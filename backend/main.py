from fastapi import FastAPI, HTTPException, Request
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import Optional, List
import pyodbc

app = FastAPI(title="Oto Bakım ve Aksesuar API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.middleware("http")
async def cache_kapat(request: Request, call_next):
    response = await call_next(request)
    if request.url.path == "/" or request.url.path.endswith((".html", ".css", ".js")):
        response.headers["Cache-Control"] = "no-store, no-cache, must-revalidate"
    return response

def get_db_connection():
    conn_str = (
        "DRIVER={ODBC Driver 17 for SQL Server};"
        "SERVER=localhost;"
        "DATABASE=OtoBakimDB;"
        "Trusted_Connection=yes;"
    )
    return pyodbc.connect(conn_str)

# --- VERİ MODELLERİ (Frontend'den gelecek verilerin şablonu) ---
class KayitModel(BaseModel):
    AdSoyad: str
    Telefon: str
    Email: Optional[str] = None
    Sifre: str

class GirisModel(BaseModel):
    Telefon: str
    Sifre: str

class AracEkleModel(BaseModel):
    KullaniciID: int
    Plaka: str
    MarkaModel: str
    KasaTipi: str  # Sedan, Hatchback, SUV, Ticari

class RandevuOlusturModel(BaseModel):
    AracID: int
    HizmetID: Optional[int] = None
    MusteriPaketID: Optional[int] = None
    RandevuTarihi: str  # Örn: "2026-12-15 14:30:00"
    ToplamTutar: float = 0

class DurumGuncelleModel(BaseModel):
    Durum: str  # Bekliyor, Islemde, Tamamlandi, Iptal

class SepetKalemi(BaseModel):
    UrunID: int
    Adet: int
    BirimFiyat: float

class SiparisOlusturModel(BaseModel):
    KullaniciID: int
    Kalemler: List[SepetKalemi]

# --- 1. KULLANICI İŞLEMLERİ ---
@app.post("/api/kayit")
def kayit_ol(veri: KayitModel):
    conn = get_db_connection()
    cursor = conn.cursor()
    try:
        cursor.execute(
            "INSERT INTO Kullanicilar (AdSoyad, Telefon, Email, Sifre) VALUES (?, ?, ?, ?)",
            (veri.AdSoyad, veri.Telefon, veri.Email, veri.Sifre)
        )
        conn.commit()
        return {"mesaj": "Kayıt başarılı!"}
    except pyodbc.IntegrityError:
        raise HTTPException(status_code=400, detail="Bu telefon veya e-posta zaten kayıtlı.")
    finally:
        conn.close()

@app.post("/api/giris")
def giris_yap(veri: GirisModel):
    temiz_tel = "".join(veri.Telefon.split())
    conn = get_db_connection()
    cursor = conn.cursor()
    cursor.execute(
        "SELECT KullaniciID, AdSoyad, Telefon, Email, Rol FROM Kullanicilar WHERE REPLACE(Telefon, ' ', '') = ? AND Sifre = ?",
        (temiz_tel, veri.Sifre)
    )
    user = cursor.fetchone()
    conn.close()
    if not user:
        raise HTTPException(status_code=401, detail="Telefon veya şifre hatalı.")
    return {
        "KullaniciID": user[0],
        "AdSoyad": user[1],
        "Telefon": user[2],
        "Email": user[3],
        "Rol": user[4]
    }

# --- 2. ARAÇ İŞLEMLERİ ---
@app.get("/api/araclar/{kullanici_id}")
def kullanici_araclari(kullanici_id: int):
    conn = get_db_connection()
    cursor = conn.cursor()
    cursor.execute("SELECT AracID, Plaka, MarkaModel, KasaTipi FROM Araclar WHERE KullaniciID = ?", (kullanici_id,))
    satirlar = cursor.fetchall()
    conn.close()
    return [{"AracID": s[0], "Plaka": s[1], "MarkaModel": s[2], "KasaTipi": s[3]} for s in satirlar]

@app.post("/api/araclar")
def arac_ekle(veri: AracEkleModel):
    conn = get_db_connection()
    cursor = conn.cursor()
    try:
        cursor.execute(
            "INSERT INTO Araclar (KullaniciID, Plaka, MarkaModel, KasaTipi) VALUES (?, ?, ?, ?)",
            (veri.KullaniciID, veri.Plaka.upper(), veri.MarkaModel, veri.KasaTipi)
        )
        conn.commit()
        return {"mesaj": "Araç eklendi."}
    except pyodbc.IntegrityError:
        raise HTTPException(status_code=400, detail="Bu plaka zaten kayıtlı.")
    finally:
        conn.close()

# --- 3. HİZMETLER VE PAKETLER ---
@app.get("/api/hizmetler")
def hizmetleri_getir():
    conn = get_db_connection()
    cursor = conn.cursor()
    cursor.execute("SELECT HizmetID, HizmetAdi, Aciklama, TabanFiyat, SureDakika FROM Hizmetler")
    satirlar = cursor.fetchall()
    conn.close()
    return [{"HizmetID": s[0], "HizmetAdi": s[1], "Aciklama": s[2], "TabanFiyat": float(s[3]), "SureDakika": s[4]} for s in satirlar]

@app.get("/api/paketler")
def paketleri_getir():
    conn = get_db_connection()
    cursor = conn.cursor()
    cursor.execute("SELECT PaketID, PaketAdi, Fiyat, KullanimHakki, GecerlilikGun FROM Paketler")
    satirlar = cursor.fetchall()
    conn.close()
    return [{"PaketID": s[0], "PaketAdi": s[1], "Fiyat": float(s[2]), "KullanimHakki": s[3], "GecerlilikGun": s[4]} for s in satirlar]

@app.get("/api/musteri-paketleri/{kullanici_id}")
def aktif_musteri_paketleri(kullanici_id: int):
    conn = get_db_connection()
    cursor = conn.cursor()
    cursor.execute("SELECT * FROM vw_AktifMusteriPaketleri WHERE KullaniciID = ?", (kullanici_id,))
    sutunlar = [c[0] for c in cursor.description]
    satirlar = cursor.fetchall()
    conn.close()
    return [dict(zip(sutunlar, s)) for s in satirlar]

# --- 4. RANDEVU İŞLEMLERİ ---
@app.get("/api/randevular")
def randevulari_getir():
    conn = get_db_connection()
    cursor = conn.cursor()
    cursor.execute("SELECT * FROM vw_RandevuListesi ORDER BY RandevuTarihi DESC")
    sutunlar = [c[0] for c in cursor.description]
    satirlar = cursor.fetchall()
    conn.close()
    return [dict(zip(sutunlar, s)) for s in satirlar]

@app.post("/api/randevular")
def randevu_olustur(veri: RandevuOlusturModel):
    conn = get_db_connection()
    cursor = conn.cursor()
    cursor.execute(
        "INSERT INTO Randevular (AracID, HizmetID, MusteriPaketID, RandevuTarihi, ToplamTutar) VALUES (?, ?, ?, ?, ?)",
        (veri.AracID, veri.HizmetID, veri.MusteriPaketID, veri.RandevuTarihi, veri.ToplamTutar)
    )
    conn.commit()
    conn.close()
    return {"mesaj": "Randevu oluşturuldu."}

@app.put("/api/randevular/{randevu_id}/durum")
def randevu_durum_guncelle(randevu_id: int, veri: DurumGuncelleModel):
    conn = get_db_connection()
    cursor = conn.cursor()
    # Bu UPDATE çalıştığında veritabanındaki trg_PaketHakkiDus trigger'ı otomatik tetiklenir!
    cursor.execute("UPDATE Randevular SET Durum = ? WHERE RandevuID = ?", (veri.Durum, randevu_id))
    conn.commit()
    conn.close()
    return {"mesaj": f"Randevu durumu '{veri.Durum}' olarak güncellendi."}

# --- 5. AKSESUAR ÜRÜNLER VE SİPARİŞ ---
@app.get("/api/urunler")
def urunleri_getir():
    conn = get_db_connection()
    cursor = conn.cursor()
    cursor.execute("SELECT UrunID, UrunAdi, Kategori, Fiyat, StokAdedi FROM Urunler")
    satirlar = cursor.fetchall()
    conn.close()
    return [{"UrunID": s[0], "UrunAdi": s[1], "Kategori": s[2], "Fiyat": float(s[3]), "StokAdedi": s[4]} for s in satirlar]

@app.post("/api/siparisler")
def siparis_ver(veri: SiparisOlusturModel):
    conn = get_db_connection()
    cursor = conn.cursor()
    try:
        toplam = sum(k.Adet * k.BirimFiyat for k in veri.Kalemler)
        cursor.execute("INSERT INTO Siparisler (KullaniciID, ToplamTutar) OUTPUT INSERTED.SiparisID VALUES (?, ?)", (veri.KullaniciID, toplam))
        siparis_id = cursor.fetchone()[0]
        
        for kalem in veri.Kalemler:
            # Bu INSERT çalıştığında veritabanındaki trg_StokDus trigger'ı otomatik stok düşer!
            cursor.execute(
                "INSERT INTO Siparis_Detay (SiparisID, UrunID, Adet, BirimFiyat) VALUES (?, ?, ?, ?)",
                (siparis_id, kalem.UrunID, kalem.Adet, kalem.BirimFiyat)
            )
        conn.commit()
        return {"mesaj": "Sipariş oluşturuldu, stoklar güncellendi.", "SiparisID": siparis_id}
    except pyodbc.Error:
        conn.rollback()
        raise HTTPException(status_code=400, detail="Stok yetersiz veya sipariş hatası oluştu.")
    finally:
        conn.close()
        
from fastapi.staticfiles import StaticFiles
app.mount("/", StaticFiles(directory="frontend", html=True), name="frontend")