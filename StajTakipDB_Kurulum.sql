/*
    Veritabani II - Staj Takip Sistemi
    Ogrenci: Aras Kaan Inan
    Ogrenci No: 251101042
    Veritabani: StajTakipDB

    Bu dosya SQL Server Management Studio (SSMS) uzerinde, bos bir SQL Server
    veritabaninda bastan sona calistirilmak uzere hazirlanmistir.
    Onceki StajTakipDB veritabanini siler ve yeniden olusturur.
*/

USE master;
GO

IF DB_ID(N'StajTakipDB') IS NOT NULL
BEGIN
    ALTER DATABASE StajTakipDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE StajTakipDB;
END;
GO

CREATE DATABASE StajTakipDB;
GO

USE StajTakipDB;
GO

/* GOREV 1 - Tablolar */

CREATE TABLE dbo.Bolumler
(
    BolumID INT IDENTITY(1,1) CONSTRAINT PK_Bolumler PRIMARY KEY,
    BolumAdi NVARCHAR(100) NOT NULL CONSTRAINT UQ_Bolumler_BolumAdi UNIQUE
);
GO

CREATE TABLE dbo.Danismanlar
(
    DanismanID INT IDENTITY(1,1) CONSTRAINT PK_Danismanlar PRIMARY KEY,
    Ad NVARCHAR(50) NOT NULL,
    Soyad NVARCHAR(50) NOT NULL,
    BolumID INT NOT NULL,
    Eposta NVARCHAR(100) NOT NULL CONSTRAINT UQ_Danismanlar_Eposta UNIQUE,
    CONSTRAINT FK_Danismanlar_Bolumler FOREIGN KEY (BolumID)
        REFERENCES dbo.Bolumler(BolumID)
);
GO

CREATE TABLE dbo.Ogrenciler
(
    OgrenciID INT IDENTITY(1,1) CONSTRAINT PK_Ogrenciler PRIMARY KEY,
    OgrenciNo CHAR(10) NOT NULL CONSTRAINT UQ_Ogrenciler_OgrenciNo UNIQUE,
    Ad NVARCHAR(50) NOT NULL,
    Soyad NVARCHAR(50) NOT NULL,
    BolumID INT NOT NULL,
    KayitTarihi DATE NOT NULL CONSTRAINT DF_Ogrenciler_KayitTarihi DEFAULT (CONVERT(date, GETDATE())),
    CONSTRAINT FK_Ogrenciler_Bolumler FOREIGN KEY (BolumID)
        REFERENCES dbo.Bolumler(BolumID)
);
GO

CREATE TABLE dbo.Firmalar
(
    FirmaID INT IDENTITY(1,1) CONSTRAINT PK_Firmalar PRIMARY KEY,
    FirmaAdi NVARCHAR(100) NOT NULL,
    Sehir NVARCHAR(50) NOT NULL,
    Kontenjan INT NOT NULL CONSTRAINT DF_Firmalar_Kontenjan DEFAULT (0),
    AktifMi BIT NOT NULL CONSTRAINT DF_Firmalar_AktifMi DEFAULT (1),
    CONSTRAINT CK_Firmalar_Kontenjan CHECK (Kontenjan >= 0)
);
GO

