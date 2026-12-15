# Admin Paneli — Karar Kaydı

## Üyeler tablosunun başlık satırı sabit (31 Ağustos 2026)

Kullanıcı isteği: *"Admin/Üyeler başlık satırı sabitlenecek"* — 18 kolonlu ve
uzun bir listede kaydırırken hangi kolonun ne olduğu kayboluyordu.
`STICKY_NAME_CELL`'in (21 Ağustos, yatay) dikey karşılığı.

⚠ **NAİF `sticky top-0` ÇALIŞMIYOR ve bu ÖLÇÜLDÜ.** Tablo `overflow-x-auto`
bir kabın içindeydi; `overflow-x: auto` verilen bir elemanda **`overflow-y` de
`auto`ya hesaplanır** (harness'te doğrulandı: `computed overflowY === 'auto'`),
yani iç kap kendi başına bir kaydırma bağlamı oluyor — ama yüksekliği
sınırsız olduğundan hiç kaymıyor ve başlık modalın gövdesiyle birlikte yukarı
kayıp gidiyordu. Ölçüm: modal 600 px kaydırılınca başlığın `top`u **−538**.

**Çözüm:** kap `overflow-x-auto` → `overflow-auto max-h-[60vh]`, yani tablo
kendi dikey kaydırıcısı oluyor ve `sticky top-0` ona göre çözülüyor.
Doğrulandı (GERÇEK derlenmiş CSS'le kurulan bir harness'te, 900 px aşağı +
500 px sağa kaydırılarak): başlığın `top`u = kabın `top`u **ve** isim
kolonunun `left`i = kabın `left`i — iki eksen birlikte çalışıyor.

**Z-SIRASI ÜÇ KATMANLI**, aksi halde yana kaydırırken başlığın ismi öteki
başlıkların altında kalır:

| Katman | z-index |
|---|---|
| Gövdedeki sabit isim hücresi (`STICKY_NAME_CELL`) | `z-[1]` |
| Başlık hücreleri (`STICKY_HEAD_CELL`) | `z-[2]` |
| İkisi birden sabit olan BAŞLIK İSİM hücresi (`STICKY_HEAD_NAME_CELL`) | `z-[3]` |

**Opak zemin ŞART** (`bg-panel`) — sabit hücre altındakilerin üstünde durur,
saydam kalırsa kayan metin içinden geçer. Aynı gerekçe `STICKY_NAME_CELL`
notunda da yazılı.

**Portta karşılığı YOK** — admin paneli bilinçli olarak web'de kalıyor
(`mobile/CLAUDE.md`, Üst Düzey Kararlar #3).


> docs/decisions/'e taşındı (context split, 24 Ağustos 2026). Admin panelinin tüm sekmeleri (Üyeler/Oyunlar/Büyüme/Geri Bildirim/Hatalar), rozet zinciri, kaynak hunisi, retention/aktivasyon panelleri burada.

## Admin Paneli

- **Erişim:** `profiles.is_admin = true` olan hesaplarda `UserMenu`'de bir "Admin Paneli" girişi açılır (yoksa hiç görünmez). Tüm admin verisi `is_admin()` (security definer) ile korunan RPC'ler üzerinden gelir; `anon`/`authenticated` rollerinden doğrudan `revoke`, yalnızca `authenticated`'e `grant execute` verilir, RPC içinde de ayrıca `is_admin()` kontrolü yapılır (yetkisizse exception fırlatır).
- **Kapanış YALNIZCA ✕ ile (30 Eylül 2026):** arka plana dokunuş ve Escape paneli kapatmaz (`useModalA11y(true, onClose, false)`, dış kapta `onClick` yok). Kullanıcı: *"ekranın yanlışlıkla başka yerine dokununca kapanmasın"* — kenara kaçan tek dokunuş sekmeyi, kaydırmayı ve açık satırları sıfırlıyordu. Panelin İÇİNDEKİ onay pencereleri (geri bildirim silme, engelleme) eskisi gibi dışarı dokununca kapanır; yalnızca kendilerini kapatırlar.
- **Sekmeler (`AdminDashboard.tsx`):**

### Üyeler sekmesi

  - **Üyeler** — `admin_list_members` RPC'si tüm kayıtlı kullanıcıları listeler, arama+sıralama var; **21 Ağustos 2026'dan beri kayıt formunun TÜM alanları + izinler tabloda** (bkz. hemen aşağıdaki madde); bir satıra tıklayınca `PlayerScoreCard` (`ScoreCard`'ın salt-okunur genel görünümü, `fetchPlayerStats`/`fetchMyGames`'in opsiyonel `userId` parametresiyle) açılır — bu bileşen 25 Temmuz 2026'ya kadar yalnızca admin panelinden erişilebilen `AdminPlayerDetail` idi; artık `Leaderboard`'daki (Sanal Lig) herhangi bir satıra tıklanınca da aynı bileşen (aynı dosya, `PlayerScoreCard.tsx`) açılıyor, bu yüzden admin'e özgü olmayan bir isim aldı. İsim altında ayrıca bir e-posta satırı gösteriliyordu, bu da aynı gün kaldırıldı — e-posta artık hiçbir skor kartında görünmüyor, yalnızca Üyeler tablosunun kendi sütununda kalıyor.

    **Kayıt alanlarının tamamı tabloda (21 Ağustos 2026, kullanıcı isteği:
    *"kayıt sırasında doldurulan tüm verileri koyalım. İzinler de dahil.
    Boş bırakılanları (-) yap. İleride yapılan değişiklikler de
    yansımalı."*):** Tablo 8 → **18 kolon**: İsim · Nickname · E-posta ·
    Cinsiyet · Doğum · Fotoğraf · **Koşullar** · **Pazarlama** · **Pazarlama
    Tarihi** · **E-posta Bildirimi** · Kanal · **Kaynak** · **Davet Eden** ·
    Katılma · Son Giriş · Rol · Durum · aksiyonlar.
    - **Değerler CANLI, dondurulmuş değil:** RPC her çağrıda `profiles`i
      okuyor, yani üye Hesap Ayarları'ndan cinsiyetini/pazarlama onayını
      değiştirirse panel bir sonraki açılışta yeni değeri gösterir. (Panel
      AÇIKKEN kendiliğinden tazelenmez — üye listesi mount'ta bir kez
      çekiliyor, bu davranış değişmedi.)
    - **Boş alan `—`, ama CSV'de GERÇEKTEN BOŞ.** Tabloda tire okunabilirlik
      içindir; elektronik tabloda sahte bir değer olur (filtre/sıralama onu
      veri sanar).
    - **BULUNAN HATA — `agreed_to_terms` YAPISAL OLARAK hep `false`du.**
      Kolonu panele koymadan önce ölçüldü: **26 üyenin 26'sında `false`**.
      Sebep `handle_new_user`ın `agreedToTerms`i HİÇ OKUMAMASIYDI — iki
      istemci de (web `signUp`, portun `signUp`u) o alanı
      `sharedxp_pending_profile` metadata'sında baştan beri gönderiyor,
      trigger gender/birthDate/marketingConsent/utmSource'u okurken bunu
      atlamış; `profiles`e yazan tek yol signUp-sonrası istemci update'iydi
      ve o yalnızca e-posta doğrulaması KAPALIYKEN koşuyor. Bu eksiklik
      `marketing_consent` eklenirken zaten yazılıydı ("ÖNCEDEN VAR OLAN bir
      eksiklik"); kolon görünür olacağı için düzeltildi.
      **Geriye dönük doldurma VARSAYIMLA DEĞİL, gerçek kayıttan:**
      `auth.users.raw_user_meta_data`da onay duruyordu (26 hesabın 25'inde
      `true`, hiçbirinde `false`) — sadece kopyalanmamıştı. Metadata'sı hiç
      olmayan tek hesap (sistemin ilk üyesi) bilerek `false` bırakıldı;
      orada bilinen bir şey yok. **Doğrulama:** trigger geri alınan bir
      transaction'da negatif eşle sınandı — onay gönderilen sahte kayıt
      `true`, onay alanı HİÇ gönderilmeyen `false`.
    - **İzin hücrelerinde kırmızı YOK, yeşil/nötr var.** "Pazarlama: Hayır"
      bir hata değil kullanıcının meşru tercihi; bu panelde kırmızı
      "Donduruldu" gibi gerçek bir soruna ayrılmış. `E-posta Bildirimi` ters
      yönde çalışıyor (opt-OUT, varsayılanı Açık) ve etiketleri Açık/Kapalı
      — Evet/Hayır ile karıştırılmamalı.
    - **`Kanal` ile `Kaynak` BAĞIMSIZ:** ilki kaydın hangi formdan geldiği
      (`signup_channel`, Direkt/Form), ikincisi kayıt anındaki `?ref=`
      etiketi (`signup_utm_source`, Kaynak Hunisi'yle AYNI alan). Ayrım `?`
      popup'ında da yazılı.
    - **`Fotoğraf` URL değil `Var`/`—`** — URL okunmaz ve satırı metrelerce
      uzatır; sorulan soru "fotoğraf koymuş mu".
    - **Yeni kolonlara sıralama BİLEREK eklenmedi** (mevcut 7 anahtar aynı
      kaldı): bu alanlar tarama/dışa aktarma için, sıralama ölçütü olarak
      anlamlı değiller ve yedi yeni ok başlığı satırı gürültüye boğardı.
    - **CSV tabloyla AYNI kolonlar, AYNI sırada** (tek fark: Ad/Soyad ayrı
      sütun). "CSV ekranda görüneni indirir" sözü ancak böyle doğru kalır —
      yeni bir kolon eklenirse ikisi birlikte değişmeli.
    - **ÖLÇÜLDÜ** (derlenmiş CSS + Chromium, gerçek `AdminDashboard`
      sunucuda render edilip, 320/390/834/1194): tablo **1816.6 px**, kap
      246–598 px, yani yatay kaydırma 1219–1571 px — **sayfa taşması her
      genişlikte 0** (kaydırma tablonun kendi `overflow-x-auto` kabında
      kalıyor) ve satır yüksekliği 33.5 px'te sabit.
    - **İSİM KOLONU SABİT (aynı gün, kullanıcı isteği: *"sola doğru
      kaydırınca isim kolonunu sabitleyebilir miyiz? Tabloda kişiyi takip
      etmek zor oluyor."*).** İlk sürümde bu bilerek YAPILMAMIŞTI (satırın
      koşullu arka planıyla çakışma gerekçesiyle) — kullanıcı isteyince
      çakışma çözülerek eklendi. `STICKY_NAME_CELL`, hem `<th>`e hem `<td>`ye
      veriliyor; üç ayrıntı zorunlu:
      - **Opak zemin (`bg-panel`).** Sabit hücre altındakilerin ÜSTÜNDE
        durur; saydam kalırsa kayan metin içinden geçer.
      - **Satır tonu AYRI BİR KATMAN.** Vurgu (`bg-accent/20`, "Kişiye Git →"
        akışı) ve hover (`bg-bg/60`) saydam olduğundan opak zeminin üstüne
        `absolute inset-0` bir `<span>` ile biniyor (`tr`de `group`,
        span'de `group-hover:`). Aksi halde tam o hücrede vurgu/hover
        KAYBOLURDU — sabit kolonu eklememe gerekçesi buydu, çözümü bu.
      - **Genişlik kapaklı (`max-w-[150px] truncate`).** İsim alanının
        uzunluk sınırı YOK ve bu kolon tablonun en genişi; kapaksız bir sabit
        kolon 320px'te (kap 246px) görünür alanın TAMAMINI yerdi. ÖLÇÜLDÜ:
        üretimdeki en uzun ad **18 karakter** (~131px), ortalama 12 — yani
        150px bugünkü hiçbir adı kırpmıyor; uç durumda `truncate` +
        `title`. Kalan görünür alan 96 / 166 / 448 px (320/390/834).
      - **Ayraç `border-r` DEĞİL `box-shadow`.** `border-r` DENENDİ ve
        ÇİZİLMEDİ: tablo `border-collapse: collapse` olduğundan kenarlık
        hücreye değil TABLOYA ait olur ve kaydıkça sabit hücrenin altında
        kalır. `shadow-[1px_0_0_0_#DCE2EA]` hücreyle birlikte taşınıyor;
        renk `border` token'ının değeri — Tailwind gölge yardımcısı token
        adı kabul etmiyor, biri değişirse öteki de değişmeli.
      - **Doğrulandı:** kap 900px kaydırıldıktan SONRA hücrenin sol kenarı
        hâlâ 0'da (üç genişlikte de), `position: sticky` hem th hem td'de,
        zemin `rgb(245,247,250)`, vurgulu satırın sabit hücresinde ton
        katmanı `rgba(37,99,235,0.2)` olarak ölçüldü.
      - **AÇIK BORÇ — ÜST BAŞLIK SATIRI da sabitlenecek (28 Ağustos 2026,
        kullanıcı isteği, iki kez ve ikincisinde kapsamı daraltarak:
        *"Admin üyelik tablosu üst başlık satırını da sabitleyelim.
        Kaydırınca neye baktığın anlaşılmıyor."* — "Not al" dedi, yani
        kayıt; uygulama sırası ayrıca verilecek).** **Kapsam YALNIZCA
        Üyeler tablosu** (`AdminDashboard.tsx`, `STICKY_NAME_CELL`'in
        kullanıldığı tablo) — paneldeki öteki tablolar (Büyüme kartlarının
        dökümleri vb.) bu istekte YOK, kendiliğinden genişletme. İsim kolonu
        YATAY kaydırmayı çözdü, bu DİKEY karşılığı: uzun üye listesinde
        aşağı inince hangi sütunun ne olduğu kayboluyor (18 kolon, hepsi
        `font-mono` ve çoğu kısa değer — başlıksız ayırt edilemiyorlar).
        **Uygularken bilinmesi gereken tuzak — kaydıran kap `<thead>`in
        ATASI DEĞİL:** dikey kaydırma modal gövdesinde
        (`AdminDashboard.tsx`'in `overflow-y-auto min-h-0` gövdesi), tablo
        ise araya giren `overflow-x-auto` kabının içinde. `overflow-x: auto`
        verilen bir elemanın `overflow-y`'si `visible` KALAMAZ (CSS kuralı,
        `auto`ya çevrilir) — yani o kap kendi başına bir kaydırma kabıdır ve
        `sticky top-0` bir `<th>` modal gövdesine DEĞİL O kaba yapışır.
        Sonuç: başlık, tablo kabı gövdenin üstünden yukarı çıkarken onunla
        birlikte gider, yani hiç sabitlenmemiş gibi davranır. Çözüm ya
        kaydırmayı tek kaba indirmek (tablo kabına bir `max-h` + kendi dikey
        kaydırması) ya da başlığı gövdenin yapışkan bir elemanı yapmak;
        hangisi seçilirse seçilsin `STICKY_NAME_CELL` ile KESİŞEN hücre
        (İsim `<th>`) iki eksende birden yapışacağından `z-index`i
        ötekilerden büyük olmalı ve zemini yine opak (bkz. yukarıdaki opak
        zemin kuralı). Ölçmeden yazma: bu tablo 1816.6 px ve dört genişlikte
        ölçülmüş bir düzen.
    - **Hukuki metin DEĞİŞMEDİ ve bu bilinçli:** yeni bir veri TOPLANMIYOR,
      yalnızca zaten toplanan alanlar admin'e gösteriliyor; `PrivacyModal`
      bu alanları "Toplanan Veriler"de zaten sayıyor ve panel `is_admin()`
      ile kilitli.
    **Regresyon notu (25 Temmuz 2026, aynı gün fark edildi):** bu "herkes herkesin kartına girebilir" özelliği eklendiğinde `games` tablosunun SELECT RLS politikası hâlâ 22 Temmuz'daki `lock_down_profiles_games_select` migration'ından kalma `owner-or-admin` idi (`fetchPlayerStats`/`fetchMyGames`/`fetchGameBoardSnapshot`'taki yorumlar zaten kaldırılmış "herkese açık select" politikasını varsayıyordu) — yani admin olmayan biri başkasının kartını açtığında istatistikler/oyun listesi boş geliyor, tahta önizlemesi hiç açılmıyordu. `game_likes_and_public_sharing` migration'ı bunu `games_select_authenticated` (`auth.uid() is not null`) politikasıyla düzeltti; aynı migration beğeni/paylaşma özelliklerini de ekledi (bkz. yukarıdaki "Skor Kartı" notu).
    **"Mesaj Gönder"** (26 Temmuz 2026'nın ikinci değişikliği, üçüncü değişiklikte kalıcı hâle getirildi) — her satırın sonunda, e-postası olan üyeler için bir "Mesaj Gönder" linki var; tıklanınca `MemberMessageModal.tsx` açılır (Konu + Mesaj serbest metin), `admin-send-message` Edge Function'ı ile gönderilir. Başlangıçta (ikinci değişiklik) bir feedback kaydına hiç bağlı değildi, DB'ye bir şey yazmıyordu; üçüncü değişiklikte artık `feedback` tablosuna `origin: 'admin'` olarak KAYDEDİLİYOR da (bkz. aşağıdaki "Geri bildirim yanıtları" bölümü) — böylece "kime ne yazıldığı" Geri Bildirim sekmesinde kalıcı olarak görünür, kartta "Gönderilen" rozetiyle ayrışır.
    **Hesabı Devre Dışı Bırakma/Aktif Etme (2 Ağustos 2026, `admin_set_user_banned` migration'ı):** Oyun İçi Mesajlaşma Faz 2'nin (bkz. aşağıdaki bölüm) doğal bir uzantısı — kullanıcı, bir şikayet geri çekilmiş olsa bile admin'in raporlanan kişi hakkında somut bir aksiyon alabilmesi gerektiğini belirtti (spam yapan birini devre dışı bırakmak gibi). Yeni bir "Durum" sütunu (Aktif/Devre Dışı) + her satırda "Mesaj Gönder"in yanına bir "Devre Dışı Bırak"/"Aktif Et" linki eklendi; her ikisi de "Emin misiniz?" onay diyaloğundan geçiyor (chat mute/report'taki aynı desen). `admin_set_user_banned(p_user_id, p_banned)` RPC'si `auth.users.banned_until`'ı günceller (`true` ise `now() + 100 yıl`, `false` ise `null`) — Supabase Auth (GoTrue) bunu native olarak okuyup bir sonraki girişte/token yenilemede reddediyor; **anlık oturum kesme kapsam dışı** — hâlâ geçerli olan kısa ömürlü access token'lar süresi dolana kadar çalışmaya devam edebilir (GoTrue'nun standart ban davranışı). RPC kendi kendini banlamayı da engelliyor (`p_user_id = auth.uid()` kontrolü). Production'da gerçek RPC çağrısı bir transaction içinde (`set local request.jwt.claims` ile admin simüle edilip) çalıştırılıp SONRA `rollback` ile geri alınarak doğrulandı — hem başarılı ban/unban hem kendi kendini banlama reddi hem admin-olmayan reddi gerçek veriyle test edildi, production'da hiçbir kalıcı iz bırakmadı. **KVKK gereği hesap SİLME** (kullanıcının "unutulma hakkı") ayrı ve daha büyük bir iş (auth.users + tüm ilişkili veriler + kaskad temizlik) — kullanıcı isteğiyle bilinçli olarak sonraki bir faza bırakıldı, bu değişikliğin kapsamında DEĞİL.
    **Aynı gün ikinci değişiklik — dondurma yetkisi SADECE Üyeler tablosunda, terminoloji "dondurma"ya çevrildi:** İlk sürümde Şikayetler (Flags) sekmesinde de raporlanan kişi için doğrudan bir ban/unban linki vardı (yukarıdaki paragrafta anlatılan "aynı aksiyon"). Kullanıcı bunun YANLIŞ olduğunu belirtti: rapor edilen bir kullanıcı, admin panelindeki bir kullanıcı mesajından (şikayet kartından) DOĞRUDAN dondurulabilmemeli — hesap dondurma yetkisi yalnızca Üyeler tablosundaki ilgili satırın en sağındaki linkten kullanılabilmeli, bu bilinçli bir sürtünme/ikinci-adım güvenlik önlemi (yanlışlıkla ya da aceleyle, tek bir şikayet kartından bakıp birini dondurmayı zorlaştırıyor — admin önce Üyeler tablosuna gidip kişiyi ORADA görmek zorunda). **Düzeltme:** Şikayetler kartındaki doğrudan ban/unban butonu tamamen kaldırıldı, yerine bir **"{isim} — Kişiye Git →"** linki geldi — tıklanınca `tab` state'i `'members'`e döner, `memberSearch` sıfırlanır (arama filtresi kişiyi gizlemesin diye) ve yeni bir `highlightedMemberId` state'i o kullanıcının id'sine ayarlanır. Üyeler tablosundaki her `<tr>`'ye eklenen `id={`admin-member-row-${m.id}`}` DOM id'si sayesinde bir `useEffect` (`[tab, highlightedMemberId]`e bağlı) o satırı `scrollIntoView({behavior:'smooth', block:'center'})` ile ekrana ortalayıp `bg-accent/20` ile 2.5 saniyeliğine vurguluyor (sonra `highlightedMemberId` otomatik `null`'a dönüyor, vurgu kalıcı değil). Aynı anda terminoloji de netleştirildi — "Devre Dışı Bırak"/"Aktif Et"/"Devre Dışı" (biraz teknik/muğlak) yerine kullanıcıya daha anlaşılır **"Hesabı Dondur"/"Dondurmayı Kaldır"/"Donduruldu"** kullanılıyor (Üyeler tablosundaki Durum sütunu ve aksiyon linki, ban confirm diyaloğunun metni/aria-label'ı, hepsi bu isimlendirmeye çevrildi) — `admin_set_user_banned` RPC'sinin kendisi ve `auth.users.banned_until` mekanizması hiç değişmedi, yalnızca kullanıcıya görünen METİN değişti (bkz. "Sanal Lig → k-lig" rebrand'indeki aynı "kod değil sadece görünen metin" ilkesi).
    **"Kayıtlar" — üyenin oyunlar hariç kritik hesap geçmişi (2 Ağustos 2026, `admin_ban_log`/`admin_get_member_activity_log` migration'ları):** Kullanıcı isteği — bir üyenin satırına tıklayınca açılan `PlayerScoreCard`'ın (yukarıdaki "Üyeler" notuna bkz.) en altına, o üyenin OYNADIĞI OYUNLAR HARİÇ tüm kritik hesap olaylarını kronolojik (en yeni önce) listeleyen bir "Kayıtlar" bölümü eklendi — üye oluş, hesap dondurma/kaldırma, admin ile mesaj geçmişi, rapor edilme/geri çekilme. `PlayerScoreCard` k-lig/beğenenler/arkadaşlar gibi admin'e özgü olmayan yerlerden de açıldığından (bkz. yukarı), bu bölüm yeni bir `isAdminView?: boolean` prop'u `true` iken (yalnızca `AdminDashboard`'ın Üyeler tablosundan açılışta) render ediliyor — diğer tüm çağrı yerlerinde prop hiç verilmiyor, davranışları değişmedi.
    - **Veri kaynakları:** (1) `auth.users.created_at` → "Üye Oldu". (2) Yeni `admin_ban_log` tablosu (`target_user_id, actor_user_id, banned, created_at`) → "Hesabı Donduruldu"/"Dondurma Kaldırıldı" + hangi admin'in yaptığı — `auth.users.banned_until` yalnızca GÜNCEL durumu tuttuğundan (geçmiş bir ban/unban'ın NE ZAMAN olduğu ayrıca saklanmıyordu), `admin_set_user_banned` RPC'si artık `banned_until`'ı güncelledikten hemen sonra bu tabloya bir satır da ekliyor — RLS'i `online_game_chat_reports` ile aynı desen (yalnızca `is_admin()` select edebilir, insert/update grant'i hiç yok, yazma tamamen SECURITY DEFINER fonksiyon üzerinden). (3) `feedback` tablosu, `origin`'e göre üç ayrı olay: kullanıcının gönderdiği ("Görüş/Mesaj Gönderdi"), admin'in bu kullanıcıya gönderdiği ("Admin Mesaj Gönderdi", `origin:'admin'`), ve admin'in kullanıcının mesajına yanıt verdiği an (`replied_at`, "Admin Yanıt Verdi") — üçü de `subject`/`message`/`reply`'den kısa bir özet (`detail`) taşıyor. (4) `online_game_chat_reports`, `reported_user_id` bazında iki ayrı olay: rapor anı ("Rapor Edildi") ve (doluysa) `withdrawn_at` ("Rapor Geri Çekildi") — kendisinin BAŞKASINI rapor etmesi bilinçli olarak DAHİL EDİLMEDİ (istenen kapsam yalnızca "rapor edilmesi", yani hedef taraf). Hepsi tek bir `admin_get_member_activity_log(p_user_id)` RPC'sinde `union all` ile birleştirilip `created_at desc` sıralanıyor — `is_admin()` kontrolü diğer tüm admin RPC'leriyle aynı.
    - **Bilinçli olarak DAHİL EDİLMEYEN bir örnek — "ilk siteye geliş":** Kullanıcının örnek listesinde "ilk siteye geliş"i "ilk üye oluş"tan ayrı bir madde olarak saymıştı. Ama `guest_visits` (misafir ziyaretçi sayacı) tablosu BİLEREK tamamen anonim tasarlandı (`anon_id`, yalnızca `localStorage`'da üretilen bir uuid, hiçbir hesap kimliğiyle eşleştirilmiyor — bkz. "Büyüme > Kullanıcı" bölümü) — bir kişinin üye olmadan ÖNCEKİ ziyaretini SONRADAN oluşturduğu hesabına bağlayacak hiçbir link (ortak bir id, e-posta eşleşmesi vb.) şemada yok, ve olsaydı bile bu, `guest_visits`'in "hiçbir kişisel veri içermez" tasarım sözünü (PrivacyModal'daki taahhüt) bozardı. Bu yüzden ayrı bir "ilk site ziyareti" olayı EKLENMEDİ — listedeki en eski/ilk olay her zaman `auth.users.created_at` ("Üye Oldu"), bu üyenin admin'in gerçekten izleyebildiği en erken kayıtlı temas noktası.
    - **Doğrulama:** Migration'lar production'a uygulandıktan hemen sonra gerçek bir kayıttaki (rapor edilip raporu geri çekilmiş bir kullanıcı) veriyle bir transaction içinde (`set local request.jwt.claims` ile admin simüle edilip) `admin_get_member_activity_log` çağrıldı, ardından aynı transaction'da `admin_set_user_banned` iki kez (ban→unban) çağrılıp fonksiyon TEKRAR çağrılarak "Hesabı Donduruldu"/"Dondurma Kaldırıldı" satırlarının doğru `actor_name`/sıra ile göründüğü doğrulandı — hepsi `rollback` ile geri alındı, production'da hiçbir iz kalmadı.
    **Dondurulan hesaba uyarı e-postası (2 Ağustos 2026, `notify-account-banned` Edge Function'ı):** Kullanıcı isteği — hesabı dondurulan kişi bunu bir e-postayla öğrenmeli, yalnızca bir sonraki girişte "reddedildi" ile karşılaşmamalı. `setUserBanned(userId, true)` (`src/lib/api.ts`) `admin_set_user_banned` RPC'si başarıyla dönünce bu Edge Function'ı fire-and-forget çağırır — `notify-friend-request`/`notify-game-invite` ile aynı desen (hata admin'e hiç yansıtılmaz, yalnızca loglanır). **İlk sürümde dondurma KALDIRILIRKEN (`banned:false`) hiçbir mail gönderilmiyordu** — bu, aşağıdaki "Dondurma kaldırılınca da bir e-posta" notuyla değişti. Auth `admin-send-message` ile birebir aynı — çağıranın kendi JWT'siyle `is_admin()` kontrol edilir, hedefin e-postası/adı service-role client'la (`auth.users` hiçbir client rolüne açılmadığından) okunur.
    - **Tarih/saat cümlesi otomatik dolduruluyor, admin elle girmiyor:** Kullanıcının istediği metin ("Tarih/saatte tarafımıza ulaşan şikayet neticesinde...") bir tarih/saat yer tutucusu içeriyordu — admin'e bunu elle yazdırmak yerine (unutma/yanlış girme riski), fonksiyon hedefin `online_game_chat_reports` tablosundaki EN GÜNCEL şikayetinin (`reported_user_id` bazında, geri çekilmiş olsa bile — Şikayetler sekmesindeki "geri çekilmiş olsa bile aksiyon alınabilmeli" ilkesiyle tutarlı) `created_at`'ini otomatik çekip `Europe/Istanbul` saatiyle ("2 Ağustos 2026 14:32" gibi) cümleye gömüyor. Hiç şikayet yoksa (admin başka bir sebeple — ör. spam mesajlar — dondurmuşsa) cümle "{tarih} tarihinde tarafımıza ulaşan bir şikayet neticesinde ve..." yerine sade "Yapmış olduğumuz incelemeler sonunda..." olarak dönüyor, var olmayan bir şikayeti uydurmuyor.
    - **"Bizimle temasa geçin" linki mevcut `?contact=1` akışını kullanıyor** — yeni bir sayfa/form icat edilmedi; `App.tsx`'in zaten okuduğu `?contact=1` parametresi (bkz. "Geri bildirim yanıtları" bölümü) genel "Görüş Bildir" formunu girişsiz de açabildiğinden (dondurulmuş hesap muhtemelen giriş yapamayacağından bu önemli), buton doğrudan `https://kelimeki.com/?contact=1`'e gidiyor.
    - **Doğrulama sınırı:** Bu ortamdan gerçek bir kullanıcı JWT'siyle Edge Function'a doğrudan HTTP isteği atılamadığından (`play-ai-turn`'ün aynı notuna bkz.), uçtan uca gönderim (gerçek bir Brevo maili) test edilmedi — yalnızca fonksiyonun production'a `ACTIVE` durumda deploy edildiği ve dosya içeriğinin (`index.ts` + `_shared/email.ts`) beklenenle birebir eşleştiği doğrulandı. Gerçek bir dondurma işlemiyle uçtan uca teyit kullanıcıdan bekleniyor.
    **Dondurma kaldırılınca da bir e-posta (aynı gün, kullanıcı isteğiyle, `notify-account-unbanned` Edge Function'ı):** Kullanıcının gerçek bir senaryo tarif etmesiyle eklendi — dondurulan kişi giriş yapamadığından itirazını yalnızca genel "Görüş Bildir" formundan (`?contact=1`) iletebiliyor; admin bu itirazı haklı bulup dondurmayı kaldırırsa, kişi hesabının tekrar açıldığından habersiz kalıyordu (giriş deneyip başarılı olana kadar). `setUserBanned(userId, false)` artık aynı fire-and-forget desenle bu yeni fonksiyonu çağırıyor — metin sabit: "Sayın {isim}, Durumunuzu tekrar değerlendirdik ve hesabınızı aktif hale getirdik. İyi Oyunlar! Kelimeki Destek" + bir **"Giriş Yapın"** butonu (`https://kelimeki.com`, `notify-friend-request`'teki "Kelimeki'yi Aç" butonuyla aynı desen — siteye özel bir "otomatik giriş modalı aç" query param'ı yok, kullanıcı ana sayfadaki normal "Giriş" butonunu kendisi kullanıyor). Ban e-postasının aksine burada tarih/şikayet referansı yok — metin kullanıcı tarafından sabit verildi, koşullu bir cümle gerekmiyor. `notify-account-banned` ile neredeyse birebir aynı dosya iskeleti (auth/is_admin kontrolü, service-role client, `online_game_chat_reports` sorgusu hariç) kasıtlı olarak ayrı bir fonksiyona çıkarıldı — projedeki `notify-friend-request`/`notify-game-invite` gibi her bildirim türünün kendi küçük, tek işi yapan Edge Function'ı olması deseniyle tutarlı, tek bir fonksiyona `p_banned` gibi bir dallanma parametresi eklemek yerine.

### Oyunlar ve Büyüme sekmeleri

  - **Oyunlar** — `admin_game_counts` RPC'si Toplam/2/4 Kişilik için yalnızca biten oyun sayısını verir (`games` tablosu — yalnızca girişli kullanıcıların skor kayıtları). Daha önce `game_starts`'a göre bir "Başlatılan" sayısı da gösteriliyordu; kaç oyunun bittiği önemli olup kaçının başladığı önemli görülmediğinden bu kaldırıldı (20 Temmuz 2026, `admin_game_counts_drop_started` migration'ı — RPC artık yalnızca `player_count, finished` döner). Aynı gün `game_starts` tablosu (RLS politikaları/index'leriyle birlikte) ve `logGameStart` çağrısı da tamamen kaldırıldı (`remove_game_starts_add_session_split_counts` migration'ı) — "başlatılan" verisine hiçbir yerde ihtiyaç görülmedi.
  - **Büyüme** — Kullanıcı/Oyun alt sekmeleri, aşağıya bakın.

### Geri Bildirim sekmesi

  - **Geri Bildirim** — `feedback` tablosu (`FeedbackModal`'dan girişli/misafir gönderilir, oyun bitince `GameOver`'dan açılır); admin okundu/okunmadı işaretleyebilir. 26 Temmuz 2026'da eklenen **yanıt** özelliği: `email` alanı dolu olan (girişliyse hesap e-postası, misafirse formda girilen e-posta) bir geri bildirime admin panelinden yazılan yanıt, `feedback-reply` Edge Function'ı üzerinden Brevo Transactional API ile gönderenin adresine e-posta olarak gönderilir ve `feedback.reply`/`replied_at`/`replied_by` kolonlarına (`feedback_reply_columns` migration'ı) kaydedilir — kart üzerinde daha önce yanıtlanmışsa yanıt metni gösterilir, yoksa bir "Yanıtla" toggle'ı açılır; `email` boşsa (anonim, e-postasız gönderim) buton yerine "E-posta yok, yanıtlanamaz" notu çıkar, çünkü gidecek bir adres yok. Kartlar varsayılan olarak kapalı (özet) gelir, tıklanınca tam mesaj + yanıt + aksiyon butonları tek bir "diyalog" olarak açılır (`expandedFeedbackId`, `AdminDashboard.tsx`).

    **Kart başlığı İKİ SATIR — gönderenin adı ARTIK KIRPILMIYOR (23 Ağustos
    2026, kullanıcı bildirdi: *"Görüş bildirim'de gelen mesajlarda gönderenin
    ismi görünmüyor. Onu tam açık görmek lazım her durumda. Diğer benzer
    yerlerde de tabiki."*):** Başlık tek satırdı ve satırdaki TEK esnek öğe
    addı (`truncate min-w-0 flex-1`), rozetler ve tarih `shrink-0` — yani
    daralan her ekranda kırpılan hep ad oluyordu (telefonda `Ser…` / `Ebr…` /
    `kelimekitest4@sh…`). Bir gelen kutusunda kırpılacak EN SON şey kimden
    geldiğidir: mesaj metni kapalı kartta bilerek kırpılıyor ve karta
    dokununca açılıyor, ama gönderenin kim olduğu hiçbir yerde açılmıyordu.
    Ad artık kendi satırında ve `break-words` ile sarıyor (uzun bir e-posta
    boşluksuz olduğundan `truncate` değil `break-words` şart); rozetler +
    tarih alttaki satırda, tarih `ml-auto` ile sağ uçta. **Aynı düzeltme
    Şikayetler kartına da uygulandı** (`{raporlayan} → {raporlanan}`) — iki
    başlık ortak `CARD_HEADER`/`CARD_HEADER_NAME`/`CARD_HEADER_META`
    sabitlerini paylaşıyor, böylece bir daha sessizce ayrışamıyorlar.
    **Tek satırlık esnek bir çözüm DENENDİ ve ELENDİ:** `flex-wrap` + adın
    `min-w-0` olması, flexbox'ın rozetleri alt satıra İTMESİ yerine adı bir
    karaktere kadar DARALTIP dikey sarmasına yol açıyor; ada `min-w-[…]`
    vermek ise rozet grubu kaba sığmadığında taşıyor.
    **ÖLÇÜLDÜ** (derlenmiş CSS + Chromium, DPR 2, gerçek modal kromu —
    `p-4` + `max-w-[640px]` + `px-5`, 320/360/390/834/1194): yeni başlıkta
    ad **hiçbir genişlikte kırpılmıyor** (`scrollWidth > clientWidth` beş
    genişlikte de false) ve yatay taşma **0**; bedeli tek satırlık adda
    kartın 67.5 → **86.5** px büyümesi. **Negatif eş:** eski başlık aynı
    harnesste 320/360/390'da adı GERÇEKTEN kırpıyor (`Serkan Yıldırım` 390'da
    bile) ve 320'de tarihi kartın sağ kenarından **38 px** dışarı itiyordu.
    **Üyeler tablosundaki `STICKY_NAME_CELL` BİLEREK dokunulmadı** — orası
    kapaklı bir sabit kolon ve gerekçesi ölçümle yazılı (en uzun üretim adı
    18 karakter/~131px, yani 150px kapak bugün kimseyi kırpmıyor; uç durumda
    tam hâli `title`da). **Doğrulama sınırı:** admin paneli oturum + admin
    rolü istediğinden Playwright duman testiyle sınanamıyor; ölçüm, sınıf
    dizeleri `AdminDashboard.tsx`'ten OKUNARAK kurulan bir harnessle yapıldı
    (kopyalanmadı — sapma imkânsız). Mobil portta karşılığı YOK: admin paneli
    porta hiç girmedi.
    **26 Temmuz 2026'nın üçüncü değişikliği — `origin`/`subject`/`related_to` (`feedback_origin_subject_related_to` migration'ı):** İki eksik giderildi. (1) `admin-send-message`'ın gönderdiği mesajlar artık `feedback`'e `origin: 'admin'`, `subject` ile kaydediliyor (`handled: true`) — önceden hiçbir iz bırakmıyordu, admin "kime ne yazdım" sorusuna cevap veremiyordu. Kartta bu satırlar "Gönderilen" rozetiyle ve `→ {alıcı}` başlığıyla (normal `origin: 'user'` satırlarındaki "kimden geldi" anlamının tersi) ayrışır; bu satırlarda "Yanıtla" gösterilmez (zaten gönderilmiş, cevap verilecek bir şey yok). (2) Hem `feedback-reply` hem `admin-send-message`'ın gönderdiği maildeki noreply notu artık linke gömülü bir referans taşıyor (`?contact=1&re=<id>`, `buildNoreplyNoticeHtml`, `_shared/email.ts`) — kişi bu linkten forma yeni bir mesaj yazarsa (`FeedbackModal`'ın yeni `relatedTo` prop'u → `submitFeedback`), yeni satır `related_to = <id>` ile kaydedilir; admin panelinde bu satırlar "↳ Cevaben" rozetiyle görünür, genişletilince üstte hangi mesaja cevaben geldiği (o mesajın konusu + yanıtı/metni) kısa bir alıntı olarak gösterilir (`feedback?.find(x => x.id === f.related_to)` — sayfalama olmadığından tüm liste zaten client'ta yüklü). **Bunun sınırı hâlâ aynı:** yalnızca kişi GERÇEKTEN o linke tıklayıp siteden yazarsa çalışır — mail programında doğrudan "Yanıtla"ya basarsa yine `noreply@kelimeki.com`'a gider ve hiçbir yere düşmez, gerçek bir e-posta thread'i değildir. `feedback_insert_any` RLS politikası da bu değişiklikte gevşetildi (`user_id is null or auth.uid() = user_id or is_admin()`) — admin artık "Mesaj Gönder" ile BAŞKA bir kullanıcı adına satır ekleyebiliyor.
    Detay için aşağıdaki "Geri bildirim yanıtları" bölümüne bakın.

### CSV export

  - **CSV export** (25 Temmuz 2026) — Üyeler tablosu, Geri Bildirim listesi, Büyüme > Kullanıcı'daki Ziyaretçi Kaynağı/Cihaz dökümleri (Ana Ekrana Ekleme ve Platform tabloları 15 Ağustos 2026'da kaldırıldı) ve tüm `GrowthChart` grafikleri (Yeni Üye/Ziyaret, Oyun Sayısı, Oyun Süresi (Medyan), Beğeni/Paylaşma) için "CSV İndir" linki var — ekranda görünen (arama/sıralama/kaynak filtresi uygulanmış) veriyi indirir. Yeni kütüphane eklenmedi; `src/utils/csvExport.ts`'teki `downloadCsv` UTF-8 BOM'lu bir CSV Blob'u üretip `<a download>` ile indiriyor (BOM olmadan Excel Türkçe karakterleri bozuk açardı). PDF/print kapsam dışı bırakıldı — kullanıcı gerekirse tarayıcının kendi "Yazdır → PDF olarak kaydet"ini kullanabilir, ama modal `fixed`/`overflow-y-auto` olduğundan düzgün basılması için ayrı bir `@media print` CSS'i gerekir, henüz eklenmedi.

### Büyüme > Kullanıcı

- **Büyüme > Kullanıcı** — `admin_user_activity_series(p_periods, p_granularity)`: günlük/haftalık/aylık/yıllık kovalarda yeni kayıt (signup, `auth.users`) sayısı (**Kayıtlı**) ve misafir (girişsiz) benzersiz ziyaretçi sayısı (**M. Ziyaret**). **16 Ağustos 2026 — etiket ve varsayılan değişti (kullanıcı isteği):** seri eskiden yalnızca "Ziyaret" diyordu ve legend'da KAPALI geliyordu. Kullanıcı "ziyaret rakamları var ama kayıtlı mı misafir mi belli olmuyor, üste Kayıtlı/Misafir filtresi eklesek?" diye sordu — o filtre YANILTICI olurdu: `guest_visits` satırı yalnızca oturum KAPALIYKEN yazıldığından (`App.tsx`'teki `if (... || authLoading || user) return;` + insert izninin yalnız `anon` rolünde olması) "Kayıtlı" her zaman 0 çıkardı, üstelik "kayıtlı üye siteye girmiyor" gibi YANLIŞ bir sonuca götürürdü; girişli kullanıcının "uygulamayı açtı" sinyali bu şemada HİÇ YOK (bkz. aşağıdaki "Bu bilerek 'MAU' DEĞİL" maddesi). Bunun yerine etiket kendini anlatır hâle getirildi (`M.` = misafir) ve İKİ seri de varsayılan açık geliyor — "yeni üye 0 ama ziyaret var" ilişkisi ancak birlikte çizilince okunuyor. Gerçekten Kayıtlı/Misafir kırılımı istenirse append-only bir `app_opens` olayı gerekir ve o YENİ bir kişisel veridir (`PrivacyModal` + port `legal_modals.dart` ile birlikte karara bağlanmalı). İkincisi `guest_visits` tablosundaki bucket başına DISTINCT `anon_id` sayısıdır — `anon_id`, `localStorage`'da üretilen rastgele bir uuid (bkz. `src/utils/visitTracking.ts`), App.tsx yalnızca oturum açık DEĞİLKEN ve günde bir kez `logGuestVisit` ile gönderir; sunucu tarafında da yalnızca `anon` rolünden insert'e izin verilerek zorlanır (`guest_visits_insert_anon` RLS politikası). Hiçbir kişisel veri taşımaz ama gerçek benzersiz İNSAN sayısı değildir — aynı kişi farklı cihaz/tarayıcı/gizli sekme kullanırsa ayrı sayılır; kayıt olmadan gelip hiç oynamadan bakıp gidenleri de (game_finishes'in hiç yakalamadığı bir kesimi) görünür kılmak için 22 Temmuz 2026'da eklendi (`guest_visits_admin_user_series` migration'ı).
  **Kaynak (UTM) etiketleme:** Sosyal medya tanıtım sprinti (23 Temmuz 2026) için `guest_visits`'e `utm_source` sütunu eklendi (`guest_visits_utm_source` migration'ı). Paylaşım/bio linklerine eklenen `?ref=tiktok` gibi bir parametre `captureUtmSource` (`src/utils/visitTracking.ts`) ile sayfa her yüklendiğinde okunur ve cihazda **ilk temas** (first-touch) olarak `localStorage`'a yazılır — üzerine bir daha yazılmaz, `?ref=` olmadan gelen sonraki ziyaretlerde de aynı kaynak etiketiyle gönderilmeye devam eder. `logGuestVisit` bunu `getStoredUtmSource()`'tan okuyup her ziyaret pingine ekler; `?ref=` ile hiç gelinmemişse `null` gider. Admin panelinde Büyüme > Kullanıcı altında ayrı bir "Ziyaretçi Kaynağı" tablosu (`admin_guest_source_breakdown(p_days)` RPC'si) kaynak başına benzersiz ziyaretçi sayısını gösteriyordu — zaman serisine kaynak kırılımı eklemek yerine bilinçli olarak ayrı/basit bir toplam döküm tercih edilmişti. **16 Ağustos 2026'da bu tablo "Kaynak Hunisi"ne dönüştü (bkz. bir alttaki madde);** RPC veritabanında duruyor ama artık hiçbir yerden çağrılmıyor, istemci sarmalayıcısı (`fetchAdminGuestSourceBreakdown`) ve tipi (`AdminGuestSourceRow`) silindi.

### Büyüme > Oyun

- **Büyüme > Oyun** — `admin_game_activity_series(p_periods, p_granularity, p_scope, p_player_count, p_source)`: aynı granülerlik + Toplam/Kayıtlı/Misafir (`p_scope`, `user_id is/is not null`'a göre) + Toplam/2/4 Kişilik (`p_player_count`) + Toplam/Canlı/Yapay Zeka (`p_source`) filtreleriyle tamamlanan (`game_finishes` where `not ended_by_surrender`, ayrıca aynı oturum/çok oturumlu kırılımıyla `games_finished_same_session`/`games_finished_multi_session`) / teslim olarak biten (`games_surrendered`) oyun sayıları ve **süre MEDYANI** döner (genel + aynı oturum/çok oturumlu kırılımı, artı `p90_duration_seconds` — 16 Ağustos 2026'da ortalamadan medyana geçildi, bkz. aşağıdaki madde; **sunucu üç kırılımı da döndürmeye devam ediyor ama 16 Ağustos 2026'dan beri Oyun Sayısı grafiği bu kırılımı ÇİZMİYOR, yalnızca süre grafiği çiziyor ve orada "Tek Oturumda / Günlere Yayılan" adıyla**, bkz. aşağıdaki madde). Bucket'lar `now()`/`created_at`'i `at time zone 'Europe/Istanbul'`e çevirip `date_trunc` ile kesiyor (`admin_game_istanbul_tz_and_surrender_split` migration'ı, 22 Temmuz 2026) — öncesinde veritabanının kendi (UTC) saat dilimini kullanıyordu, yani "bugün" kovası aslında İstanbul saatiyle 03:00-03:00 arasıydı; `admin_user_activity_series` de aynı düzeltmeyi aldı.
  - **"Bitirilen" ile "Teslim" ayrımı:** Bir `game_finishes` satırının iki farklı geliş yolu var — bag+raf boşalarak ya da pas turuyla GERÇEKTEN sonuna kadar oynanmış olmak, ya da teslim (`endGame`'in hangi yoldan çağrıldığı `GameState.endReason: 'normal'|'surrender'` olarak tutulur, `src/game/gameReducer.ts`; `logGameFinish`'e `endedBySurrender` olarak iletilir, `game_finishes.ended_by_surrender`). İkincisi gerçek bir oyun süresini yansıtmaz; RPC bunu `games_finished`/`avg_duration_*`'a değil ayrı `games_surrendered` sayacına koyar, "Teslim" oyunları ortalama süreye hiç katılmaz. 22 Temmuz 2026'dan önce kaydedilmiş satırlarda bu sütun yok (varsayılan `false`) — o kayıtlar teslimle bitmiş olsa bile geriye dönük olarak ayrıştırılamıyor, hepsi "Bitirilen"de kalıyor. 3 Ağustos 2026'dan beri yerelde teslimin TEK kaynağı 7 günlük süre aşımıdır (manuel/anlık teslim 29 Temmuz'da, ondan ayrı bir "Terk" serisi de 3 Ağustos'ta kaldırıldı — bkz. "Terk edilen oyunun otomatik temizliği"); Canlı'da ise 48 saatlik sıra aşımı (`check_turn_timeout`) aynı işi görüyor ve `games`+`online_game_states` üzerinden ayrıca sayılıyor.
  - "Başlatılan" (eski `game_starts` tablosu/serisi) 20 Temmuz 2026'da tamamen kaldırıldı — hiçbir yerde ihtiyaç görülmedi. `game_finishes` tamamen anonim bir sayaç tablosudur (skor/kelime gibi kişisel veri yok) — misafir oyunlar için de `user_id=null` satır alır (`game_finishes_insert_anon` RLS politikası). `GrowthChart.tsx` tek bir generic bileşen; tıklanabilir legend'larla seri açıp kapatma, tablo görünümü ve (süre grafiğinde) `formatDuration` ile sn/dk/sa/gün/hafta/ay/yıl kademeli biçimlendirme sağlar.
  - **"Aynı Oturum / Çok Oturumlu" kırılımı Oyun Sayısı grafiğinden KALDIRILDI, süre grafiğinde ADI DÜZELTİLDİ (16 Ağustos 2026, yalnızca `AdminDashboard.tsx` — sunucuya DOKUNULMADI):** Kullanıcı sordu: *"çok oturumlu tam olarak ne anlama geliyor? Mesela oynarken Setup'a çıkıp oyuna hemen geri dönmek çok oturuma mı giriyor?"* Cevap hayır — ve soruyu takip etmek metriğin fiilen anlamını yitirdiğini gösterdi.
    - **Bayrağın gerçek tanımı:** `GameState.multiSession` TEK bir yerde `true` oluyor, `loadGameState()` içinde (`src/utils/gameStorage.ts`) — yani uygulama/sekme GERÇEKTEN kapanıp oyun localStorage'dan sürdürüldüğünde. Setup'a çıkıp dönmek saymaz: `handleLogoClick` state'i BELLEKTEN `savedGame`'e yazıyor ve `RESUME_SAVED` onu olduğu gibi uyguluyor, `loadGameState()` hiç çalışmıyor.
    - **Girişli kullanıcıda metrik 31 Temmuz'dan (bulut kayıtları) beri ÖLÜ:** o tarihten sonra girişli kullanıcı için `clearGameState()` her state değişiminde koşuyor, localStorage hiç kullanılmıyor, `loadGameState()` hep `null` dönüyor ve `handleResumeCloudSave` bayrağı BİLEREK işaretlemiyor (bkz. "Devam eden oyunun kalıcılığı"). **Canlıda ölçüldü:** son "girişli + çok oturumlu" kayıt 2 Ağustos; 9-16 Ağustos arası 53 oyunda hiçbir türden çok-oturumlu YOK. 22-29 Temmuz'daki 25 kayıt gerçek — o dönemde girişli kullanıcılar da localStorage kullanıyordu.
    - **Üstüne, `admin_game_activity_series` TÜM Canlı oyunları koşulsuz "çok oturumlu" tarafına yazıyor** (`games_finished_multi_session = l.cnt_done_multi + o.cnt_done`, bir alttaki maddede belgeli). İki etki birleşince Oyun Sayısı grafiğindeki iki seri, hemen üstteki **Toplam/Canlı/Yapay Zeka** filtresinin yaptığı ayrımı yanlış bir etiketle tekrarlar hâle gelmişti (ölçüldü: 9 Ağustos'tan sonra "çok oturumlu"nun tamamı = 16 Canlı oyun).
    - **Karar — sayı grafiğinden kaldır, SÜRE grafiğinde tut:** süre tarafında ayrım gerçek iş yapıyor; Canlı oyunlar 48 saatlik sıra penceresi yüzünden günlere yayılıyor ve tek bir ortalamaya katılırlarsa "bir oyun ne kadar sürer" sayısı anlamsızlaşıyor. Yalan söyleyen ETİKETTİ: `Aynı Oturum`→**`Tek Oturumda`**, `Çok Oturumlu`→**`Günlere Yayılan`**. Grafiğin altına projenin kendi kuralıyla (tanım ekranın KENDİSİNDE yazar — aktif oyuncu grafiğindeki aynı refleks) tek satırlık bir açıklama eklendi; **ertesi gün (17 Ağustos) o metin `?` popup'ına taşındı** (bkz. "Grafik altındaki açıklama paragrafları `?` popup'ına taşındı") — kural değişmedi, yalnızca nerede durduğu değişti.
    - **Reddedilen alternatif:** bulut devamını da `multiSession` işaretlemek (metriğin niyetini kurtarırdı). Elendi çünkü asıl soruyu ("insanlar yarım oyuna dönüyor mu?") 14 Ağustos'ta eklenen retention kohortları + aktif oyuncu serisi zaten daha temiz cevaplıyor; ayrıca `handleResumeCloudSave` hem "az önce çıkıp döndüm" hem "başka cihazdan açtım" durumunda çalıştığından ayırmak "bu satır bu uygulama oturumunda mı oluşturuldu" gibi bir ek mekanizma isterdi (iki istemcide birden). **"Geriye dönük doldurulamaz, o hâlde şimdi düzelt" argümanı burada `games.platform`taki kadar güçlü DEĞİL** — orada yerine geçecek hiçbir sinyal yoktu, burada var.
    - **Sunucu tarafı BİLİNÇLİ olarak değişmedi:** `admin_game_activity_series` üç sütunu (`games_finished_same_session`/`_multi_session` + iki ortalama) döndürmeye devam ediyor ve `game_finishes.multi_session` yazılmaya devam ediyor — istemci sayı grafiğinde ikisini okumayı bıraktı, o kadar. Geri alması tek satır; ileride gerçek bir "oturum" tanımı kurulursa veri kaybı olmadan geri açılabilir.

#### Oyun süresi — medyan + p90

  - **Ortalama süre → MEDYAN + p90 (16 Ağustos 2026, `admin_game_duration_median` + `admin_game_duration_median_fix_ambiguous_bucket` migration'ları):** Yukarıdaki denetimin ikinci bulgusu — grafiğin kendisi doğru veriyi çiziyordu ama YANLIŞ İSTATİSTİKLE. Dağılım aşırı çarpık: "tek oturumda" biten 200 yerel oyunda **ortalama 246,6 dk iken medyan 18,1 dk** (13 kat fark); 49 oyun 1 saatten, **7 oyun 1 GÜNDEN** uzun (açık unutulmuş ya da Setup'a çıkılıp günler sonra dönülmüş oyunlar). Yani panel "ortalama oyun süresi ≈ 4 saat" diyordu, tipik oyun 18 dakikaydı — sayı yanlış değil, TEMSİL ETMİYORDU. Üç `avg_duration_*` sütunu `med_duration_*`ile değiştirildi, üstüne `p90_duration_seconds` eklendi (medyanın gizlediği kuyruk; grafikte gri, varsayılan KAPALI legend — açılınca "uzun oyunlar ne kadar uzun" sorusunu yanıtlıyor).
    - **Medyan iki kaynaktan BİRLEŞTİRİLEMEZ, ortalama birleştirilebiliyordu.** Eski hesap yerel (`game_finishes`) ve Canlı (`games`+`online_game_states`) tarafını ayrı ayrı `sum`/`count` ile toplayıp bölüyordu — `percentile_cont` böyle çalışmaz. RPC artık iki kaynağın HAM sürelerini tek bir `durations` CTE'sinde `union all` ile toplayıp yüzdelikleri orada hesaplıyor. Aynı/çok oturumlu kırılımı `filter (where ...)` ile — **`FILTER` sıralı-küme agregalarıyla (`within group`) çalışıyor**, canlıda ölçülerek doğrulandı.
    - **BULUNAN HATA — migration temiz uygulandı, İLK ÇAĞRIDA patladı (`42702`):** yeni `dur_agg` CTE'si çıplak `bucket` seçip `group by bucket` yapıyordu; `bucket` aynı zamanda fonksiyonun bir OUT parametresi olduğundan Postgres `column reference "bucket" is ambiguous` verdi. Mevcut CTE'ler bu tuzağa hiç düşmemişti çünkü onlar bir İFADEYİ adlandırıyor (`date_trunc(...) as bucket`) ve konumsal `group by 1` kullanıyor — kolona ÇIPLAK referans vermiyorlar. Üçüncü bir migration her şeyi `dd.bucket`/`dd.dur`/`dd.is_multi` diye niteledi. **Bu, bu projede geçerli SQL'in temiz uygulanıp ilk çağrıda düştüğü İKİNCİ vaka** (öncesi: `admin_game_activity_include_online_fix_numeric_cast`) — ders aynı: bir migration'ı uyguladıktan sonra "uygulandı" yetmez, **fonksiyonu GERÇEKTEN çağır**.
    - **Doğrulama:** canlıda gerçek admin JWT'siyle (`set local role authenticated`) koşuldu — yıllık/yerel kova **18,1 / 841,9 dakika** döndü, yani migration'dan ÖNCE bağımsız olarak yapılan doğrudan ölçümle BİREBİR aynı; admin olmayan çağrı `Yetkisiz erişim.` ile reddedildi; grant'ler diğer admin RPC'leriyle aynı (`authenticated`+`service_role`, `anon` YOK) ve her ad tek bir overload taşıyor.

#### "YZ Dengesi" paneli
  - **Sabit 3 × 3 ızgara (7 Ekim 2026, kullanıcı isteği: *"İlk satır 2 kişilik kolay, normal, zor; ikinci satır 4 kişilik kolay, normal, zor. 3. satır ikincilikler olsun"*):** sütun = YZ seviyesi (Kolay · Normal · Zor), satırlar 2 kişilik birincilik · 4 kişilik birincilik · 4 kişilik İKİNCİLİK (`aiBalanceRows`). Üç seviye HER ZAMAN çizilir; o seviyede oyun yoksa kutu `—` (eskiden kutu sayısı veriye bağlıydı, Kolay/Zor gelince ızgara kayıyordu). 2 kişilik ikincilik bilerek yok (= kayıp oranı). RPC değişmedi.

  - **"YZ Dengesi" paneli (16 Ağustos 2026, `admin_ai_balance` migration'ı)** — aynı denetimin üçüncü bulgusu: veri `games`te BAŞTAN BERİ vardı ve hiçbir yerde gösterilmiyordu, oysa bu, YZ'ye (`src/utils/ai.ts` ve onun Dart kopyası) dokunan her değişikliğin regresyonunu yakalayan tek sayı. `admin_ai_balance()` yerel (`online_game_id is null`) oyunlarda İNSANIN sonuç dağılımını oyuncu sayısı bazında döner (`games`/`wins`/`ties`/`losses`/`second_places`); Büyüme > Oyun'un tepesindeki angajman kutularının altında kutu olarak gösteriliyor.
    - **Teslim satırları HARİÇ** (`not surrendered`) — onlar bir beceri sonucu değil, 7 günlük terk-edilme cezasının kaydı (bkz. "Terk edilen oyunun otomatik temizliği"); dahil edilselerdi YZ olduğundan güçlü görünürdü.
    - **Rastgele referansı EKRANDA yazıyor, dokümanda değil:** kutunun altında "rastgele %50" / "rastgele %25". Onsuz 4 kişilikteki **%31** alarm verici görünürken aslında rastgelenin (%25) ÜSTÜNDE. Ölçüm anındaki değerler: 2 kişilik **%57** (95/167), 4 kişilik **%31** (29/93) — insan iki modda da rastgelenin biraz üstünde, yani denge makul.
    - **Dönüş kolonu `players`, `player_count` DEĞİL** — plpgsql'de OUT parametresiyle aynı adı taşıyan bir kolona referans vermek yukarıdaki `42702`yi üretir; bu fonksiyon o tuzağa baştan düşmeyecek şekilde adlandırıldı.
    - Panel üstteki periyot/granülerlik kontrollerine BİLEREK bağlı değil (retention/aktivasyon paneliyle aynı gerekçe): tüm zamanların dağılımı, "son N gün" penceresiyle anlam değiştirmez ve bugünkü hacimde günlük kırılım zaten gürültü olurdu. Panel ilk yüklenirken bir kez çekiliyor.
    - **17 Ağustos 2026 — 4 kişiliğe "İkincilik" kutusu eklendi (kullanıcı isteği, `admin_ai_balance_second_places` migration'ı).** Panel o güne kadar yalnızca birinciliği ölçüyordu, oysa 4 kişilikte k-lig İKİNCİLİĞE de puan veriyor (`player_stats`: `rank=2 AND player_count<>2 THEN 1`) — yani "insan puan alıyor mu" sorusunun yarısı ölçülmüyordu. Kutu sayısı 2'den 3'e çıktı.
      - **Tanım `player_stats.second_places` ile BİREBİR aynı ifade** (`count(*) filter (where rank = 2)`) — aynı metriğin iki yerde sessizce ayrışması bu projenin en sık tekrarlayan hata sınıfı (bkz. `CountBadge` rozet zinciri, `player_stats_overall_second_places`); biri değişirse öteki de değişmeli.
      - **2 kişilikte kutu BİLEREK YOK.** Alan RPC'de dolu ama orada `rank=2` kaybetmenin kendisi ve k-lig puanı getirmiyor; canlıda ölçüldü: 2 kişilikte `second_places` (75) tam olarak `losses`a (75) eşit, yani kutu kayıp oranını ikinci kez yazardı.
      - **Rastgele referansı iki kutuda da `100 / oyuncu sayısı`** — rastgele bir sonuçta 1. olmak da 2. olmak da aynı olasılıkta (4 kişilikte %25). **Asıl denge sayısı ikisinin TOPLAMI** (insan "puan alan" ilk ikiye giriyor mu; rastgele %50) ve bu, kutuya değil `?` popup'ına yazıldı — dördüncü bir kutu paneli şişirirdi. Ölçüm anındaki değer: 4 kişilikte 30+17=47/93 = **%50,5**, yani insan birincilikte rastgelenin ÜSTÜNDE (%31 vs %25) ama ikincilikte ALTINDA (%18 vs %25) ve net sonuç neredeyse tam rastgele — daha güçlü bir oyuncunun daha çok kazanıp daha az ikinci olması tutarlı bir tablo.
      - **Etiketler `Kazanma` → `Birincilik` oldu** (iki mevcut kutuda da), yeni `İkincilik` kutusuyla aynı eksende okunsun ve `ScoreCard`'ın kendi sözlüğüyle (Birincilik/İkincilik) örtüşsün diye. Anlam değişmedi.
      - **Sütun sayısı inline `style` ile veriliyor** (`repeat(min(n,3), minmax(0,1fr))`), Tailwind sınıfıyla değil: çalışma anında kurulan bir `grid-cols-${n}` SESSİZCE uygulanmaz (Tailwind yalnızca kaynakta geçen sınıfları üretir — bkz. `CountBadge`'in ölçüm tuzağı). Böylece kutu sayısı 1/2/3 olduğunda ızgara kendiliğinden uyuyor.
      - **Ölçüldü** (derlenmiş CSS + Chromium): 390px'te üç kutu 100px, yükseklikleri eşit (grid stretch), etiket/detay taşması 0, sayfada yatay taşma yok; 834px'te 194px ve etiketler tek satır.

#### Kaynak kombosu ve filtre denetimi

  - **Toplam/Canlı/Yapay Zeka kaynak kombosu + biten Canlı oyunların grafiklere dahil edilmesi (31 Temmuz 2026, `admin_game_activity_include_online` migration'ı):** Kullanıcı biten Canlı (online) oyunların Büyüme > Oyun grafiklerinde hiç görünmediğini fark etti. Kök sebep: `game_finishes` yalnızca YEREL (Yapay Zeka'ya karşı, aynı cihaz) oyunlar bitince `logGameFinish()` ile yazılıyordu (`App.tsx`, yalnızca yerel `useReducer`/`state.isGameOver` efektlerine bağlı) — Canlı oyunlar tamamen sunucu tarafında `_finish_online_game_records()` üzerinden `games`'e yazılıyor, `game_finishes`'e hiç dokunmuyordu. **Sanal Lig puanları bundan etkilenmiyordu** — `player_stats`/`player_stats_overall` view'ları zaten `games` tablosunu okuduğundan, `_finish_online_game_records`'ın yazdığı satırlar (her insan koltuk için ayrı, `result`/`rank`/`surrendered` dolu) otomatik doğru sayılıyordu; production'da gerçek bir kullanıcının online-oyun katkısı (`games` üzerinden elle hesaplanan puan) `player_stats_overall.total_score`'a dahil olduğu sorgu ile doğrulandı. Düzeltme yalnızca admin telemetri tarafındaydı: `admin_game_activity_series`'e yeni bir `p_source` (`'total'|'local'|'online'`) parametresi eklendi — `'local'` dalı eskisi gibi `game_finishes`'i okuyor, yeni `'online'` dalı `games`+`online_game_states`'i `online_game_id` bazında gruplayıp (Canlı'da `games`'e koltuk başına bir satır yazıldığından, tek oyunu bir kez saymak için önce oyun bazında `bool_or(surrendered)`/süre hesaplanıyor) katıyor; `'total'` ikisinin toplamı. Online oyunların "Aynı Oturum"/"Çok Oturumlu" ayrımı yok — hepsi "Çok Oturumlu" tarafına yazılıyor (toplam = aynı+çok oturumlu değişmezliği korunuyor); "Terk" kavramı da yok (misafir yok, süresi dolan sıra otomatik teslime dönüşüyor — bkz. Faz 3.6), `games_abandoned` yalnızca yerelden geliyor. Süre `online_game_states.started_at` (oyun gerçekten aktif olduğu an) ile `games.created_at` (bitiş anı) farkından hesaplanıyor. Admin panelinde (`AdminDashboard.tsx`) Büyüme > Oyun'un filtre satırının EN BAŞINA yeni bir **Toplam/Canlı/Yapay Zeka** kombosu (`gameSource` state) eklendi; Canlı seçilince hemen yanındaki Toplam/Kayıtlı/Misafir kombosu tek seçeneğe (**Kayıtlı**) düşüp devre dışı kalıyor ve `gameScope` otomatik `'registered'`e sabitleniyor (`selectGameSource`) — Canlı oyunda misafir kavramı yok. **16 Ağustos 2026 — kilit TEK YÖNLÜYDÜ, simetriği eklendi (kullanıcı fark etti):** Misafir seçiliyken kaynak kombosu hâlâ "Canlı"yı gösteriyor, seçilince de `gameScope` SESSİZCE `'registered'`e atlıyordu — yani kullanıcının az önce kurduğu filtre habersizce değişiyordu. Artık `gameScope==='guest'` iken kaynak kombosu tek seçeneğe (**Yapay Zeka**) düşüp devre dışı kalıyor (`selectGameScope`); misafir bir Canlı oyun olamayacağından o kombinasyon zaten her zaman 0 satır dönüyordu. İkisi aynı anda kilitlenemez: biri seçildiğinde öteki zaten geçerli tek değere çekiliyor. Diğer tüm kombolar (2/4 kişilik, granülerlik, periyot) ve alttaki iki grafik (Oyun Sayısı, Oyun Süresi (Medyan)) zaten aynı `gameActivity` state'ini paylaştığından yeni kombo otomatik olarak hepsiyle interaktif çalışıyor, ayrı bir bağlama gerekmedi. **Uygulama sırasında bir hata yakalandı:** ilk migration denemesinde `sum(integer)/count(bigint)` bigint/bigint tamsayı bölmesine düşüp fonksiyonun bildirdiği `numeric` dönüş tipiyle uyuşmadığından production'da anında hata verdi (`structure of query does not match function result type`) — üç ortalama-süre ifadesinin payına `::numeric` cast'i eklenen ikinci bir migration'la (`admin_game_activity_include_online_fix_numeric_cast`) düzeltildi; iki migration da (ilk hatalı + düzeltme) gerçek uygulanan versiyon numaralarıyla ayrı dosyalar olarak repoda tutuluyor (bkz. "Migration'lar" bölümündeki dosya adı/versiyon eşleştirme kuralı). Production'da `total`/`local`/`online` üç kaynağın da toplamlarının doğru eklendiği (`total = local + online`, kova kova) doğrulandı.
  - **Aynı gün ikinci değişiklik — "0 gösteriyor" şüphesi üzerine tam denetim + filtre kombolarının kompaktlaştırılması:** Kullanıcı Canlı+4 Kişilik filtresinde 30 Temmuz için "0 Bitirilen" görünce ("dün bir çok Canlı 2 ve 4 kişilik oyun bitirdim, veri yanlış") tüm oynanmış oyunları (kayıtlı+misafir, yerel+Canlı) baştan denetleyip admin'e kıyaslamam istendi. Gerçek hesabıyla (`Ironman`, admin) `online_games`/`online_game_states` production'da tek tek incelendi: 30 Temmuz'da başlattığı İKİ 4 kişilik Canlı oyun da (`e7e97fcd-...`, `990cf25d-...`) hâlâ `status='active'` — bag/rack'ler tam boşalmadığından oyun kuralına göre GERÇEKTEN bitmemiş, yalnızca "oynanmış" ("son turdayım" hissi ile "sunucuya göre bitti" farklı şeyler). Kullanıcının tek gerçekten bitmiş 4 kişilik Canlı oyunu 28-29 Temmuz'dan (eski test oyunu) — grafikteki "0" DOĞRUYDU, bir veri hatası değildi. 2 kişilik tarafında ise 30 Temmuz'da gerçekten 2 oyun bitirmişti (`37e47591-...` 16:49, `2316b655-...` 16:52 İstanbul) ve bunlar "Canlı+Kayıtlı+2 Kişilik" filtresinde doğru gözüküyordu — kullanıcı büyük ihtimalle 4 kişilik sekmesindeyken bunu görüp genellemişti.
    Bu denetim sırasında ayrı, gerçek ama küçük bir tarihsel boşluk da bulundu: `games` (yerel, kayıtlı, `online_game_id is null`) ile `game_finishes`'i (aynı kullanıcı, ±15 dk eşleşme) 19 Temmuz'dan bugüne kova kova karşılaştırınca, **yalnızca 19-26 Temmuz arasında** toplam ~10 satırlık bir fark bulundu (`game_finishes` tablosu `admin_growth_user_game_split` migration'ıyla tam 19 Temmuz'da oluşturulmuştu — o günün bir kısmı özellik canlıya alınmadan önceydi; `ended_by_surrender` kolonu da 22 Temmuz'da `admin_game_istanbul_tz_and_surrender_split` ile geldiğinden, o migration'dan (19:04 UTC) ÖNCE teslim olup biten 4 oyun `completed=true/ended_by_surrender=false` ile yanlış "Bitirilen"e düşmüş, "Teslim"e değil). **27 Temmuz'dan bugüne (31 Temmuz) her gün tam eşleşme — sıfır fark** — yani bu, sürüp giden bir hata değil, `game_finishes` özelliğinin ilk hafta rollout'undan kalma, kendiliğinden kapanmış bir iz. `games`'in aksine `game_finishes`'e giden `logGameFinish()` çağrısının (`App.tsx`) `saveGameDurable`'daki (`gameSync.ts`) gibi bir offline/yeniden-deneme kuyruğu yok — ama son 5 gündür sıfır kayıp gözlendiğinden şu an için ek bir dayanıklılık katmanı eklenmedi (gerekirse aynı `pending-games` deseni tekrarlanabilir). Bu ~10 eski satır geriye dönük DOLDURULMADI — `games` tablosu `duration_seconds` tutmadığından (yalnızca `game_finishes`'te var) gerçek süreyi kurtarmanın yolu yok, uydurma bir değer yazmak veri bütünlüğünü bozardı; kullanıcıya bu sınır açıkça belirtildi.
    Ayrı bir şikayet: "filtreler kocaman oldu" — kök sebep BENİM eklediğim kombo değil, AYNI GÜN daha önce başka bir oturumda gelen global iOS zoom-önleme kuralıydı (`input,textarea,select{font-size:16px!important}`, `src/index.css` — bkz. "Form Input'ları — iOS Safari Zoom Bug'ı" bölümü, aşağıda) — bu kural TÜM admin select'lerini (benimkiler dahil, ama benden önce de) büyütüyordu, kullanıcı bunu ilk kez Canlı kombosu eklenip satır 2 satıra taştığında fark etti. **Üç adımda çözüldü, ilk ikisi gerçek bir iPad'de (private sekmede, önbellek dışlanarak) test edilip yetersiz bulundu:**
    1. `appearance-none` + küçük özel ok ikonu + `padding-right` (native iOS select kromunu kaldırıp metni 16px'te tutmayı hedefledi) — gerçek cihazda kutu boyutu görünür şekilde küçülmedi, iOS Safari `<select>`'in iç yükseklik/dolgusuna appearance:none'a rağmen kısmen kendi native mantığıyla karar vermeye devam ediyordu (bilinen bir WebKit tuhaflığı).
    2. `box-sizing:border-box` + `height:28px!important` + dikey dolguyu sıfırlama — kutunun DIŞ boyutu bu sefer gerçekten küçüldü (gerçek cihazda doğrulandı), ama kullanıcı bu sefer "yazılar çok büyük, Kullanıcı/Oyun butonlarındaki boyda olmalı" dedi — asıl sorun kutu boyutu değil, METNİN KENDİSİYDİ: `tabBtn`'in (Kullanıcı/Oyun sekme butonları) `text-[11px]`'i gerçekten 11px render ediyordu çünkü `<button>` zoom-önleme kuralının kapsamı DIŞINDA — ama select'in `text-[11px]`'i her zaman 16px!important tarafından eziliyordu (aynı proje içinde defalarca doğrulanmış "class specificity input/select/textarea element selector'ına karşı hiçbir zaman kazanamaz" dersiyle birebir aynı mekanizma). Yani gerçek `<select>`'in METNİ 16px'in altına ASLA çekilemez (zoom bug'ı geri gelir) — kutu boyutunu ne kadar küçültürsen küçült, punto farkı `tabBtn`'e göre hep göze batacaktı.
    3. **Asıl çözüm — görsel/erişilebilir ayrımı:** Yeni bir `AdminSelect` bileşeni (`AdminDashboard.tsx`, module-level) gerçek `<select>`'i `opacity-0` ile TAMAMEN görünmez ama hâlâ odaklanabilir/tıklanabilir/native-picker-tetikleyebilir bırakıyor (bu yüzden hesaplanan font-size'ı hâlâ 16px — zoom bug'ı hâlâ engelleniyor, opacity görünürlüğü etkiler font-size hesaplamasını etkilemez) — üstüne `aria-hidden` bağımsız, tamamen ayrı bir `<div>` `tabBtn` ile BİREBİR AYNI görsel stili (`text-[11px] font-bold uppercase tracking-[1px]`, artı küçük bir SVG ok ikonu) taşıyıp seçili option'ın etiketini gösteriyor. Yedi çağrı yeri de (`selectCls`'i kullanan TÜM select'ler — Kullanıcı sekmesindeki 2 + Oyun sekmesindeki 5) buna geçirildi; artık hem doğru boyutta hem hem `tabBtn` ile birebir aynı punto/kalınlıkta görünüyorlar. `selectCls`/`.admin-select` (önceki iki denemenin kalıntıları) tamamen kaldırıldı — artık kullanılmıyorlar.
    **Ders:** iOS zoom-önleme kuralı (`font-size:16px!important` on input/textarea/select) sadece o ÜÇ element türünü hedefliyor — `<button>`/`<div>` gibi diğer form-benzeri elementler bu kısıtlamaya hiç tabi değil. Bir `<select>`'i küçük punto ile göstermek gerektiğinde CSS'le küçültmeye çalışmak (appearance/padding/height) asla işe yaramaz çünkü METİN her zaman ≥16px kalmak zorunda — gerçek çözüm select'i görünmez bırakıp AYRI bir küçük-punto `<button>`/`<div>` ile görsel olarak temsil etmek (native davranış/erişilebilirlik gerçek select'te kalır).

#### Beğeni/paylaşma ve arkadaşlık istatistikleri

  - **Beğeni/Paylaşma istatistikleri** (25 Temmuz 2026, `game_engagement_admin_stats` migration'ı) — bu tarihe kadar admin panelinde beğeni (`game_likes`) ve paylaşma (`games.shared`) için hiçbir toplu istatistik yoktu, yalnızca oyuncunun kendi kartında oyun başına sayı görünüyordu. İki parça eklendi: (1) `admin_engagement_totals()` — tüm zamanların toplam beğeni sayısı ve toplam paylaşılan oyun sayısı (`shared=true`, tarihten bağımsız), Büyüme > Oyun sekmesinin tepesinde iki sabit kutu (`ScoreCard`'daki `btn-raised-neutral` istatistik hücreleriyle aynı görsel dil) olarak gösterilir — sekme her açıldığında değil, panel ilk yüklenirken bir kez çekilir. (2) `admin_engagement_activity_series(p_periods, p_granularity)` — diğer `admin_*_activity_series` fonksiyonlarıyla aynı İstanbul saat dilimi kova mantığıyla günlük/haftalık/aylık/yıllık beğeni ve paylaşma SAYISI, "Oyun Sayısı"/"Oyun Süresi (Medyan)" grafikleriyle aynı periyot/granülerlik kontrollerini paylaşan üçüncü bir `GrowthChart` olarak render edilir (kendi scope/oyuncu sayısı filtresi yok — RPC yalnızca `p_periods`/`p_granularity` alıyor). Paylaşma sayısı `games.shared_at` (yeni kolon) üzerinden hesaplanır — `shared` eskiden yalnızca bir bayraktı, NE ZAMAN paylaşıldığı hiç tutulmuyordu; `set_game_shared` artık ilk paylaşımda `shared_at`'i de dolduruyor (`coalesce` ile idempotent — sonraki paylaşımlarda üzerine yazmıyor). Bu migration'dan ÖNCE paylaşılmış oyunlarda `shared_at` null kalır (geriye dönük doldurulamaz) — bu eskiler zaman serisinde hiçbir kovaya düşmez ama `admin_engagement_totals`'taki toplam paylaşılan oyun sayısına (tarihten bağımsız `shared=true` sayımı olduğundan) yine dahildir.
  - **Arkadaşlık istatistikleri** (27 Temmuz 2026, `admin_friend_stats` migration'ı) — Arkadaşlık Sistemi (bkz. aşağıdaki bölüm) eklendiğinden beri admin panelinde bu konuda hiçbir toplu istatistik yoktu; `profiles.invited_by` o migration'da zaten "ileride kullanılabilir" notuyla eklenmişti, ilk kez burada gerçek bir metriğe bağlanıyor. Büyüme > Kullanıcı'nın en altına, Ana Ekrana Ekleme dökümünden sonra eklendi: (1) `admin_friend_activity_series(p_periods, p_granularity)` — diğer `admin_*_activity_series` fonksiyonlarıyla aynı İstanbul saat dilimi kova mantığıyla, Kullanıcı sekmesinin granülerlik/periyot kontrollerini paylaşan bir `GrowthChart` — gönderilen istek sayısı (`friend_requests.created_at`) ve o kovada kurulan (accepted olan, `responded_at`) arkadaşlık sayısı. (2) `admin_friend_totals()` — tüm zamanların toplam arkadaşlık (`status='accepted'`), bekleyen istek (`status='pending'`), oluşturulan davet linki (`friend_invite_links` satır sayısı) ve davetle katılan üye sayısı (`profiles.invited_by is not null`) — panel ilk yüklenirken bir kez çekilip dört sabit kutuda gösterilir.

#### Grafik açıklamaları — `?` popup'ı

  - **Grafik altındaki açıklama paragrafları `?` popup'ına taşındı (17 Ağustos 2026, kullanıcı isteği: *"bazı grafiklerin altına yazılan açıklamalar hikaye gibi olmuş… tüm CSV'lerin yanına ? koyup tıklanınca popupda ne olduklarını verelim"*):** Beş uzun paragraf (Aktif Oyuncu, Aktivasyon, Retention, Kaynak Hunisi, Oyun Süresi) + YZ Dengesi'ninki paneli "hikaye" gibi gösteriyordu. **Tanımın ekranın KENDİSİNDE yaşaması kararı DEĞİŞMEDİ** (dokümanda kalsa ilk yanlış yorum kaçınılmazdı — retention/aktif oyuncu/huni panellerinde bu gerekçe yazılıydı); değişen yalnızca nerede durduğu: metinler `AdminDashboard.tsx`'teki tek bir `HINTS` kayıt defterine taşındı, ekranda 13px'lik bir `?` rozeti duruyor, dokununca tek bir popup açılıyor.
    - **Kapsam — `?` yalnızca açıklaması olan yerlerde DEĞİL, HER CSV'nin yanında** (kullanıcı isteği: "tüm CSV'lerin"): tanımı olmayan altı yere (Yeni Üye/Ziyaret, Cihaz, Arkadaşlık, Oyun Sayısı, Beğeni/Paylaşma, Üyeler, Geri Bildirim) de yazıldı — panel tek tip olsun diye. **CSV'si OLMAYAN iki panelde (Aktivasyon, YZ Dengesi) `?` bölüm başlığının yanında:** yalnızca CSV'lere bakılsaydı o ikisinin açıklaması hiçbir yere düşmeden KAYBOLURDU.
    - **Aktivasyonun paragrafı bir AÇIKLAMA değil kısmen VERİYDİ** (üçlü dağılım: aynı gün / 1-3 gün / sonra) — tamamını popup'a gömmek canlı veriyi bir tıklamanın arkasına saklardı. Tanım `?`e taşındı, sayılar tek satırlık bir veri notu olarak ekranda kaldı (`captionCls` artık YALNIZCA bunun için var).
    - **`?` veri boşken de çizilir** (grafiklerde ve üç tabloda da) — "bu grafik neyi sayıyor?" sorusu tam da hiç veri yokken sorulur; CSV ise indirilecek satır olmadığından gizleniyor. Bunun için `GuestBreakdownTable`/`RetentionCohortTable`/`SourceFunnelTable`'ın erken dönüşleri de rozeti taşıyacak şekilde yeniden düzenlendi.
    - **Görsel dil icat EDİLMEDİ:** rozet `ScoreCard`/`PlayerScoreCard`'daki k-lig "?" rozetinden alındı (yuvarlak, `border-muted`); boyut oradaki 14px yerine 13px, çünkü kardeşi olan "CSV İndir" 9px'lik bir satır. **Daire İÇ `span`'de** — dolgu doğrudan butona verilseydi `rounded-full` 15×23'lük bir ELİPS üretirdi (ilk sürümde tam bu yapıldı, ölçümde yakalandı). `p-1 -m-1` dokunma alanını 13→21px yaparken layout ayak izini değiştirmiyor (`SourceFunnelTable`'ın "% / Sayı" düğmesindeki aynı desen).
    - **Ölçüldü** (derlenmiş CSS + Chromium, 390/834px): rozet tam daire (13×13), dokunma hedefi 21×21, kontrol satırının yüksekliği DEĞİŞMEDİ (15px), yatay taşma yok. Popup en uzun metinle (Kaynak Hunisi) iPhone'da 668px — `max-h-[80vh]` (675px) sınırına DAYANMIYOR, yani kaydırma bir güvenlik ağı; daha kısa ekranlarda devreye giriyor.

#### Kaynak Hunisi

  - **Kaynak Hunisi — MİSAFİR hunisi: kaynak → gelen → üye → başlayan → biten (16 Ağustos 2026, `source_funnel` migration'ı; sütun adları/ölçüleri 22 Ağustos 2026'da değişti, bkz. aşağıdaki "Biten" maddesi)** — kullanıcı isteği: *"Admin ziyaretçi kaynağı tablosunu funnel şeklinde yapabilir miyiz? … kaynak > kişi > üye > oyun … yukarıdaki zaman filtrelerine göre çalışabilir."* Zaman filtresi kısmı ZATEN öyleydi (tablo baştan beri Kullanıcı grafiğinin granülerlik+periyodunu `GRANULARITY_TO_DAYS` ile gün sayısına çevirip kullanıyor); asıl iş son iki adımdı.
    - **Funnel'ın son iki adımı HESAPLANAMIYORDU ve bu şemanın bilinçli bir kararıydı:** `guest_visits` tamamen anonim ve bir ziyaretçiyi sonradan açtığı hesaba bağlayacak hiçbir alan YOK — olsaydı `PrivacyModal`'daki "hiçbir kişisel veri içermez" taahhüdünü bozardı (bkz. "Kayıtlar" bölümündeki aynı gerekçeyle reddedilen "ilk siteye geliş" olayı). Ölçüldü: 266 benzersiz ziyaretçi, 23 üye, aralarında SIFIR bağ.
    - **Çözüm ziyaret satırlarını hesaba BAĞLAMAK DEĞİL:** kayıt anında profilin KENDİSİNE ilk-temas kaynağı damgalanıyor (`profiles.signup_utm_source`) — gender/birth_date/marketing_consent ile birebir aynı yol (`sharedxp_pending_profile` → `handle_new_user`), yani e-posta doğrulaması AÇIKKEN de çalışıyor. Funnel iki AYRI dimension'ı yan yana koyuyor, `guest_visits` ile `profiles` arasında JOIN YOK. Bu yüzden **dönüşüm oranı sütunu bilerek YOK** — "Kişi" ile "Üye" farklı ölçümler, oranları yanıltıcı olurdu.
    - **`null` ≠ `'direkt'` (bilinçli):** web artık `?ref=` hiç yoksa bile AÇIKÇA `'direkt'` damgalıyor, dolayısıyla null yalnızca "bu istemci damgalamadı" demek — bu özellikten önceki üyeler ve **bugün Flutter portundan gelen kayıtlar**. Böylece uygulama kayıtları "Direkt" satırını sessizce şişirmiyor, "Bilinmiyor"da toplanıyor. Portun kendi damgasını göndermesi (mağaza/deep-link attribution) bilinçli olarak sonraya bırakıldı.
    - **Geriye dönük ŞEMADAN doldurulamaz** (`games.platform` ile birebir aynı gerekçe) — kolon tam bu yüzden pazarlama linkleri yayınlanmadan ÖNCE eklendi. **Ama aynı gün 23 üyenin hepsi `arkadas` olarak dolduruldu** (`backfill_signup_source_arkadas`), çünkü o bilgi şemada olmasa da BİLİNİYORDU: kullanıcı kazanımını bizzat hesap sahibi yapmış, o tarihe kadar hiç reklam/tanıtım yayınlanmamış ve organik aramadan üye gelmemiş (kendi ifadesi: *"Bütün üyeler benim sayemde geldi… özetle hepsi arkadaş"*). Kapsam `created_at < now()` ile bugüne KİLİTLİ — ileride mobil uygulamadan gelecek damgasız kayıtlar "arkadaş" DEĞİL ve bu migration'ın körlemesine tekrarı onları süpürmesin diye. Geri alınabilir (23 satırın da önceki değeri null'dı). **"Bilinmiyor" satırı böylece bugün tamamen boşaldı**; bir daha ancak damgalamayan bir istemciden (bugün: port) kayıt gelirse dolar.
    - **Bir gün önceki `invited_by` itirazı bu kararla çelişmiyor:** o turda 5 davet kaydından 2'sinde (Minka, Esiner) davet kabulünün üyelikten **96-98 saat** sonra olduğu ölçülmüştü — yani onlar zaten üyeyken bir arkadaşının linkine tıklamıştı ve `invited_by` sonradan dolmuştu. O itiraz "hangi MEKANİZMA getirdi" sorusuna aitti; backfill ise KANALI yazıyor ve ikisi de arkadaş kanalı. Ölçüm hâlâ geçerli, kararı değiştiren şey kullanıcının getirdiği yeni bilgi.
    - **Hesap sahibi `arkadas` DEĞİL `direkt` (aynı gün, `founder_signup_source_direkt`):** backfill 23 üyenin hepsini `arkadas` yapınca kullanıcı *"22 arkadaş 23 üye olmaz, 1 üyeyi direkte al"* dedi. Doğru olmayan tek satır zaten hesap sahibininki: projeyi o kurdu, kimse davet etmedi — ölçüldü, `Ironman` sistemin İLK üyesi (28 Haziran 2026, projenin başladığı gün) ve `invited_by` NULL, yani "1 üye" keyfi değil davetle gelmediği KESİN olan tek hesap. Migration satırı id ile değil `is_admin` + `invited_by is null` + en eski üye koşuluyla seçiyor. Sonuç: `direkt` 246 kişi / 1 üye, `arkadas` 22 kişi / 22 üye.
    - **`arkadas` satırının %100'ü bir ÖLÇÜM DEĞİL, tesadüf** (backfill öncesi %104.5'ti): ziyaretçi ucu yalnızca Setup'taki paylaş butonunun ürettiği `?ref=arkadas` linkiyle gelenleri sayıyor, üye ucu ise ağırlıkla `/davet/:token` davet linkinden gelenleri — o path `?ref=` TAŞIMIYOR, dolayısıyla iki uç aynı popülasyonu ölçmüyor ve "arkadaş kanalı kusursuz dönüyor" demek DEĞİL. **Bu asimetri 21 Ağustos 2026'da KAPATILDI** — aşağıdaki maddeye bak; buradaki rakamlar o tarihe kadarki durumu anlatan tarihsel kayıt.
    - **`% / Sayı` düğmesi (aynı gün, kullanıcı isteği: "basınca değerden yüzdeye dönsün, basınca % sayı olsun, dönüşümlü çalışsın"):** tablonun sağ üstünde, "CSV İndir"in yanında; üç sütunu birden çevirir. Düğme İKİ etiketi birden gösterip aktif olanı vurguluyor: tek kelimelik bir düğme ("%") "şu an yüzde mi gösteriyorum, yoksa basınca yüzdeye mi geçerim" belirsizliğini taşırdı. **CSV düğmeden BAĞIMSIZ, her zaman ham sayı** (retention tablosundaki aynı karar: yuvarlama kaybı yok, yüzde yeniden hesaplanabilir). Ölçüldü (derlenmiş CSS + Chromium, 390px): iki modda da yatay taşma YOK; `py-1 -my-1` ile iki düğmenin dokunma yüksekliği 13.5 → 21.5px olurken satırın layout yüksekliği 13.5px'te SABİT kalıyor (negatif margin dolguyu birebir geri alıyor).
    - **"Başlayan" sütunu — huninin KÖR adımı kapandı (21 Ağustos 2026, ROADMAP #9, `game_starts_source_funnel` migration'ı):** İlk Instagram kampanyası ölçüldüğünde huninin son adımı hiçbir şey söylemiyordu — `instagram` etiketiyle **80 kişi / 0 üye / 0 oyun**. Panel DOĞRU çalışıyordu (veri Supabase'ten teyit edildi); sorun ölçülen ŞEYDE: (a) yalnızca **bitmiş** oyun kaydediliyordu — `game_starts` tablosu 20 Temmuz 2026'da "hiçbir yerde ihtiyaç görülmedi" diye kaldırılmıştı, o gün doğruydu, ücretli trafik gelince yanlış oldu; (b) yerel oyunun medyan süresi **18,1 dakika**, yani soğuk bir ziyaretçinin ilk temasta BİTİRMESİNİ beklemek gerçekçi değil; (c) "Oyun" sütunu misafir oyunlarını TANIM GEREĞİ göremiyor (`games` satırı yalnızca girişli kullanıcı için açılıyor). Üçü birleşince "açılış sayfası mı çalışmıyor, oyun mu fazla uzun bir taahhüt?" sorusu AYRILAMIYORDU — ve ikisi tamamen farklı aksiyon gerektiriyor. Yeni `game_starts` tablosu başlatılan her YEREL oyunu misafir dahil sayıyor; sütun sayı modunda **oyun adedini**, yüzde modunda **başlatan benzersiz cihaz / kişi** oranını gösteriyor.
    - **`starters / visitors` bu tablodaki TEK gerçek cihaz-bazlı dönüşüm oranı:** iki uç da AYNI anonim koddan (`anon_id`) sayılıyor. `signups`/`players` ise `profiles.signup_utm_source` üzerinden geliyor, yani ayrı bir dimension — o yüzden aralarında join YOK ve olamaz.
    - **`game_starts`te BİLEREK `user_id` YOK.** `PrivacyModal` bölüm 6, anonim cihaz kodu için "hesabınızla ASLA eşleştirilmez" diyor; `anon_id` ile `user_id`'yi aynı satıra koymak tam olarak o eşleştirmeyi yapardı. Bedeli: bu olay için Kayıtlı/Misafir kırılımı yapılamıyor — ama huninin sorduğu soruya gerekmiyor ve bitmiş taraf için `game_finishes` zaten sağlıyor. **RLS:** yazma `anon` + `authenticated`, **okuma hiç kimseye açık DEĞİL** (select politikası yok; yalnızca security definer admin RPC'si okuyor). Canlıda ölçüldü: anon kendi yazdığı satırı bile göremiyor (0 satır), girişli kullanıcı da göremiyor, admin olmayan RPC çağrısı `Yetkisiz erişim.` alıyor.
    - **`utm_source` sözleşmesi `profiles.signup_utm_source` ile AYNI:** web `?ref=` hiç yoksa bile AÇIKÇA `'direkt'` gönderir, dolayısıyla NULL yalnızca "bu istemci damgalamıyor" demektir (bugün: Flutter portu) ve `'bilinmiyor'` olarak sayılır. Bu ayrım olmadan port satırları `direkt`i sessizce şişirirdi — canlıda negatif eşle doğrulandı (damgasız satır `bilinmiyor`a düştü).
    - **KAPSAM yerel (YZ) oyunlar** — `game_finishes`in birebir aynası. Canlı oyunun başlama anı zaten sunucuda kayıtlı (`online_game_states.started_at`), ayrıca Canlı oyun hesap + arkadaş gerektirdiğinden soğuk reklam trafiğinin girebileceği bir yol değil. **İKİ istemci de yazıyor:** web `App.tsx`'in `startLocalGame` yardımcısı (`START` dispatch eden İKİ yer de oradan geçiyor — Setup'ın "Oyunu Başlat"ı ve oyun sonu "Tekrar Oyna"), portta `GamesRepo.logStart` (aynı iki ekran). **`RESUME_SAVED` bilerek dahil DEĞİL** — devam eden bir oyuna dönmek yeni bir başlangıç değil, aksi halde aynı oyun her oturum dönüşünde tekrar sayılırdı. **Ölçüldü:** 5 sütunlu tablo 348px, 390px'te bile yatay kaydırma YOK.
    - **Yüzdelerin TABANI sütuna göre değişir (aynı gün, kullanıcının ikinci turu, `source_funnel_players` migration'ı):** *"kişi %'ye dönünce toplamın yüzdesini göstersin. Ama üye yüzdesi kişinin % kaçı üye olmuş, oyun yüzdesi de kişinin % kaçı oyun oynamışı göstersin."* İlk sürümde üçü de sütun payıydı ve satır yönünde oran BİLEREK yoktu; kullanıcı bunu tersine çevirdi ve karar doğru — damgalama yerleştikten sonra `üye/kişi` o kaynak için GERÇEK bir dönüşüm oranı (ziyaretçi de üye de aynı `?ref=` etiketini taşıyor). Yeni tabanlar: **Kişi** = sütun payı, **Üye** = `üye/kişi`, **Oyun** = `oynayan kişi/kişi`.
    - **"Oyun" sütununun yüzdesi oyun ADEDİNDEN hesaplanAMAZ** — bir kişi 50 oyun oynayabilir, `oyun/kişi` %100'ü kolayca aşar ve "kaç kişi oynadı" demek olmaz. Bu yüzden RPC'ye dördüncü bir ölçü eklendi: `players` = o damgayı taşıyan, pencerede en az bir oyun bitirmiş BENZERSİZ kullanıcı. Sütun sayı modunda oyun adedini, yüzde modunda `players/kişi` oranını gösterir — taban farkı ekranın kendisinde yazılı (17 Ağustos 2026'dan beri tablonun altındaki paragrafta değil, `?` popup'ında). `players` tabloda ayrı bir sütun DEĞİL (tablo 4 sütunda kalsın diye) ama CSV'de var, yani yüzde her zaman ham veriden yeniden hesaplanabilir. Dönüş tipi değiştiğinden drop+create gerekti, grant'ler elle geri kuruldu.
    - **Huni BAŞTAN SONA misafire indi (22 Ağustos 2026, kullanıcı isteği: *"gelenler üye olmadan kaç oyun başlatmış (başlayan), gelenler üye olmadan kaç oyun bitirmiş (biten)"*; `game_starts_is_guest` + `source_funnel_guest_only` migration'ları):** Tablo o güne kadar **ÜÇ farklı kitleyi yan yana koyuyor ve bunu hiçbir yerde söylemiyordu** — "Gelen" BAŞTAN BERİ misafir-only (`App.tsx`: `if (... || user) return;`, ziyaret kaydı yalnızca oturum KAPALIYKEN yazılıyor), "Başlayan" ile "Biten" ise karışıktı. Bedeli ölçüldü: `arkadas` satırındaki 292 üye oyunu, aylardır oynayan üyelerin — "bu kanal işe yaradı mı" sorusuyla ilgisi yok ama cevabı boğuyordu. Artık üçü de aynı kitle: *bu kanaldan gelip HENÜZ ÜYE OLMADAN ürünü deneyenler*.
      - **"Biten"i ayırıp "Başlayan"ı bırakmak YANLIŞ olurdu.** İkisi bir ÇİFT ve `biten/başlayan` tamamlanma oranını besliyor; yalnız birini indirmek oranı "misafir bitişi ÷ TÜM başlangıçlar" yapıp sessizce düşük gösterirdi. "Biten" bunu zaten yapabiliyordu (`game_finishes.user_id` nullable — 299 satırın 42'si misafir), "Başlayan" YAPAMIYORDU.
      - **Çözüm `user_id` DEĞİL, BAYRAK (`game_starts.is_guest`).** O tablo bilerek hesap kimliği taşımıyor (kendi yorumu: *"anon_id ile hesap kimliğini aynı satırda birleştirmek PrivacyModal bölüm 6'daki taahhüdü bozardı"*). Bir boolean hangi hesap olduğunu söylemez ve anon kodu bir hesapla eşleştirmeye izin vermez — **taahhüt aynen ayakta, hukuki metinlerde değişiklik GEREKMEDİ.**
      - **`is_guest is true`, `is not false` DEĞİL:** NULL "bilinmiyor"dur (22 Ağustos öncesi 81 satır + damgalamayan istemci) ve bilinmeyeni misafir saymak ölçümü şişirirdi. **GERİYE DÖNÜK DOLDURULAMAZ** — "Başlayan" bir süre düşük görünecek; uydurma bir varsayılan yazmak ölçümü sessizce yanlışlardı. `starters` da aynı filtreyi taşıyor, aksi halde oranın payı ile paydası farklı kitlelerden gelirdi.
      - **Bayrak İKİ istemcide FARKLI yerden okunuyor ve bu bilinçli:** web `startLocalGame`de (`!user`) — orası TEK bir huni noktası ve `user` zaten elde; port ise `SupabaseGamesGateway.logGameStart` içinde (`client.auth.currentUser == null`), çünkü orada İKİ ekran çağırıyor (Setup + oyun sonu "Tekrar Oyna") ve üçüncü bir çağrı yeri eklenince birini atlamak sessizce eksik sayıma yol açardı.
      - **ÜYE tarafı bilerek ekrana ALINMADI.** Kullanıcı "Oyun tabına bir kaynak kombosu koysak?" diye sordu; cevap hayır, üç sebeple: (1) **`games` tablosunda `utm_source` YOK**, yani Canlı dalı kaynak kırılımı yapamaz ve kombo üçüncü bir kilit gerektirirdi (panelde zaten Misafir↔YZ kilidi var); (2) panelde 5 kontrol var ve altıncısının kombinasyonlarının çoğu tanım gereği boş; (3) **zaten var** — huninin CSV'sindeki `Üye Oyunu`/`Oynayan Üye` kaynak kırılımlı. Üstelik onlar üyenin KAYIT damgasından gelir (hesabı takip eder), cihaz etiketinden değil: bir üye başka cihazdan oynarsa cihaz etiketi 'bilinmiyor'a düşer, kayıt damgası düşmez. Cihaz etiketiyle ikinci bir üye ölçüsü üretmek aynı sorunun iki farklı yanıtını doğururdu.
      - **Doğrulandı (canlı, hepsi rollback):** aynı kaynağa üç başlangıç yazıldı (misafir / üye / bayraksız) ve **yalnızca 1'i** sayıldı; misafir bitişi kendi kaynağına düştü. Üye bitişleri de dışarıda: 299 bitişin yalnızca 49'u (damgasız misafir bitişleri) görünüyor.
      - **Kayda geçen düzeltme:** `20260822043116` migration'ının başlığı *"Biten sütununun tabanı starts DEĞİL visitors olmaya devam ediyor"* diyordu — istemci o gün tabanı `starts` olarak uyguladı (tamamlanma oranı) ve doğrusu odur. Uygulanmış migration dosyaları geriye dönük düzeltilmediğinden kayıt `source_funnel_guest_only`ın başlığında.
    - **"Biten" sütunu — huninin son adımı ARTIK misafiri de sayıyor (22 Ağustos 2026, kullanıcı isteği: *"game_finishes'e utm_source ekle. Tabloda üye başlığı gelen olsun… Başlayan ve biten olsun (oyun ismi değişecek)"*; `game_finishes_utm_source` + `source_funnel_finishes` migration'ları):** 21 Ağustos'ta "Başlayan" eklenip huninin kör adımı açıldığında SON adım hâlâ eski ölçüyle duruyordu — "Oyun" sütunu `games` üzerinden yalnızca ÜYELERİN bitirdiği oyunu sayıyordu, yani reklamdan gelen misafir trafiğinde TANIM GEREĞİ 0 gösteriyordu. **Ölçüldü:** `instagram` → 47 başlayan / 39 başlatan cihaz / **3 üye** / **0 üye-oyunu**; aynı pencerede `game_finishes`te 296 bitiş vardı ama hiçbiri kaynak taşımıyordu, çünkü o tabloda `utm_source` kolonu YOKTU. Yani "başlayanların kaçı bitirdi" sorusu — huninin asıl sorusu — sorulamıyordu. `game_finishes.utm_source` eklendi; sütun artık `finishes` (misafir dahil, cihaz bazlı, damgalı).
      - **Sütun adları VE sırası:** `Kişi` → **`Gelen`**, `Oyun` → **`Biten`**; yeni sıra **Kaynak · Gelen · Üye · Başlayan · Biten** (kullanıcı kararı, aynı gün ikinci tur). "Başlayan"la "Biten" AYNI popülasyonu ölçen bir ÇİFT olduğundan yan yana duruyorlar; "Üye" ise ayrı bir dimension (kayıt damgası) ve tabanı doğrudan "Gelen" olduğundan onun hemen ardında. CSV de AYNI sırayı izliyor.
      - **"Biten"in yüzde TABANI "Gelen" DEĞİL "Başlayan"** — sorduğu soru "gelenlerin kaçı bitirdi" değil TAMAMLANMA oranı. Bu, tablodaki üçüncü farklı taban (Gelen = sütun payı; Başlayan/Üye = satırın "Gelen"i) ve bilinçli: iki uç da anonim cihaz tablolarından geldiğinden oran gerçek.
      - **Eski ölçü SİLİNMEDİ, gizlendi:** RPC hâlâ `member_games` (üyelerin oyun adedi) ve `players` (benzersiz oynayan üye) döndürüyor, ikisi de CSV'de duruyor — tabloda gösterilmiyorlar. Dönüş tipi değiştiğinden drop+create gerekti, grant'ler elle yeniden kuruldu (`create or replace` sessizce İKİNCİ bir overload yaratırdı — `fix_withdraw_report_wrong_overload` dersi).
      - **`utm_source` istemcide `logGameFinish`in İÇİNDEN okunuyor, çağırandan DEĞİL** — `logGameStart`ın aksine. Sebep: üç çağrı yeri var (`App.tsx`'te normal bitiş, misafir kuyruğu, bulut kaydı süpürmesi) ve üçü de aynı değeri geçerdi; birini atlamak NULL yazardı, NULL ise bu sözleşmede "bu istemci damgalamıyor" (bugün: Flutter portu) demek — yani huninin "bilinmiyor" satırını sessizce şişirirdi. `?ref=` yoksa açıkça `'direkt'` (`logGameStart`/`signUp` ile AYNI sözleşme).
      - **GERİYE DÖNÜK DOLDURULAMAZ** (`games.platform`/`game_starts` ile aynı sınıf): kolondan önceki 296 bitişin hepsi `'bilinmiyor'` satırında toplanıyor. `anon_id` BİLEREK eklenmedi — `game_finishes` zaten `user_id` taşıyor, ikisini aynı satıra koymak `PrivacyModal` §6'nın "anonim kod hesabınızla ASLA eşleştirilmez" taahhüdünü bozardı; bu yüzden "başlayan CİHAZ / bitiren CİHAZ" oranı da hesaplanamıyor, oran oyun ADEDİ üzerinden.
      - **Doğrulandı (canlı, hepsi rollback):** `anon` ve `authenticated` rolleri `utm_source` YAZABİLİYOR (kolon grant'i), `anon` tabloyu HÂLÂ OKUYAMIYOR (select politikası yok); damgalı bir bitiş kendi kaynağına, damgasız (portun yazacağı) bir bitiş `'bilinmiyor'`a düşüyor (296 → 297) — negatif eş ölçüldü. Admin RPC gerçek admin JWT'siyle koştu, admin olmayan `Yetkisiz erişim.` aldı.
      - **Ölçüldü** (derlenmiş CSS + Chromium, DPR 2): tablo 345.09 → **360.34** px, başlıklar üç genişlikte de TEK satır (29 px), sayfa taşması 320/390/834'te **0** — 15 px'lik büyüme tablonun KENDİ `overflow-x-auto` kabında kalıyor (390 px'te kap 358, yani 2.3 px kaydırma; 320'de zaten kaydırmalıydı).
      - **Flutter portu `utm_source: null` gönderiyor** (`games_api.dart`, `logGameStart`ın aynı gerekçesi: portun `?ref=` damgası henüz yok) — `'direkt'` yazmak webin gerçek doğrudan trafiğini şişirirdi.
    - **`kişi = 0` iken oran HİÇ hesaplanmaz, "—" gösterilir** — sıfıra bölmek yerine bilinmediğini söylemek doğrusu. Bugün bu istisna değil KURAL: damgalama öncesi tüm üyelerin toplandığı "bilinmiyor" satırının ziyaretçisi 0. Oran %100'ü de aşabilir (iki ölçü ayrı dimension, ör. bir kaynağın ziyaretleri pencereye düşmemişken üyeleri düşmüş olabilir) ve bu bir hata değil; `?` popup'ı bunu da söylüyor.
    - **Davet linki artık `?ref=arkadas` taşıyor — ama ASIL hata etiket değil YAKALAMAYDI (21 Ağustos 2026, ROADMAP #7):** Planlanan iş "tek satır"dı (`buildInviteUrl`e etiketi ekle). ÖLÇÜLDÜ ve tek başına **SESSİZ BİR NO-OP** olacağı çıktı: `/davet/:token?ref=arkadas` ve gerçek uuid'li `/game/:id?ref=tiktok` etiketi `localStorage`a **HİÇ yazmıyordu** (`null`), yalnızca `/` çalışıyordu. Sebep: `captureUtmSource()` `App.tsx`'in bir effect'indeydi, oysa bu İKİ route `App`'i hiç mount etmiyor — `boot.tsx` onların yerine `SharedGamePage`/`FriendInvitePage` render ediyor. Yani **dolaşımdaki her davet ve her paylaşılan oyun linki kaynağını sessizce kaybediyordu**; davetle gelip üye olan herkes `direkt` satırına düşüp gerçek doğrudan trafiği şişiriyordu. Çağrı `boot.tsx`e, ROUTE AYRIMINDAN ÖNCEYE taşındı (üç dalın da tek ortak giriş noktası — dördüncü bir route eklenirse kendiliğinden kapsanır) ve `App.tsx`'teki artık ölü effect kaldırıldı. Karşılama katmanı ayrı kalıyor: uygulama hiç mount edilmediğinden `main.tsx` kendi dalında AYNI çağrıyı yapıyor, ikisi birlikte tüm yüzeyleri örtüyor.
    - **`buildInviteUrl` İKİ istemcide de değişti** (`FriendsModal.tsx` + portun `friends_api.dart`'ı) — port da web linki üretip paylaşıyor, yalnız web'i değiştirmek porttan paylaşılan davetleri etiketsiz bırakırdı. `parseInviteToken` (port) etkilenmiyor: `uri.pathSegments` sorgu dizesini içermez. Etiket **first-touch** olduğundan `instagram` ile gelmiş bir cihazın kaydını EZMEZ (ölçüldü).
    - **Regresyon `tests/smoke.spec.ts`te kilitli** (18 → **20 test**): iki route da etiketi yakalıyor + ikinci kaynak ilk teması ezmiyor. **Negatif eş:** `boot.tsx`teki `captureUtmSource()` satırı yorumlanınca iki test de GERÇEKTEN düşüyor. **Test tuzağı:** `boot.tsx` DİNAMİK import edildiğinden `page.goto` dönerken henüz çalışmamış olabiliyor — `localStorage` okunmadan önce sayfanın mount olması beklenmeli, yoksa test ürüne değil zamanlamaya bağlanır (ilk yazımda tam bu yüzden düştü).
    - **Pencere her adıma KENDİ olay tarihinden uygulanır (kohort DEĞİL):** 2 ay önce üye olup bugün oynayan biri "Oyun"a girer, "Üye"ye girmez. Tanımın tamamı ekranın KENDİSİNDE yazıyor (retention/aktif oyuncu panellerindeki aynı karar; 17 Ağustos 2026'dan beri `?` popup'ında) — dokümanda kalsaydı ilk yanlış yorum kaçınılmazdı.
    - **`signup_utm_source` write-once:** `trg_keep_signup_utm_source` (BEFORE UPDATE) alanı her UPDATE'te eski değerine geri çeviriyor. `profiles`in UPDATE grant'i tablo düzeyinde `authenticated`'e açık olduğundan bu olmadan kullanıcı kendi kaynağını değiştirebilir, ya da ileride tüm profili yayan bir `updateProfile` yaması onu sessizce silebilirdi (`marketing_consent_at`i koruyan trigger ile aynı gerekçe). **Yan etki:** yanlış bir değeri düzeltmek için trigger'ı geçici olarak `disable` etmek gerekir.
    - **Doğrulama (canlı, hepsi rollback):** admin RPC gerçek admin JWT'siyle koştu (246 direkt / 22 arkadas ziyaretçi, 23 üye + 337 oyun "bilinmiyor"da); admin olmayan `Yetkisiz erişim.` aldı; sahte bir `auth.users` insert'i `handle_new_user`'ın alanı trim'leyip 32 karaktere kırparak yazdığını, `utmSource` gönderilmezse null kaldığını gösterdi; write-once trigger UPDATE'i engelledi ama AYNI update'in ilgisiz alanını (display_name) yazmaya devam etti; iki profile 'instagram' damgalanınca funnel satırı 2 üye/6 oyun ile ayrıştı ve toplamlar korundu (23=21+2, 337=331+6). Tablo ayrıca derlenmiş CSS + Chromium ile 390px'te render edilip ölçüldü (yatay taşma yok; `lang="tr"` sayesinde başlık "KİŞİ" olarak büyüyor). **16 Ağustos 2026 — gerçek cihazda admin hesabıyla uçtan uca teyit edildi** (tablo, `% / Sayı` düğmesi, tabanlar, CSV); pencere tuzağı da orada doğrulandı: hesap sahibi 28 Haziran'da üye olduğundan "Son 30 Gün"de `direkt` üyesi 0 görünüyor, "Son 3 Ay"da 1 — kullanıcı bunu bir hata sanıp sordu, davranış tasarlandığı gibiydi.
    - **`PrivacyModal` güncellendi** (yeni kişisel veri → proje kuralı) ve Flutter portunun `legal_modals.dart`'ı aynı commit'te senkronlandı — `legal_text_test.dart` "Son güncelleme" tarihlerini karşılaştırdığından port bayat kalsa test düşerdi.

#### Aktif oyuncu · Retention · Aktivasyon

  - **Aktif oyuncu / Retention / Aktivasyon (14 Ağustos 2026, `admin_growth_retention_activation` migration'ı)** — kullanıcı sorusuyla başladı ("elimizdeki veriyle başka hangi istatistikleri izleyebiliriz, mesela MAU?"). Denetim gerçek bir boşluk gösterdi: panel yalnızca "kaç yeni üye/ziyaret geldi" ve "kaç oyun bitti" sorularını yanıtlıyordu, yani **en pahalı soru (kazanım) ölçülüyor, en değerlisi (elde tutma) hiç ölçülmüyordu.** Üç panel Büyüme > Kullanıcı'ya eklendi (sıra bilinçli — kazanım → aktivasyon → retention → kaynak/cihaz → sosyal).
    - **"Aktif oyuncu" TANIMI, TEK KAYNAK: `_admin_user_activity` view'ı** (istemciye kapalı — Supabase yeni view'lara varsayılan anon+authenticated GRANT verdiğinden migration içinde açıkça `revoke` edildi; yalnızca SECURITY DEFINER fonksiyonlar okuyor, canlıda admin'in bile doğrudan `select` edemediği doğrulandı). Kullanıcı şu ÜRÜN eylemlerinden birini yaptığı an aktiftir: oyun bitirme, Canlı hamle, Canlı sohbet mesajı, beğeni, arkadaşlık isteği, Canlı oyun kurma. **Aktif oyuncu serisi ve retention kohortları AYNI view'dan besleniyor** — aynı metriğin iki yerde sessizce ayrışması bu projenin en sık tekrarlayan hata sınıfı (bkz. `CountBadge` rozet zinciri, `player_stats_overall_second_places`).
    - **Bu bilerek "MAU" DEĞİL ve gerekçesi ÖLÇÜLDÜ (14 Ağustos 2026, canlıda):** girişli kullanıcı için "uygulamayı açtı" sinyali BU ŞEMADA YOK. Dört aday tek tek elendi — (1) `auth.users.last_sign_in_at` token yenilemede güncellenMİYOR (yani gerçek giriş anı; 15 kullanıcıda son refresh ondan >2 saat yeni), ama tek bir ÜZERİNE YAZILAN kolon: "şu an son 28 günde giriş yapmış mı" sorusunu yanıtlar, geçmiş bir ay için asla — seri üretilemez; (2) `auth.refresh_tokens` ~saatlik bir "uygulama açıktı" nabzı (427 satır) ama **~26 günde budanıyor** (en eski satır 26 günlük, ilk hesap 28 Haziran'dan) ve auth'un iç tablosu, sessizce kırılır; (3) `auth.audit_log_entries` **SIFIR satır** (kapalı/budanıyor); (4) `guest_visits` tasarım gereği yalnızca oturum KAPALIYKEN yazılıyor (RLS insert'i yalnız `anon` rolüne veriyor) ve hesapla eşleştirilemez (PrivacyModal taahhüdü). **Bir metriğin MAU sayılabilmesinin şartı penceresinin herhangi bir geçmiş tarih için YENİDEN hesaplanabilmesidir** — bunu yalnızca append-only ürün olayları sağlıyor. Gerçek MAU istenirse append-only bir `app_opens` olayı (anon_id + nullable `user_id`, kullanıcı başına günde bir satır) eklenmeli; o yeni bir kişisel veri olduğundan `PrivacyModal` de güncellenmek zorunda. Tanım ekranın KENDİSİNDE de yazıyor (17 Ağustos 2026'dan beri grafiğin altındaki paragrafta değil, "CSV İndir"in solundaki `?` popup'ında) — dokümanda kalsa ilk yanlış yorum kaçınılmazdı.
    - **`admin_active_players_series(p_periods, p_granularity)`** — diğer `admin_*_activity_series`'lerle aynı İstanbul kova mantığı; iki seri: `active_in_bucket` (kova içi benzersiz aktif = günlükte DAU, haftalıkta WAU) ve `active_28d` (kovanın sonunda biten 28 günlük yuvarlanan pencere). **28 gün, 30 değil:** tam dört hafta olduğundan hafta-içi/hafta-sonu dalgalanması pencereye eşit dağılır ve sayı takvim ayı uzunluğuyla oynamaz.
    - **`admin_retention_cohorts(p_cohorts)`** — kayıt haftasına göre kohortlar, UZUN (long) biçimde (her hücre ayrı satır; pivotlamayı istemci yapıyor, SQL'de dinamik kolon üretmek gerekmesin diye). **3 Ekim 2026'dan beri süren hafta da döner ama `is_partial` ile işaretli (`admin_retention_cohorts_v2`)** — kullanıcı sordu: *"retention grafiğinde son hafta niye yok?"* (cevap: bilerek gizliydi) → *"süren haftayı soluk renkle göster"*. Hücre gizlenmek yerine İŞARETLENDİ: gerekçe (yarım hafta her zaman yapay olarak düşük görünür, son köşegeni yalancı bir "düşüş" gibi gösterirdi) DEĞİŞMEDİ, yalnızca çözüm değişti. İstemci süren hücreyi aynı tonun %40'ıyla (`PARTIAL_TINT`; azami alfa 0.22 → yazı `text-text` kalıyor), italik ve kesikli çerçeveyle çizer — renk tek başına işaret değil — ve tablonun altına açıklama satırı koyar; **CSV'ye KOYMAZ** (öncesiyle aynı: yalnızca tamamlanmış hücreler). `is_partial` yoksa istemci hücreyi tamamlanmış sayar. Eski 28 tamamlanmış hücre yeni fonksiyonda BAYT-EŞ çıktı (md5 `abcd1ad3…`, 28 hücre). Süren hafta köşegeni ölçüldü: 28.09 kohortu 22 üye, 15'i şu ana kadar aktif. **Neden `_v2` (aynı ad değil):** dönüş tipi değişince `drop` gerekir, ama `execute_sql`/`apply_migration` `drop function`ı yıkıcı sayıp kullanıcı onayı bekliyor ve onay yolu olmadığından üç deneme 60 sn'de zaman aşımına uğradı (`lock_timeout` koymak sonucu değiştirmedi → sebep DB kilidi değil araç onayı; `pg_stat_activity` boştu). Bonus: önbellekteki eski web istemcisi eski fonksiyonu çağırmaya devam eder, süren haftayı hiç görmez. **Eski `admin_retention_cohorts(integer)` aynı gün (3 Ekim 2026) silindi** (`20261003151904_drop_old_admin_retention_cohorts`): ajanın `drop function`ı aynı onay kapısına takıldı (iki deneme, 60 sn), kullanıcı satırı Supabase SQL Editor'da kendisi çalıştırdı; ajan silindiğini doğrulayıp sürümü `schema_migrations`a elle kaydetti. Silmeden önce çağıran olmadığı ölçüldü (depo + `pg_proc.prosrc` taraması). **Ders: bir `drop function` gerektiren değişikliği baştan `_vN` adıyla yap ve silmeyi kullanıcıya, SQL Editor'da çalıştırması için tek satır olarak ver — araçta bekleme.**
    - **`admin_activation_stats()`** — kaç üye hiç oyun bitirmemiş + ilk oyuna kadar geçen süre (medyan, dağılım). **Aktivasyon BİLEREK farklı tanımlı ve bu view'ı KULLANMIYOR:** buradaki soru "hiç oyun BİTİRDİ mi" (`games` satırı), "herhangi bir şey yaptı mı" değil — yalnızca arkadaşlık isteği göndermiş bir üye aktif oyuncu SAYILIR ama aktive SAYILMAZ. İki farklı soru, iki farklı tanım; biri ötekine "tutarlılık" gerekçesiyle uydurulMAMALI. **Negatif süre gerçek bir durum, hata değil:** misafirken bitirilen bir oyun `gameSync` kuyruğuyla (`kelimeki:pending-games`) kişi SONRADAN üye olunca hesabına işleniyor ve `games.created_at` oyunun GERÇEK bitiş anını taşıyor — yani hesaptan önce olabilir; süre sıfıra kırpılıyor.
    - **Medyan kutudan indi, yerine "İlk Saatte Aktive" (9 Eylül 2026, `admin_activation_first_hour` migration'ı)** — kullanıcı sorusuyla başladı: *"ilk oyuna medyan süre hep 2,3 saat"*. **Sayı donmuş DEĞİLDİ, gerçekten 2,3 saatti — ama hiçbir kullanıcı 2,3 saat sürmemişti.** Canlıdan ölçüldü (30 aktive üye, sıralı): 15 kişi ilk 1 saatte (0,00–0,87 sa), sonraki en küçük değer 3,68 sa; arada tek bir gözlem yok. `percentile_cont` çift sayıda gözlemde ortadaki İKİ değeri interpolasyonla ortalıyor — (0,87 + 3,68) / 2 = 2,27 → **medyan dağılımın BOŞLUĞUNA düşüyor** ve ancak yeni bir aktivasyon tam o aralığa denk gelirse kıpırdıyor ("hep aynı" hissinin sebebi bu). **Ders, bu panelin ötesinde geçerli: çift tepeli bir dağılımda medyan bir "tipik kullanıcı" tarif etmez** — burada gerçek desen "ya kaydolur olmaz oynuyor ya da günler sonra dönüyor" ve tek sayı bu desenin ortasındaki boşluğu gösteriyor. Çözüm medyanı "düzeltmek" değil (`percentile_disc` gerçek bir gözlem döndürürdü ama yine tek bir eşiği rastgele seçerdi), ürünün sorduğu EŞİĞİ ölçmek: `activated_within_1h` — "kaydolduğu oturumda oynadı mı". **İki sayım ailesi bilerek farklı:** iki kutu (1 sa ⊂ 24 sa) KÜMÜLATİF bir huni okur, alttaki dağılım satırı (24 saatte / 1-3 gün / sonra) AYRIK ve toplamı aktive üye sayısıdır — biri ötekine benzetilmemeli. Medyan silinmedi, dağılım satırına indi ve `?` popup'ı artık neden kutuda olmadığını da anlatıyor. **Aynı turda bir etiket kusuru da düzeldi:** "Aynı Gün Aktive" aslında `gap < interval '1 day'`, yani *24 saat içinde* demekti (23:00'te kaydolup 02:00'de oynayan "aynı gün" sayılıyordu) → **"24 Saatte Aktive"**. ⚠ Dönüş tipine kolon eklemek `create or replace` ile OLMAZ ("cannot change return type of existing function"); migration önce `drop function` ediyor ve grant'leri yeniden yazıyor.
    - **Retention kohort tablosu (`RetentionCohortTable`, `AdminDashboard.tsx`)** — hücre tonu TEK bir hueyle (accent) açıktan koyuya gider; kohort tablolarında gökkuşağı palet bir anti-desendir (renk sırası büyüklük sırası değildir). **Ton yalnızca İKİNCİL bir işaret** — oran her hücrede sayıyla da yazıyor, yani bilgi asla renge tek başına bağlı değil (renk körlüğü/baskı). Azami ton `MAX_TINT=0.55` ve bu ÖLÇÜLMÜŞ bir sınır: `text-text` (#1B2430) o zeminde **6.7:1** kontrast veriyor (WCAG AA 4.5:1'in üstünde); hücre yazısı bu yüzden `text-muted` DEĞİL — muted 0.25 tonun üstünde 4.5:1'in altına düşüyor (ölçüldü). CSV **yüzde değil HAM SAYI** dışa aktarıyor (yuvarlama kaybı yok; "Üye" sütunu paydayı taşıdığından oran her zaman yeniden hesaplanabilir).
    - **Grafik renk çifti tahminle DEĞİL ölçülerek seçildi:** ilk denenen mavi+mor, renk körlüğü ayrım testinde **deutan ΔE 5.2** ile AYIRT EDİLEMEZ çıktı (eşik 8). Kullanılan mavi+amber çifti (`#2a78d6`/`#D97706`, `USER_SERIES` ile aynı) protan 27.0 / tritan 28.8 / normal 32.9 ile altı kontrolün hepsinden geçiyor. **Yeni bir seri rengi eklerken çifti ölç** — "farklı görünüyor" bir kanıt değil.
    - **Retention/aktivasyon üstteki periyot kontrollerine BİLEREK bağlı değil:** kohort tablosunun ekseni kayıt haftası (sabit 8 hafta), aktivasyon ise tüm zamanların oranı — ikisi de "son N gün" penceresiyle anlam değiştirmez, panel ilk yüklenirken bir kez çekiliyor.
    - **Aynı gün ikinci migration (`admin_growth_metrics_turkish_error_text`) — dosya↔üretim ayrışması:** ilk uygulamada üç fonksiyonun hata mesajı "temkinli olsun diye" ASCII'ye indirilmişti (`Yetkisiz erisim.`), oysa repodaki migration dosyası Türkçesini taşıyordu ve projedeki DİĞER TÜM admin RPC'leri `Yetkisiz erişim.` kullanıyor. MCP kanalı Türkçeyi sorunsuz taşıyor (düzeltmenin kendisi kanıt) — indirgeme yalnızca sessiz bir fark üretti. **Ders: uygularken SQL'i "sadeleştirme"; dosyada ne yazıyorsa o uygulanmalı, aksi halde repo bir daha asla üretimin aynası olmaz.**
    - **Doğrulama:** üç RPC de canlıda gerçek admin JWT'siyle (`set local role authenticated`) koşuldu; admin olmayan çağrı `Yetkisiz erişim.` ile reddedildi; `_admin_user_activity`'ye doğrudan `select` admin kimliğiyle bile `permission denied` verdi; EXECUTE grant'leri mevcut admin RPC'leriyle birebir aynı (`authenticated`+`service_role`, `anon` YOK). Kohort tablosu derlenmiş Tailwind CSS + Chromium ile GERÇEK üretim verisiyle render edilip gözle incelendi (bu tur, kaption metnindeki bir Türkçe ek hatasını — "2'i" — tam bu adımda yakaladı; sayıya iyelik eki takmayan kalıba çevrildi, bkz. "Sıra: {isim}" kararı).
    - **Bilinen sınır — test hesapları her metriği kirletiyor:** 23 profilin 4'ü test hesabı (%17) ve 325 oyunun 27'si onlara ait; bunları eleyecek bir bayrak YOK. Kullanıcı kararı (14 Ağustos 2026): bayrak eklemek yerine iş bittikten sonra test verisi silinecek — silme, metrikleri kendiliğinden düzeltir. **Hangileri olduğu ÖLÇÜLDÜ (aynı gün, tahmin değil) — dördü bunlar, başkası DEĞİL:** `T1` (alp.capa@hotmail.com, 11 oyun), `T2` (kelimekitest2@…testinator.email, 7), `T5` (kelimekitest5@…, 8), `T3` (kelimekitest3@…, 1). **17 Ağustos 2026'da BEŞİNCİSİ eklendi: `T4` (kelimekitest4@…testinator.email, 1 oyun)** — `mobile/TESTING.md` bölüm 9'un "üyelik teklifi → kayıt" maddesi gereği açıldı, `signup_channel='form'` olan ikinci üye; silinecekler listesine o da dahil. (Bu satır bir dönem "T4 diye bir hesap hiç yok" diyordu, o gün doğruydu.) **`Ironman` (alprcapa@gmail.com, 100 oyun) HİÇBİR KOŞULDA SİLİNMEZ** — hesap sahibinin gerçek ana/admin hesabı ve öyle KALACAK (kullanıcı kararı, 14 Ağustos 2026). İçindeki oyunların bir kısmı fiilen test olsa da ayırmanın yolu yok; o oyunlar da budanMAyacak, metriklerde gerçek kullanım olarak kalıyorlar. **Silme ZAMANI önemli:** T1/T2 hâlâ aktif kullanımda (14 Ağustos'ta giriş yapmışlar) ve `mobile/TESTING.md`'nin bitmemiş bölümleri (bölüm 11 mesajlaşma + tekil/SQL maddeleri, platform maddeleri) İKİ gerçek hesap gerektiriyor — testler bitmeden silmek test edecek hesabı bırakmaz. **T1 kullanıcının KENDİ kişisel e-postası**, ötekiler tek kullanımlık testinator adresleri. Silmeden önce kaskad zinciri (`games`, `friend_requests`, `local_game_saves`, sohbet mesajları, devam eden Canlı oyunlar; bazıları cascade bazıları değil — ayrıca bu hesaplar gerçek kullanıcıların oyunlarında rakip olarak görünüyor olabilir) tek tek çıkarılıp kullanıcıya gösterilmeli: geri dönüşü yok. Ayrıca 23 hesap/325 oyun ölçeğinde kohort eğrileri istatistiksel olarak gürültüdür; buradaki amaç ENSTRÜMANTASYONU şimdi kurmak (özellikle geriye dönük doldurulamayan kısmı), eğrileri şimdiden ürün kararına çevirmek değil.

#### Platform dökümü

  - **Platform dökümü — "app mi web mi" (14 Ağustos 2026, `games_platform` migration'ı)** — kullanıcı isteği ("Platform column'u da ekle"). Panel bugüne kadar girişli bir kullanıcının hangi İSTEMCİDEN oynadığını hiç bilmiyordu; **bu kolon eklenmeden mobil lansmanı ölçmek İMKÂNSIZDI** ve geriye dönük doldurulamaz — o yüzden Flutter portu yayına çıkmadan önce eklendi.
    - **15 Ağustos 2026 — tablo panelden KALDIRILDI, veri toplama SÜRÜYOR (kullanıcı kararı).** Kullanıcı Büyüme > Kullanıcı'daki dört dökümü sorguladı ("bazıları tekrar veya benzer gibi duruyor, Platformda Bilinmiyor açık ara önde, datalar doğru mu?"). **Veri doğruydu ve bu ÖLÇÜLDÜ:** kolon canlıya çıktıktan SONRA biten 11 oyunun 11'i platformu doğru çözüyor (yereli `games.platform`, Canlı'yı `online_game_clients` üzerinden), ÖNCEKİ 326 satırın hiçbiri çözmüyor — yani "Bilinmiyor"un ezici üstünlüğü bir kayıt hatası değil, geriye dönük doldurulamayan geçmiş. Buna rağmen tablo bugün karar verdirecek bir şey söylemediğinden (ve uygulamalar henüz mağazada olmadığından) UI'dan kaldırıldı; `games.platform`/`online_game_clients` yazılmaya DEVAM EDİYOR. Uygulamalar çıkınca döküm **web/iOS/Android/diğer** olarak yeniden yapılandırılacak. `fetchAdminPlatformBreakdown` + `AdminPlatformRow` (`src/lib/api.ts`) bu yüzden BİLEREK duruyor ve şu an hiçbir yerden çağrılmıyor — kullanılmayan export olduğundan üretim paketine de girmiyor (`dist`te `admin_platform_breakdown` dizesi YOK, ölçüldü). **Ölü kod sanıp silme.**
    - **Aynı kararla "Ana Ekrana Ekleme" dökümü de kaldırıldı — gerekçesi metrik değil YAPISAL:** `guest_visits` yalnızca GİRİŞSİZKEN yazılıyor, oysa PWA'yı ana ekrana ekleyenler tipik olarak GİRİŞLİ kullanıcılar; yani o tablo hedef kitleyi hiçbir zaman ölçemezdi (canlı veri bunu doğruluyor: App 9 / Browser 219 benzersiz ziyaretçi). Doğru ölçüm kurulum bilgisini girişli kullanıcı için de kaydetmeyi gerektirir — yeni bir kişisel veri alanı, dolayısıyla `PrivacyModal` ile birlikte ayrıca karara bağlanmalı. `is_standalone` yazılmaya devam ediyor, `fetchAdminGuestStandaloneBreakdown` de aynı gerekçeyle duruyor. **"Ziyaretçi Kaynağı" ve "Cihaz" tabloları DEĞİŞMEDİ** (kullanıcı kararı: kaynak ileride UTM pazarlama linkleri için, cihaz şimdilik olduğu gibi).
    - **`guest_visits.device_type` ile KARIŞTIRILMAMALI:** o alan yalnızca oturum KAPALIYKEN yazılıyor (RLS insert'i yalnız `anon` rolüne veriyor) ve "tarayıcı mobil mi masaüstü mü" sorusunu yanıtlıyor — "app mi web mi" DEĞİL. İkisi bir dönem ayrı tablolar halinde yan yana duruyordu ve fark başlık altındaki açıklama satırında ekranın KENDİSİNDE de yazıyordu; Platform tablosu 15 Ağustos 2026'da kaldırıldığından bugün ekranda yalnızca "Cihaz" var (tanımı 17 Ağustos 2026'dan beri `?` popup'ında). **Tablo geri geldiğinde o ayrım da geri gelmeli** — aksi halde ilk yanlış yorum kaçınılmaz.
    - **İKİ KAYNAK, tek okuma noktası:** yerel/YZ oyunlarda satırı istemci yazıyor (`games.platform`); Canlı oyunlarda o satırı SUNUCU yazdığından (`_finish_online_game_records`) istemcinin kim olduğu oraya hiç ulaşmıyor — bu yüzden Canlı taraf ayrı bir `online_game_clients` tablosuna (oyun+kullanıcı başına tek satır, upsert) yazıyor. İkisi okuma anında `admin_platform_breakdown`'ın `coalesce`'unda çözülüyor.
    - **`submit_move`'a parametre EKLENMEDİ (bilinçli):** o, projenin en uzun (424 satır) ve en kritik RPC'si; lansman öncesi imzasını değiştirmenin riski kazancından büyüktü. Ölçüldü: games satırı olan 15 kullanıcının HEPSİNİN yerel oyunu var, yalnızca Canlı oynayan SIFIR kişi — yani ayrı bir Canlı yolu olmasa bile kapsam kaybı olmayacaktı; yine de tam kapsam için küçük, izole bir RPC (`set_online_game_platform`) tercih edildi.
    - **Telemetri oyunu ASLA etkilemez:** RPC yetkisiz çağıranda, geçersiz platform değerinde ve katılımcı olmayanda **sessizce no-op** döner (exception fırlatmaz); istemci tarafında da çağrı fire-and-forget (`setOnlineGamePlatform` / `OnlineGamesRepo.reportPlatform`) ve `_refresh()` döngüsünün DIŞINDA kendi effect'inde — bir telemetri hatası oyun durumu senkronuyla aynı kod yolunu paylaşmamalı.
    - **`games.platform` istemciye YAZILIR ama OKUNMAZ:** kolon grant'i yalnızca INSERT (`games`in tablo düzeyinde SELECT'i yok, kolonlar tek tek veriliyor — bkz. sohbet arşivi gizlilik notu); `online_game_clients` ise istemci rollerine tamamen kapalı (RLS açık, hiç policy yok). Yani bir kullanıcı başkasının hangi cihazdan oynadığını göremez.
    - **Değer kümesi ÜÇ yerde elle senkron** (`games.platform` kısıtı, `online_game_clients.platform` kısıtı, RPC girdi doğrulaması) + iki istemci sabiti (`src/utils/platform.ts`, `mobile/app/lib/src/util/platform.dart`). Kısıtta olmayan bir değer yollamak `games` insert'ini DÜŞÜRÜR — yani bir telemetri alanı yüzünden oyun KAYDI kaybolur; portta `test/client_platform_parity_test.dart` migration SQL'ini okuyup bu kümeyi karşılaştırıyor. Masaüstü gibi yayınlanmayan hedeflerde port `null` döner (sütun nullable — satır kaydedilir, yalnızca ölçülmez); uydurma bir değer YOLLANMAZ.
    - **Fikstür karşılaştırması `platform` HARİÇ:** `web_game_record.json` iki istemcinin AYNI satırı ürettiğini kanıtlıyor, ama `platform` tanımı gereği farklı olmak ZORUNDA — test onu ayırıp kalan 20 sütunu bayt bayt karşılaştırıyor ve ayrıca "iki taraf da yazıyor + değerler kümede + BİRBİRİNDEN farklı" diyor (sonuncusu olmadan port web'in sabitini kopyalasa test geçerdi).
    - **Doğrulama (canlı, hepsi rollback):** admin RPC gerçek admin JWT'siyle koşuldu (300 oyun, hepsi `bilinmiyor` — kolon yeni); bir yerel satıra `ios`, bir Canlı oyuna `android` yazılınca döküm İKİ kaynağı da doğru çözdü ve toplam korundu (298+1+1); RPC gerçek katılımcı kimliğiyle satırı açtı, geçersiz değerde satır değişmedi, katılımcı olmayanda hiç satır açılmadı; yetki matrisi ölçüldü (istemci `platform`'a INSERT var/SELECT yok, `online_game_clients` okunamıyor, `anon` admin RPC'sini çağıramıyor).

#### Cihaz tablosu — `device_visits`

  - **"Cihaz" tablosu artık HERKESİ sayıyor — `device_visits` (24 Ağustos 2026, `device_visits_all_users` migration'ı, kullanıcı isteği).** İlk turda (`guest_visits_os_breakdown`, aynı gün) yalnızca "Cihaz" tablosunun mobile/desktop kabalığı iOS/Android/masaüstüne ayrıştırılmıştı — hâlâ `guest_visits` üzerinden, yani hâlâ MİSAFİR-ONLY. Kullanıcı bunu sorguladı ("Logged in don't count? Don't we need all the data?") ve netleştirdi: *"Funnel'ın amacı değişik kaynaklardan gelen kişilerin hareketlerini takip etmekti… Bu tamamen misafir (girişsiz) datası. Cihaz datası ise gelen tüm insanların (girişli veya girişsiz) hangi cihazlardan, işletim sistemlerinden vb geldiğini görmek. Girişliler için kişisel bilgi olarak ilişkilendirilmeleri gerekmiyor. Anonim olsunlar."* — yani iki soru KASITLI olarak farklı kapsamlı: Kaynak Hunisi misafir-only KALMALI (22 Ağustos'ta tam bunun için daraltılmıştı, bkz. `source_funnel_guest_only`), Cihaz ise herkesi kapsamalı.
    - **`guest_visits`e DOKUNULMADI** — genişletmek RLS'ini (`guest_visits_insert_anon`, yalnızca `anon` rolü) değiştirmeyi ve huniyi üye trafiğiyle geri karıştırmayı gerektirirdi. Bunun yerine TAMAMEN AYRI, bağımsız bir tablo: `device_visits` — `game_starts`in aynı deseni (anonim `anon_id`, BİLEREK `user_id` YOK — anonim kodu hesapla aynı satırda birleştirmek `PrivacyModal` bölüm 6'nın "asla eşleştirilmez" taahhüdünü bozardı; okuma yalnızca yeni `admin_device_breakdown` RPC'sinden, client'a SELECT hiç açık değil).
    - **İKİ yazıcı, `guest_visits`in İKİ-yazarlı desenini birebir tekrarlıyor** ama BAĞIMSIZ bir günlük damgayla (`deviceVisitAlreadyLoggedToday`/`markDeviceVisitLoggedToday`, `visitTracking.ts`) — `misafirZiyaretiBildir`in damgasıyla PAYLAŞILSAYDI biri ötekini bastırabilirdi (ör. girişliyken atılan cihaz pingi misafir damgasını da doldurup o gün sonradan gerçekleşen girişsiz bir ziyareti huniden düşürürdü). (1) `main.tsx`'in karşılama-katmanı dalı (`cihazZiyaretiBildir`, düz `fetch`, Supabase SDK'sı DEĞİL — bundle boyutu gerekçesi `misafirZiyaretiBildir` ile aynı) — yalnızca App.tsx'in HİÇ mount olmadığı (henüz "uygulama moduna" geçmemiş) ziyaretçide çalışır. (2) `App.tsx`'in kendi effect'i (`logDeviceVisit`, `src/lib/api.ts`) — `authLoading` bitince, **`user` kontrolü OLMADAN** (yukarıdaki misafir-only effect'in hemen ALTINDA, bilerek AYRI bir effect — ikisi aynı efekte birleştirilmedi, biri `user`e bakıyor biri bakmıyor).
    - **`guest_visits.device_type`/`os_version`/`device_model` ve `admin_guest_device_breakdown` RPC'si SİLİNMEDİ** — `guest_visits`in kendi yazarları hiç değişmedi (hâlâ yazıyorlar), `fetchAdminGuestDeviceBreakdown`/`AdminGuestDeviceRow` da `api.ts`/`database.types.ts`'te duruyor, yalnızca AdminDashboard artık çağırmıyor (`fetchAdminPlatformBreakdown`'ın "kod duruyor, çağrılmıyor" hâliyle BİREBİR aynı desen — bkz. yukarıki madde). "Cihaz" tablosunun `rows` kaynağı `fetchAdminDeviceBreakdown`/`AdminDeviceBreakdownRow`'a, state adı `guestDevices`ten `deviceBreakdown`a çevrildi; "Mobil (eski)" satırı (yalnızca `guest_visits`in eski `pointer:coarse` döneminden kalma) yeni tabloda hiç oluşamayacağından etiket eşlemesinden düşürüldü.
    - **`?` popup'ı** artık huniyle bağını AÇIKÇA anlatıyor ("Kaynak Hunisi'nden BAĞIMSIZ — huni bilinçli olarak yalnızca misafir trafiğini izole ediyor, bu tablo o ayrımı hiç yapmadan herkesi sayıyor") — dokümanda kalsaydı ilk yanlış yorum ("neden iki yerde de misafir?" ya da tam tersi "neden funnel de üye içermiyor?") kaçınılmazdı (bkz. bu dosyanın "?" popup'larına taşınan açıklama kuralı, 17 Ağustos 2026).
    - **`PrivacyModal`/`legal_modals.dart` (§6, Çerezler ve Yerel Depolama) güncellendi** — cihaz/OS pinginin artık girişli ziyaretlerde de (yalnızca anonim `anon_id` ile, hiçbir hesap kimliğiyle eşleştirilmeden) atıldığı eklendi; tarih "24 Ağustos 2026"ya bir kez daha çekildi (`legal_text_test.dart` port ↔ web tarih eşitliğini zorluyor).
    - **Doğrulama sınırı:** bu ortamdan gerçek bir girişli oturumla `device_visits`e insert atılıp Realtime/RLS uçtan uca test edilemedi — yalnızca migration production'a uygulanıp `execute_sql` ile RLS/grant/fonksiyon tanımı doğrulandı (bkz. "Migration'lar" bölümündeki zorunlu akış); girişli bir hesapla gerçek bir ziyaretin `device_visits`e düştüğü kullanıcıdan bekleniyor.

## Kaynak Hunisi: "Bitiren Cihaz" (`finishers`) — 31 Ağustos 2026

Kullanıcı 28 Ağustos 2026'da sordu: *"Bitirenler kaç unique kişi? Ya da hepsi
farklı kişi mi?"* → *"Evet işlere ekle"*. Huninin "Başlayan" tarafında
`starters` (benzersiz cihaz) vardı, "Biten" tarafında karşılığı YOKTU.

**Neden yoktu — bir eksiklik değil, yazılı bir gizlilik kararıydı**
(`20260822043039_game_finishes_utm_source`): `game_finishes` `user_id`
TAŞIYOR ve yanına cihaz kodunu koymak Gizlilik Politikası 6. bölümdeki
*"anonim kod hesabınızla ASLA eşleştirilmez"* taahhüdünü bozardı.
`game_starts`te `anon_id` bulunabilmesinin sebebi tam tersi: o tablo hesap
kimliği hiç taşımıyor, yalnızca bir `is_guest` bayrağı var.

**Çözüm taahhüdü bozmuyor:** `anon_id` YALNIZCA `user_id` NULL iken yazılır.
İkisi aynı satırda hiçbir zaman bulunmadığından cihaz↔hesap eşlemesi doğmaz.
Huninin misafir sütunları zaten `user_id is null` filtreliyor, yani ölçü tam
da o satırlar için üretiliyor.

**İKİ KATMANLI zorlama, ve ikincisi bu projenin kendi dersi.** Backlog
"kısıt SQL'de zorlanmalı, yorumla değil" diyordu; uygulanan CHECK **artı**
bir BEFORE INSERT trigger:

| Katman | Ne yapar | Neden |
|---|---|---|
| Trigger | `user_id` doluyken `anon_id`i NULL'a çeker | Tek başına CHECK, ileride bir istemci ikisini birden yollarsa INSERT'i reddeder ve **bitiş telemetrisini kaybettirir** — gizliliği korurken ölçümü öldürür. Bu, kayıtlı bir hata sınıfı (`platform.dart`: *"bir telemetri alanı yüzünden oyun kaydı kaybolur"*) |
| CHECK | `anon_id is null or user_id is null` | Değişmezi doğrudan SQL'e karşı da kanıtlar; yoruma bırakılmaz |

Aynı "tek savunma hattı olmamalı" deseni `client_errors`ın `_mask_route`
trigger'ında zaten var.

**Canlıda ölçüldü (rollback'li, üretim tablosuna satır bırakmadan):** üyeli
bitişte `anon_id` → NULL, misafir bitişte korunuyor.

**Panelde: "Biten" yüzdesinin tabanı değişti.** Artık `finishers / starters`
— cihaz bölü cihaz. Oyun adedi üzerinden hesaplanan eski oran tek bir cihazın
açtığı onlarca oyunla çarpılabiliyordu: ölçüldü, 117 oyunun 64 cihazdan
geldiği bir pencerede **İKİ cihaz tek başına 47 oyun** başlatmıştı.

⚠ **"0%" DEĞİL "—"**. Kolon yeni ve geriye dönük doldurulamaz; eski
bitişlerde (ve damgalamayan istemcide — bugün Flutter portu) `finishers` 0
kalır. Orada "0%" yazmak *"hiçbir cihaz bitirmedi"* der, oysa gerçek *"cihaz
bilgisi yok"*. Bu yüzden `completionCell` ayrı bir fonksiyon: biten VAR ama
bitiren cihaz YOKSA "—". İkisi de 0 ise oran gerçekten 0'dır ve öyle yazılır.
(Uygulandığı gün canlıda TÜM satırlarda `finishers = 0`di — yani bu kural
olmasaydı panel ilk günden yanlış konuşurdu.)

**Gizlilik metni dörde çıktı.** 6. bölüm anonim kodun ÜÇ durumunu sayıyordu;
dördüncüsü eklendi (YZ oyununu bitirme, yalnızca girişsizken) ve "Bu üç
kaydın hiçbirinde hesap kimliğiniz YER ALMAZ" cümlesi *"Bu dört kaydın
hiçbirinde anonim kod ile hesap kimliğiniz BİR ARADA YER ALMAZ"* oldu — daha
dar ve daha doğru bir iddia. Web (`LegalContent.tsx`) + port
(`legal_modals.dart`) aynı PR'da, "Son güncelleme" tarihi ikisinde de
31 Ağustos 2026 (`legal_text_test.dart` bunu zorluyor).

**Port BUGÜN göndermiyor:** `anon_id`/`?ref=` damgalama katmanı porta hiç
girmedi (`games_api.dart`ın kendi notu), yani port satırları `finishes`e
girer `finishers`a girmez. Pratikte sapma yaratmıyor — port `utm_source`u da
null gönderdiğinden o satırlar zaten 'bilinmiyor' kaynağında toplanıyor ve
reklam kampanyalarının baktığı satırlarda yalnızca web var. Port damgalamayı
eklerse burası da güncellenmeli.

## Kaynak Hunisi: Kişi / Oyun görünümleri — 24 Eylül 2026

Kullanıcı sordu: *"Direkt başlayan 267, biten 204 ama yüzdeleri 6.4% ve
10.5% — biten yüzdesi nasıl daha yüksek olabilir?"* Veri doğruydu, sunum
yanlıştı: `% / Sayı` düğmesinin sayı kipi oyun ADEDİ, yüzde kipi CİHAZ
oranı gösteriyordu ve yüzdenin tabanı sütuna göre değişiyordu ("Başlayan" →
`starters / visitors`, "Biten" → `finishers / starters`). Canlıda ölçülen
(son 30 gün, `direkt`): 229 oyun 29 cihazdan, 172 bitiş yalnızca 4-5
cihazdan — oyun ile kişi arasında ~8 kat fark var, yan yana okunamazlar.

Kullanıcı kararı: *"Bence bu tablo elma armut karışmış. Burada görmek
istediğimiz hangi kaynaktan kaç kişi gelmiş, kaçı üye olmuş, kaçı oyun
başlatmış, kaçı oyun bitirmiş… Ayrıca başlayan, biten oyun ve ortalama oyun
(kişi başı) kolonları da olabilir alternatif olarak."*

- **`% / Sayı` → `Kişi / Oyun`.** Kişi: Gelen · Üye · Başlatan · Bitiren,
  her hücrede sayı + o satırın GELEN'ine göre yüzde (tek taban → soldan sağa
  okunan huni). Oyun: Başlayan Oyun · Biten Oyun · Oyun / Kişi
  (`starts / starters`).
- **RPC DEĞİŞMEDİ** (`admin_source_funnel`) — bütün sayılar zaten dönüyordu.
  CSV de aynı (ham, iki birim birden).
- **"—" kuralı korundu ve Başlatan'a da yayıldı:** oyun > 0 ama cihaz = 0
  ise "bilinmiyor". Port iki tarafa da `anon_id` yazmıyor (`app` satırı: 73
  oyun, 0 cihaz), bitiş tarafı 31 Ağustos'tan önce hiç yazmıyordu.

**Aynı gün ikinci tur — "Oynayan Üye" (`signup_players`, migration
`20260924125439_source_funnel_signup_players`).** Kullanıcı: *"arkadaş
davetinden gelen 31 kişinin 26'sı üye olmuş fakat 4'ü oyun başlatıp hiçbiri
bitirmemiş — bu mümkün mü?"* Mümkün: davetle gelen ÖNCE üye olur (isteği
kabul etmek hesap ister), SONRA oynar; misafir sütunları onu hiç görmez.
Ölçüldü (90 gün): 26 üyenin 17'si oynamış, 1.348 oyun.

- **Mevcut `players` KULLANILAMADI:** pencere OYUN tarihine uygulanıyor,
  yani pencerede oynayan eski üyeleri de sayıyor (30 gün Arkadaş: 6 üye /
  15 players → %250). Yeni kolon bir KOHORT: pencerede üye olanlardan
  bugüne kadar en az bir oyun (`games`, bitmiş) bitirmiş olan →
  `signup_players <= signups`.
- **Yüzdesinin tabanı ÜYE**, tablodaki tek istisna (öteki sütunlar Gelen'e
  göre) — "gelenlerin yüzde kaçı oynayan üye oldu" değil "üye olanların
  yüzde kaçı oynadı" sorusu soruldu.
- Dönüş tipi değiştiği için drop + create; `proacl` öncesi/sonrası birebir
  (`postgres, authenticated, service_role` — `anon` YOK), `security
  definer` + `search_path` elle geri kuruldu.

## Tanıtım Turu kartı (Onboarding Faz 5, 8 Eylül 2026)

Büyüme > Kullanıcı → Kaynak Hunisi'nin hemen altında. Kaynak
(`admin_tutorial_funnel`, `tutorial_events`) başına bir satır.

**Neden ayrı bir kart:** tanıtım bilerek bir "oyun" SAYILMIYOR —
`logGameStart` çağrılmıyor, `games` satırı açılmıyor, k-lig/istatistik
etkilenmiyor (bkz. `docs/decisions/onboarding.md`). Bunun bedeli, tanıtımın
Kaynak Hunisi'nin hiçbir adımında görünmemesiydi: özelliğin varlık gerekçesi
ölçülebilir bir iddiaydı (*"çoğu kişi okumuyor, sıkılıp çıkıyor"*) ve o
iddianın doğrulanacağı tek sayı yoktu.

**İki satır, bilerek ayrı:** `Otomatik` = kapı ilk oyunda açtı; `Tekrar` =
kullanıcı "Nasıl oynanır?" penceresinden kendi başlattı. Kendi isteğiyle
izleyen tanım gereği daha meraklıdır — tek satırda toplansalar `auto`
kitlesinin gerçek terk oranı yukarı çekilirdi.

**Sayı çifti 15 Eylül 2026'da TERS ÇEVRİLDİ:** `Başlatma`/`Bitirme`
sütunundaki büyük sayı artık ADET, parantezdeki soluk sayı BENZERSİZ CİHAZ;
oran (`Oran`) da ADET üzerinden. `Başlatma` sıfırsa oran `—` (aynı
"0% ≠ bilgi yok" kuralı).

**Neden çevrildi (kullanıcı sordu: *"sanki sadece parantez içindeki
rakamlar artıyor"*):** kartın ilk hâli `Kaynak Hunisi`'nin ayrımını
kopyalıyordu (büyük sayı cihaz, parantez adet) ve oranı CİHAZ üzerinden
hesaplıyordu — adet payda olsaydı tanıtımı iki kez açıp bir kez bitiren
cihaz oranı yapay olarak düşerdi diye. Ama port `anon_id` YAZMIYOR
(`games_api.dart` → `'anon_id': null`) ve `count(distinct anon_id)` NULL
saymaz: uygulamadan gelen her satır YALNIZCA parantezi büyütüyordu, yani
büyük sayı da oran da fiilen WEB-ONLY idi. Canlıdan ölçüldü (son 30 gün,
`tutorial_events`): `auto` için 13 başlangıç / 11 bitirme, bunların 11'i ve
10'u iOS'tan; kart `2 (13) · 1 (11) · %50` yazıyordu, gerçek bitirme
**%85**. Yani kartın var olma sebebi olan tek soru (*"açanların yüzde kaçı
bitiriyor"*) kitlenin %15'lik bir diliminden cevaplanıyordu.

**Adet paydasının bedeli kabul edildi:** aynı cihazda iki kez açıp bir kez
bitirmek oranı biraz düşürür. Kitlenin tamamını biraz gürültülü ölçmek,
%15'ini temiz ölçmeye yeğlendi. `starters`/`finishers` KALDI (parantez) —
port damgalamayı eklerse (ROADMAP → "Port anonim cihaz damgası") cihaz
paydasına geri dönülebilir ve bu paragraf güncellenmeli.

**Kartın asıl cevabı satırın altındaki sahne dökümü** (`skip_steps`, jsonb):
*bırakılan sahne: 1. (4) · 3. (1)*. "Atlayan var" bilgisi tek başına ne
yapılacağını söylemez; BAŞTA kaybediyorsa sorun metin/hız, SONDA
kaybediyorsa tanıtım uzun.

**Port `anon_id` göndermiyor** (`game_starts`taki aynı durum): port satırları
ADET'te sayılır, BENZERSİZ CİHAZ'da sayılmaz. `AdminTutorialFunnelRow` bunu
açıkça yazıyor; port damgalamayı eklerse burası da güncellenmeli. ⚠ Bu
"küçük bir sapma" DEĞİL — 15 Eylül 2026'da kartın oranını yanlış gösterdiği
ölçüldü (yukarı bkz.). Aynı boşluk `game_starts`ta çok daha büyük: son 30
günde 618 uygulama satırı (`android` 587 · `ios` 16 · `app-web` 15)
`anon_id` NULL taşıyor.

**Güncelleme (26 Eylül 2026, ROADMAP #30):** `game_starts` boşluğu #601 ile
kapandı; `tutorial_events` de artık 1.1.2'den itibaren `anon_id` yazıyor
(`logGameStart`ın aynı `DeviceStamp`'i). Sahaya 5 Ekim treniyle iner; 1.1.1
ve öncesi hâlâ NULL. **Cihaz paydasına dönüş BİLEREK ertelendi:** eski
paketler sahada durdukça cihaz paydası yine kitlenin bir kısmını görür.
Karar, 1.1.2'nin payı ölçülünce (`tutorial_events.app_version`) verilmeli;
dönülürse bu bölüm, `docs/decisions/onboarding.md` ve
`docs/testing-admin.md`'deki notlar birlikte güncellenmeli.

⚠ `skips` ile döküm toplamı EŞİT OLMAYABİLİR: sahne yazmayan bir istemcinin
satırı `skips`e girer, döküme girmez.

---

## Cihaz / Marka / Model / İşletim Sistemi tabloları (11-12 Eylül 2026)

Kullanıcı isteği, sözleri birebir: *"Admin kurulu cihaz da görebiliyor
muyuz? Iphone 17, 14, Samsung, vb. Onun için ayrı bir tablo mesela."*

**Yeni veri TOPLANMADI — biriken veri okunur hâle getirildi.**
`device_visits.device_model` ve `os_version` 24 Ağustos 2026'dan beri
yazılıyordu ve o migration'ın kendi yorumu ikisini de *"şimdilik hiçbir
admin ekranında gösterilmiyor"* diye işaretlemişti. Bu tur yalnızca iki
okuma RPC'si (`admin_device_model_breakdown`, `admin_os_version_breakdown`)
ve üç tablo ekledi. Yeni bir veri sınıfı toplanmadığı için
`TermsModal`/`PrivacyModal` ve mağaza beyanları **değişmedi** — toplansaydı
değişmeleri ZORUNLU olurdu.

### Önce ölçüldü, sonra yazıldı

Migration'ın kendi yorumu *"Android'de sık sık null (User-Agent reduction)"*
diyordu; doğruysa tablo baştan anlamsız olurdu. Canlıdan ölçüldü (son 90
gün, benzersiz ziyaretçi):

| | |
|---|---|
| Android modeli dolu | **546/613 ≈ %89** — korkulan olmamış |
| Farklı model kodu | **174** |
| Samsung (`SM-` öneki) | **428** (Android'in %78'i) |
| iOS modeli | yalnızca `iPhone`/`iPad` — tarayıcı gerçek modeli vermiyor |
| Masaüstü modeli | her zaman null |
| OS sürümü | çok temiz: Android 16 → 273 · Android 13 → 64 · iOS 18.7 → 28 |

### İki tablo TEK tabloya indi (11 Eylül 2026)

İlk sürümde "Cihaz Markası" ve "Cihaz Modeli" AYRI iki tabloydu. Kullanıcı
aynı gün: *"Cihazlara minik aşağı ok koy, tıklayınca açılsın ve model
kırılımını göstersin. Böyle çok uzun ve gereksiz detay oluyor. İstenirse
bakılsın."*

Haklı bir ölçüye dayanıyordu: canlıda **174 farklı model kodu** var, yani
ikinci tablo tek başına sayfanın en uzun bloğuydu ve çoğu satır 1 ziyaretçi
taşıyordu.

Artık tek tablo: **marka satırı + minik ok**, tıklayınca o markanın modelleri
altında açılıyor. Varsayılan KAPALI.

⚠ **Katlamak GİZLEMEK değil:** CSV marka ve modeli birlikte, DÜZ olarak
indiriyor — ekran kısaldı, veri kısalmadı.

⚠ **Yüzdeler açılan satırlarda da GENEL toplamın payı**, markanın değil.
Markanın payı olsaydı açık satırların yüzdeleri kapalı satırlarınkiyle
kıyaslanamazdı.

⚠ **`useState` erken `return`ün ÜSTÜNDE** — altına inseydi boş/yüklenen
durumda hook atlanır ve React #300 patlardı (`npm run verify-hook-order`
bu deponun kapısı, aynı PR'da koşuldu).

### Kod → pazarlama adı çevirisi BİLEREK yok

Tabloda duran değer `SM-A176B`, `24116RACCG` gibi bir iç model kodu.
"Galaxy A17" çevirisi elle bakımı gereken, her yeni cihazla bayatlayan bir
eşleme tablosu isterdi. Çevrilen tek şey **marka** (`src/utils/deviceLabels.ts`
→ `deviceBrand`), o da önekten: `SM-` → Samsung, `CLT-`/`JNY-` → Huawei,
sayıyla başlayanlar → Xiaomi. **Tanınmayan kod `Diğer`e düşer** — uydurma
bir marka atanmaz. Ham kod kendi tablosunda duruyor, yani hiçbir bilgi
gizlenmiyor.

⚠ Önek listesi "kapsamlı" DEĞİL, GÖRÜLENE dayanıyor. Kapısı
`npm run verify-device-labels` ve oradaki vakaların tamamı canlıdan çekilmiş
GERÇEK kodlar — uydurulmadı. Yeni bir kural eklenirken oraya da vaka
eklenir.

### Marka toplamı neden doğru

Satırlar (cihaz tipi × model) başına benzersiz ziyaretçi sayıyor; markaya
toplamak, aynı cihaz iki satırda görünürse şişerdi. Ölçüldü: model başına
benzersizlerin toplamı **788**, gerçek benzersiz **788**, birden fazla model
dizesi taşıyan cihaz **0**. Bir gün ayrışırsa belirtisi görünür: marka
tablosunun toplamı "Cihaz" tablosununkini AŞAR.

### İşletim sistemi de "Cihaz"ın ALTINA girdi (12 Eylül 2026)

Kullanıcı isteği, sözleri birebir: *"Admin ekranında işletim sistemi
kırılımlarını da cihaz altına alalım, ayrı tabloya gerek yok. Cihaz
markasında yaptığımız gibi Android oka basınca altında detayı görelim."*

Bir gün önce marka/model için verilen kararın aynısı, bu kez OS için:
"İşletim Sistemi" ayrı bir tablo olmaktan çıktı, **"Cihaz" tablosunun
satırları açılır oldu** (`DeviceOsTable`, `osBreakdown`). Sayfa üç uzun
tablodan ikiye indi; ok, hareket, girinti, `?` popup'ı ve düz CSV marka
tablosuyla BİREBİR aynı — yan yana duran iki ağacın farklı davranması
okuyanı durdururdu.

⚠ **Tek fark, ve bilerek: üst satırın sayısı alt toplamı DEĞİL.**
`brandBreakdown`da marka satırı modellerin toplamıdır; burada cihaz satırı
"Cihaz" tablosunun kendi RPC'sinden (`admin_device_breakdown`) gelir. Sebep
ölçüldü — canlı, son 90 gün, 12 Eylül 2026:

| Cihaz | "Cihaz" satırı | OS satırlarının toplamı |
|---|---|---|
| Android | 568 | 568 |
| Masaüstü | 132 | 132 |
| **iOS** | **91** | **92** |

Fark tek bir cihaz: pencere içinde iOS'u `26.5.2` → `26.6.1` güncellemiş,
yani iki sürüm satırında da benzersiz sayılıyor. Alt toplamı üst satır
yapmak "Cihaz" tablosunun (ve panelin en çok bakılan sayısının) değerini
sessizce şişirirdi; alt satırları kırpmak veriyi gizlerdi. Üçüncü yol
seçildi: **üst satır benzersiz ziyaretçi olarak kalır, fark ekranda
görünür durur**, `?` popup'ı da bunu yazıyor. Aynı davranış
`verify-device-labels`te canlıdan alınmış bu sayılarla kilitli.

⚠ **Sürüm sıralaması alfabetik DEĞİL** (`compareOsVersionDesc`): düz
`trCompare` "Android 9"u "Android 13"ün ÜSTÜNE koyardı ("1" < "9").
Sıralama önce ziyaretçi sayısı, eşitlikte sayısal ve YENİDEN ESKİYE;
sürümsüz satır her zaman en sonda.

⚠ **`?` popup'ı birleşti:** `isletim-sistemi` girdisi silindi, içeriği
(özellikle `iOS 10.15.7` uyarısı — aşağı bkz.) `cihaz` girdisine taşındı.
Tablo kalkarken açıklamasının kalması, panelde açıklaması olmayan bir
kavram bırakırdı.

### Yan bulgu — `iOS 10.15.7` bir iOS sürümü değil

"İşletim Sistemi" tablosu bir sınıflandırma hatasını da görünür kıldı:
`device_type='ios'` satırlarının 24'ünde `os_version = 10.15.7`, yani
macOS'un dondurulmuş sürüm dizesi. Masaüstü User-Agent'ı veren cihazlar
(iPad'in "Masaüstü site" modu, Mac) iOS kovasına düşüyor. **Düzeltilmedi**
— `getDeviceType`ı değiştirmek geçmiş verinin anlamını da kaydırırdı ve
kimse bu ayrımı bugüne kadar sormadı; tablo hatayı gizlemek yerine
gösteriyor (etiket platformu HER ZAMAN yazıyor, bu yüzden).

### Cihaz ağacı: Marka tablosu "Cihaz"la birleşti, model altına SÜRÜM girdi (7 Ekim 2026)

Kullanıcı isteği (sözleri birebir): *"Admin büyümedeki cihaz ve cihaz markası
tabloları birleşemez mi? Android → Marka → Model gibi"*, ardından *"Şu anda
zaten Samsung Android 13'te kaç kişi var. Modelin alt kırılımı olabilir"*.
**"Cihaz Markası" ayrı tablo olmaktan çıktı**; `DeviceOsTable` +
`DeviceBrandTable` tek `DeviceTreeTable` oldu (ağacı kuran saf fonksiyon
`deviceTree`, `src/utils/deviceLabels.ts`; `osBreakdown`/`brandBreakdown` onun
yapı taşı olarak duruyor).

```
Platform ▸ Marka ▸ Model ▸ İşletim sistemi sürümü
         ▸ Sürümler ▸ (platformun TÜM sürümleri, markadan bağımsız)
Masaüstü ▸ yalnızca sürümler (hiçbir tarayıcı model vermiyor)
```

- **Marka × sürüm ÇAPRAZI için yeni RPC:** `admin_device_model_os_breakdown`
  (`20261007053639`; platform × model × sürüm başına `count(distinct anon_id)`,
  aynı bot süzgeci, `proacl` kardeş fonksiyonlarla AYNI: `anon` yok). İki eski
  RPC ayrı sorular soruyor, çaprazı yalnızca tek satırda (`device_visits`)
  hesaplanabilir. Canlıda ilk ölçüm (30 gün): **Samsung + Android 13 = 70**.
- **"Sürümler" dalı bilerek duruyor:** "kaç kişi hâlâ eski Android'de?" sorusu
  markaya bakmadan buradan okunur; ağaçtan çıkarılsaydı o soru cevapsız kalırdı.
- ⚠ **Üst satır alt toplamın toplamı DEĞİL** (üç RPC, her biri kendi
  benzersizini sayıyor): platform → `admin_device_breakdown`, marka/model →
  `admin_device_model_breakdown`, model altındaki sürümler → yeni RPC. Aynı
  ziyaretçi pencerede OS güncellerse iki sürüm satırında görünür (canlıda 30
  gün: çapraz toplam **1655**, gerçek benzersiz **1648**). Yüzdeler GENEL
  toplamın payı (eski iki tablonun kuralı).
- **CSV ağacı DÜZ verir**, her satırda `Seviye` sütunu (platform · marka ·
  model · model-sürüm · platform-sürüm).
- Kapı: `npm run verify-device-labels` (12 yeni vaka: Samsung → model → Android
  13 toplamı, platformlar arası model karışmaması, masaüstünde marka yok…).
  Ekran görüntüsü doğrulaması: bileşen sahte veriyle gerçek tarayıcıda çizilip
  tıklandı (admin hesabı olmadığından canlı panel görülmedi).

### Aşama 2 — gerçek cihaz modeli (YAPILMADI)

*"iPhone 17 ↔ iPhone 14"* ayrımı **web'den çıkmaz**: Safari'nin
User-Agent'ı yalnızca `iPhone` diyor. Ancak kurulu uygulamadan ölçülebilir
(`device_info_plus` → iOS `utsname.machine`). Karar ve bedelleri
`docs/decisions/product-backlog.md`'de; App Store gönderimi kapıdayken
YAPILMADI, çünkü yeni veri sınıfı App Privacy/Data safety beyanlarını
yeniden açardı.

## Açılır tablolar + üç grafiğin kaldırılması (16 Eylül 2026)

Kullanıcı isteği, yedi madde hâlinde: *"Kaynak hunisini expandible ana
kategorilere getirip detayları altlarına topla · Sürüm dağılımını expandible
ana kategorilere getirip detayları altlarına topla · Kurulu sürümler datası
hatalı gibi. Düzelt onları da expandible kategori yap. · Arkadaşlık grafiğini
kaldır · Oyun sayısına genel, ios, android, web kırılımı ekleyebilir miyiz?
Terk genel olarak kalsın. · Oyun süresi grafiğini kaldır. YZ dengesi gibi
kutulara koyalım · Beğeni/Paylaşma grafiğini kaldıralım"*

Desen YENİ DEĞİL: "Cihaz" (12 Eylül) ve "Cihaz Markası" (11 Eylül) tabloları
zaten açılır. Bu tur o deseni panelin geri kalanına yaydı ve yolda iki
DOĞRULUK hatası çıkardı — asıl kayıt onlar.

### Gruplama kuralları tek bir saf dosyada

`src/utils/adminGroups.ts` (`deviceLabels.ts`in kardeşi) + `npm run
verify-admin-groups` (CI'da). Vakaların tamamı canlıdan alınmış GERÇEK
etiketler.

⚠ **`?ref=` etiketlerinin merkezî bir kaydı YOK** — pazarlama malzemesine elle
yazılıyor (`ig-bio`, `fb-reel`, `fb-btn`, …). Kural bu yüzden önek-bazlı:
`ig`/`instagram` → Instagram, `fb`/`facebook` → Facebook, `li`/`linkedin` →
LinkedIn (16 Eylül 2026'da eklendi; lansman turu dört etiket birden üretti:
`li-sayfa`, `li-profil`, `li-hakkinda`, `li-buton` — beşincisi `li-deneyim`
profil deneyim girişinde). **Önek eşleşmesi sınır karakteri arar** (`-`, `_`,
`.` ya da dize sonu); yoksa `fb` öneki `fbi`yi, `ig` öneki `ignore`u yutardı —
ve iki harflik `li` bunu daha da kritik yapıyor: `link`, `lig`, `liste`
LinkedIn DEĞİL, üçü de kapıda ölçülüyor. Tanınmayan etiket UYDURMA bir kanala
atanmaz, **Diğer**'de GÖRÜNÜR kalır — yeni bir kanal açılırsa (TikTok) fark
edilir.

⚠ **`direkt` ile `bilinmiyor` birleştirilmedi** — 16 Ağustos 2026'nın kararı
aynen duruyor: `direkt` = `?ref=` olmadan geliş, `bilinmiyor` = istemcinin hiç
damgalamaması (bugün Flutter portu).

⚠ **`verify-device-labels` aynı turda CI'a bağlandı.** 11 Eylül 2026'da
yazılmıştı ama hiçbir iş akışında koşmuyordu — yani bir gerileme yakalayacak
kapı vardı, kapıda kimse yoktu. Kardeş betiği eklerken fark edildi.

### Hata 1 — "Kurulu Sürümler" başlığı yalan söylüyordu

Kullanıcının *"datası hatalı gibi"* sezgisi doğruydu ama sorun sayıda değil
BAŞLIKTAYDI. Canlıda ölçüldü (16 Eylül 2026, son 30 gün):

| | |
|---|---|
| Tablonun gösterdiği | 8 kişi (ios 1.1.0 → 2, android 1.1.0 → 4, android 1.0.9 → 2) |
| Aynı pencerede android 1.1.0'dan oyun açılışı | **134** |

Sayılar doğruydu: tablo `push_tokens`tan besleniyor, yani **yalnızca giriş
yapmış VE bildirim izni vermiş** kişiyi görüyor. Ama "Kurulu Sürümler — Kişi"
başlığı "kaç kişide hangi sürüm KURULU" vaat ediyordu. Kullanıcı kararı:
**"Bildirim izni verenler yap"** — başlık artık ölçtüğü şeyi söylüyor, kapsam
`?` metninde ölçümüyle birlikte yazılı.

Ders: bir sayının "hatalı görünmesi" çoğu zaman sayının değil, ona verilen
ADIN hatası. Panelde bir tabloyu yeniden adlandırırken sorulacak soru "bu
başlık neyi vaat ediyor" olmalı.

### Hata 2 — platform/genel toplam istemcide TOPLANAMAZ

Tabloyu açılır yapmak platform düzeyinde bir sayı gerektiriyor ve o sayıyı
yaprakları toplayarak bulmak **yanlış**: değerler `count(distinct user_id)`,
yani iki telefonu olan (ya da pencere içinde sürüm atlayan) biri iki yaprakta
birden görünür ve toplamada İKİ KEZ sayılır.

Canlıda bugün kimse iki gruba birden düşmüyor, yani **eski TOPLAM tesadüfen
doğruydu**. Kural tesadüfe bırakılmadı: `admin_push_version_breakdown` artık
`grouping sets` ile üç düzeyi de (`surum` / `platform` / `toplam`) ayrı ayrı
`distinct` sayıyor ve satırın düzeyini `level` sütunuyla söylüyor.

⚠ **"Sürüm Dağılımı"nda durum FARKLI** — orada ölçü oyun AÇILIŞI, yani
toplanabilir; gruplar istemcide kuruluyor. İki tablo yan yana duruyor ve aynı
gövdeyi (`PlatformVersionTable`) paylaşıyor, bu yüzden toplam ÇAĞIRANDAN
parametre olarak alınıyor — bileşen asla kendi toplamasını yapmıyor.

⚠ Yan bulgu: RPC'nin `cihaz` sütunu **cihaz değil token SATIRI** sayıyor.
Uygulama yeniden kurulunca yeni satır açılıyor; canlıda tek bir iPhone 30
günde **5 satır** üretmişti. Hiçbir ekranda gösterilmiyor, adı tarihsel —
`AdminPushVersionRow`de bu notla birlikte duruyor.

### "Oyun Sayısı" platform kırılımı — kolon eklemek YETMEZDİ

`game_finishes` tablosunda `platform` kolonu YOKTU. Kolonu eklemek tek başına
bu depoda zaten denenmiş ve geri alınmış bir hata: "Platform" tablosu 15
Ağustos 2026'da tam bu yüzden kaldırılmıştı (337 oyunun 326'sı "Bilinmiyor").

Bu yüzden kolon **geriye dönük dolduruldu** — `games` tablosundan, `(user_id,
player_count, ±120 sn)` üçlüsüyle. Doldurmadan ÖNCE ölçüldü (1.468 satır):

| | |
|---|---|
| Doldurulabilen | **1.037** (çelişkili eşleşme: **0**) |
| Misafir — yapısal olarak bilinemez (`games` satırı hiç açılmaz) | 240 |
| 17 Ağustos 2026 öncesi — `games.platform` da yoktu | 191 |

Yani geçmişin **%71'i** kurtarıldı. Çelişkili eşleşme (aynı pencerede iki
FARKLI platform) NULL bırakılıyor — bugün sıfır vaka var ama kural ölçüme
değil sorgunun `n = 1` koşuluna yazıldı.

**Canlı oyunun platformu ayrı çözülüyor:** `online_game_clients`, ve yalnızca
oyunun TÜM istemcileri aynı platformdaysa. Karma bir oyunu tek bir platforma
yazmak uydurma olurdu — ölçüldü, **Canlı oyunların %40'ı karma** (34/85).

⚠ **Dört seri (Web/iOS/Android/Diğer) HER ZAMAN "Bitirilen"e TAM olarak
toplanır** — sunucunun değişmezi, canlıda doğrulandı (429+10+484+477 = 1400).
"Diğer" tam da bunun için var ve DÖRT farklı şeyi toplar (misafir · kolondan
önce · karma Canlı · şimdilik mobil uygulama); ayrım `?` metninde.
**"Teslim" bilerek kırılmadı** (kullanıcı kararı): terk bir platformun değil,
7 günlük/48 saatlik pencerenin sonucu.

⚠ **PORT İKİZİ `main`'DE DEĞİL.** Kullanıcı kararı (16 Eylül 2026, merge
anında): *"Pr aç merge et. Mobile dokunma"* — inceleme dondurması sürüyor ve
`mobile/app/**` altındaki tek bir dosya bile `main`'e girse `mobile-build.yml`
**yayınlar** (`mobile-latest` ezilir, TestFlight'a build gider). `games_api.dart`in
tek satırlık `'platform': currentPlatform` eklentisi bu yüzden ayrı bir PR'da
bekliyor (`claude/oyun-bitis-platform-port`).
**25 Eylül 2026:** o PR (#565) dondurma kalkınca merge edildi; bedel bir
sonraki mağaza paketi sahaya inene kadar sürer.

**Bunun ÖLÇÜLEBİLİR bedeli var ve gizlenmemeli:** o PR merge edilip yeni bir
mağaza paketi çıkana kadar **iOS/Android serileri yalnızca Canlı oyunları
sayar**; app'ten biten YZ oyunları "Diğer"e düşer. Bu yüzden ayrım üç yere
birden yazıldı — `?` metni, `AdminGameActivityPoint` doc'u ve `logGameFinish`in
yanı (`errorMessage.ts`in aynı durumdaki deseni). Panelde bir sayıyı
"bilinmiyor"dan ayırt edilemez hâlde bırakmak, bu depoda kaydı olan bir hata
sınıfı.

### "Oyun Süresi" grafikten kutulara — MEDYANLAR TOPLANMAZ

İstek sunumla ilgiliydi ama kaynağı da değiştirmek zorunda bıraktı: seri
KOVA BAŞINA medyan taşıyor ve kova medyanlarının medyanı (ya da son kova)
pencerenin medyanı DEĞİLDİR. Bu yüzden `admin_game_duration_summary` RPC'si
açıldı — tek satır, filtreleri seriyle **birebir aynı** (ikisi aynı ekranda
yan yana; gövde oradan kopyalandı, biri değişirse öteki de değişmeli).

Aynı gerekçe 16 Ağustos 2026'da ortalamadan medyana geçilirken de yaşanmıştı
(seriler tek bir `union`da birleştirilmişti) — aynı tuzağa ikinci kez
düşülmedi.

p90 artık "varsayılan kapalı bir seri" değil, dördüncü kutu: dört sayı bir
grafiği kalabalıklaştırmıyor.

### Kaldırılan iki grafik — RPC'ler DURUYOR

**Arkadaşlık** ve **Beğeni / Paylaşma** grafikleri kaldırıldı, kutuları kaldı.
İki serinin zaman içindeki şekli bir karar değiştirmiyordu; sorulan soru "kaç
arkadaşlık var / kaç beğeni var" ve onu kutular zaten yazıyor.

⚠ Sunucu RPC'leri (`admin_friend_activity_series`,
`admin_engagement_activity_series`) ve `api.ts`teki sarmalayıcıları **DURUYOR**
— yalnızca admin ekranı artık çağırmıyor. `fetchAdminPlatformBreakdown` ile
aynı bilinçli bekleme deseni; grafiği geri getirmek tek bileşenlik iş.

⚠ Kutuların sayıları **TÜM zamanlar**, üstteki periyot kombosuna bağlı DEĞİL
(`admin_friend_totals`/`admin_engagement_totals` parametresiz). Grafik
varken bu ayrım görünürdü (grafik pencereli, kutular değil); grafik kalkınca
görünmez oldu, bu yüzden `?` metinlerine AÇIKÇA yazıldı.

## Üyeler tablosuna "Onay" kolonu + onaylanmamış filtresi (16 Eylül 2026)

Kullanıcı isteği: *"üyeler tablosuna onay kolonu ekleyecektik"*. ROADMAP #9
("onaylanmamış filtresi", 23 Ağustos 2026'da onaylanmış ama kapsam dışı
bırakılmış) aynı işin öteki yarısıydı — filtre zaten bu kolon olmadan
kurulamıyordu, ikisi birlikte kapandı. Maddenin tam metni ve kapanış kaydı:
`docs/decisions/roadmap-arsiv-cilt-1.md`.

### Kolon neden `ConsentCell` kullanmıyor

Tablodaki öteki üç onay hücresi (`Koşullar`, `Pazarlama`, `E-posta
Bildirimi`) `ConsentCell` ile çiziliyor: "evet" yeşil, "hayır" SOLUK
(`text-muted`). O soluklaştırma bilinçli — orada "hayır" bir eksik değil,
**kullanıcının tercihi**.

Onay kolonunda durum tam tersi: onaysız hesap **48 saat içinde silinecek**,
yani bakılması gereken geçici bir durum. `Bekliyor` bu yüzden TURUNCU
(`text-orange`) ve `ConsentCell` bilerek kullanılmadı. Soluk bir "Hayır"
tam da görülmesi gereken satırı gizlerdi.

`Onaylı` tarafında onay TARİHİ `title`da duruyor (kolon dar); CSV'de ise
sütun ya tarihi ya `Bekliyor` yazıyor.

### Pencere yapısı gereği 48 SAAT — "boş liste" iyi haberdir

`sweep-unconfirmed-accounts` 48. saatte onaysız hesabı siliyor (zincirin
tamamı: `docs/decisions/friends.md` → "Onaylanmamış hesap süpürmesi").
Dolayısıyla bu kolonda `Bekliyor` görülen her satır **son iki günün**
kaydıdır.

Ölçüldü (16 Eylül 2026): 56 hesabın 52'si onaylı, 4'ü onaysız ve **dördü de
1 günden yeni**. Bu tesadüf değil, süpürmenin çalıştığının kanıtı —
⚠ **eskimiş bir "Bekliyor" satırı görmek bir ARIZA işaretidir.** Bu cümle
`?` metnine de yazıldı, çünkü kolonu okuyanın ilk refleksi "demek ki 4 kişi
kayıp" olur; asıl okuma "süpürme ayakta".

### Filtre — düğme yokken çizilmiyor

"Yalnızca onaylanmamışlar (N)" arama kutusunun altında ve **aramayla
BİRLİKTE** daraltıyor (önce arama, sonra onay) — "şu isim onaylamış mı?"
sorusu ancak böyle sorulabiliyor.

⚠ Onaysız hesap YOKKEN düğme hiç çizilmiyor: basılabilen ama hiçbir şey
yapmayan bir kontrol "bozuk" hissi verir (`DeviceOsTable`teki *"sürüm satırı
yoksa ok da yok"* kuralının aynısı). Sayı zaten düğmenin kendisinde.

⚠ Alt sayacın koşulu da düzeltildi: eskiden yalnızca ARAMA doluyken
`N / M üye` yazıyordu, filtre açıkken "Toplam N üye" demeye devam edip
ekrandaki satır sayısıyla çelişirdi. Koşul artık aramaya değil DARALTMAYA
bakıyor.

⚠ **Sıralama anahtarı EKLENMEDİ** — ROADMAP #9'un kendi kararı ve 21 Ağustos
2026'daki yedi-anahtar gerekçesiyle aynı: onaysızları toplamanın yolu
sıralama değil, filtre.

### ⚠ Beklenmeyen bulgu — drop+create `anon` grant'ini GERİ GETİRDİ

ROADMAP #9 "dönüş tipi değişince drop+create + grant'leri elle geri kur"
diyordu. Eksik olan şey bunun TERSİYDİ: canlıda drop+create sonrası ACL
`{postgres, ANON, authenticated, service_role}` çıktı — oysa öncesinde
`anon` YOKTU.

Supabase yeni fonksiyonlara varsayılan olarak `anon`a da execute veriyor ve
`revoke ... from public` **doğrudan verilmiş** bir grant'i düşürmüyor. Veri
sızmazdı (fonksiyon girişte `is_admin()` kontrol ediyor) ama bu depo yüzeyi
bilerek dar tutuyor (`revoke_anon_identity_leak` · `head_to_head_stats_revoke_anon`).
Ayrı bir migration'la geri alındı ve ACL merge öncesiyle birebir aynı
doğrulandı.

**Ders (kök `CLAUDE.md`'ye de yazıldı):** dönüş tipi değişen her fonksiyonda
drop+create'ten SONRA `proacl`i OKU. "Grant'leri geri kur" yetmiyor — geri
GELEN bir grant de olabiliyor.

## "Aktif Saatler" — günün ritmi (18 Eylül 2026)

Kullanıcı isteği: *"Admin oyun sayfasına Aktif Saatler bar grafiği eklemek
istiyorum. 2 saatlik dilimler olsun. Web, ios ve android kırılımları olursa
iyi olur. Oyun bitişleri baz alalım."*

Büyüme > Oyun sekmesinde, "Oyun Sayısı"nın hemen altında. İkisi de oyun
bitişlerini sayıyor ama farklı soruları yanıtlıyor: biri **zaman içindeki
hacmi**, öteki **günün içindeki ritmi**.

`admin_active_hours(p_days)` · `StackedBucketChart.tsx` · `AdminActiveHoursRow`

⚠ Bileşen 20 Eylül 2026'da `ActiveHoursChart.tsx`ten `StackedBucketChart.tsx`e
TAŞINDI ve kovadan bağımsız hale geldi — "Aktif Günler" aynı dosyayı
kullanıyor (aşağı bkz.).

### Kararlar

| Karar | Gerekçe |
|---|---|
| Kaynak `game_finishes` | MİSAFİR oyunlarını da kapsayan tek bitiş tablosu. `games`ten okunsaydı grafiğin misafir kolu tamamen kör kalırdı (`games` satırı yalnızca girişli kullanıcı için açılıyor) |
| Saat dilimi `Europe/Istanbul` | Deponun tamamının kuralı. Burada süs değil **metriğin kendisi**: UTC dağılımı 3 saat kaydırıp grafiği sessizce yanlış okuturdu |
| **Teslim satırları HARİÇ** | Teslim satırı 7 günlük/48 saatlik zaman aşımının DOLDUĞU anı taşır, bir insanın oyun bitirdiği anı değil. Dahil edilseydi dağılıma insan davranışıyla ilgisi olmayan bir saat deseni karışırdı. Son 30 günde **152 teslim / 1199 bitirilen** — %11, yuvarlama hatası değil |
| Kombolardan BAĞIMSIZ, sabit 30 gün | Kullanıcı kararı. Kendi `useEffect`'i var ve bağımlılık dizisi boş — yukarıdaki effect'e eklenseydi her kombo değişiminde gereksiz bir RPC daha koşardı |
| ~~Efsane TIKLANABİLİR DEĞİL~~ → **Efsane bir FİLTRE (2 Ekim 2026)** | Kullanıcı: *"üstteki legend'lara tıklayınca o kanalı filtrelese iyi olur"*. Eski gerekçe (segmentler `finished`e TAM toplanıyor, bir segmenti GİZLEMEK çubuğu yalan söyletirdi) hâlâ doğru — bu yüzden aç/kapa DEĞİL, tek kanala DARALTMA: süzülünce çubuk, y ekseni ve tooltip o kanalın değeri; "Bitirilen" toplamı ekrandan kalkar. Aynı rozet ya da "Tümü" geri açar. Tablo/CSV bilerek süzülmez. `GrowthChart`ın aç/kapa'sından hâlâ ayrı |
| "Diğer" en ÜSTTE | Bugün şişkin (aşağı bkz.); en üste konunca çubuğun TABANI kararlı kalıyor ve boşluk kapandıkça grafik alttan değil üstten inceliyor |

### Neden `GrowthChart` kullanılmadı

`GrowthChart` bir ZAMAN SERİSİ çizgi grafiği: x ekseni tarih
(`bucket: string`), etiketleri `toLocaleDateString` ile biçimliyor, serileri
üst üste BİNEN çizgiler olarak çiziyor. Buradaki soru başka: 12 sabit kova ve
segmentleri TOPLANAN tek bir çubuk. Zorlanarak uydurulsaydı tarih
biçimlendirmesi de çizgi mantığı da yolda bozulurdu. Görsel dil yine de
birebir aynı (viewBox, kenar boşlukları, ızgara/metin renkleri, CSV + Tablo
Görünümü + `?` üçlüsü, padding-top oranı tekniği).

**Tek bilinçli sapma — `niceCeil`'in merdiveni.** `GrowthChart` 1·2·5·10
kullanıyor; burada 1·1,5·2·2,5·3·4·5·6·8·10. Sebep grafik türü: çizgi
ŞEKİLDEN okunur, çubuk YÜKSEKLİKTEN. Kaba merdivende 236'lık tepe 500'e
yuvarlanıyordu ve en yüksek çubuk çizim alanının **%47**'sinde kalıyordu —
gerçek 30 günlük veriyle ekran görüntüsü alınarak ölçüldü. İnce merdivende
aynı tepe 250'ye yuvarlanıyor: **%94**.

### ⚠ Platform kırılımı bugün YARIM — geçici ve beklenen

`game_finishes.platform` damgasını **yalnızca web istemcisi** yazıyor;
portun aynı satırı (`games_api.dart`) inceleme dondurması yüzünden AYRI bir
PR'da bekliyor (#565). Canlıda ölçüldü (18 Eylül 2026):

| Gün | web | android | ios | boş |
|---|---|---|---|---|
| 17 Eyl | 35 | 0 | 0 | **54** |
| 15 Eyl | 9 | 21 | 5 | 5 |

android/ios 16 Eylül'de sıfırlandı. ⚠ **Öncesindeki android/ios satırları
CANLI VERİ DEĞİL** — `20260916054513`'ün `games`ten geriye doldurduğu
satırlar. O PR merge edilip yeni mağaza paketi dağılana kadar app'ten biten
oyunlar "Diğer"e düşer.

**Toplam çubuk yüksekliği bundan ETKİLENMEZ** — yalnızca rengin dağılımı
eksik. Grafiğin asıl sorusu (günün hangi saatinde oynanıyor) bugün de doğru
cevaplanıyor.

⚠ "Diğer"in tanımı `admin_game_activity_series` ile BİREBİR aynı tutuldu
(`platform is null or platform = 'app-web'`). İki grafik aynı sekmede yan
yana; kovaların anlamı ayrışırsa sayılar birbirini tutmaz.

### SQL tuzağı — `left join`de `count(*)` boş kovayı 1 gösterir

12 dilim `generate_series` ile HER ZAMAN üretiliyor (boş saatler 0 olarak
gelmeli, eksik satır olarak değil — yoksa çubuklar kayar). Ama `left join`
sonrası eşleşme olmayan dilim için `count(*)` **1** döndürür. İki yerde
tuzağa düşülebilirdi ve ikisi de kapatıldı:

- `finished` → `count(*)` değil **`count(b.hour_start)`**.
- "Diğer" filtresi → `b.platform is null` tek başına YETMEZ (eşleşmeyen
  dilimde de doğrudur); filtreye **`b.hour_start is not null`** şartı eklendi.

Değişmez canlıda 12 dilimde de doğrulandı: web + ios + android + other =
finished.

### Başlıkta "(Son 30 Gün)" — 30 Eylül 2026

Kullanıcı bildirdi: *"üst kısımdaki 30/90 gün filtresi değişince veriler
değişmiyor sanki"*. Filtre çalışıyordu (canlıda admin kimliğiyle ölçüldü:
`admin_game_duration_summary` 30 gün → 1.534, 90 gün → 2.244 oyun; seri 30 ↔
90 kova). Yanılgı, sabit pencereli üç panelin ikisinde pencerenin yalnızca
`?` açıklamasında yazmasıydı — "Oyun Dağılımı (Son 30 Gün)" gibi. "Aktif
Saatler" ve "Aktif Günler" başlıkları da artık "(Son 30 Gün)" taşıyor.
**Kural:** kombolara BAĞLI OLMAYAN bir panel, penceresini BAŞLIĞINDA söyler.

## "Aktif Günler" — haftanın ritmi (20 Eylül 2026)

Kullanıcı isteği: *"Admin oyunda saatler gibi Aktif Günler bar chartı da
koyabilir miyiz?"*

Büyüme > Oyun sekmesinde, "Aktif Saatler"in hemen altında. Üçlü artık şöyle
okunuyor: **Oyun Sayısı** = zaman içindeki hacim · **Aktif Saatler** = günün
içindeki ritim · **Aktif Günler** = haftanın içindeki ritim.

`admin_active_days(p_days)` · `StackedBucketChart.tsx` · `AdminActiveDaysRow`
(migration `20260920151346_admin_active_days`)

### Bu bir İKİZ — ve ikizliği korumak kuralın kendisi

"Aktif Saatler"in TÜM kararları (kaynak `game_finishes` · saat dilimi
`Europe/Istanbul` · teslim satırları hariç · kombolardan bağımsız sabit 30
gün · efsane tek kanala süzer (2 Ekim 2026) · "Diğer" en üstte · `niceCeil`'in ince merdiveni)
buraya **aynen** geçti. Yukarıdaki bölümdeki tablo tekrar edilmiyor; iki
grafik aynı sekmede yan yana duruyor ve bir karar değişirse **İKİSİ
BİRLİKTE** değişmeli.

**Değişmez, canlıda ölçüldü (20 Eylül 2026):**

```
ham pencere (30 gün, teslim hariç) = 1279
saat kovalarının toplamı           = 1279
gün kovalarının toplamı            = 1279
```

Bu üç sayı ayrışırsa kovalardan biri sessizce başka bir popülasyonu
sayıyordur. Kontrol listesine de girdi (`docs/testing-admin.md` §9.20).

İlk ölçümün gün dağılımı: Pzt 191 · Sal 158 · Çar 154 · **Per 234** · Cum 179
· Cmt 199 · Paz 164. Yedi günün hepsinde `web + ios + android + other =
finished` doğrulandı.

### `isodow`, `dow` DEĞİL

Postgres'in `extract(dow)`u **0 = Pazar** ile başlar. Onunla çizilen grafik
Türkçe bir panelde haftayı Pazar'dan açar ve **hafta sonu çubukları grafiğin
iki ucuna dağılır** (Pazar en solda, Cumartesi en sağda) — "hafta sonu daha
mı yoğun" sorusu grafiğe bakılarak cevaplanamaz hale gelir. `isodow`
(1 = Pazartesi … 7 = Pazar) ile Cmt+Paz yan yana, sağ uçta duruyor.

### Teslim kuralının gerekçesi burada DAHA GÜÇLÜ

Saat kovasında teslim satırlarını dışarıda bırakmanın sebebi "zaman aşımının
dolduğu an insan davranışı değil"di. Gün kovasında aynı satır **daha zararlı**:
7 günlük terk-edilme gecikmesi haftanın gününü **KORUR** (7 ≡ 0 mod 7), yani
her teslim, terk edildiği günün kovasına düşer ve dağılıma insan
davranışıyla ilgisi olmayan, birebir kopyalanmış ikinci bir desen bindirir.
%11'lik bir kirlilik burada gürültü değil, sistematik sapma olurdu.

### İkinci bir bileşen YAZILMADI

`ActiveHoursChart.tsx` → `StackedBucketChart.tsx` olarak taşındı ve kovadan
bağımsız hale getirildi (`bucketKey` · `bucketLabel` · `axisLabel` ·
`bucketHeader` prop'ları). Kopyalanmış 300 satırlık ikinci bir çizim kodu,
bu depoda tam olarak cezalandırılan şeydi — `Setup.tsx` ile
`LiveGamesTab.tsx`in aynı kartı ayrışmış ve kullanıcı ikisini iki sekmede
yan yana görmüştü (kök `CLAUDE.md`, eş-dosya tablosu).

Seri sabiti de TEK: `ACTIVE_HOURS_SERIES` → **`FINISH_PLATFORM_SERIES`**.
İkiye ayrılsaydı "Web" iki grafikte iki renge kayabilir ve yan yana duran iki
çubuk okunamaz hale gelirdi.

**Kova sözlükleri bilerek bileşenin yanında** (`StackedBucketChart.tsx`
altı): grafiğin genel olması etiket kurallarının dağılması anlamına gelmesin.
Gün adları **elde** yazılı, `toLocaleDateString('tr-TR', { weekday })` ile
DEĞİL — o yol bir tarih nesnesi uydurmayı ve tarayıcının ICU verisine
güvenmeyi gerektirirdi; aynı panelde iki tarayıcıda iki farklı kısaltma
çıkabilirdi.

### Eksen etiketleri: saatte atlanır, günde atlanmaz

`axisLabel` `null` dönerse o kova etiketsiz çizilir. Saat ekseninde 12 etiket
640 px'de kalabalık, o yüzden yalnızca dört saatlik adımlar yazılıyor; gün
ekseninde yedi kısaltma (Pzt…Paz) rahat sığdığından **hiçbiri atlanmıyor**.

## Oyun Dağılımı — iki pasta, tek RPC (22 Eylül 2026)

Kullanıcı isteği, birebir: *"Admin Oyun altına 2 pie chart yanyana.
1. Yapay zeka vs Arkadaşınla  2. 2 player vs 4 player (biten count)"*

`admin_game_mix(p_days)` · `SplitPieChart.tsx` · `AdminGameMix`

Yeri: Büyüme > Oyun, "Oyun Süresi (Medyan)" ile "Beğeni / Paylaşma"
arasında. Üstündeki dört panel (Oyun Sayısı · Aktif Saatler · Aktif Günler ·
Oyun Süresi) hep AYNI kümeyi — pencerede biten oyunları — farklı eksenlerden
anlatıyor; pastalar o dizinin son halkası: *o oyunlar NEYDİ*.

### Tek RPC, çünkü toplamlar tutmak zorunda

İki pasta aynı popülasyonu iki farklı eksende bölüyor, yani
`ai_finished + friend_finished` ile `p2_finished + p4_finished` **eşit olmak
zorunda**. İki ayrı RPC olsaydı pencereler sessizce ayrışabilirdi — Aktif
Saatler ↔ Aktif Günler için yazılmış kuralın aynısı, burada daha bağlayıcı
çünkü iki pasta tek satırda, yan yana.

"Biten" tanımı `admin_game_activity_series`in `games_finished`iyle birebir:
yerel taraf `game_finishes`ten `not ended_by_surrender`, canlı taraf
`games`ten `online_game_id` **başına tekilleştirilmiş** ve
`not bool_or(surrendered)`. Teslimle biten oyun hiçbir dilimde sayılmaz.

⚠ **`online_game_states` JOIN'i süs değil:** seri RPC'si canlı oyunları o
join'in içinden sayıyor. Düşürülürse state satırı olmayan bir canlı oyun
pastada görünür, grafikte görünmez — fark "biten oyun" sayısında sessiz bir
sapma olarak kalır.

### "Arkadaşınla" OYUN TİPİDİR, "rakip insandı" DEĞİL

Canlı bir oyunun boş koltuğu YZ ile doldurulabiliyor — **22 Eylül 2026'da
canlıdan sayıldı: 4 kişilik 8 canlı oyunun 5'inde bir `{"type":"ai"}` koltuğu
var.** Ayrım, oyunun Setup'ta hangi sekmeden başlatıldığıdır — üçüncü bir terim
üretilmedi.

**Etiket 22 Eylül 2026'da "Yapay Zeka ile" → "Yapay Zeka" olarak kısaldı**
(kullanıcı: *"uzama sorunu kalksın"*) — dar telefonda efsane satırı iki satıra
sarıyordu. Kısaltma tesadüfen bir tutarlılık da kazandırdı: aynı sekmedeki
**Kaynak** kombosu zaten `Toplam · Canlı · Yapay Zeka` diyor, yani pastanın
sol dilimi artık kombonun kelimesiyle birebir aynı.

⚠ **Sağ dilimde bu hizalama YOK ve bu bilinçli:** kombo "Canlı" derken pasta
"Arkadaşınla" diyor (kullanıcının istediği kelime, Setup'ın sekme adı). İkisi
AYNI ayrımı iki kelimeyle anlatıyor; birleştirilecekse ikisi BİRLİKTE
değişmeli. Sarma güvenliği (`break-words`) yine de duruyor — etiket bir gün
uzarsa kırpılmak yerine sarar. *"Rakiplerin kaçı insandı"* başka bir soru ve
`online_games.slots` okunmasını gerektirir; bu RPC onu yanıtlamaz. `?`
rozetinin metni bunu açıkça yazıyor.

### Üçüncü sütun ölçüm değil, sağlama

`game_finishes.player_count`te CHECK **yok** (`games`/`online_games`te var —
2 ya da 4). Bir gün 3 kişilik bir satır düşerse ikinci pasta onu sessizce
yutardı. `finished_total` ayrıca döndüğünden pastaların altındaki satır
`2 + 4 <> toplam` durumunu ekranda söylüyor.

### Pencere sabit, kombolara bağlı DEĞİL

Aktif Saatler/Günler ile aynı karar (`p_days`, varsayılan 30, ayrı effect,
boş bağımlılık dizisi) ama gerekçe burada daha güçlü: **pastaların kırdığı
boyutlar, üstteki kombolarla aynı boyutlar.** Kaynak "Canlı" seçiliyken
soldaki pasta %100 tek dilime, "2 kişilik" seçiliyken sağdaki pasta tek
dilime düşerdi — yani filtre, grafiğin ölçtüğü şeyi yok ederdi.

### Pasta bilinçli bir seçim (ve bilinen itiraz)

İki dilimlik pasta, veri görselleştirme literatüründe yığılmış tek çubuğa
göre zayıf bir formdur — açı, uzunluktan zor okunur. Burada yine de pasta:
kullanıcı açıkça pasta istedi ve soru *"kabaca hangi oranda"* düzeyinde.
Okunabilirlik iki ek kanalla kurtarılıyor: dilimin İÇİNDE yüzde (yalnızca
≥%8 dilimlerde — altında etiket komşusuna biner) ve altında etiket + **ham
sayı**.

**Renkler yeniden seçilmedi:** `USER_SERIES`/`ACTIVE_PLAYER_SERIES`in
mavi+amber çifti (protan ΔE 27,0 · tritan 28,8 · normal 32,9). İki pasta da
aynı çifti kullanıyor çünkü yan yana duruyorlar ve her birinin KENDİ efsanesi
var — renk, pastalar arasında değil pastanın içinde anlam taşır.

⚠ **Amberin panel zeminine (`bg-panel` #F5F7FA) kontrastı 2,97:1**, yani 3:1
eşiğinin hemen altında (ölçüldü). Renk tek başına taşıyıcı olamaz: yüzde
dilimin içinde, etiket ve ham sayı efsanede yazıyor, dilimler arasında 2px
zemin boşluğu var — sınır renkten değil boşluktan okunuyor.

### Efsanede KIRPMA yok

İlk sürüm `truncate` kullanıyordu; önizlemede ölçüldü: iki pasta dar bir
telefonda ~150px sütuna düşüyor ve orada *"Yapay …"* ile *"Arkadaşı…"* ayırt
edilemiyordu. Etiket artık sarıyor — satırın iki satıra çıkması, etiketin
okunamamasından iyi. Etiketin kendisi de kısaldı (yukarı bkz.), yani sarma
artık normal değil SON ÇARE.

## Ziyaretçi Yolculuğu — web'de "nerede ayrıldı" (23 Eylül 2026)

Kullanıcı isteği: *"Bizim web tarafında bounce rate'leri görmemiz lazım.
Ziyaretçiler hangi noktalarda bounce ediyor."* Büyüme > Kullanıcı →
Kaynak Hunisi'nin hemen üstünde. Yazan `src/utils/webJourney.ts`, sunucu
`web_sessions` + `record_web_session` / `admin_web_journey`
(`20260923103044_web_sessions_journey.sql`), kapı `npm run verify-web-journey`.

### 30 Eylül 2026 — "Uygulamaya geçti" gizlendi, "Tanıtımı atladı" eklendi

Kullanıcı soruları (ekran: Yeni, son 30 gün) ve canlıdan cevapları:

- *"Uygulamaya geçti ile uygulama açıldı aynı değil mi?"* — pratikte evet:
  53 = 53, geçip açılmayan 0 (tüm oturumlarda da 0). `landing_cta` kartta
  GİZLİ (`JOURNEY_HIDDEN`), veri toplanmaya DEVAM ediyor.
- *"53 açtı, neden 24 tanıtım?"* — tanıtım uygulama açılınca değil, Setup'ta
  "Oyna"ya basınca açılır. 29'un 16'sı oynamadan mağazaya, 3'ü girişe
  gitmiş, 9'u hiçbir şeye basmadan çıkmış (asıl kayıp).
- *"24 açtı 13 bitirdi — 11 atladı mı?"* — 6'sı ATLAYIP oyuna geçmiş
  (19 = 13 + 6), 5'i tanıtımda ayrılmış (4 gitti, 1 mağaza). Atlayanlar
  hiçbir satırda görünmüyordu → türetilmiş **`tutorial_skip`** satırı
  (`20260930110120_admin_web_journey_tutorial_skip.sql`): sunucu okuma
  anında hesaplar (tutorial_start ∧ game_start ∧ ¬tutorial_done), istemci
  GÖNDERMEZ, `v_steps`/`JOURNEY_STEPS` DEĞİŞMEDİ; `left_here` 0, kartta
  Ayrılan/Ayrılma "—" (`JOURNEY_INFO`), en yüksek ayrılma vurgusuna girmez.
- *"Oyun başlatan 19'dan 3 gitti, neden 16 değil 15?"* — hamle yapmayan
  4'ün 1'i mağazaya/kayda gitmiş; Ayrılan EN İLERİ adıma göre sayıldığı
  için o 1 sonraki satırda. Kart düz bir huni değil.
- *"Oyun bitti'de ayrılan 3 gitti mi?"* — bitirdikten sonra kayıt/giriş/
  mağaza yok; sekmeyi kapattı mı, aynı sekmede tekrar mı oynadı AYIRT
  EDİLEMEZ (sekme başına tek satır, ikinci oyun yeni adım yazmaz).

### Neden vardı

Mevcut tablolar huninin UÇLARINI görüyordu, ARASINI görmüyordu. Canlıdan
ölçüldü (21-23 Eylül, 34 web cihazı): masaüstündeki 14 cihazın hiçbiri oyun
başlatmamıştı, ama karşılama sayfasında mı yoksa kurulum ekranında mı
çıktıkları BİLİNEMİYORDU. 8 başlangıçtan 1'i bitmişti, ama öteki 7'nin
ilk hamlede mi yoksa 15. dakikada mı bıraktığı BİLİNEMİYORDU.

### Şekil: sekme başına tek satır

Her yeni adımda ve sekme gizlenirken (`visibilitychange`/`pagehide`) aynı
satır güncellenir. `steps` ulaşılan adımların KÜMESİ, `last_step` ise
kronolojik olarak SON adım, yani "burada ayrıldı". Kart adım başına Ulaşan /
Ayrılan / Ayrılma % / medyan süre gösterir ve en çok kaybettiren adımı
kırmızıyla vurgular. Karşılamada ayrılanlar için medyan kaydırma derinliği
ayrıca yazılır (`#karsilama` kendi kaydırma kabı, belge değil).

### Kimlik yok (kullanıcı kararı: *"Gizlilik metnine dokunmadan başla"*)

`anon_id` ve `user_id` yok. Satır kodu sekmeye özel bir koddur
(`sessionStorage`), sekme kapanınca silinir. `signup_events` ile aynı duruş:
gizlilik metni anonim kodun gittiği durumları SAYIYOR, bu tablo o kodu
taşımadığı için listeye madde eklemiyor. Bedeli: ölçü KİŞİ değil OTURUM
bazlıdır. Kişi bazlı huni gerekirse metin değişikliği (#33 ile birlikte) +
port kopyası gerekir, yani iş dondurma sonrasına kalır.

### Tuzaklar (kodda da yazılı)

- **Adımlı pingler SIRAYLA gider** (tek bir promise zinciri). `landing_cta`
  ile `app` milisaniyeler içinde ateşleniyor, sunucu da `last_step`i geliş
  sırasıyla yazıyor. Paralel gitseler ziyaretçiyi yanlış adımda "ayrılmış"
  gösterirdi. Adımsız pingler `last_step`e dokunmadığı için sıra beklemez.
- **Auth olayı ↔ AuthModal yarışı:** giriş/kayıt sonrası `useAuth` olayı
  AuthModal'ın `login`/`signup_done` çağrısından önce gelebiliyor. Oturum
  "üye" olunca adım yazımı durur, ama bu İKİ kapanış adımı yine geçer.
- **Hamle adımları yalnızca bu sekmede BAŞLATILAN oyunu sayar.** Kayıttan
  devam ettirilen oyunun eski hamleleri sayılmaz (`journeyGameRef`, `App.tsx`).
- **Tablo istemciye kapalı:** RLS açık, politika yok, `anon`/`authenticated`
  grant'leri revoke edildi. Yazma yalnızca security definer RPC'den (upsert
  için select+update vermek, herkesin başkasının satırını okuması demekti).
  Bir günden eski satır güncellenmez. Canlıda ölçüldü: `anon` yalnızca
  `record_web_session`i çağırabiliyor, admin RPC'sinde `anon` yok.
- `navigator.webdriver` taşıyan tarayıcılar sayılmaz (botlar + Playwright).
- **Adım listesi İKİ yerde:** `JOURNEY_STEPS` ↔ migration'daki iki `v_steps`.
  `verify-web-journey` üçünü sıra dahil karşılaştırır. Yeni adım ekleyen
  ikisini birden güncellemeli, yoksa sunucu adımı SESSİZCE yok sayar.

### Yeni ↔ Dönen süzgeci (aynı gün, `20260923135848_admin_web_journey_entry_filter.sql`)

Karta düşen İLK gerçek satır bir Android web misafiriydi: app → oyun → 5.
hamle → oyun bitti, 594 sn. Kullanıcı fark etti: *"önceki android test
grubundan düzenli oyuncu olmalı çünkü android hala Play Store'da yok."*
Canlıdan doğrulandı: aynı cihaz 22 Ağustos'tan beri 205 oyunu MİSAFİR
olarak başlatmış. Yani "misafir" iki ayrı kitleyi birleştiriyordu: bounce
sorusunun konusu olan YENİ ziyaretçi ve hesapsız düzenli oyuncu. İkincisi
uzun oyunlarıyla "oyun bitti" payını şişirip yeni gelenin kaybını gizler.

**Veri zaten vardı:** `web_sessions.entry`. Karşılama sayfası yalnızca ilk
kez gelene gösteriliyor, bu yüzden `landing` = yeni, `app` = karşılama
atlandı. Kartın varsayılanı **Yeni**. Yazan tarafa dokunulmadı, geçmiş
satırlar da doğru ayrılıyor.

⚠ **`app` ≠ "dönen", birebir değil.** Kapı (`scripts/landing-plugin.js` →
`kapiScript`) karşılamayı şunlarda da atlıyor: `/` dışındaki her yol
(paylaşılan oyun `/game/:id`, davet `/davet/:token`, yani linkle gelen YENİ
ziyaretçi) ve ana ekrana eklenmiş PWA. Tersi de var: `?tanitim=1` dönen
kullanıcıya karşılamayı bilerek yeniden gösteriyor. Etiket bu yüzden `?`
metninde açıklanıyor. Linkle gelen yeniyi ayırmak gerekirse satıra giriş
YOLU yazılmalı (bugün yazılmıyor).

`p_entry` bir parametre EKLEMESİ olduğu için eski `(integer, text)` imzası
`drop` edildi. `proacl` sonrasında okundu ve öncekiyle aynı çıktı
(`authenticated` + `service_role`, `anon` YOK). Eski istemci iki
parametreyle çağırıyor, üçüncünün varsayılanı `null` olduğu için yayın
sırası önemsiz. `verify-web-journey` artık adım dizisi taşıyan İKİ
migration'ı da okuyor.


### Görünmeyen sayfa sayılmaz — 31. saniye yığılması (2 Ekim 2026)

Kullanıcı: *"Web'e gelenlerin %95'i bounce ediyor, iOS 59, Android 62 —
Web'de bir sorun var."* Canlıdan, son 30 gün, "Yeni" (karşılama) oturumları:

| Cihaz | Oturum | Karşılamada ayrılan | 31-33 sn yığılması | Yığılmasız |
|---|---|---|---|---|
| Masaüstü | 25 | %92 | 7 | %89 |
| iOS | 117 | %59 | 7 | %56 |
| Android | 448 | %62 | **133** | **%46** |

- **Sayfada hata YOK:** masaüstü derlemesi açıldı, "Hemen Oyna" Setup'a
  geçiyor, konsol temiz. "Web %95" = MASAÜSTÜ ve 30 günde 25 oturum; 7'si
  27-28 Eylül'de (Meta kampanyalarının kurulduğu gün, büyük olasılıkla
  inceleme robotları — 30 Eylül'den beri bot UA'ları zaten süzülüyor), kalanı
  telefon uygulaması reklamına bilgisayardan tıklayan ya da FB/LI paylaşım
  linkiyle gelen. Önerilen: Meta'da masaüstü yerleşimini kapatmak (kullanıcı
  kararı bekliyor; organik masaüstü verisi bundan etkilenmez).
- **Android'in üçte biri ölçüm artefaktı:** "ayrılma" süresi TAM 31-33 sn,
  kaydırma ilk ekran (~%18), 30. saniyede SIFIR, 31-32'de 124 oturum —
  insan dağılımı böyle yığılmaz. 133'ün 133'ü Meta/Instagram etiketli,
  ilki 28 Eylül. Hipotez: uygulama içi tarayıcı reklamın sayfasını tıklamadan
  ÖNCE arka planda yüklüyor, açılmazsa ~30 sn sonra atıyor.
- **Düzeltme:** `src/utils/pageVisible.ts` (`whenPageVisible`). Yolculuk
  (`webJourney.ts` → olaylar sayfa görününce SIRAYLA işlenir, süre görünme
  anından sayılır), Huni v2'nin `land`/`visit`i (`funnelOpen` — kanal kararı
  ve `writeLand` HÂLÂ yüklemede, yalnızca ağ gönderimi bekler; görünmeden
  kapanırsa `sent:false` kalır, gerçek açılış aynı kanalla gönderir) ve iki
  eski sayaç (`guest_visits`/`device_visits`, `main.tsx` + `App.tsx`)
  sayfa hiç görünmeden HİÇBİR ŞEY göndermez. Tarayıcıda üç senaryo ölçüldü
  (sahte uç, mobil UA): görünür açılış → hemen; gizli açılıp 3 sn sonra
  görünen → 3,7 sn'de hepsi, yolculuk süresi 2 sn (5 değil); hiç görünmeyen
  → **0 istek**.
- ⚠ **Doğrulama (SONUÇ aşağıda: 12 Ekim'de yığılma kaybolmadı):** düzeltme canlıya çıktıktan sonra 31-33 sn
  yığılması yeni satırlarda kaybolursa hipotez doğru. Kaybolmazsa önyükleme
  sayfayı "görünür" çalıştırıyor demektir; o zaman Huni v2 LAND'ı da hâlâ
  şişkin. Sorgu: `web_sessions` → `seconds between 31 and 33 and
  last_step='landing'`, `created_at` yayın sonrası.
- ❌ **Doğrulama SONUCU (12 Ekim 2026): düzeltme yığılmayı GİDERMEDİ.**
  #787 `main`'e 2 Ekim 15:52'de girdi; canlı derleme `877b43e` onu içeriyor
  (`git merge-base --is-ancestor`, `curl` ile okundu) — bayat derleme
  açıklaması YOK. `web_sessions`, `last_step='landing'`, 2 Ekim 13:30 UTC
  sonrası: 1298 oturumun **528'i (%41) 31-33 sn**; günlük 2 Ekim 40/104,
  6 Ekim 130/237, 11 Ekim 68/227, 12 Ekim 21/78. Komşu aralıklar (28-30,
  34-36) sivri değil. Yığılmanın TAMAMI Meta etiketli ve **Android'e özgü**:
  Meta kaynaklı 509 yığılmanın 507'si Android, iOS'ta 245 Meta oturumundan
  yalnızca 2'si. ⚠ "Öncesi" sayıları (25 Eyl–2 Eki: 13/267) KARŞILAŞTIRMA
  DEĞİL — geçmiş aynı gün silindi (aşağıdaki "Geçmiş TEMİZLENDİ"). Anlamı:
  Android'in Meta tarayıcısı, arka planda yüklenirken de
  `visibilityState !== 'hidden'` döndürüyor (ya da bu kapıya hiç
  takılmayan başka bir yol var) → `whenPageVisible` onu "görünür" sayıyor.
  Bu hâlâ BİR HİPOTEZ; "hayalet" olduklarının kanıtı da yok. Sonuç:
  Android karşılama ayrılması ve Huni v2 `land` hâlâ şişkin olabilir.
  Araştırma planı aşağıda ("Yığılmanın kaynağını bulma").
- **Yığılmanın kaynağını bulma (plan, 12 Ekim 2026 — ADIM 1 CANLIDA (#847), 12 Ekim'den beri
  veri topluyor):** ölçüm kodu
  `src/utils/visibilityProbe.ts` (karşılamada mobil için bir kez başlar,
  `main.tsx`te tek çağrı) → `record_visibility_probe` RPC'si →
  `visibility_probe` tablosu (sayfa başına 1 satır; `vis_state`, `has_focus`,
  `load_ms`, `in_app`, `became_visible_ms`, `first_input_ms`, `input_count`,
  `alive_ms`). Migration'lar canlıda: `20261012093127_visibility_probe` +
  `20261012100000_visibility_probe_null_fix` (⚠ `greatest(null,0)` Postgres'te
  0 döner → "girdi yok" ile "0. ms'de girdi" karışıyordu; canlı doğrulamada
  yakalandı). İstemci okuyamaz (`anon` yalnızca fonksiyonu çağırır). Canlıda
  iki test satırı kaldı (`utm_source='meta_test'`, id `00000000-…0001/2`) —
  silme çağrısı MCP'de zaman aşımına uğradı; sorgularda `utm_source <>
  'meta_test'` ile ele. ⚠ GEÇİCİ: ölçüm bitince modül, `main.tsx` çağrısı,
  tablo ve fonksiyon silinir. Okuma sorgusu: `in_app`, `vis_state` ve
  `first_input_ms is null` kırılımında 31-33 sn grubu ile ötekileri karşılaştır.
  **İLK GÜN VERİSİ (13 Ekim 2026, 217 satır, ~24 sa):** (a) 31,4–34,0 sn'de
  53 sayfa bitti; 49'unda hiç girdi yok, 47'si Instagram, kalanı Facebook,
  **iOS'ta bu aralıkta tek satır yok**. Android + Meta girdisiz 94 sayfanın
  52'si 30-40 sn kovasında; girdili sayfalar dağınık. (b) `vis_state` ve
  `has_focus` **ayırt ETMİYOR**: neredeyse her sayfa `visible` +
  `has_focus=false`, gerçek (girdili) kullanıcılar da — webview'da bu iki
  sinyal bilgi taşımıyor, #787'nin `visibilityState` kapısının neden
  yığılmayı gidermediğinin açıklaması bu. (c) `alive_ms` son ping'in saati
  (ping'ler: yükleme, 20. sn, `hidden`, `pagehide`); 31-34 sn dar bir pencere
  → ölçüm artefaktı değil, o anda gerçek bir `hidden`/`pagehide` var.
  (d) iOS girdisiz sayfalar 20-30 sn kovasında toplanıyor (muhtemelen 20.
  sn ping'inin kendisi; doğrulanmadı). **Hâlâ bilinmeyen:** o olayı kimin
  attığı → ADIM 2.
  **ADIM 2 (13 Ekim 2026, `claude/visibility-probe-tetikleyici`):** yeni
  kolonlar `end_event` (`load|timer|hidden|pagehide`, ömrü en uzun ping'in
  olayı), `first_hidden_ms`, `hidden_count`, `persisted` (`pagehide`
  bfcache mi). Migration `20261013092347_visibility_probe_trigger` canlıda.
  ⚠ **Eski 11 argümanlı fonksiyon BİLEREK duruyor** (canlıdaki istemci onu
  çağırıyor; yeni istemci merge edilene kadar veri akar). İki imza
  adlandırılmış argümanlarla ayrışıyor; ölçüm bitince İKİSİ DE silinir.
  Yeni satırlarda `end_event is null` = eski istemci. Test satırları:
  `utm_source='meta_test'` (bu turda `…0a1` eklendi, silme çağrısı MCP'de yine
  zaman aşımına uğradı). Okuma: 31-33 sn grubunu `end_event`, `first_hidden_ms`
  ve `persisted` kırılımında ötekilerle karşılaştır.
  **ADIM 2 BULGUSU (15 Ekim 2026; yeni istemci 13 Ekim 10:08'den beri, 181 satır, Android + Meta uygulama-içi tarayıcı: 133 satır — "birkaç yüz"ün ALTINDA, desen çok sıkı ama kesin hüküm değil):**
  (a) **31-33 sn grubundaki 29 sayfanın TAMAMI `pagehide` ile bitiyor** (`hidden` ya da 20. sn zamanlayıcısı DEĞİL), hepsi `persisted=false` (bfcache'e gitmiyor, sayfa YOK EDİLİYOR).
  (b) **Ama asıl ayrıntı `first_hidden_ms`:** bu grupta sayfa yüklemeden **~2-3 sn sonra `hidden` oluyor** (Instagram ort. 2.082 ms, Facebook 2.656 ms) ve ~30,3-30,5 sn sonra yok ediliyor — yani 32 sn'nin 30 sn'si sayfanın ZATEN GİZLİ beklediği süre. Süre dar (σ küçük), yani bizim kodda bir zamanlayıcı değil, webview'ın gizlenmiş sayfayı ~30 sn sonra yıkması.
  (c) **Girdisiz Android+Meta 70 sayfanın 29'u (~%41) 30-35 sn kovasında**; girdili sayfalar (gerçek kullanıcı) dağınık, `pagehide` ort. 70-78 sn, ilk gizlenme 18-34 sn. Öteki girdisiz sayfalar da gizlendikten 21-23 sn sonra yok ediliyor (gecikme sabit 30 değil; bellek baskısı/farklı yol olabilir, ölçülmedi).
  **Yorum:** bunlar bizim sayacın uydurduğu bir "hayalet" değil. Sayfa açılıyor, ~2 sn içinde kullanıcı (ya da Meta) sayfayı gizliyor, hiç dokunuş olmuyor, webview ~30 sn sonra kapanıyor. Yani **hemen çıkan ziyaretler** (reklama dokunup 2-3 sn içinde dönenler ya da önceden yüklenip hiç görülmeyenler — ikisi bu veriden AYRILAMIYOR; `vis_state` ikisinde de `visible`). Önemli sonuç: **`web_sessions.seconds` bu sayfalarda ~32 yazıyor, gerçek görünür süre ~2 sn** → yığılma bir ÖLÇÜM yorumu hatasıdır, sayfa sayısı hatası değil. Meta LPV'si/`land` sayımı bu sayfaları doğru sayıyor (yüklendiler), yanlış olan onları "32 sn kaldı" okumak.
  **Karar seçenekleri (kullanıcıya sunuldu; 15 Ekim'de 1+2 YAPILDI → #866, bkz. "Görünür süre + Hemen çıkan" altta):** (1) süreyi `first_hidden_ms`'ye kadar kes (`web_sessions.seconds` görünür süre olsun) — yığılma kendiliğinden kaybolur; (2) "hemen çıkan" (görünür süre < ~3 sn ve girdisiz) etiketi, admin Yolculuk/Huni'de ayrı kova; (3) `land`ı olduğu gibi bırak. Önerim 1+2; kampanyada "girdili sayfa başı maliyet" ölçütü (Meta teaser Aşama 2) geçerliliğini koruyor.
  **Bilinmeyen:** `hidden` ile biten 15 satırda `pagehide` hiç gelmedi (alive ort. 184 sn): öldürülen sayfalar olay göndermeden gidiyor olabilir, yani 31-33 grubu EKSİK sayılıyor olabilir.
  **Reklam kırılımı (13 Ekim 2026, son 3 gün, kaynak = `utm_source`):**
  `meta-h1` 76 sayfa / 23 yığılma (%30), `meta-h2` 66 / 20 (%30), `meta-h3`
  68 / 10 (%15); `meta-karusel` 4 / 0. Yığılma reklama göre değişiyor, yani
  kampanya kararlarında Meta'nın LPV'si ve `web_sessions` oturumu 'girdili
  sayfa' ile birlikte okunmalı. Kampanya yorumu:
  `marketing/meta-reklam/kampanya-teaser-ekim-2026.md` §5, 13 Eki satırı.
  `web_sessions`'ta user-agent kolonu YOK (id, entry, device_type,
  utm_source, steps, last_step, moves, seconds, scroll_pct, created_at,
  updated_at), yani sorun yalnızca bu tablodan ÇÖZÜLEMEZ.
  1. **Ölç, tahmin etme:** `whenPageVisible` ilk karar anında
     `visibilityState`, `document.hidden`, `document.hasFocus()` ve
     `performance.now()`'u bir `client_errors`/geçici telemetri satırına
     yazsın (yalnızca Meta+Android örneklemi, birkaç yüz satır yeter). Hangi
     sinyalin hayalet ile gerçek ziyareti ayırdığını CANLIDAN gör.
  2. **Ayırt edici ara:** gerçek ziyaretçi etkileşir (dokunma, kaydırma
     OLAYI, `focus`), hayalet etkileşmez. `scroll_pct` hiçbir yığılma
     satırında 0 değil (ort. %17) → kaydırma yüzdesi ilk ekranın kendisi,
     etkileşim kanıtı DEĞİL; gerçek bir `touchstart`/`scroll` olayı sayacı
     gerekir.
  3. **Karar ölçütü:** yeni sinyal koyduktan sonra yığılma %41 → <%5
     düşmeli. Düşmezse hipotez yanlış (yığılma başka yerden geliyor:
     ör. sunucu tarafı ping tekrarı, `updated_at` aralığı).
  4. **Uygulama:** kapıyı `whenPageVisible`e değil, "etkileşim ya da
     gerçek odak oldu mu"ya bağla; hem Yolculuk hem Huni v2 `land`ı, hem
     eski sayaçları (`guest_visits`/`device_visits`) kapsasın. Motor/oyun
     koduna dokunmaz; mobil port etkilenmez.
  5. **Raporlama:** düzeltme gelene dek Android karşılama ayrılma oranı
     güvenilmez; kampanya kararlarında (ROADMAP Meta teaser) yığılmasız
     sayıyı (`not (seconds between 31 and 33)`) kullan.
- **Geçmiş TEMİZLENDİ (aynı gün, kullanıcı: *"Sil"*):** yığılma oturumu
  (`seconds` 31-33, `last_step='landing'`, kaydırma ≤%25, ikinci ping
  gelmiş) ±3 sn içindeki aynı cihaz tipi + aynı `utm_source` `guest_visits`
  satırıyla eşlendi → `anon_id`. Yalnızca BAŞKA HİÇBİR izi olmayan cihazlar
  (tek eşleşme, tek ziyaret, ≤1 cihaz satırı, Huni'de yalnız o günün
  `land`/`visit`i) silindi: `web_sessions` 129 · `funnel_events` 212 ·
  `guest_visits` 106 · `device_visits` 106. Kalan 23 cihazın yalnızca
  yolculuk satırı gitti. Sonuç: Web LAND (30 gün) 636 → 531, Android
  karşılama ayrılması %62 → %47.
  **Yedek:** `archive.preload_spike_20261002_{ids,web_sessions,funnel_events,guest_visits,device_visits}`
  — `archive` şeması API'ye KAPALI (yalnız `postgres`). Geri koymak:
  `insert into public.<t> select * from archive.preload_spike_20261002_<t>`.
  **İkinci temizlik — Meta reklam incelemesi (aynı gün):** masaüstünde
  Meta etiketli 18 oturumun 16'sı 28 Eylül 13:15-15:55'te (yayın 17:30;
  kampanya kütüğü zaten "17:30 öncesini dışarıda bırak" diyordu), 29 Eylül'den
  beri masaüstünden Meta ziyareti SIFIR — reklam seti zaten "Tüm mobil
  cihazlar", kapatılacak masaüstü yerleşimi YOK. 28 Eyl 17:30 öncesi
  `meta%` silindi: `web_sessions` 44 (iOS 21 · masaüstü 15 · Android 8) ·
  `funnel_events` 57 · `guest_visits` 40 · `device_visits` 38 (sonradan
  tekrar gelen 1 cihazın yalnız yolculuk satırı). Yedek:
  `archive.meta_review_20260928_*`.
  ⚠ Dört `delete`i TEK işlemde koşmak MCP'nin 60 sn sınırına iki kez takıldı
  (ikisinde de tamamen geri alındı, ölçüldü); tablo tablo koşunca her biri
  anında bitti.
- Mobil port ETKİLENMEZ (yerel uygulama, önyükleme yok).

### Görünür süre + "Hemen çıkan (<3 sn)" (15 Ekim 2026, `20261015120000_admin_web_journey_left_fast.sql`)

`visibility_probe` bulgusu (PR #865): Android + Meta uygulama-içi tarayıcıda
31-33 sn'de "ayrılan" oturumlar yüklemeden ~2 sn sonra GİZLENİYOR, ~30 sn sonra
webview sayfayı yıkıyor; istemci duvar saatini yazdığı için 32 sn çıkıyordu
(son 7 gün Android Meta: 848 oturumun %35'i 30-35 sn, ortanca 32). Kullanıcı
kararı "1 + 2":

1. **`web_sessions.seconds` artık GÖRÜNÜR süre** (`webJourney.ts`: `hide`/`show`
   olayları, `visibleMs` + `visibleSince`; `flush` kalktı). Sunucuda
   `record_web_session` DEĞİŞMEDİ (`greatest(eski, yeni)`). Yenileme ölü zamanı
   sayılmaz; alanları olmayan eski sekme oturumu (güncelleme geçişi) donuk kalır.
2. **`left_fast` sütunu:** o adımda AYRILANLARDAN görünür süresi `< v_fast` (**3 sn**)
   olanlar. Eşik OKUMA anında (SQL sabiti), yani 3→5 tek sabit ve geçmişe de
   uygulanır. 3 sn'nin gerekçesi: girdisiz sayfaların ilk gizlenmesi 1-2 sn'de 38,
   3 sn'de 6, 4 sn'de 5; dokunmuş sayfalardan yalnızca 1 tanesi 3 sn'den önce →
   etiketin ~%97'si dokunmamış sayfa (5 sn'de %84). ⚠ `web_sessions` dokunma
   sayısı TUTMAZ; tanım yalnızca "görünür süre < eşik".

⚠ **Geçmiş satırlar DÜZELMEZ** (görünür süre hiç saklanmamıştı): 15 Ekim öncesi
satırlar 32 sn yığılmasını taşımaya devam eder; 7/30 günlük pencere geçiş
tarihinden sonra karışık veri gösterir. `not (seconds between 31 and 33)`
önerisi bu yüzden YALNIZCA 15 Ekim öncesi veri için geçerli.
⚠ Dönüş tipi değişti → `drop` + `create`; `proacl` yeniden kuruldu (anon YOK).
Arayüz `left_fast` gelmezse "—" gösterir (migration–deploy sırası güvenli).

### Etkileşimsiz oturumlar ayrı sayılır (27 Eylül 2026, `20260927121128_admin_web_journey_idle.sql`)

Kullanıcı sordu: *"20 kişinin anında bounce ettiğini söylüyor, hata olabilir
mi?"* Kart "Yeni" süzgecinde 20 oturumdan 19'unu karşılamada, medyan **0 sn**
ile ayrılmış gösteriyordu. Canlıda satır satır okundu:

- **14/20** oturuma yalnızca İLK ping ulaşmıştı (`updated_at = created_at`):
  süre 0, kaydırma `null`, kaynak yok, 12'si "masaüstü" (tanınmayan UA'nın
  varsayılanı), çoğu **ikişer ikişer aynı milisaniyede** açılmış. Gerçek bir
  ziyaretçi sekmeyi kapatınca/arka plana alınca `flush` süre ve kaydırmayı
  taşıyan ikinci bir ping gönderir; bunlarda hiç gelmedi → kendini
  `navigator.webdriver` ile bildirmeyen önizleme/tarama botları.
- Kalan 6'nın biri (li-profil, iOS) tanıtımı ve oyunu bitirdi; beşi 1-32 sn
  içinde, çoğu **%32 kaydırmada** (masaüstünde kaydırmadan görünen kısım) çıktı.
  Yani gerçek kaçış var, ama 20'de 19 değil 6'da 5.

**Çözüm:** `admin_web_journey` bu oturumları adım satırlarından DÜŞÜYOR ve
yeni `idle` sütununda sayıyor (her satırda aynı değer); kart üstte
`N oturum · M etkileşimsiz` yazıyor. Gizlenmedi, çünkü sayının kendisi de bir
bilgi (bot trafiği ↔ gerçek ziyaret oranı).
⚠ Bedeli: kapanış pingini kaybeden gerçek ziyaretçi (iOS'ta sekme
öldürülürse `pagehide` gelmeyebilir) de "etkileşimsiz"e düşer — o kişi zaten
hiç etkileşmeden ayrılan sınıfta.
⚠ Dönüş tipi değişti → DROP + CREATE; `proacl` öncesiyle aynı (authenticated
+ service_role, anon YOK), `security definer` ve `search_path` doğrulandı.

Aynı turda "Kayıt Hunisi boş" da okundu: **hata değil.** `signup_events` 21
Eylül'den beri boş, ama o tarihten sonraki iki kaydın ikisi de uygulamadan
(biri iOS push token'ı, öteki `signup_utm_source = 'app'`), web yolculuğunda
da `signup_form`a ulaşan tek oturum yok. Tabloya `anon` rolüyle yazma denendi
(geri alındı), çalışıyor.

### Kayıt Hunisi — Uygulama satırının Tamamlaması da sayaçtan (1 Ekim 2026, #651)

#651 (port, 1.1.2) uygulamanın kayıt açılışı/tamamlanmasını `signup_events`e
yazmaya başlayınca Uygulama satırı iki kaynaktan okunuyor olacaktı: Açılış
sayaçtan (yalnızca 1.1.2+), Tamamlama `profiles`tan (TÜM sürümler) → oran
geçiş boyunca sahte yüksek. Karar: ikisi de sayaçtan (web'in baştan beri
uyduğu ilke). Bedeli: güncellemeyen cihazların hesapları satırda görünmez;
`?` metni söylüyor. Migration `20261001104454_admin_signup_funnel_app_same_source.sql`
**#651 merge edilirken uygulandı** (1 Ekim 2026, sürüm kesimi; hazırlanırken
`20261005070000` adını taşıyordu, canlı sürüme göre değiştirildi; `proacl`
öncesiyle aynı). Uygulama satırı 1.1.2 sahaya inene kadar düşük görünür.
Ajan hazırladı, kullanıcı onayı: *"Hazırla"*.

### Kayıt Hunisi platform satırlarına geçti (29 Eylül 2026, `20260929091355_admin_signup_funnel_platform.sql`)

Kullanıcı: *"Web ve App (ya da ios, android) diye 2 satırda göstersek, altta
toplamla birlikte."* Kart kanal (Doğrudan/Form) yerine **Web · Uygulama ·
Toplam** satırları gösteriyor; "Web" etiketi başlıktan kalktı.
- **Web:** Açılış + Tamamlama `signup_events`ten, değişmedi.
- **Uygulama:** Tamamlama `profiles`tan (`signup_utm_source = 'app'`, ya da
  damgasız + push token'ı var: 1.1.0 bazı kayıtları damgasız bırakıyor,
  24 Eylül vakası). Açılış "—": port `signup_started`ı yalnızca Firebase'e
  yazıyor.
- **Ortak başlangıç:** pencere 21 Eylül 12:40 UTC'den erkene gitmez. İlk
  denemede web 0 · uygulama 11 çıktı, çünkü uygulama satırı 30 günü, web
  sayacı 8 günü sayıyordu.
- **iOS / Android ayrımı yok:** 30 günde uygulamadan açılan 11 hesabın
  yalnızca 3'ünde platform izi (push token / oyun) vardı. Doğrusu portun
  `signup_events`e `platform` ile yazması (mobil iş, tren kuralına tabi);
  o gelince uygulama satırı ikiye bölünür ve Açılış dolar.


### "Ayrılan" = en ileri adım, son kayıt değil (29 Eylül 2026, `20260929074711_admin_web_journey_furthest_step.sql`)

Kullanıcı sordu: *"5 kişi uygulamaya geçmiş, 1 terk etmiş, kalan 4 olması
lazım ama sadece 1 oyun bitirmiş."* Satır satır okundu: 2'si uygulamadan
mağazaya, 1'i giriş yaptı (oturum kapanır), 1'i 52 sn'de çıktı, 1'i oyunu
bitirdi. Kaybolan yoktu, ama kartta bir yanlış vardı: oyunu bitiren
li-profil oturumu **"5. hamle — Ayrılan 1 — %100"** diye kırmızı
görünüyordu. Adımlar `first_move, game_finish, move_5` sırasıyla gelmişti
(hamle sayacı oyun bitişinden SONRA işlendi) ve `Ayrılan` `last_step`e
bakıyordu. `last_step` ağ sırasına bağlı, en ileri adım değil.

**Çözüm (yalnızca sunucu):** çıkış adımı = `steps` içinde `v_steps`
sırasında en sonda duran adım. Okuma anında hesaplandığı için tarihsel
satırlar da düzeldi (canlıda 30 gün: 5. hamle 1→0, Oyun bitti 17→18,
`landing_cta` 1→0, Uygulama açıldı 12→13). İmza/dönüş tipi aynı → `create or
replace`; `proacl` önce/sonra aynı. `record_web_session` ve `last_step`
kolonu DEĞİŞMEDİ (ham kayıt olarak duruyor).
⚠ Bilinen sonucu: `store` sırada en sonda; mağazaya gidip dönüp oynayan
oturum "Mağazaya gitti"de sayılır (başarı satırı, ✓).

Aynı gün Dönen görünümünden iki gösterim düzeltmesi daha (yalnızca web):
**Oyun bitti** artık başarı satırı (✓) — oyunu bitiren doğal olarak orada
"ayrılıyor", kart onu en çok kaybettiren adım diye kırmızı yakıyordu. Ve
**Dönen**'de `landing` / `landing_cta` satırları gizleniyor: oturum zaten
uygulamada başladı, `landing_cta` orada yalnızca uygulama içi bir bağlantıdan
sonra akışın ORTASINDA düşüyor ("Uygulamaya geçti 4" en üst satırda
kafa karıştırıyordu). Kullanıcının sorduğu "25 − 3 = 22 olmalı" türü farkların
hepsi oyun sırasında giriş yapan misafirlerdi (oturum girişte kapanır);
`?` metni bunu artık söylüyor.

### "Web" etiketi + iOS/Android kapsam denetimi (27 Eylül 2026)

Kullanıcı isteği: *"sadece web olanlara Web yazalım, belli olsun"* ve *"ios ve
android verilerini sağlıklı ölçmek için eklenmesi gereken bir kod var mı?"*
Her admin RPC'sinin kaynak tablosu canlı `pg_proc`tan, portun yazdığı tablolar
`mobile/app/lib`ten okundu. `PlatformTag kind="web"` şu beş kartta (Kayıt Hunisi 29 Eylül 2026'da çıktı, aşağı bkz.):

| Kart | Kaynak | Neden web |
|---|---|---|
| Ziyaretçi Yolculuğu | `web_sessions` | tanım gereği (tarayıcı sekmesi) |
| ~~Huni v2~~ | `funnel_events` | ~~port yarısı (PR 2) henüz yok~~ — **etiket 2 Ekim 2026'da KALDIRILDI** |
| ~~Cihaz · Cihaz Markası~~ | `device_visits` | ~~port bu tabloya hiç yazmıyor~~ — **etiket 2 Ekim 2026'da KALDIRILDI** |

**2 Ekim 2026 — üç etiket kalktı** (kullanıcı: *"Web etiketlerini kaldır"*).
1.1.2 (#659 + #709) Play'de yayına girdi; aynı sabah canlıda ölçüldü:
`funnel_events`te 1 Ekim'den beri 28 Android + 24 iOS satırı (hepsi
`app_version = 1.1.2`; iOS'takiler TestFlight — App Store onayı bekliyordu),
kanallar `app` · `mevcut` · `meta-karusel` (Install Referrer çalışıyor);
`device_visits`e iOS satırları `iPhone`/`iPad` olarak düşüyor. Üç kartın
`?` metni de buna göre güncellendi. "Web" artık YALNIZCA Ziyaretçi
Yolculuğu'nda — o kart tanım gereği tarayıcı sekmesi sayıyor, kalıcı.

Öteki kartlar iki tarafı da görüyor (`games`, `game_starts`, `game_finishes`,
`guest_visits`, `tutorial_events`, `profiles`); "Sürüm Dağılımı" ve "Bildirim
İzni Verenler" tersine YALNIZCA uygulama — aynı gün onlara da
`PlatformTag kind="app"` ("Uygulama") kondu (kullanıcı: *"sadece uygulama
olanlara etiket koy"*).

**Açık kalan tek ölçüm boşluğu `game_finishes.platform`:** son 7 günde üye
bitişlerinin 251'i `null` (12 kişi) — hepsi platform damgası taşımayan 1.1.0
paketinden (1.1.1 damgalıyor: o sürümdeki satırlar `ios`/`android` geliyor).
Kod tarafında yapılacak iş yok, kullanıcılar güncelledikçe kendiliğinden
kapanıyor; o zamana kadar "Oyun Sayısı" grafiğinde bu satırlar "Diğer"de.
`games.platform`un `null`ları ise Canlı oyun satırları (sunucu yazıyor, tek bir
platformu yok) — tasarım gereği.

### `store` adımı — mağaza rozetine dokundu (28 Eylül 2026, `20260928100430_web_journey_store_step.sql`)

Meta reklamı Trafik kampanyasında mağaza linkine izin vermediği için (#1487810)
reklam `kelimeki.com/?ref=meta-…`e gidiyor; mağazaya sitedeki rozetten
(`StoreBadges`) ya da telefon şeridinden (`AppStoreStrip`) geçiliyor. Bu adım
olmadan "reklamdan gelen kaç kişi mağazaya gitti" hiçbir tabloda yoktu.

- Adım listenin SONUNA eklendi (sıra admin kartının satır sırası; araya
  girse mevcut satırlar kayardı). Oturum başına bir kez, oturumu KAPATMAZ.
- Admin kartında "Mağazaya gitti", `JOURNEY_SUCCESS`te: orada ayrılmak
  bounce değil.
- Aynı değişiklik rozet linklerine ziyaretçinin `?ref=` etiketini ekliyor
  (`taggedStoreUrl`): Play `utm_source=<etiket>&utm_medium=web`, App Store
  `pt=<sağlayıcı>&ct=<etiket>`. Karşılama katmanı sunucuda render edildiği için oradaki
  linkler `main.tsx`te (`magazaLinkleriniKur`, `data-kelimeki-magaza`)
  yeniden yazılıyor.
- ⚠ `verify-web-journey` 28 Eylül'e kadar adım dizisi taşıyan HER migration'ı
  okuyordu; liste ilk kez değişince eski (canlıya uygulanmış, değiştirilemez)
  dosyalar düşerdi. Artık yalnızca iki fonksiyonu EN SON yeniden yazan dosya
  okunuyor — fonksiyonlardan biri yeniden yazılırsa oradaki dosya adı
  değişmeli.
- Kampanya planı ve etiket başına sorgu: `marketing/meta-reklam/kampanya-ekim-2026.md` §5.

## Masaüstü kipindeki iPad: iOS altında sahte "10.15.7" (23 Eylül 2026)

Kullanıcı fark etti: *"Admin Cihaz ios altında 10.15.7 gözüken 27 kişi var.
Bu masaüstünde de olan bir versiyon."* iPadOS 13+ Safari varsayılan olarak
"masaüstü sitesi" kipinde açılıyor ve User-Agent'ı bir Mac'inkiyle birebir
aynı (`Macintosh; Intel Mac OS X 10_15_7`). `getDeviceType` bu cihazları
dokunmatik oldukları için doğru biçimde `ios`a ayırıyordu. Ama
`getOsVersion` `Mac OS X` dalına düşüp Apple'ın bütün Mac'lerde
SABİTLEDİĞİ `10.15.7`yi yazıyordu, `getDeviceModel` de boş dönüyordu.
Gerçek iPadOS sürümü bu kipte hiç gönderilmiyor.

- **Kaynak:** `visitTracking.ts` → `isDesktopModeIPad`. Bu kipte sürüm
  artık `null` ("sürüm yok"), model `'iPad'`. Bilinmeyen sürüm, yanlış
  sürümden iyidir. `verify-device-labels` üç UA'yı sınıyor: masaüstü
  kipindeki iPad, gerçek Mac (değişmedi) ve iPhone.
- **Geçmiş:** `20260923141944_ipad_desktop_mode_os_version.sql`,
  `device_visits` + `guest_visits`. Eşleşme kesin, çünkü `ios` + `10.15…`
  yalnızca bu kipten gelebilir (iOS 10'un son sürümü 10.3.4). Canlıda
  eşleşen satırların hepsi modelsizdi.
- ⚠ **Masaüstü `10.15.7` de aynı dondurmanın ürünü:** Safari ve Chrome
  bütün Mac'lerde bu diziyi gönderiyor, yani "Masaüstü → 10.15.7" satırı
  "bir Mac" demek, sürüm bilgisi değil. Satıra dokunulmadı: platform
  doğru, yanıltıcı olan yalnızca sürüm. Aynısı Windows'ta `10.0` için de
  geçerli (Windows 11 de `NT 10.0` gönderiyor).
- **Masaüstü satırlarına aile adı (aynı gün, kullanıcı isteği: *"MacOS ve
  windows başına yazılsa iyi olur, yoksa sayılardan neyin ne olduğu
  anlaşılmayacak"*):** `osVersionLabel` → `desktopOsLabel`. Aile, sürüm
  dizesinin şeklinden okunuyor: Windows iki parçalı bir NT numarası
  (`10.0` → **Windows 10/11**, `6.1` → Windows 7), macOS üç parçalı
  (`macOS 10.15.7`). Tanınmayan iki parçalı dize ham kalır ("Masaüstü
  7.9"). Veri DEĞİŞMEDİ, yalnızca etiket. Canlıdaki her masaüstü sürümü
  eşlendi (son 90 gün: `10.0` 67, `10.15.7` 21, `15.7.2` 2, `10.7.2` 1
  cihaz). Kartın `?` metni sayının sürüm bilgisi olmadığını söylüyor.

### Masaüstü "sürüm yok" kovası: bot mu, Linux mu? Önce ÖLÇ (aynı gün)

Masaüstünde sürümsüz 115 cihaz vardı (son 90 gün). 107'si tek seferlik, 1'i
oyun başlatmış, 112'sinin kaynak etiketi yok ve günün her saatine
yayılmışlardı. Bu örüntü tarayıcı botlarına uyuyor. İlk öneri satırı "bot"
diye etiketlemekti. **Kullanıcı itiraz etti ve haklıydı:** *"Bunların gerçek
ziyaretçi olma ihtimali de var… bunları bot olarak değerlendirmek tahmin olur
ancak."* Ayrıca bilinen botların zaten dışarıda tutulduğunu sanıyordu. Kod
okundu: ziyaret ve cihaz sayaçlarında HİÇBİR bot süzgeci yoktu, yalnızca
Ziyaretçi Yolculuğu `navigator.webdriver`ı eliyordu.

Kesin olan tek şey şuydu: Windows ve Mac tarayıcıları sürüm bildirir, yani
bu kovaya yalnızca Linux, ChromeOS ya da kendini tanıtmayan istemci düşebilir.
Reklamdan gelip oynamadan çıkan bir Windows/Mac kullanıcısı buraya düşmez.
Ama kovanın içini bölmek için veri yoktu.

**Karar: süzme yok, sınıflama var** (`visitTracking.ts`):
- `isBotUserAgent` (açık liste) → `os_version = 'bot'`, model `null`.
  Bot yine SAYILIYOR. Etiket: "bot (kendini tanıtan)".
- `CrOS` → `'ChromeOS'`, kalan `Linux` → `'Linux'`.
- Boş kalan masaüstü artık "Masaüstü · bilinmiyor". "Bot" DENMEZ.

⚠ **İki tuzak, ikisi de `verify-device-labels`ta:** (1) Bot kontrolü işletim
sistemi okumadan ÖNCE yapılmalı, çünkü Googlebot'un telefon tarayıcısı kendini
`Linux; Android 6.0.1; Nexus 5X` olarak tanıtıyor ve Android sayılırdı.
(2) `/bot/` ile eşleştirilmez: `CUBOT` gerçek bir Android markası.

Geçmiş satırlar DEĞİŞTİRİLMEDİ, çünkü o satırlar için elde tarayıcı kimliği
yok. **Sonraki adım:** bir hafta sonra kovanın dökümüne bak. Süzmeye
("bilinen botları hiç sayma") ancak o sayılar varken karar verilir.

## Kaynak Hunisi → "Kanal → Üye Kalitesi" — 24 Eylül 2026

Kullanıcı: *"V1'i de farklı bir bakış açısı için modifiye edip tutmak mümkün
mü? Rakamların anlamlı olduğu başka bir versiyon gibi."* Huni v2
(`funnel_events`, `docs/decisions/funnel-v2.md`) misafir hunisini sıfırdan
ölçmeye başlayınca Kaynak Hunisi'nin misafir sütunları (Gelen / Başlatan /
Bitiren — üç ayrı anonim tablo, farklı başlangıç tarihleri) emekliye ayrıldı;
üye yarısı yeni bir RPC'ye (`admin_member_quality`,
`20260924151205_admin_member_quality.sql`) KOHORT olarak taşındı: pencerede
hesap açanlar × kayıt etiketi → Üye · Oynayan · 7 Günde · 2+ Gün (iki
farklı İstanbul gününde oyun bitiren) · Oyun / Üye.

- Yukarıdaki iki Kaynak Hunisi bölümü ("Bitiren Cihaz", "Kişi / Oyun
  görünümleri") bu tarihten itibaren TARİHÇE.
- `app` etiketi (mobil kayıtlar) artık kendi kanalında: "Mobil Uygulama"
  (`sourceChannel`, TAM eşleşme — `apple`/`app-store` yutulmasın;
  `verify-admin-groups` kilitliyor).
- Bilinen kanallar (`MEMBER_QUALITY_ALWAYS`: Instagram, Facebook,
  LinkedIn, Arkadaş, Mobil Uygulama, Direkt) üye getirmese de 0 ile
  çiziliyor (kullanıcı isteği) — ölçüldüğü gün Facebook hiç üye
  getirmemişti ve satırın yokluğu "ölçülmedi" gibi okunuyordu.
- `admin_source_funnel` veritabanında DURUYOR ama çağrılmıyor (geri dönüş
  yolu).

## Port kaynak damgası (#601) — web yarısı #625'le aşıldı (25 Eylül 2026)

#601 (22 Eylül) iki yarıydı: port artık huninin dört tablosuna da kaynak
damgası yazıyor (`data/device_stamp.dart` → `'app'`, deep link'ten gerçek
`?ref=` gelirse o) ve web'de `app` için ayrı bir "Uygulama" kanalı +
"Bilinmiyor satırında oran hesaplanmaz" kapısı. PR dondurmayı beklerken
#621/#622/#625 Kaynak Hunisi'ni baştan kurdu: misafir sütunları Huni v2'ye
gitti, kalan üye kohortu (`admin_member_quality`) `app`i "Mobil Uygulama"
kanalına TAM eşleşmeyle zaten topluyor. Merge anında web dosyaları
`main`'in hâliyle bırakıldı; port yarısı ve iki migration (ikisi de 22
Eylül'den beri canlıda) girdi. Port damgası hâlâ gerekli: `backfill`
yalnızca geçmişi `'app'` yaptı, damgasız yeni app kayıtları Üye
Kalitesi'nde `Bilinmiyor`a düşer.

### Bir haftalık döküm ve karar: kendini tanıtan botlar sayılmıyor (30 Eylül 2026)

Döküm (23 Eylül 14:49 → 30 Eylül, masaüstü, benzersiz cihaz): bot 16,
Windows 14, **Linux 13**, bilinmiyor 3, macOS 1. Masaüstü dışında 7
"Android" ve 4 "iOS" bot. 27 botun HİÇBİRİ oyun başlatmadı. Eski 115
cihazlık "sürüm yok" kovasının yerini büyük ölçüde Linux aldı (tek ziyaret,
kaynaksız, her saate yayılmış, yani aynı örüntü). 13 Linux cihazdan 1'i
oyun başlattı, bu yüzden Linux'a dokunulmadı.

**Kampanya bulgusu:** 28 Eylül'de Meta kampanyası kurulurken reklam
inceleme botları etiketli linklere geldi. Aynı saniyede, aynı etiketle
"Windows" cihazlar da geldi (ör. 11:10:24, `meta-kare`, 3 bot + 3 Windows);
bunlar büyük olasılıkla Meta'nın normal tarayıcı gibi görünen inceleme
sistemleri. `meta-reel` satırında 15 gelenin 3'ü bot. Bot ziyaretlerinin
neredeyse hepsinin karşısında `web_sessions`ta bir "karşılamada ayrıldı"
oturumu vardı, yani Ziyaretçi Yolculuğu da şişiyordu.

**Karar (kullanıcı: *"Evet, botları sayımdan çıkar"*):**
- `20260930063329_admin_visits_exclude_bots.sql`: `guest_visits`/`device_visits`
  okuyan sekiz admin fonksiyonuna `os_version is distinct from 'bot'`.
  `<>` DEĞİL, çünkü null sürümlü satırlar düşerdi. Satırlar SİLİNMEDİ,
  karar filtre kaldırılarak geri alınabilir. İmza ve dönüş tipi aynı
  (`create or replace`), `proacl` öncesiyle aynı (canlıda okundu).
  Cihaz toplamı (30 gün) 602 → 576.
- `webJourney.ts` → `isAutomated`: `webdriver`a ek olarak `isBotUserAgent`
  (`funnelEvents.ts` ile aynı kapı). `web_sessions`ta bot işareti olmadığı
  için geçmiş bot oturumları AYIKLANAMIYOR. Çoğu 0 sn'lik "boşta" oturum
  ve kart onları zaten saymıyor, 3–33 sn'lik olanlar kalıyor.
- Kendini TANITMAYAN botlar (Linux kimlikli olanlar, Windows gibi görünen
  inceleme sistemleri) sayılmaya devam ediyor. Onları ayıracak işaret yok
  ve tahmine dayalı süzgeç reddedildi.

### Kaynak grupları: "Meta" (30 Eylül 2026)

Kullanıcı isteği: *"Admin'de Meta grubunu ekle ama ayrı tablo olmasın, aynı
tablo içinde etiket değişsin sadece."* 28 Eylül'de başlayan Meta reklam
kampanyasının etiketleri Huni v2'de web trafiğinin ~%88'iydi (`meta-karusel`
165, `meta-kare` 54, `meta-reel` 12) ve tanınmadıkları için hepsi "Diğer"
satırındaydı. `adminGroups.ts` → `sourceChannel`: `meta` öneki → **Meta**
kanalı. Huni v2 ve Kanal → Üye Kalitesi aynı kuralı kullanır. Yeni tablo
yok, yalnızca grup etiketi.

- ⚠ **Meta ≠ Instagram/Facebook:** `ig-`/`fb-` etiketleri ORGANİK
  paylaşımlar (bio, sayfa, profil). Reklam etiketleri `meta-` ile başlıyor
  ve ayrı satırda kalmalı, yoksa ücretli ile organik aynı satıra karışır.
- `hasPrefix` sınırı sayesinde `metin`, `metaverse` gibi etiketler Meta
  SAYILMAZ (`verify-admin-groups`).
- Meta, Üye Kalitesi'nin "her zaman görünür" listesine (`MEMBER_QUALITY_ALWAYS`)
  bilerek EKLENMEDİ. İstek yalnızca etiketti, Meta satırı üye geldiğinde
  kendiliğinden çıkar.

## Hamle Avı kartı (3 Kasım 2026, ROADMAP #48)

**KONUM (15 Aralık 2026, kullanıcı isteği): Admin → Büyüme → OYUN sekmesinde** (öncesinde Kullanıcı'da "Tanıtım Turu"nun altındaydı); `PlatformTag kind="web"` etiketi KALDIRILDI (port da `hamle_avi_events`e yazıyor). Kart Oyun sekmesinin DÖNEM seçicisini izler (`gamePeriod × gameGranularity`); kaynak/kapsam/oyuncu sayısı kombolarına uygulanmaz. Kullanıcı isteği (özgün, 3 Kasım): Kullanıcı isteği: *"kaç kişi oynamış, toplam oyun, ortalama oyun sayısı, win ratio vb. kutular"*; seçimler: **üye + misafir ANONİM**, kutular = oynayan kişi + toplam oyun · bulma oranı · süre ve seri · günlük trend.

**Yer değişti (15 Aralık 2026, kullanıcı isteği: *"Admin'deki hamle avı datalarını Oyun tabı altına alalım"*):** kart artık Büyüme → **Oyun**'da, "YZ Dengesi"nin altında. Dönemini Oyun alt sekmesinin dönem/granülerlik seçiminden alır (ayrı `useEffect`, bağımlılık `[gamePeriod, gameGranularity]`); Kapsam / Kişi sayısı / Kaynak süzgeçleri BİLEREK uygulanmaz — olay tablosu anonim, kişi sayısı ve kayıt kaynağı yok. Yukarıdaki "Büyüme → Kullanıcı" yeri tarihsel.

**Kutu biçimi (5 Kasım 2026, kullanıcı isteği):** sekiz kutu "YZ Dengesi" kutularının AYNI biçimine çekildi — `btn-raised-neutral bg-bg border border-border rounded-md py-3 px-1 text-center`, büyük ortalı değer, altında 8px büyük harfli etiket ve ayrıntı. Izgara Hamle Avı'na özgü kaldı (mobilde 2, ≥580 px 4 sütun; sekiz kutu). İki yerde biçim ayrışırsa biri değişince öteki de değişmeli.

**Günlük grafik (11 Kasım 2026, kullanıcı isteği: *"günlük grafikler yerine oyun/üye gibi line graph"*):** `HamleAviCard`ın eski yatay çubuk listesi (son 14 gün) yerine `GrowthChart` (Yeni Üye / Oyun Sayısı ile AYNI bileşen: seri düğmeleri · CSV · tablo görünümü). Seriler: Oyun · Kişi (cihaz) · Bulunan (ilk ikisi açık). `daily` yalnızca olayı OLAN günleri döndürdüğü için istemci boş günleri sıfırla doldurur (`utils/dailySeries.ts` → `fillDailyGaps`, "bugün" İstanbul gününe göre) — doldurulmazsa çizgi sessiz günleri atlayıp yanıltırdı. ⚠ Oyun ile Kişi AYNI eksende: oyun yüzlerce, kişi tek haneliyken kişi çizgisi düz görünür; düğmeden tek tek açılabilir. Pencere artık `slice(-14)` ile kısılmıyor, seçili aralığın tamamı görünür.

- **Kaynak:** `hamle_avi_events` (anonim: `anon_id`, `is_guest` [sunucu `auth.uid() is null` varsayılanı], `puzzle_id`, `result` found/missed/left, `seconds`, `streak_before`, `source`, `platform`) — **`user_id` YOK**, `tutorial_events`/`game_starts` ile aynı gizlilik kararı (Gizlilik §6 (9)). Yazma `anon`+`authenticated` INSERT (select YOK); okuma yalnızca `admin_hamle_avi_stats(p_days, p_source)` (jsonb, `is_admin()` kapılı).
- **`source`:** istemci `location.hostname` kelimeki.com ise 'prod', değilse 'preview' yazar; RPC varsayılan 'prod' sayar → preview/yerel denemeler kutulara KARIŞMAZ.
- **Sayım kuralları:** *Oynayan kişi* = benzersiz cihaz (`anon_id`; depolaması kapalı olan sayılmaz ama adede girer). *Bulma oranı* = found / (found+missed+left). *Ort. seri* = seri BOZULURKEN (missed/left) ulaşılan seri. *Rekorlu üye / üye başına görülen* `hamle_avi_stats`tan, zaman penceresinden BAĞIMSIZ.
- **Olay anı:** bulundu → `finish(true)`; süre bitti → `finish(false)`; bulmaca SÜRERKEN ÇIK/logo → 'left'. Her bulmaca için TEK olay (`loggedRef`); tanıtım penceresinden vazgeçmek ölçülmez; review'dan çıkış ikinci olay üretmez.
- **Geçmiş yok:** ölçüm 3 Kasım 2026'dan itibaren birikir. Migration `20261103152534_hamle_avi_events` (canlıda; ilk denemede `drop policy/function if exists` ifadeleri Supabase aracını onay sormaya itip zaman aşımına uğrattı — yeni tablo/fonksiyonda `drop` gereksiz, `create or replace` + düz `create policy` yeterli).
- **Ölçüm AÇIK ama Gizlilik metni GECİKMELİ (3 Kas 2026, kullanıcı kararı):** `HAMLE_AVI_SERVER_ENABLED = true` (`hamleAviApi.ts`); metin 1.1.6 ile web+port birlikte gelecek (bkz. product-backlog.md → "gizlilik GECİKMELİ"). Süre sabit değil: 1.1.6 yayına çıkana kadar.
- **Doğrulama sınırı:** kartın görünümü preview'da admin olarak teyit edilmeli (yerelde admin oturumu yok, yalnızca tip kontrolü + RPC'nin SQL'de gerçek satırlarla denenmesi yapıldı).


## Kelime Avı kartı — SUNUCU YARISI (15 Aralık 2026, ROADMAP #56)

Hamle Avı kartının kalıbı (`hamle_avi_events` ↔ `admin_hamle_avi_stats`). **Canlıda:** migration `20261215085634_kelime_avi_events` (tablo + RLS: yalnızca `anon`/`authenticated` INSERT, okuma yok · RPC `admin_kelime_avi_stats(p_days, p_source)`, `is_admin()` kapılı, `proacl` = authenticated + service_role, anon YOK).

- **Şema:** `anon_id`, `is_guest` (sunucu varsayılanı), `result` ∈ found/missed/left/**pass**, `guesses` 0..6, `seconds` 0..300, `streak_before`, `source` prod/preview, `platform`, `app_version`. **`user_id` ve cevap KELİMESİ yok** (kullanıcı kararı yok → sadece sonuç; kelime ölçümü istenirse ayrı karar).
- **Pas (kullanıcı kararı, 15 Ara):** ölçülür ama seriyi bozmaz ve **bulma oranı paydasına girmez** — oran = found / (found+missed+left). `passes` ayrı kutu. `rounds` = pas hariç tur.
- **Rekor sunucuda tutulmadığından (#54) "üye rekoru" kutuları YOK.**
- **Test:** rollback'li DO bloğu — geçerli `pass`+`found` satırları girdi; `result='x'`, `'FOUND'` ve `guesses=7` check ile reddedildi.
- **Kalan (aynı sırayla):** web istemcisi `logKelimeAviEvent` + gizlilik §6 (12) (`LegalContent.tsx` ↔ `legal_modals.dart` ↔ `legal_text_test.dart`) → port ikizi (taslak PR, Sonraki sürüm) → `KelimeAviCard` + `api.ts`/`database.types.ts` → `TESTING.md`/`testing-olcum.md`.

**Admin kartı (15 Aralık 2026, kullanıcı isteği: Hamle Avı + Kelime Avı Oyun sekmesinde):** `KelimeAviCard` (`AdminDashboard.tsx`) ← `fetchAdminKelimeAviStats` (`api.ts`) ← `AdminKelimeAviStats` (`database.types.ts`); Hamle Avı'nın hemen altında. Sekiz kutu: oynayan kişi · toplam tur (pas hariç) · kişi başı tur · bulma oranı · ort. tahmin · ort. bulma süresi · ort. seri · pas. Bulma oranı = found / rounds (pas paydada YOK). Üye rekoru kutuları yok (sunucuda rekor tutulmuyor). Elle koşulan liste: `docs/testing-admin.md` §9.18.

## Harf Ağı kartı (15 Aralık 2026, ROADMAP #57)

Kelime Avı kartının kalıbı (`harf_agi_events` ↔ `admin_harf_agi_stats`). **Sunucu CANLIDA:** migration `20261215165236_harf_agi_events` (RLS: yalnızca `anon`/`authenticated` INSERT, okuma yok · RPC `is_admin()` kapılı, `proacl` = authenticated + service_role, anon YOK; kısıtlar rollback'li denemeyle doğrulandı: `size=6`, `result='FINISH'`, `seconds=301` reddedildi).

- **Şema:** `anon_id`, `is_guest` (sunucu varsayılanı), `size` 4/5, `result` ∈ time (süre doldu) / finish (BİTİR) / **left** (tur sürerken ÇIKIŞ), `words`, `score`, `longest`, `total_words` (tahtadaki toplam çözülebilir kelime), `seconds`, `new_record`, `source`, `platform`, `app_version`. **`user_id`, bulunan kelimeler ve tahta harfleri YOK.**
- **`left` ortalamalara GİRMEZ** (puan sayılmadı, rekor yazılmadı); "Tamamlanan" = (time+finish) / tüm tur. Doluluk = bulunan / tahtadaki kelime. Kelime bulunmadan ÇIK onaysız `left` yazar; kelime varken onay sonrası. Açılış/sonuç ekranından çıkış ölçülmez. Bir tur = en fazla BİR satır.
- **Rekor sunucuda tutulmaz** — `new_records` cihaz rekoruna göredir.
- **Admin kartı:** `HarfAgiCard` (`AdminDashboard.tsx`) ← `fetchAdminHarfAgiStats` ← `AdminHarfAgiStats`; Kelime Avı'nın altında, Oyun sekmesinin dönem seçicisini izler. Elle liste: `docs/testing-admin.md` §9.19.
- **Gizlilik:** §6 (13) (`LegalContent.tsx` ↔ `legal_modals.dart` ↔ `legal_text_test.dart`); "on üç durumda". `verify-funnel-events` sayıyı kilitler.
- **Port ikizi:** `harf_agi_api.dart` + Harf Ağı ekranına bağlama, #1058 (Harf Ağı portu) dalına bağımlı olduğundan AYRI taslak PR'da.
