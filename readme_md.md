# Oto Bakım & Servis

Oto Bakım & Servis; müşterilerin araçlarını kaydedebildiği, servis ve bakım randevusu oluşturabildiği, paket haklarını takip edebildiği ve oto bakım ürünlerini inceleyip sipariş verebildiği full-stack bir web uygulamasıdır. Yönetim paneli randevu ve stok takibini tek çatı altında sağlar.

## Öne Çıkan Özellikler

### Ana Sayfa — `frontend/index.html`

- Kullanıcı kaydı ve telefon numarası/şifre ile giriş
- Araç ekleme ve kayıtlı araçları görüntüleme
- Bakım hizmetleri ile paketleri listeleme
- Form doğrulama, yüklenme ve hata durumları

### Randevu — `frontend/randevu.html`

- Kayıtlı araç, hizmet veya aktif paket seçimi
- Seçilen araç, işlem, süre, tarih ve tutarı gösteren canlı özet
- Pazartesi günleri kapalı randevu takvimi
- 06:00–22:00 çalışma saatleri; geçmiş saatler ve dolu randevu aralıkları seçilemez
- Randevularım tablosunda durum etiketleri

### Aksesuar Mağazası — `frontend/aksesuar.html`

- Ürün arama ve kategori filtreleme
- Kategori ikonları ve ürün görselleri
- Ürün ekleme/çıkarma ve toplam tutar hesabı
- Sayfa kaydırılırken görünür kalan sticky sepet
- Sipariş ve stok durumlarına yönelik bildirimler

### Yönetim Paneli — `frontend/admin.html`

- Toplam randevu, bekleyen randevu, işlemdeki randevu ve ürün sayısı KPI kartları
- Randevu durumlarını görüntüleme ve güncelleme
- Ürün stoklarını ve kategorilerini görüntüleme, stok tablosunda arama
- Düşük stok seviyeleri için görsel uyarılar

### Ortak Tasarım ve Bildirimler

Arayüz koyu tema, cam efekti (Glassmorphism) ve kırmızı vurgu renkleri kullanır. `frontend/app.js` içindeki ortak yardımcılar toast bildirimleri, HTML kaçışlama, API hata yönetimi ve işlem sırasında butonların devre dışı bırakılması işlevlerini sağlar.

## Teknolojiler

- **Frontend:** HTML5, CSS3, Vanilla JavaScript
- **Backend:** Python, FastAPI, Uvicorn
- **Veritabanı:** Microsoft SQL Server (`OtoBakimDB`), `pyodbc`
- **API:** FastAPI üzerinden sunulan REST uçları

## Veritabanı Mimarisi (`OtoBakimDB`)

Veritabanı 3NF ilkelerine uygun olarak **10 ilişkisel tablo**, **2 tetikleyici (trigger)** ve **2 görünüm (view)** içerir:

- **Tablolar:** `Kullanicilar`, `Araclar`, `Hizmetler`, `Paketler`, `Paket_Icerikleri` (N–M ara tablo), `Musteri_Paketleri`, `Urunler`, `Randevular`, `Siparisler`, `Siparis_Detay` (N–M ara tablo).
- **Tetikleyiciler (`database/trigger_view.sql`):**
  - `trg_StokDus` — `Siparis_Detay` tablosuna kayıt eklendiğinde `Urunler.StokAdedi` değerini düşürür.
  - `trg_PaketHakkiDus` — Randevu durumu `Tamamlandi` olduğunda bağlı müşteri paketinin kalan hakkını 1 azaltır; 0 olursa paketi pasifleştirir (`AktifMi = 0`).
- **Görünümler (`database/trigger_view.sql`):**
  - `vw_RandevuListesi` — Randevu, araç, müşteri, hizmet ve paket bilgilerini birleştirir.
  - `vw_AktifMusteriPaketleri` — Süresi dolmamış ve aktif müşteri paketlerini listeler.

## Temel REST API Uç Noktaları

