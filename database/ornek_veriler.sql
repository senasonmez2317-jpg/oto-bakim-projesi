USE OtoBakimDB;
GO

-- 1. Kullanıcılar (Admin, Personel ve Müşteriler)
INSERT INTO Kullanicilar (AdSoyad, Telefon, Email, Sifre, Rol) VALUES
('Ahmet Yılmaz', '05551112233', 'ahmet@otobakim.com', '123456', 'Admin'),
('Mehmet Demir', '05552223344', 'mehmet@otobakim.com', '123456', 'Personel'),
('Ayşe Kaya', '05553334455', 'ayse@gmail.com', '123456', 'Musteri'),
('Can Öztürk', '05554445566', 'can@gmail.com', '123456', 'Musteri');

-- 2. Araçlar (Ayşe ve Can'ın araçları)
INSERT INTO Araclar (KullaniciID, Plaka, MarkaModel, KasaTipi) VALUES
(3, '23 AB 123', 'Volkswagen Passat', 'Sedan'),
(3, '23 CD 456', 'Hyundai Tucson', 'SUV'),
(4, '34 EF 789', 'Ford Focus', 'Hatchback');

-- 3. Hizmetler
INSERT INTO Hizmetler (HizmetAdi, Aciklama, TabanFiyat, SureDakika) VALUES
('İç-Dış Detaylı Yıkama', 'Köpüklü dış yıkama, iç süpürme ve torpido bakımı', 350.00, 45),
('Seramik Kaplama', '3 yıl garantili boya koruma ve su itici seramik kaplama', 6500.00, 240),
('Pasta Cila & Boya Koruma', 'Kılcal çizik giderme ve derin parlaklık', 2500.00, 150),
('Motor Temizliği ve Koruma', 'Susuz özel solüsyon ile detaylı motor temizliği', 600.00, 40);

-- 4. Paketler
INSERT INTO Paketler (PaketAdi, Fiyat, KullanimHakki, GecerlilikGun) VALUES
('5''li VIP Yıkama Paketi', 1400.00, 5, 90),
('Kışlık Tam Koruma Paketi', 2800.00, 3, 120);

-- 5. Paket İçerikleri (N-N İlişki)
INSERT INTO Paket_Icerikleri (PaketID, HizmetID) VALUES
(1, 1), -- VIP Pakette İç-Dış Yıkama var
(2, 1), -- Kışlık Pakette İç-Dış Yıkama var
(2, 4); -- Kışlık Pakette Motor Temizliği var

-- 6. Müşteri Paketleri (Ayşe 5'li VIP paket almış olsun)
INSERT INTO Musteri_Paketleri (KullaniciID, PaketID, KalanHak, BitisTarihi) VALUES
(3, 1, 5, DATEADD(DAY, 90, GETDATE()));

-- 7. Oto Parça ve Aksesuar Ürünleri
IF NOT EXISTS (SELECT 1 FROM Urunler WHERE UrunAdi = N'Bosch Aerotwin Silecek Takımı')
    INSERT INTO Urunler (UrunAdi, Kategori, Fiyat, StokAdedi)
    VALUES (N'Bosch Aerotwin Silecek Takımı', N'Yedek Parça', 750.00, 25);

IF NOT EXISTS (SELECT 1 FROM Urunler WHERE UrunAdi = N'Meguiar''s Hızlı Cila Spreyi 500ml')
    INSERT INTO Urunler (UrunAdi, Kategori, Fiyat, StokAdedi)
    VALUES (N'Meguiar''s Hızlı Cila Spreyi 500ml', N'Bakım Kimyasalı', 520.00, 40);

IF NOT EXISTS (SELECT 1 FROM Urunler WHERE UrunAdi = N'Mikrofiber Kurulama Havlusu (90x60)')
    INSERT INTO Urunler (UrunAdi, Kategori, Fiyat, StokAdedi)
    VALUES (N'Mikrofiber Kurulama Havlusu (90x60)', N'İç Aksesuar', 240.00, 60);

IF NOT EXISTS (SELECT 1 FROM Urunler WHERE UrunAdi = N'3D Havuzlu Oto Paspas Seti')
    INSERT INTO Urunler (UrunAdi, Kategori, Fiyat, StokAdedi)
    VALUES (N'3D Havuzlu Oto Paspas Seti', N'İç Aksesuar', 1150.00, 15);

-- Ek tekil aksesuar ve bakım ürünleri
INSERT INTO Urunler (UrunAdi, Kategori, Fiyat, StokAdedi)
SELECT v.UrunAdi, v.Kategori, v.Fiyat, v.StokAdedi
FROM (VALUES
    (N'Oto Şampuanı 1L', N'Bakım Kimyasalı', 320.00, 30),
    (N'Mikrofiber Yıkama Eldiveni', N'Yıkama Aksesuarı', 210.00, 40),
    (N'Jant Temizleyici 500ml', N'Bakım Kimyasalı', 280.00, 35),
    (N'Lastik Parlatıcı 500ml', N'Bakım Kimyasalı', 290.00, 30),
    (N'İç Mekan Temizleyici 500ml', N'Bakım Kimyasalı', 270.00, 35),
    (N'Cam Temizleyici 500ml', N'Bakım Kimyasalı', 190.00, 35),
    (N'Detay Fırça Seti (3''lü)', N'Yıkama Aksesuarı', 240.00, 30),
    (N'Mikrofiber Bez Seti (3''lü)', N'İç Aksesuar', 190.00, 40),
    (N'Torpido Koruyucu 300ml', N'Bakım Kimyasalı', 230.00, 30),
    (N'Deri Temizleyici 500ml', N'Bakım Kimyasalı', 350.00, 20),
    (N'Deri Bakım Kremi 300ml', N'Bakım Kimyasalı', 390.00, 20),
    (N'Kumaş Döşeme Temizleyici 500ml', N'Bakım Kimyasalı', 320.00, 20),
    (N'Araç Kokusu', N'İç Aksesuar', 150.00, 50),
    (N'Hızlı Detaylandırıcı 500ml', N'Bakım Kimyasalı', 380.00, 25),
    (N'Pasta Cila 250gr', N'Bakım Kimyasalı', 450.00, 20),
    (N'Boya Koruma Wax 250gr', N'Bakım Kimyasalı', 520.00, 20),
    (N'Oto Cam Buz Kazıyıcı', N'Yol Güvenliği', 95.00, 40),
    (N'Dijital Lastik Basınç Ölçer', N'Yol Güvenliği', 480.00, 20),
    (N'Araç İçi Telefon Tutucu', N'İç Aksesuar', 390.00, 25),
    (N'Akü Takviye Kablosu 600A', N'Yol Güvenliği', 650.00, 15)
) AS v(UrunAdi, Kategori, Fiyat, StokAdedi)
WHERE NOT EXISTS (
    SELECT 1 FROM Urunler u WHERE u.UrunAdi = v.UrunAdi
);

-- 8. Randevular (1 tekil hizmet, 1 paket kullanımlı randevu)
INSERT INTO Randevular (AracID, HizmetID, MusteriPaketID, RandevuTarihi, Durum, ToplamTutar) VALUES
(3, 3, NULL, DATEADD(DAY, 1, GETDATE()), 'Bekliyor', 2500.00),
(1, NULL, 1, GETDATE(), 'Islemde', 0.00);

-- 9. Aksesuar Siparişleri ve Detayları (Trigger'ı test etmek için)
INSERT INTO Siparisler (KullaniciID, ToplamTutar) VALUES (4, 1270.00);

INSERT INTO Siparis_Detay (SiparisID, UrunID, Adet, BirimFiyat) VALUES
(1, 1, 1, 750.00), -- Bosch Silecek stoğu 25'ten 24'e düşecek!
(1, 2, 1, 520.00); -- Meguiar's Cila stoğu 40'tan 39'a düşecek!
GO

-- Kontrol Sorguları (Trigger'ın çalıştığını görmek için):
SELECT * FROM Urunler; -- Stokların 24 ve 39 olduğunu gör
SELECT * FROM vw_RandevuListesi; -- Hazır görünümü test et
GO
USE OtoBakimDB;
GO

-- Berken Admin kayıt
IF NOT EXISTS (SELECT 1 FROM dbo.Kullanicilar WHERE Email = 'berkenasafciftci@gmail.com')
BEGIN
    INSERT INTO dbo.Kullanicilar (AdSoyad, Telefon, Email, Sifre, Rol)
    VALUES ('Berken Çiftci', '0505 970 64 23', 'berkenasafciftci@gmail.com', 'Asaf7321', 'Admin');
END
GO

-- Sena sende buraya yazcan aynı sekilde
IF NOT EXISTS (SELECT 1 FROM dbo.Kullanicilar WHERE Email = 'arkadasin@gmail.com')
BEGIN
    INSERT INTO dbo.Kullanicilar (AdSoyad, Telefon, Email, Sifre, Rol)
    VALUES ('Kendi giris yaptigin yerin ad soyadi sena buralari tek tek yaz', '05XXXXXXXXX', 'arkadasin@gmail.com', '123456', 'Admin');
END
GO