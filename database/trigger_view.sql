USE OtoBakimDB;
GO

-- =============================================
-- 1. TRIGGER: Sipariş verildiğinde ürün stoğunu otomatik düşürür
-- =============================================
CREATE TRIGGER trg_StokDus
ON Siparis_Detay
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE u
    SET u.StokAdedi = u.StokAdedi - i.Adet
    FROM Urunler u
    INNER JOIN inserted i ON u.UrunID = i.UrunID;
END;
GO

-- =============================================
-- 2. TRIGGER: Randevu tamamlandığında müşteri paket hakkını 1 azaltır
-- =============================================
CREATE TRIGGER trg_PaketHakkiDus
ON Randevular
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Sadece durumu 'Tamamlandi' olarak güncellenen ve paket kullanan kayıtları yakala
    IF UPDATE(Durum)
    BEGIN
        UPDATE mp
        SET mp.KalanHak = mp.KalanHak - 1,
            mp.AktifMi = CASE WHEN (mp.KalanHak - 1) <= 0 THEN 0 ELSE 1 END
        FROM Musteri_Paketleri mp
        INNER JOIN inserted i ON mp.MusteriPaketID = i.MusteriPaketID
        INNER JOIN deleted d ON i.RandevuID = d.RandevuID
        WHERE i.Durum = 'Tamamlandi' 
          AND d.Durum <> 'Tamamlandi'
          AND i.MusteriPaketID IS NOT NULL;
    END
END;
GO

-- =============================================
-- 3. VIEW: Randevu detaylarını tek tabloda birleştiren rapor görünümü
-- =============================================
CREATE VIEW vw_RandevuListesi AS
SELECT 
    r.RandevuID,
    k.AdSoyad AS MusteriAdi,
    k.Telefon,
    a.Plaka,
    a.MarkaModel,
    a.KasaTipi,
    ISNULL(h.HizmetAdi, p.PaketAdi + ' (Paket Kullanımı)') AS IslemAdi,
    r.RandevuTarihi,
    r.Durum,
    r.ToplamTutar
FROM Randevular r
INNER JOIN Araclar a ON r.AracID = a.AracID
INNER JOIN Kullanicilar k ON a.KullaniciID = k.KullaniciID
LEFT JOIN Hizmetler h ON r.HizmetID = h.HizmetID
LEFT JOIN Musteri_Paketleri mp ON r.MusteriPaketID = mp.MusteriPaketID
LEFT JOIN Paketler p ON mp.PaketID = p.PaketID;
GO

-- =============================================
-- 4. VIEW: Müşterilerin aktif paket ve kalan haklarını gösteren görünüm
-- =============================================
CREATE VIEW vw_AktifMusteriPaketleri AS
SELECT 
    mp.MusteriPaketID,
    k.KullaniciID,
    k.AdSoyad AS MusteriAdi,
    p.PaketAdi,
    mp.KalanHak,
    p.KullanimHakki AS ToplamHak,
    mp.BitisTarihi,
    mp.AktifMi
FROM Musteri_Paketleri mp
INNER JOIN Kullanicilar k ON mp.KullaniciID = k.KullaniciID
INNER JOIN Paketler p ON mp.PaketID = p.PaketID
WHERE mp.AktifMi = 1 AND mp.BitisTarihi >= GETDATE();
GO