| Metot | Uç Nokta | Açıklama |
|---|---|---|
| `POST` | `/api/kayit`, `/api/giris` | Kullanıcı kaydı ve telefon/şifre ile giriş |
| `GET`, `POST` | `/api/araclar/{kullanici_id}`, `/api/araclar` | Araç listeleme ve yeni araç ekleme |
| `GET` | `/api/hizmetler`, `/api/paketler` | Hizmet ve paket katalogları |
| `GET` | `/api/musteri-paketleri/{kullanici_id}` | `vw_AktifMusteriPaketleri` üzerinden aktif paketler |
| `GET`, `POST` | `/api/randevular` | `vw_RandevuListesi` listesi ve yeni randevu oluşturma |
| `PUT` | `/api/randevular/{randevu_id}/durum` | Durum güncelleme (`trg_PaketHakkiDus` tetiklenir) |
| `GET` | `/api/urunler` | Aksesuar ve bakım ürünlerini listeleme |
| `POST` | `/api/siparisler` | Sipariş oluşturma (`trg_StokDus` tetiklenir, hata halinde rollback) |

## Proje Yapısı

```text
.
├── backend/
│   └── main.py
├── database/
│   ├── tablolar.sql
│   ├── trigger_view.sql
│   └── ornek_veriler.sql
├── frontend/
│   ├── admin.html
│   ├── aksesuar.html
│   ├── app.js
│   ├── index.html
│   ├── randevu.html
│   ├── style.css
│   └── images/
├── baslat.bat
├── requirements.txt
├── SECURITY-REVIEW.md
└── README.md
```

## Kurulum ve Çalıştırma

### Gereksinimler

- Python
- Microsoft SQL Server
- SQL Server ODBC Driver 17
- Veritabanını hazırlamak için SQL Server Management Studio (SSMS) veya eşdeğer bir araç

### 1. Python ortamını hazırlayın

Komutları proje ana dizininde PowerShell ile çalıştırın:

```powershell
py -m venv venv
.\venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
```

### 2. Veritabanını oluşturun

SQL Server’da aşağıdaki dosyaları sırasıyla çalıştırın:

1. `database/tablolar.sql` — `OtoBakimDB` veritabanını ve 10 tabloyu oluşturur.
2. `database/trigger_view.sql` — Tetikleyicileri (`trg_StokDus`, `trg_PaketHakkiDus`) ve görünümleri (`vw_RandevuListesi`, `vw_AktifMusteriPaketleri`) ekler.
3. `database/ornek_veriler.sql` — Örnek kullanıcı, araç, hizmet, paket, ürün ve test sipariş verilerini ekler.

Backend’in `backend/main.py` içindeki bağlantı ayarları `localhost`, `OtoBakimDB`, Windows güvenilir bağlantısı ve ODBC Driver 17 kullanacak şekilde tanımlıdır. Farklı bir ortamda bu bağlantı ayarları ve ODBC sürücüsü kendi kurulumunuza göre düzenlenmelidir.

### 3. Uygulamayı başlatın

Proje ana dizininde:

```powershell
uvicorn backend.main:app --reload
```

Uygulamayı [http://127.0.0.1:8000](http://127.0.0.1:8000) adresinden açın. Backend, `frontend/` klasöründeki statik dosyaları da sunar.

Alternatif olarak, Python ortamı ve veritabanı hazırlandıktan sonra Windows’ta `baslat.bat` dosyasını çalıştırabilirsiniz.

## Güvenlik Notu

Bu proje geliştirme ve demo amaçlıdır. Tespit edilen güvenlik bulgularının (sunucu tarafı yetkilendirme eksikliği, düz metin parola saklama ve geniş CORS ayarları) tamamı [SECURITY-REVIEW.md](./SECURITY-REVIEW.md) dosyasında raporlanmıştır. Canlı ortama alınmadan önce tüm kritik ve orta düzey bulgular giderilmeli; ayrıca `database/ornek_veriler.sql` içindeki örnek/gerçek iletişim bilgileri temizlenmelidir.