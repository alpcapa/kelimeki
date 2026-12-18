---
paths:
  - "mobile/**"
  - ".github/workflows/**"
  - "marketing/**"
  - "tests/**"
---

# Etki analizi — mobil port ve CI

> 18 Aralık 2026'da kök `CLAUDE.md`'den BİREBİR taşındı (boyut bütçesi; kanarya testi: yola bağlı kural, `paths:` listesindeki bir dosya OKUNUNCA yüklenir). Dosyaya dokunmadan bir şeyi tasarlıyorsan bu dosyayı AÇIK oku.

Kök `CLAUDE.md` → "Çalışma İlkesi" tablosunun ilgili satırları (aşağıdaki sütun başlıkları aynı):

| Dokunduğun yer | Aynı PR'da güncellenecek |
|---|---|
| `mobile/app/` — sunucuya/platforma dokunan bir şey | `mobile/TESTING.md` (cihazda koşulan ÖZELLİK listesi; arkadaşlık/Canlı oyun için `mobile/docs/testing-arkadaslar-canli.md`, tarihli etkileşim/görünüm turları için `mobile/docs/testing-ux-turlari.md`, sunucuya düşen telemetri/huni satırları için `mobile/docs/testing-olcum.md`, k-lig için `mobile/docs/testing-klig.md`, tanıtım için `mobile/docs/testing-tanitim.md`, Hamle Avı/Kelime Avı için `mobile/docs/testing-mini-oyunlar.md`) |
| `mobile/app/` ya da `mobile/kelimeki_core/` altında HERHANGİ bir dosya | `ROADMAP.md` → "Sıradaki sürüme binecekler" tablosuna bir satır — **kendi PR'ını da say**; bu tablo DÖRT kez eksik yakalandı ve bir kez sürümü bir gün geciktirdi. Refleks: `git log --oneline <mağazadaki-paketin-commiti>..origin/main -- mobile/app mobile/kelimeki_core` |
| Bir Dart↔Kotlin/Swift MethodChannel adı ya da bildirim kanalı kimliği | Parite testi (`notification_*_parity_test.dart`) — derleyici görmez, uyuşmazlık SESSİZ arızadır |
| `mobile/` DIŞINDA bir dosya (port işi sırasında) | kök `CLAUDE.md`/`README.md` — port dokümanı TEK BAŞINA yetmez |