CREATE TABLE dbo.Stajlar
(
    StajID INT IDENTITY(1,1) CONSTRAINT PK_Stajlar PRIMARY KEY,
    OgrenciID INT NOT NULL,
    FirmaID INT NOT NULL,
    DanismanID INT NOT NULL,
    BaslangicTarihi DATE NOT NULL,
    BitisTarihi DATE NOT NULL,
    Durum NVARCHAR(20) NOT NULL CONSTRAINT DF_Stajlar_Durum DEFAULT (N'Başvuruldu'),
    BasvuruTarihi DATETIME NOT NULL CONSTRAINT DF_Stajlar_BasvuruTarihi DEFAULT (GETDATE()),
    CONSTRAINT FK_Stajlar_Ogrenciler FOREIGN KEY (OgrenciID) REFERENCES dbo.Ogrenciler(OgrenciID),
    CONSTRAINT FK_Stajlar_Firmalar FOREIGN KEY (FirmaID) REFERENCES dbo.Firmalar(FirmaID),
    CONSTRAINT FK_Stajlar_Danismanlar FOREIGN KEY (DanismanID) REFERENCES dbo.Danismanlar(DanismanID),
    CONSTRAINT CK_Stajlar_Tarih CHECK (DATEDIFF(DAY, BaslangicTarihi, BitisTarihi) >= 28),
    CONSTRAINT CK_Stajlar_Durum CHECK (Durum IN (N'Başvuruldu', N'Onaylandı', N'Reddedildi', N'Tamamlandı'))
);
GO

/* Reddedildi ve Tamamlandi disindaki durumlar aktif staj sayilir. */
CREATE UNIQUE INDEX UX_Stajlar_TekAktifStaj
ON dbo.Stajlar(OgrenciID)
WHERE Durum IN (N'Başvuruldu', N'Onaylandı');
GO

CREATE TABLE dbo.StajGunlukleri
(
    GunlukID INT IDENTITY(1,1) CONSTRAINT PK_StajGunlukleri PRIMARY KEY,
    StajID INT NOT NULL,
    Tarih DATE NOT NULL,
    Aciklama NVARCHAR(500) NOT NULL,
    DanismanOnayi BIT NOT NULL CONSTRAINT DF_StajGunlukleri_DanismanOnayi DEFAULT (0),
    CONSTRAINT FK_StajGunlukleri_Stajlar FOREIGN KEY (StajID) REFERENCES dbo.Stajlar(StajID),
    CONSTRAINT UQ_StajGunlukleri_Staj_Tarih UNIQUE (StajID, Tarih)
);
GO

/* GOREV 2 - Ornek veriler */
INSERT INTO dbo.Bolumler (BolumAdi)
VALUES (N'Bilgisayar Programcılığı'),
       (N'Elektrik'),
       (N'Makine'),
       (N'Elektronik Teknolojisi');
GO

INSERT INTO dbo.Danismanlar (Ad, Soyad, BolumID, Eposta)
VALUES (N'Ayşe', N'Yılmaz', 1, N'ayse.yilmaz@okul.edu.tr'),
       (N'Mehmet', N'Demir', 2, N'mehmet.demir@okul.edu.tr'),
       (N'Zeynep', N'Kaya', 3, N'zeynep.kaya@okul.edu.tr'),
       (N'Burak', N'Çelik', 1, N'burak.celik@okul.edu.tr');
GO

INSERT INTO dbo.Ogrenciler (OgrenciNo, Ad, Soyad, BolumID)
VALUES ('251101001', N'Ahmet', N'Yıldız', 1),
       ('251101002', N'Elif', N'Öztürk', 1),
       ('251101003', N'Mert', N'Arslan', 2),
       ('251101004', N'Deniz', N'Şahin', 3),
       ('251101005', N'Ece', N'Koç', 4),
       ('251101006', N'Can', N'Aydın', 2);
GO

INSERT INTO dbo.Firmalar (FirmaAdi, Sehir, Kontenjan, AktifMi)
VALUES (N'Mersin Yazılım', N'Mersin', 4, 1),
       (N'Akdeniz Teknoloji', N'Adana', 3, 1),
       (N'Yeni Nesil Otomasyon', N'Mersin', 2, 1),
       (N'Çukurova Makine', N'Adana', 1, 1),
       (N'Pasif Bilişim', N'Mersin', 2, 0);
GO

/*
   Ornek stajlarda iki aktif kayit vardir. Bu nedenle Mersin Yazilim
   kontenjani baslangicta 4 iken 2'ye indirilerek eklenmistir.
*/
INSERT INTO dbo.Stajlar
    (OgrenciID, FirmaID, DanismanID, BaslangicTarihi, BitisTarihi, Durum)
