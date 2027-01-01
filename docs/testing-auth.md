# Elle Test — Auth e-postaları, hata mesajları, profil fotoğrafı

> `TESTING.md`'den 18 Aralık 2026'da BİREBİR taşındı (boyut bütçesi). Başlıklar ve numaralar korundu; `TESTING.md`'de her birinin yerinde işaretçi satır var.

## 6. Auth e-postaları (Supabase şablonları)

Bunlar Edge Function değil, Supabase Auth'un kendi mailleri. Şablonlar
`supabase/email-templates/*.html`'de duruyor ama **repodan otomatik
okunmuyor** — Dashboard → Authentication → Emails → Templates'e elle
yapıştırılmaları gerekiyor. Şablon dosyaları değiştiyse Dashboard'daki
kopyanın da güncellendiğini doğrula.

- [ ] Kayıt onayı, şifre sıfırlama, e-posta değişikliği — üçü de marka kartıyla
      gelmeli, gönderen "Kelimeki &lt;noreply@kelimeki.com&gt;" olmalı.
- [x] **Web'den şifre sıfırlama, uygulaması KURULU telefonda** (1 Ocak 2027):
      Safari/Chrome'da kelimeki.com → "Şifremi unuttum" → maildeki link
      **tarayıcıda** `sifre.kelimeki.com`u açmalı (uygulamayı DEĞİL), logo ve
      "Yeni Şifre Belirle" gelmeli; kaydedince "Giriş Yap" → kelimeki.com.
      iPhone ve Android ayrı ayrı (**iPhone ✓ · Android ✓, 1 Ocak 2027**).
      "Giriş Yap" uygulamayı açabilir; uygulama eski oturumla en fazla ~1 saat
      girişli görünür (sunucuda oturum hemen silinir). Kullanılmış linke ikinci kez basınca
      "Bu bağlantı geçersiz ya da süresi dolmuş" çıkmalı. ⚠ Gmail aynı konulu
      mailleri tek konuşmada toplar: EN ALTTAKİ (en yeni) maile bas. İstek
      uygulamadan DEĞİL siteden yapılmalı; uygulamanınki `kelimeki://reset`e döner.
