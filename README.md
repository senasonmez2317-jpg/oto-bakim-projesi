# Oto Bakım & Servis

Oto Bakım & Servis; müşterilerin araçlarını kaydedebildiği, servis randevusu oluşturabildiği ve oto bakım ürünlerini inceleyip sipariş verebildiği full-stack bir web uygulamasıdır. Yönetim paneli randevu ve stok takibini sağlar.

## Öne Çıkan Özellikler

### Ana Sayfa — `frontend/index.html`

- Kullanıcı kaydı ve telefon numarasıyla giriş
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
- **Veritabanı:** Microsoft SQL Server, `pyodbc`
- **API:** FastAPI üzerinden sunulan REST uçları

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
- Veritabanını hazırlamak için SQL Server Management Studio veya eşdeğer bir araç

### 1. Python ortamını hazırlayın

Komutları proje ana dizininde PowerShell ile çalıştırın:

```powershell
py -m venv venv
.\venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
```

### 2. Veritabanını oluşturun

SQL Server’da aşağıdaki dosyaları sırasıyla çalıştırın:

1. `database/tablolar.sql` — `OtoBakimDB` veritabanını ve tabloları oluşturur.
2. `database/trigger_view.sql` — veritabanı tetikleyicilerini ve görünümlerini ekler.
3. `database/ornek_veriler.sql` — örnek kullanıcı, hizmet, paket ve ürün verilerini ekler.

Backend’in `backend/main.py` içindeki bağlantı ayarları `localhost`, `OtoBakimDB`, Windows güvenilir bağlantısı ve ODBC Driver 17 kullanacak şekilde tanımlıdır. Farklı bir veritabanı ortamında bu bağlantı ayarları ve ODBC sürücüsü kendi kurulumunuza göre düzenlenmelidir.

### 3. Uygulamayı başlatın

Proje ana dizininde:

```powershell
uvicorn backend.main:app --reload
```

Uygulamayı [http://127.0.0.1:8000](http://127.0.0.1:8000) adresinden açın. Backend, `frontend/` klasöründeki statik dosyaları da sunar.

Alternatif olarak, Python ortamı ve veritabanı hazırlandıktan sonra Windows’ta `baslat.bat` dosyasını çalıştırabilirsiniz.

## Güvenlik Notu

Bu proje geliştirme ve demo amaçlıdır. [SECURITY-REVIEW.md](./SECURITY-REVIEW.md) raporunda, tüm randevuları listeleyen ve randevu durumunu güncelleyen API uçlarında sunucu tarafı kimlik doğrulama ve yönetici yetkilendirmesi eksikliği belirtilmiştir. Bu nedenle yetkisiz kişiler randevu ve müşteri bilgilerine erişebilir veya randevu durumlarını değiştirebilir. Canlıya almadan önce bu işlemler sunucu tarafında güvenli biçimde yetkilendirilmeli; yalnızca frontend kontrollerine güvenilmemelidir.