VALUES
    (1, 1, 1, '2026-01-05', '2026-02-10', N'Onaylandı'),
    (2, 1, 4, '2026-02-01', '2026-03-05', N'Başvuruldu'),
    (3, 2, 2, '2025-06-01', '2025-07-05', N'Reddedildi'),
    (4, 3, 3, '2025-07-01', '2025-08-05', N'Tamamlandı'),
    (6, 2, 2, '2026-03-01', '2026-04-05', N'Başvuruldu');
GO

/* Aktif stajlar nedeniyle firmalarin bos kontenjanlarini guncelle. */
UPDATE dbo.Firmalar SET Kontenjan = Kontenjan - 2 WHERE FirmaID = 1;
UPDATE dbo.Firmalar SET Kontenjan = Kontenjan - 1 WHERE FirmaID = 2;
GO

INSERT INTO dbo.StajGunlukleri (StajID, Tarih, Aciklama, DanismanOnayi)
VALUES (1, '2026-01-06', N'İş ortamı ve kullanılan yazılımlar tanıtıldı.', 1),
       (1, '2026-01-07', N'Veritabanı tabloları incelendi.', 0),
       (2, '2026-02-02', N'Proje gereksinimleri analiz edildi.', 0),
       (5, '2026-03-02', N'Test senaryoları hazırlandı.', 1);
GO

/* GOREV 3 - T-SQL sorgulari */

/* 3.1 Tum stajlarin ayrintisi ve staj suresi. */
SELECT o.OgrenciNo,
       CONCAT(o.Ad, N' ', o.Soyad) AS OgrenciAdSoyad,
       f.FirmaAdi,
       CONCAT(d.Ad, N' ', d.Soyad) AS DanismanAdSoyad,
       s.BaslangicTarihi,
       s.BitisTarihi,
       DATEDIFF(DAY, s.BaslangicTarihi, s.BitisTarihi) AS SureGun,
       s.Durum
FROM dbo.Stajlar AS s
INNER JOIN dbo.Ogrenciler AS o ON o.OgrenciID = s.OgrenciID
INNER JOIN dbo.Firmalar AS f ON f.FirmaID = s.FirmaID
INNER JOIN dbo.Danismanlar AS d ON d.DanismanID = s.DanismanID
ORDER BY s.BaslangicTarihi;
GO

/* 3.2 Bolumlere gore toplam ve onayli staj sayisi. */
SELECT b.BolumAdi,
       COUNT(s.StajID) AS ToplamStaj,
       SUM(CASE WHEN s.Durum = N'Onaylandı' THEN 1 ELSE 0 END) AS OnayliStaj
FROM dbo.Bolumler AS b
LEFT JOIN dbo.Ogrenciler AS o ON o.BolumID = b.BolumID
LEFT JOIN dbo.Stajlar AS s ON s.OgrenciID = o.OgrenciID
GROUP BY b.BolumAdi
ORDER BY b.BolumAdi;
GO

/* 3.3 En az iki aktif stajyeri olan firmalar. */
SELECT f.FirmaAdi,
       f.Sehir,
       f.Kontenjan AS KalanKontenjan,
       COUNT(s.StajID) AS AktifStajyer
FROM dbo.Firmalar AS f
INNER JOIN dbo.Stajlar AS s ON s.FirmaID = f.FirmaID
WHERE s.Durum IN (N'Başvuruldu', N'Onaylandı')
GROUP BY f.FirmaAdi, f.Sehir, f.Kontenjan
HAVING COUNT(s.StajID) >= 2;
GO

/* 3.4 Hic staj kaydi olmayan ogrenciler. */
SELECT o.OgrenciNo, o.Ad, o.Soyad
FROM dbo.Ogrenciler AS o
WHERE NOT EXISTS
(
    SELECT 1
    FROM dbo.Stajlar AS s
    WHERE s.OgrenciID = o.OgrenciID
);
GO

