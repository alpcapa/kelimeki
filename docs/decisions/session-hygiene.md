# Oturum Hijyeni — tam metin (12 Ara 2026'da kök `CLAUDE.md`'den taşındı)

> Kök `CLAUDE.md`'de özet kural kaldı. Birebir taşındı.

## Oturum Hijyeni — yeni oturum ÖNERİSİ ajanın işi (3 Eylül 2026)

Kullanıcı isteği, sözleri birebir: *"Bana gerektiğinde yeni session önerisi
yap"*. Gerekçe aynı gün yaşandı: tek bir oturum "avatar boyutu → APK →
canlıda çökme" zincirini taşıdı, birkaç kez sıkıştırma (compaction) yedi.
Sıkıştırma repoyu etkilemez, ama erken turların ÖLÇÜMLERİ özete iner.

**Kullanıcıdan beklenmiyor — bunu ben söyleyeceğim.** Bir iş kapandığında
(merge edildi, doğrulandı) ve sıradaki iş ONDAN BAĞIMSIZSA, tek cümlelik bir
öneri: *"Bu iş kapandı; sıradakine `/clear` ile temiz bir oturumda başlamak
daha verimli olur."*

| Öner | ÖNERME |
|---|---|
| İş kapandı + sıradaki konu ilgisiz | Zincir sürüyor: teşhis → düzeltme → PR → merge → doğrulama |
| Oturumda zaten sıkıştırma olduysa ve yeni bir konuya geçiliyorsa | Kullanıcı bir hata bildirmiş ve bağlam DEĞERLİ (bugünkü React #300 turu: eski turların kararları teşhisi hızlandırdı) |
| Çok okuma gerektiren bir tur başlıyorsa (cihaz testi turu, doküman bölme, sözlük işi) | Yalnızca "uzun sürdü" diye — süre değil KONU DEĞİŞİMİ ölçüt |

⚠ **Öneriyle birlikte devir notunu da ver:** dal adı, açık PR numarası,
bekleyen iş. Yeni oturum repoyu okuyabilir ama bu üçünü tahmin edemez.

⚠ **DEVİR NOTU KISA OLUR — en fazla 5-6 madde işareti, tablo/başlık YOK**
(12 Eylül 2026, kullanıcı: *"Kısa devir notu, yine hikaye yazmışsın. Bir
daha yapma."*). Notun işi yeni oturumu **konumlandırmak**, ona dosyayı
özetlemek değil: sıradaki iş + nerede kaldığı + varsa TEK tehlike. Gerekçe,
ölçüm, tarihçe ve "nerede ne var" tablosu zaten repoda — devir notunda
tekrar edilirse hem uzun hem bayat olur. Ayrıntı gerekiyorsa notta dosya
adı yeter.

