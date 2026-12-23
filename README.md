# Oto Bakım & Servis (OtoBakimDB)

Oto Bakım & Servis; müşterilerin araçlarını kaydedebildiği, servis ve bakım randevusu oluşturabildiği, paket haklarını takip edebildiği ve oto bakım ürünlerini inceleyip sipariş verebildiği full-stack bir web uygulamasıdır. Yönetim paneli randevu ve stok takibini tek çatı altında sağlar.

## Grup Üyeleri

- **Berken Asaf Çiftci** — `250291025`
- **Sena Sönmez** — `250291006`

## Erişim ve Bağlantılar

- **GitHub Deposu:** https://github.com/senasonmez2317-jpg/oto-bakim-projesi
- **Yerel Web Adresi:** `http://127.0.0.1:8000`
- **Swagger API Dokümantasyonu:** `http://127.0.0.1:8000/docs`

> Uygulama yerel ortamda Microsoft SQL Server (`OtoBakimDB`) üzerinde çalışacak şekilde yapılandırılmıştır; kurulum adımları aşağıdadır.

## Test Hesap Bilgileri (`database/ornek_veriler.sql`)

| Rol | Ad Soyad | Telefon | Şifre | Not |
|---|---|---|---|---|
| **Admin** | Ahmet Yılmaz | `05551112233` | `123456` | Yönetim paneli (`admin.html`) erişimi |
| **Personel** | Mehmet Demir | `05552223344` | `123456` | Personel hesabı |
| **Müşteri** | Ayşe Kaya | `05553334455` | `123456` | 2 kayıtlı araç ve aktif 5'li VIP Yıkama Paketi |
| **Müşteri** | Can Öztürk | `05554445566` | `123456` | 1 kayıtlı araç ve 1 örnek sipariş |

> Girişlerde telefon numarası boşluklu veya boşluksuz yazılabilir (güncel `backend/main.py` ile).

## Öne Çıkan Özellikler

### Ana Sayfa — `frontend/index.html`
- Kullanıcı kaydı ve telefon numarası/şifre ile giriş
- Araç ekleme ve kayıtlı araçları görüntüleme
- Bakım hizmetleri ile paketleri listeleme
- Form doğrulama, yüklenme ve hata durumları

### Randevu — `frontend/randevu.html`
- Kayıtlı araç, hizmet veya aktif paket seçimi
- Seçilen araç, işlem, süre, tarih ve tutarı gösteren canlı özet
- Ön yüzde (frontend) Pazartesi kapalılığı, 06:00–22:00 saat seçimi ve dolu saat/geçmiş saat kontrolü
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

### Ortak Tasarım ve Yardımcılar — `frontend/style.css`, `frontend/app.js`
Arayüz koyu arka plan, beyaz kartlar ve limon yeşili vurgu renkleriyle stillendirilmiştir (`frontend/style.css`). `frontend/app.js` içindeki ortak yardımcılar toast bildirimleri, HTML kaçışlama, API hata yönetimi, işlem sırasında butonların devre dışı bırakılması ve `localStorage` tabanlı oturum/menü güncellemesini sağlar.

## Teknolojiler

- **Frontend:** HTML5, CSS3, Vanilla JavaScript
- **Backend:** Python, FastAPI, Uvicorn
- **Veritabanı:** Microsoft SQL Server (`OtoBakimDB`), `pyodbc`
- **API:** FastAPI üzerinden sunulan 12 REST ucu

## Veritabanı Mimarisi (`OtoBakimDB`)

Veritabanı 3NF ilkelerine uygun olarak **10 ilişkisel tablo**, **2 tetikleyici (trigger)** ve **2 görünüm (view)** içerir:

- **Tablolar (`database/tablolar.sql`):** `Kullanicilar`, `Araclar`, `Hizmetler`, `Paketler`, `Paket_Icerikleri` (N–M ara tablo), `Musteri_Paketleri`, `Urunler`, `Randevular`, `Siparisler`, `Siparis_Detay` (N–M ara tablo).
- **Tetikleyiciler (`database/trigger_view.sql`):**
  - `trg_StokDus` (`AFTER INSERT ON Siparis_Detay`) — Eklenen sipariş kalemi için `Urunler.StokAdedi` değerini düşürür (negatif stok `StokAdedi >= 0` CHECK kısıtı ile engellenir).
  - `trg_PaketHakkiDus` (`AFTER UPDATE ON Randevular`) — Randevu durumu `Tamamlandi` dışından `Tamamlandi` durumuna geçtiğinde bağlı müşteri paketinin kalan hakkını 1 azaltır; 0 veya altına inerse `AktifMi = 0` yapar.
- **Görünümler (`database/trigger_view.sql`):**
  - `vw_RandevuListesi` — `Randevular`, `Araclar`, `Kullanicilar`, `Hizmetler`, `Musteri_Paketleri` ve `Paketler` (6 tablo) kayıtlarını birleştirir.
  - `vw_AktifMusteriPaketleri` — `AktifMi = 1` ve `BitisTarihi >= GETDATE()` koşulunu sağlayan müşteri paketlerini listeler (`KalanHak` alanını gösterir, `KalanHak > 0` filtresi uygulamaz).

## REST API Uç Noktaları (Toplam 12)

| Metot | Uç Nokta | Açıklama |
|---|---|---|
| `POST` | `/api/kayit`, `/api/giris` | Kullanıcı kaydı ve telefon/şifre ile giriş (2) |
| `GET`, `POST` | `/api/araclar/{kullanici_id}`, `/api/araclar` | Araç listeleme ve yeni araç ekleme (2) |
| `GET` | `/api/hizmetler`, `/api/paketler`, `/api/musteri-paketleri/{kullanici_id}` | Hizmet, paket ve aktif müşteri paketleri (3) |
| `GET`, `POST` | `/api/randevular` | `vw_RandevuListesi` listesi ve yeni randevu oluşturma (2) |
| `PUT` | `/api/randevular/{randevu_id}/durum` | Durum güncelleme (`trg_PaketHakkiDus` tetiklenir) (1) |
| `GET` | `/api/urunler` | Aksesuar ve bakım ürünlerini listeleme (1) |
| `POST` | `/api/siparisler` | Sipariş oluşturma (`trg_StokDus` tetiklenir, DB hatasında rollback) (1) |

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
├── Oto_Bakim_Servis_Proje_ve_Guvenlik_Raporu_ER_Ekli.pdf
├── OtoBakimDB_5_Dakika_Revize_12_Slayt.pptx
├── security_review_md.md
└── readme_md.md