/* 3.5 Onayli stajlarin bitmesine kalan gun sayisi. */
SELECT CONCAT(o.Ad, N' ', o.Soyad) AS OgrenciAdSoyad,
       DATEDIFF(DAY, CONVERT(date, GETDATE()), s.BitisTarihi) AS BitiseKalanGun
FROM dbo.Stajlar AS s
INNER JOIN dbo.Ogrenciler AS o ON o.OgrenciID = s.OgrenciID
WHERE s.Durum = N'Onaylandı';
GO

/* GOREV 4 - View ve tablo degerli fonksiyon */

/* Aktif stajlari gosteren view. */
CREATE VIEW dbo.vw_AktifStajlar
AS
SELECT s.StajID,
       o.OgrenciNo,
       CONCAT(o.Ad, N' ', o.Soyad) AS OgrenciAdSoyad,
       b.BolumAdi,
       f.FirmaAdi,
       f.Sehir,
       CONCAT(d.Ad, N' ', d.Soyad) AS DanismanAdSoyad,
       s.BaslangicTarihi,
       s.BitisTarihi,
       s.Durum
FROM dbo.Stajlar AS s
INNER JOIN dbo.Ogrenciler AS o ON o.OgrenciID = s.OgrenciID
INNER JOIN dbo.Bolumler AS b ON b.BolumID = o.BolumID
INNER JOIN dbo.Firmalar AS f ON f.FirmaID = s.FirmaID
INNER JOIN dbo.Danismanlar AS d ON d.DanismanID = s.DanismanID
WHERE s.Durum IN (N'Başvuruldu', N'Onaylandı');
GO

SELECT * FROM dbo.vw_AktifStajlar;
GO

/* Ogrencinin tum staj gecmisini donduren inline table-valued function. */
CREATE FUNCTION dbo.fn_OgrenciStajGecmisi (@OgrenciID INT)
RETURNS TABLE
AS
RETURN
(
    SELECT s.StajID,
           f.FirmaAdi,
           s.BaslangicTarihi,
           s.BitisTarihi,
           s.Durum
    FROM dbo.Stajlar AS s
    INNER JOIN dbo.Firmalar AS f ON f.FirmaID = s.FirmaID
    WHERE s.OgrenciID = @OgrenciID
);
GO

SELECT * FROM dbo.fn_OgrenciStajGecmisi(1);
SELECT * FROM dbo.fn_OgrenciStajGecmisi(2);
GO

/* GOREV 5 - Stored procedure'ler */

