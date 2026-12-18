---
paths:
  - "src/fonts/**"
  - "public/fonts/**"
  - "index.html"
  - "vite.config.ts"
  - "src/index.css"
  - "src/components/**"
---

# Font yükleme ve form input kuralı — tam metin

> 18 Aralık 2026'da kök `CLAUDE.md`'den BİREBİR taşındı (boyut bütçesi; kanarya testi: yola bağlı kural, `paths:` listesindeki bir dosya OKUNUNCA yüklenir). Dosyaya dokunmadan bir şeyi tasarlıyorsan bu dosyayı AÇIK oku.

## Font Yükleme Stratejisi

Fontlar kendi sunucumuzdan `.woff2` + `font-display: swap`. Logo bir font
DEĞİL (statik SVG path, `LogoMark`); ilk boyamada görünen Space Grotesk 700
/ Space Mono 400-700 `public/fonts/`'tan `<link rel="preload">` ile iner.
⚠ **"Kısa süre görünüp kendiliğinden düzeliyor" tarifi = FOUT sinyali** —
yeni bir yerde görülürse önce preload edilmemiş ağırlıklara bak; desen:
dosyayı `public/fonts/`'a taşı, `index.html`'e preload, `vite.config.ts`
`includeAssets`'e ekle. Tam kayıt (PWA güncellemesinin FOUT'u neden bir
açılış daha tekrarlattığı, 1 Ağustos yanlış teşhisi):
`docs/decisions/components.md` → "Font Yükleme Stratejisi".

## Form Input'ları — iOS Safari Zoom Kuralı

`input`/`textarea`/`select` elemanının hesaplanan font-size'ı **her zaman
≥16px** kalmalı; kural `index.css`'te elemente göre ve `!important` ile
uygulanıyor (`input, textarea, select { font-size: 16px !important; }`),
yani yeni bir form/modal bunu kendiliğinden miras alır — `text-sm`/`text-xs`
sınıfı verilse bile. Aksi hâlde iOS Safari odaklanınca sayfayı yakınlaştırır
ve geri açmaz. Neden `!important` (ilk düzeltmenin yanlış `@layer`
gerekçesi, Tailwind v3'ün native `@layer` üretmediğinin ölçümü):
`docs/decisions/touch-ux-bugs.md` → "iOS Safari Zoom Bug'ı".
