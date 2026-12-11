CREATE DATABASE OtoBakimDB;
GO
USE OtoBakimDB;
GO

CREATE TABLE Kullanicilar(
    KullaniciID INT PRIMARY KEY IDENTITY(1,1),
    AdSoyad NVARCHAR(100) NOT NULL,
    Telefon NVARCHAR(15) UNIQUE NOT NULL,
    Email NVARCHAR(100) UNIQUE,
    Sifre NVARCHAR(255) NOT NULL,
    Rol NVARCHAR(20) DEFAULT 'Musteri' CHECK(Rol IN ('Musteri','Personel','Admin')),
    KayitTarihi DATETIME DEFAULT GETDATE()
);

CREATE TABLE Araclar(
    AracID INT PRIMARY KEY IDENTITY(1,1),
    KullaniciID INT NOT NULL FOREIGN KEY REFERENCES Kullanicilar(KullaniciID),
    Plaka NVARCHAR(15) UNIQUE NOT NULL,
    MarkaModel NVARCHAR(100) NOT NULL,
    KasaTipi NVARCHAR(30) NOT NULL CHECK(KasaTipi IN ('Sedan','Hatchback','SUV','Ticari')) 
);

CREATE TABLE Hizmetler (
    HizmetID INT PRIMARY KEY IDENTITY(1,1),
    HizmetAdi NVARCHAR(100) NOT NULL,
    Aciklama NVARCHAR(255),
    TabanFiyat DECIMAL(10,2) NOT NULL,
    SureDakika INT NOT NULL 
);

CREATE TABLE Paketler (
    PaketID INT PRIMARY KEY IDENTITY(1,1),
    PaketAdi NVARCHAR(100) NOT NULL,
    Fiyat DECIMAL(10,2) NOT NULL,
    KullanimHakki INT NOT NULL, 
    GecerlilikGun INT NOT NULL  
);

CREATE TABLE Paket_Icerikleri (
    PaketID INT NOT NULL FOREIGN KEY REFERENCES Paketler(PaketID),
    HizmetID INT NOT NULL FOREIGN KEY REFERENCES Hizmetler(HizmetID),
    PRIMARY KEY (PaketID, HizmetID)
);

CREATE TABLE Musteri_Paketleri (
    MusteriPaketID INT PRIMARY KEY IDENTITY(1,1),
    KullaniciID INT NOT NULL FOREIGN KEY REFERENCES Kullanicilar(KullaniciID),
    PaketID INT NOT NULL FOREIGN KEY REFERENCES Paketler(PaketID),
    KalanHak INT NOT NULL,
    BitisTarihi DATETIME NOT NULL,
    AktifMi BIT DEFAULT 1
);

CREATE TABLE Urunler (
    UrunID INT PRIMARY KEY IDENTITY(1,1),
    UrunAdi NVARCHAR(120) NOT NULL,
    Kategori NVARCHAR(50) NOT NULL, 
    Fiyat DECIMAL(10,2) NOT NULL,
    StokAdedi INT NOT NULL CHECK (StokAdedi >= 0) 
);

CREATE TABLE Randevular (
    RandevuID INT PRIMARY KEY IDENTITY(1,1),
    AracID INT NOT NULL FOREIGN KEY REFERENCES Araclar(AracID),
    HizmetID INT NULL FOREIGN KEY REFERENCES Hizmetler(HizmetID),
    MusteriPaketID INT NULL FOREIGN KEY REFERENCES Musteri_Paketleri(MusteriPaketID),
    RandevuTarihi DATETIME NOT NULL,
    Durum NVARCHAR(30) DEFAULT 'Bekliyor' CHECK (Durum IN ('Bekliyor', 'Islemde', 'Tamamlandi', 'Iptal')),
    ToplamTutar DECIMAL(10,2) DEFAULT 0
);

CREATE TABLE Siparisler (
    SiparisID INT PRIMARY KEY IDENTITY(1,1),
    KullaniciID INT NOT NULL FOREIGN KEY REFERENCES Kullanicilar(KullaniciID),
    SiparisTarihi DATETIME DEFAULT GETDATE(),
    ToplamTutar DECIMAL(10,2) DEFAULT 0
);

CREATE TABLE Siparis_Detay (
    DetayID INT PRIMARY KEY IDENTITY(1,1),
    SiparisID INT NOT NULL FOREIGN KEY REFERENCES Siparisler(SiparisID),
    UrunID INT NOT NULL FOREIGN KEY REFERENCES Urunler(UrunID),
    Adet INT NOT NULL CHECK (Adet > 0),
    BirimFiyat DECIMAL(10,2) NOT NULL
);
GO