/* 5.1 Yeni staj basvurusu olusturur, kontenjani atomik olarak azaltir. */
CREATE PROCEDURE dbo.sp_StajBasvurusuOlustur
    @OgrenciID INT,
    @FirmaID INT,
    @DanismanID INT,
    @BaslangicTarihi DATE,
    @BitisTarihi DATE,
    @YeniStajID INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @YeniStajID = NULL;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF DATEDIFF(DAY, @BaslangicTarihi, @BitisTarihi) < 28
            THROW 50015, N'Hata: Staj süresi en az 28 gün olmalıdır!', 1;

        IF NOT EXISTS
        (
            SELECT 1
            FROM dbo.Ogrenciler AS o WITH (UPDLOCK, HOLDLOCK)
            INNER JOIN dbo.Danismanlar AS d WITH (UPDLOCK, HOLDLOCK)
                ON d.DanismanID = @DanismanID
               AND d.BolumID = o.BolumID
            WHERE o.OgrenciID = @OgrenciID
        )
            THROW 50010, N'Hata: Öğrenci veya danışman geçersiz ya da bölümleri uyuşmuyor!', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.Firmalar WITH (UPDLOCK, HOLDLOCK) WHERE FirmaID = @FirmaID)
            THROW 50011, N'Hata: Firma bulunamadı!', 1;

        IF EXISTS (SELECT 1 FROM dbo.Firmalar WHERE FirmaID = @FirmaID AND AktifMi = 0)
            THROW 50012, N'Hata: Firma yeni başvuru kabul etmiyor!', 1;

        IF NOT EXISTS
        (
            SELECT 1 FROM dbo.Firmalar WITH (UPDLOCK, HOLDLOCK)
            WHERE FirmaID = @FirmaID AND Kontenjan > 0
        )
            THROW 50013, N'Hata: Firmanın kontenjanı dolmuştur!', 1;

        IF EXISTS
        (
            SELECT 1 FROM dbo.Stajlar WITH (UPDLOCK, HOLDLOCK)
            WHERE OgrenciID = @OgrenciID
              AND Durum IN (N'Başvuruldu', N'Onaylandı')
        )
            THROW 50014, N'Hata: Öğrencinin zaten aktif bir stajı var!', 1;

        UPDATE dbo.Firmalar
        SET Kontenjan = Kontenjan - 1
        WHERE FirmaID = @FirmaID AND Kontenjan > 0;

        IF @@ROWCOUNT = 0
            THROW 50013, N'Hata: Firmanın kontenjanı dolmuştur!', 1;

        INSERT INTO dbo.Stajlar
            (OgrenciID, FirmaID, DanismanID, BaslangicTarihi, BitisTarihi, Durum)
        VALUES
            (@OgrenciID, @FirmaID, @DanismanID, @BaslangicTarihi, @BitisTarihi, N'Başvuruldu');

        SET @YeniStajID = CONVERT(INT, SCOPE_IDENTITY());

        COMMIT TRANSACTION;
        PRINT N'Staj başvurusu başarıyla oluşturuldu.';
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

/* 5.2 Izinli durum gecislerini yapar ve yer acilinca kontenjani iade eder. */
CREATE PROCEDURE dbo.sp_StajDurumGuncelle
    @StajID INT,
    @YeniDurum NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @EskiDurum NVARCHAR(20);
        DECLARE @FirmaID INT;

        SELECT @EskiDurum = Durum, @FirmaID = FirmaID
        FROM dbo.Stajlar WITH (UPDLOCK, HOLDLOCK)
        WHERE StajID = @StajID;

        IF @EskiDurum IS NULL
            THROW 50020, N'Hata: Staj kaydı bulunamadı!', 1;

        IF NOT
        (
            (@EskiDurum = N'Başvuruldu' AND @YeniDurum IN (N'Onaylandı', N'Reddedildi'))
            OR (@EskiDurum = N'Onaylandı' AND @YeniDurum = N'Tamamlandı')
        )
            THROW 50021, N'Hata: Bu durum geçişine izin verilmiyor!', 1;

        UPDATE dbo.Stajlar
        SET Durum = @YeniDurum
        WHERE StajID = @StajID;

        IF @YeniDurum IN (N'Reddedildi', N'Tamamlandı')
        BEGIN
            UPDATE dbo.Firmalar
            SET Kontenjan = Kontenjan + 1
            WHERE FirmaID = @FirmaID;
        END;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

/* 5.3 Duruma gore stajlari listeler; NULL ise tumunu getirir. */
CREATE PROCEDURE dbo.sp_StajListele
    @Durum NVARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT s.StajID,
           o.OgrenciNo,
           CONCAT(o.Ad, N' ', o.Soyad) AS OgrenciAdSoyad,
           f.FirmaAdi,
           CONCAT(d.Ad, N' ', d.Soyad) AS DanismanAdSoyad,
           s.BaslangicTarihi,
           s.BitisTarihi,
           s.Durum
    FROM dbo.Stajlar AS s
    INNER JOIN dbo.Ogrenciler AS o ON o.OgrenciID = s.OgrenciID
    INNER JOIN dbo.Firmalar AS f ON f.FirmaID = s.FirmaID
    INNER JOIN dbo.Danismanlar AS d ON d.DanismanID = s.DanismanID
    WHERE @Durum IS NULL OR s.Durum = @Durum
    ORDER BY s.BasvuruTarihi DESC, s.StajID DESC;
