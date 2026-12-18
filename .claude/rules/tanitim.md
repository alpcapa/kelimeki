---
paths:
  - "src/utils/tutorialScript.ts"
  - "src/utils/onboarding.ts"
  - "src/components/TutorialGame.tsx"
  - "src/hooks/useOnboardingHints.ts"
  - "scripts/verify-tutorial-script.ts"
  - "mobile/app/lib/src/ui/tutorial/**"
  - "mobile/app/lib/src/util/onboarding.dart"
  - "mobile/app/test/tutorial_*"
---

# İlk Oyun: Tanıtım Ekranı (tam metin)

> 18 Aralık 2026'da kök `CLAUDE.md`'den BİREBİR taşındı (boyut bütçesi; kanarya testi: yola bağlı kural, `paths:` listesindeki bir dosya OKUNUNCA yüklenir). Dosyaya dokunmadan bir şeyi tasarlıyorsan bu dosyayı AÇIK oku.


İlk oyunda Hızlı Başlangıç PENCERESİ açılmaz; yerine raylı, 60 saniyelik bir
mini oyun gelir (`TutorialGame` + `utils/tutorialScript.ts`). Aynı kural
kümesine bağlı üç yüzey daha var: **eğitim balonları** (`pickOnboardingHint` —
1 Ekim 2026'dan beri SIRA: menü → anlam → zoom → hamleler → torba → mesaj,
birer kez, 2. turdan sonra 4'er tur arayla; **+ SIRAYA GİRMEYEN `joker`**, 25 Kasım
2026: torba boş + sırası gelenin rafında joker → rafa çapalı, 7 sn, iki cümle),
**tekrar oynama** (`TUTORIAL_REPLAY_CTA`, yalnızca Setup'tan açılan pencerede)
ve **oyun sonu kutlaması** (`pickFirstWinCelebration`). Dördünün de kararı
`utils/onboarding.ts`'te SAF FONKSİYON — koşula bileşen içinde karar verme.

**Dört değişmez:**

1. **Tanıtım motora DOKUNMAZ.** Yeni reducer action'ı ya da yeni `GameState`
   alanı YOK; senaryo mevcut `PLACE_TILE`/`PLAY` ile sürülür. Motorun dört
   kopyası olduğu için bu bilinçli bir sınır.
2. **Tanıtım bir "oyun" DEĞİLDİR.** Kendi `useReducer`'ı var; kayıt, bulut
   kaydı, `logGameStart`, `games` satırı, k-lig, istatistik ve terk-edilme
   cezası ÇALIŞMAZ. Gerçek oyun tanıtım kapanınca başlar.
3. **Senaryoyu, metni, ipucu sırasını/tavanını ya da motorun puan/vergi/
   çarpan kuralını değiştiren `npm run verify-tutorial-script` koşar** —
   tanıtım EKRANDA puan yazıyor, kural değişince metin sessizce bayatlar.
4. **Port ikizi AYNI PR'da:** `mobile/app/lib/src/ui/tutorial/*` +
   `util/onboarding.dart`. `tutorial_parity_test.dart` web kaynağını OKUR
   (metin/sayı/koordinat/süre ayrışırsa web CI'ın `parite` işi düşer),
   `tutorial_script_test.dart` senaryoyu Dart motorunda oynatır.

⚠ **Kapı tek bayrağa bakmaz** — *"sadece yeni gelenlere bir kere"*
(kullanıcı isteği): `shouldShowTutorial` dört sinyali birden okur ve
varsayılan GÖSTERME tarafındadır.

Sahneler, kapanış penceresi, kapının dört sinyali, ipucu metinleri/sırası,
ölçüm (`tutorial_events`) ve tuzaklar: `docs/decisions/onboarding.md`.


## Çalışma İlkesi tablosundan ilgili satır

| Dokunduğun yer | Aynı PR'da güncellenecek |
|---|---|
| Tanıtım senaryosu (`src/utils/tutorialScript.ts`), `TutorialGame.tsx`in metin/süreleri, `utils/onboarding.ts`in kapısı **ya da bağlamsal ipucu metinleri/sırası/tavanı** ya da motorun puan/vergi/çarpan kuralı | `npm run verify-tutorial-script` (CI'da) — tanıtım EKRANDA puan yazıyor, kural değişince metin sessizce bayatlar. **Port ikizi AYNI PR'da:** `mobile/app/lib/src/ui/tutorial/*` + `util/onboarding.dart`; `tutorial_parity_test.dart` web kaynağını okur (metin/sayı ayrışırsa web CI'ın `parite` işi düşer), `tutorial_script_test.dart` senaryoyu Dart motorunda oynatır |
