CREATE OR REPLACE TABLE lake.gold.kopru_haftalik
USING iceberg
AS
SELECT
    b.kopru,
    b.tarih,
    b.saat,
    b.ort_arac,
    g.ort_arac AS gecen_hafta,
    ROUND(b.ort_arac - g.ort_arac, 1) AS fark
FROM lake.gold.kopru_saatlik b
JOIN lake.gold.kopru_saatlik g
    ON b.kopru = g.kopru
    AND b.saat = g.saat
    AND g.tarih = date_sub(b.tarih, 7);


SELECT
    kopru,
    ROUND(AVG(ABS(fark)), 1) AS ort_oynama
FROM lake.gold.kopru_haftalik
WHERE saat = 3
GROUP BY kopru
ORDER BY ort_oynama DESC;

-- Performans notu. Her sorunun altındaki Cevap satırını doldurun; satırlar -- ile başlar.

-- 1. Spark Adım 1'deki join için hangi stratejiyi seçti? Planın hangi satırında gördünüz, neden bu stratejiyi seçti?

-- Cevap: Spark BroadcastHashJoin stratejisini seçti.
-- Fiziksel planda BroadcastHashJoin ve BroadcastExchange
-- satırlarında gördüm. Kaynak tablo 207.6 KB boyutunda
-- olduğu için broadcast işlemi tercih edildi. Böylece
-- SortMergeJoin için gereken sıralama ve shuffle
-- maliyetlerinden kaçınılabildi.

-- 2. lake.gold.kopru_haftalik kaç dosyadan oluşuyor? Bu tabloya partition ekler miydiniz? Neden?

-- Cevap: Tablo 1 dosyadan oluşuyor ve ortalama dosya boyutu
-- 261.2 KB. Partition eklemezdim. Çünkü tablo yalnızca
-- 37.226 satır ve 261.2 KB boyutunda. Bu kadar küçük bir
-- tabloda partition kullanmak gereksiz dosya ve metadata
-- maliyeti oluşturur.

-- 3. Adım 2'nin sonucuna göre bakım ekibi geçen haftanın gece trafiğine hangi köprüde en az güvenebilir?

-- Cevap: Yavuz Sultan Selim Köprüsü. Saat 03.00 için
-- haftalık ortalama mutlak trafik değişimi 13.1 ile
-- diğer köprülerden daha yüksektir.