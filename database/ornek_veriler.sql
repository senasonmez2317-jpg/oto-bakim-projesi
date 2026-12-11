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
INSERT INTO Urunler (UrunAdi, Kategori, Fiyat, StokAdedi) VALUES
('Bosch Aerotwin Silecek Takımı', 'Yedek Parça', 750.00, 25),
('Meguiar''s Hızlı Cila Spreyi 500ml', 'Bakım Kimyasalı', 520.00, 40),
('Mikrofiber Kurulama Havlusu (90x60)', 'İç Aksesuar', 240.00, 60),
('3D Havuzlu Oto Paspas Seti', 'İç Aksesuar', 1150.00, 15);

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