- [ ] **Güvenlik bildirimleri** (1 Ocak 2027; Dashboard'da açıldıktan sonra):
      "Şifremi unuttum" ile şifreyi değiştir → *"Şifren değiştirildi"* maili
      Türkçe ve marka kartıyla gelmeli. E-posta değiştir → *"E-posta adresin
      değiştirildi"* maili eski ve yeni adresi doğru yazmalı.
- [ ] **Kayıt sonrası kırmızı uyarı** (16 Eylül 2026): "Kayıt Ol"a basınca
      pencere giriş moduna döner ve kırmızı satır çıkar — tamamı
      **BÜYÜK HARF ve KALIN**: *"**LÜTFEN E-POSTANIZI KONTROL EDİP DOĞRULAMA
      YAPIN.**"* ("Hesap oluşturuldu." 26 Eylül 2026'da kaldırıldı — hesabın
      hazır olduğu sanılıyordu). ⚠ Türkçe harflere bak: `LÜTFEN`/`EDİP`
      noktalı **İ** taşımalı (`I` görüyorsan biri metni CSS `uppercase`
      sınıfına bağlamış demektir — `trUpper` kuralının CSS'teki eşi).
- [ ] **Onay linki pencereyi KAPATIR** (16 Eylül 2026, kullanıcı bildirdi):
      yukarıdaki kırmızı uyarı EKRANDAYKEN e-postadaki onay bağlantısına
      bas. Uygulama açılıp oturum kurulduğunda *"onay verin"* penceresi
      **kendiliğinden kapanmalı** — X'e basmak GEREKMEMELİ. Aynı kontrolü
      PWA (ana ekrana eklenmiş) kurulumunda da yap: hata tam orada
      görülmüştü, çünkü link uygulamanın AÇIK örneğine düşüyor.

## 9. Auth hata mesajları

Hepsi Türkçe olmalı — ham İngilizce ("User is banned", "Invalid login
credentials") görünmemeli. Bilinmeyen bir hata olduğu gibi geçer, bu doğru:
uydurma bir Türkçe cümleyle gizlemek hata ayıklamayı imkânsız kılardı.

- [ ] **Hatalı giriş.** Yanlış şifre → "E-posta ya da şifre hatalı."
- [ ] **Dondurulmuş hesap.** → "Hesabınız donduruldu. Gerekçesi ve itiraz yolu
      e-posta adresinize gönderildi." Şifre doğru da yanlış da olsa aynı mesaj
      çıkar (GoTrue şifreyi doğrulamadan ban'a bakıyor, ölçüldü).
- [ ] **Zaten kayıtlı e-posta.** Kayıt formunda mevcut bir adresle dene.
- [ ] **Form doğrulamaları bozulmamış.** Alınmış takma isim, işaretlenmemiş
      Kullanım Koşulları → kendi Türkçe mesajları çıkmalı (bunlar aynı
      `catch`'ten geçiyor, çeviri katmanı onları ezmemeli).
- [ ] **Eski sekme, yeni dağıtım (web, 11 Aralık 2026).** kelimeki.com'u aç,
      sekmeyi AÇIK bırak; `main`'e web değişikliği merge olup Vercel deploy
      ettikten sonra aynı sekmede `/auth` ya da `/game` gibi YENİ bir rotaya
      git. Beklenen: "Bir şeyler ters gitti" ekranı GÖRÜNMEZ, sayfa bir kez
      kendiliğinden yenilenir ve açılır. (Tetiklemek zor — asıl kapı
      `npm run verify-chunk-reload`; bu yalnızca bir dağıtımın ardından
      fırsat olursa bakılacak saha kontrolü.)
- [ ] **Passkey (web, 2 Ekim 2026 — ROADMAP #43). YALNIZCA kelimeki.com'da**
      (RP ID; Vercel önizlemesinde tören başarısız olur). Girişliyken Hesap
      Ayarları → "Passkey'ler" → PASSKEY EKLE → Face ID / parmak izi → liste
      satırı + "Passkey eklendi…". Çıkış yap → Giriş → PASSKEY İLE GİRİŞ →
      doğrudan giriş. Pencereyi iptal et → hata YOK, sessiz. Ayarlar → Sil →
      satır kalkar. **Passkey'i hiç eklenmemiş cihazda** PASSKEY İLE GİRİŞ →
      OS penceresi AÇILMAZ, "Passkey'i giriş yaptıktan sonra Hesap
      Ayarları'ndan ekleyebilirsin." + "Bu cihazda passkey'im var, devam et"
      (o bağlantı töreni açar). Üç ortam: iPhone Safari (iCloud Keychain), masaüstü
      Chrome, Android Chrome (**Android Chrome ✓ 1 Ocak 2027**: giriş çalıştı,
      ikinci ekleme "Bu cihazda bu hesap için zaten bir passkey var." dedi;
      silme ve iptal denenmedi). WebAuthn'suz tarayıcıda iki yüzey de HİÇ
      çizilmez.
- [ ] **Çıkış yalnızca O cihazı kapatır (web, 2 Ekim 2026).** İki cihazda
      (ör. iPad + Android Chrome) aynı hesapla girişli ol. Android'de Çıkış
      Yap → iPad'de sayfayı YENİLEMEDEN Hesap Ayarları → "Passkey'ler" listesi
      dolu gelmeli, PASSKEY EKLE "Auth session missing!" VERMEMELİ, iPad
      girişli kalmalı. (Öncesi: web çıkışı supabase-js varsayılanıyla
      `global`ti, öteki cihazların oturumu sunucuda siliniyordu.)
- [ ] **Şifre en az 8 karakter (web 2 Ekim 2026, uygulama 1.1.3).** Kayıtta
      şifrenin altında "En az 8 karakter olmalı."; 7 karakterle KAYIT OL →
      tarayıcı/form engeller. Şifre sıfırlamada 7 karakter → "Yeni şifre en
      az 8 karakter olmalı." **Girişte** de 7 karakter → "Şifre en az 8 karakter
      olmalı." (ayar baştan beri 8, kısa şifreli hesap yok).
- [ ] **Ad/soyad İSTEĞE BAĞLI (web 2 Ekim 2026, uygulama 1.1.3).** Kayıt
      formunda sıra: Takma isim · E-posta · Şifre (üçü `*`) → "İSTEĞE BAĞLI"
      çizgisi → Ad | Soyad, Cinsiyet | Doğum Tarihi → onay kutuları. Ad/soyad
      BOŞ bırakılarak hesap açılabilmeli; Hesap Ayarları'nda da boş ad/soyadla
      kaydet çalışmalı. Hoş geldin maili takma isimle selamlar.
- [ ] **E-posta linkinden gelen geri bildirim.** Bir bildirim mailindeki
      "cevap için tıklayın" ile gel, mesaj gönder: gönderim sonrası
      **üyelik teklifi çıkmamalı**, yalnızca teşekkür + "Kapat". (Uygulama
      içinden — oyun sonu, Terms/Privacy — açılan formda teklif hâlâ çıkar.)

## 9.5. Profil fotoğrafı (Hesap Ayarları)

13 Ağustos 2026'da iki şey birden değişti; ikisi de web'de elle
doğrulanmalı (mobil eşi `mobile/TESTING.md` bölüm 12'de).

- [ ] **Fotoğrafı DEĞİŞTİRME.** Zaten avatarı olan bir hesapta yeni bir
      fotoğraf yükle: hata ÇIKMAMALI. 20 Temmuz 2026'da `security_hardening`
      `avatars_public_read` SELECT politikasını düşürünce bu **web'de de**
      kırılmıştı (`upsert` var olan satırı görmeyi gerektiriyor) ve 13
      Ağustos'a kadar fark edilmemişti — yalnızca İLK yükleme çalışıyordu.
      `avatars_owner_read` ile düzeltildi.
- [ ] **10 MB giriş sınırı + küçültme.** Gerçek bir telefon fotoğrafı
      (2-10 MB) seç: yükleme başarılı olmalı. Sonra Supabase Dashboard →
      Storage → `avatars` → `<uid>/avatar.*` boyutuna bak: **saklanan dosya
      ~50-150 KB olmalı**, seçtiğin megabaytlar DEĞİL — 10 MB yalnızca
      giriş sınırı, `shrinkAvatar` yüklemeden önce 512 px kenara indirip
      JPEG'e çeviriyor. Avatar bulanık/bozuk görünmemeli. 10 MB üstünde
      "Görsel 10 MB'den küçük olmalı." çıkmalı.
- [ ] **Oyun ekranında avatarın dikey hizası (17 Ağustos 2026).** Profil
      FOTOĞRAFI olan bir hesapla bir oyuna gir: sağ üstteki avatarın dikey
      merkezi, solundaki skor kutularının merkeziyle aynı hizada olmalı.
      3.5px yukarıda duruyorsa `UserMenu`'deki avatar butonundan `flex`
      düşmüş demektir (`<img>` inline-level olduğundan butona taban çizgisi
      payı ekleniyor — ayrıntı `CLAUDE.md`, `UserMenu`). **Baş harfli
      (fotoğrafsız) bir hesap bu hatayı GÖSTERMEZ.**