END;
GO

/* GOREV 6 - Log tablosu ve trigger */
CREATE TABLE dbo.StajLog
(
    LogID INT IDENTITY(1,1) CONSTRAINT PK_StajLog PRIMARY KEY,
    StajID INT NOT NULL,
    EskiDurum NVARCHAR(20) NOT NULL,
    YeniDurum NVARCHAR(20) NOT NULL,
    DegisimZamani DATETIME NOT NULL CONSTRAINT DF_StajLog_DegisimZamani DEFAULT (GETDATE()),
    Kullanici NVARCHAR(128) NOT NULL CONSTRAINT DF_StajLog_Kullanici DEFAULT (SUSER_SNAME())
);
GO

CREATE TRIGGER dbo.trg_Stajlar_DurumLog
ON dbo.Stajlar
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.StajLog (StajID, EskiDurum, YeniDurum)
    SELECT i.StajID, d.Durum, i.Durum
    FROM inserted AS i
    INNER JOIN deleted AS d ON d.StajID = i.StajID
    WHERE i.Durum <> d.Durum;
END;
GO

/* GOREV 6 - Trigger testi: iki izinli durum degisikligi. */
EXEC dbo.sp_StajDurumGuncelle @StajID = 2, @YeniDurum = N'Onaylandı';
EXEC dbo.sp_StajDurumGuncelle @StajID = 5, @YeniDurum = N'Reddedildi';
SELECT * FROM dbo.StajLog ORDER BY LogID DESC;
GO

/* GOREV 5 - Prosedur listeleme testi. */
EXEC dbo.sp_StajListele;
EXEC dbo.sp_StajListele @Durum = N'Onaylandı';
GO

/* GOREV 2 - Kurallari ihlal eden uc INSERT testi.
   Her komut ayri TRY/CATCH icinde calistirilir; hata metni Messages'ta gorulur.
   1) 28 gunden kisa sure, 2) gecersiz durum, 3) ayni ogrenciye ikinci aktif staj.
*/
BEGIN TRY
    INSERT INTO dbo.Stajlar (OgrenciID, FirmaID, DanismanID, BaslangicTarihi, BitisTarihi, Durum)
    VALUES (5, 4, 3, '2026-05-01', '2026-05-20', N'Başvuruldu');
END TRY
BEGIN CATCH
    PRINT CONCAT(N'Beklenen tarih hatasi: ', ERROR_MESSAGE());
END CATCH;
GO

BEGIN TRY
    INSERT INTO dbo.Stajlar (OgrenciID, FirmaID, DanismanID, BaslangicTarihi, BitisTarihi, Durum)
    VALUES (5, 4, 3, '2026-05-01', '2026-06-05', N'Beklemede');
END TRY
BEGIN CATCH
    PRINT CONCAT(N'Beklenen durum hatasi: ', ERROR_MESSAGE());
END CATCH;
GO

BEGIN TRY
    INSERT INTO dbo.Stajlar (OgrenciID, FirmaID, DanismanID, BaslangicTarihi, BitisTarihi, Durum)
    VALUES (1, 2, 1, '2026-05-01', '2026-06-05', N'Başvuruldu');
END TRY
BEGIN CATCH
    PRINT CONCAT(N'Beklenen aktif staj hatasi: ', ERROR_MESSAGE());
END CATCH;
GO

/* Raporun sonuna eklenecek son durum sorgulari. */
SELECT * FROM dbo.StajLog ORDER BY DegisimZamani DESC, LogID DESC;
SELECT * FROM dbo.Firmalar ORDER BY FirmaID;
GO
