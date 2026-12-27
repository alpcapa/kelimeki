// Hukuki metinlerin TEK KAYNAĞI.
//
// NEDEN AYRI DOSYA (23 Ağustos 2026): bu metinler artık İKİ yerde
// gösteriliyor — uygulama içindeki pencereler (`PrivacyModal`/`TermsModal`)
// ve derleme zamanında üretilen statik sayfalar (`/gizlilik/`,
// `/kullanim-kosullari/`). Play'in Data safety formu doğrudan açılan bir
// URL istiyor ve o form kapalı test kanalı için de zorunlu.
//
// **Metin KOPYALANMAZ.** Kopyalansaydı, portun `legal_modals.dart`'ıyla
// birlikte ÜÇ kopya olurdu ve `legal_text_test.dart` yalnızca "Son
// güncelleme" TARİHLERİNİ karşılaştırıyor, metnin kendisini DEĞİL — yani
// ayrışma sessiz kalırdı.
//
// İki tüketici arasındaki TEK fark iletişim bağlantısı: pencere içinde
// `FeedbackModal`'ı açan bir `<button>`, statik sayfada `/?contact=1`'e
// giden bir `<a>`. Bu yüzden `contact` bir prop — metnin geri kalanı ortak.
import type { ReactNode } from 'react';

/**
 * Silme talebinin sonuçlandırılma süresi (gün).
 *
 * İKİ yerde geçiyor — Gizlilik Politikası'nın "Veri Saklama Süresi" bölümü ve
 * `/hesap-silme/` sayfası — bu yüzden sabit. Sayıyı iki yere ayrı ayrı yazmak,
 * biri güncellenince ötekinin sessizce yanlış kalması demekti; üstelik ikincisi
 * Play'in Data safety formuna verilen URL, yani yanlış kalması pahalı.
 */
export const SILME_SURESI_GUN = 30;

export const Section = ({ title, children }: { title: string; children: ReactNode }) => (
  <div className="flex flex-col gap-2">
    <h3 className="font-mono font-bold text-[11px] uppercase tracking-[1.5px] text-accent border-b border-border pb-1">
      {title}
    </h3>
    {children}
  </div>
);

export const P = ({ children }: { children: ReactNode }) => (
  <p className="text-xs font-sans text-text leading-relaxed">{children}</p>
);

export function PrivacyBody({ contact }: { contact: ReactNode }) {
  return (
      <div className="flex flex-col gap-5">
        <P>
          Kelimeki olarak gizliliğinize önem veriyoruz. Bu politika, hangi verileri topladığımızı,
          nasıl kullandığımızı ve haklarınızı açıklar. Son güncelleme: 19 Aralık 2026</P>

        <Section title="1. Veri Sorumlusu">
          <P>
            Kelimeki, herhangi bir şirket ya da tüzel kişilik bulunmaksızın, bağımsız bir geliştirici
            tarafından bireysel olarak geliştirilmekte ve işletilmektedir; faaliyet merkezi
            Sarıyer, İstanbul'dur. 6698 sayılı Kişisel Verilerin Korunması Kanunu ("KVKK") anlamında
            veri sorumlusu bu bireysel geliştiricidir ve işbu politikada "Kelimeki" bu kapsamda
            anılmaktadır. Talep ve başvurularınız için 8. bölümdeki iletişim kanalını
            kullanabilirsiniz.
          </P>
        </Section>

        <Section title="2. Toplanan Veriler">
          <P>Hesap oluştururken şu bilgileri topluyoruz:</P>
          <ul className="text-xs font-sans text-text leading-relaxed list-disc list-inside flex flex-col gap-1">
            <li>Ad ve soyad (isteğe bağlı)</li>
            <li>E-posta adresi</li>
            <li>Takma isim (zorunlu — oyunlarda ve k-lig'de herkese görünür)</li>
            <li>Cinsiyet (isteğe bağlı)</li>
            <li>Doğum tarihi (isteğe bağlı)</li>
            <li>Profil fotoğrafı (isteğe bağlı)</li>
            <li>
              Passkey kullanırsanız cihazınızın açık anahtarı ve passkey'in eklenme/son kullanım
              tarihi (isteğe bağlı; yüz/parmak izi verisi cihazınızdan çıkmaz)
            </li>
            <li>Pazarlama iletişimi onayı ve onay tarihi (isteğe bağlı)</li>
            <li>
              Hoş geldiniz mesajı, arkadaşlık isteği, oyun daveti ve süre uyarısı gibi işlemsel
              e-posta bildirimlerini alma tercihi
            </li>
            <li>Oyun istatistikleri (oynanan oyunlar, kazanma/kaybetme, puan geçmişi)</li>
            <li>
              Hamle Avı bulmacalarında ulaştığınız en yüksek seri (rekor), daha önce karşınıza
              çıkan bulmacaların numaraları ve bunlardan doğru hamlesini bulduklarınızın numaraları
              (çözdüğünüz bulmaca sayısı) — aynı bulmacayı size tekrar göstermemek ve rekorunuzu ile
              çözdüğünüz bulmaca sayınızı cihazlarınız arasında taşımak için. Bu bilgi yalnızca size görünür; k-lig'e ya da
              lider tablosuna yansımaz. Üye değilseniz yalnızca cihazınızda tutulur, sunucuya
              gönderilmez
            </li>
            <li>
              Harf Ağı ve Kelime Avı'nda ulaştığınız rekorlar (Harf Ağı'nda her tahta boyutu için
              puan, kelime sayısı ve en uzun kelimenizin harf sayısı; Kelime Avı'nda en uzun seri,
              seri içindeki ortalama tahmin sayısı ve toplam süre) — rekorunuzu cihazlarınız arasında
              taşımak için. Bulduğunuz kelimeler ve cevaplar kaydedilmez. Bu bilgi yalnızca size
              görünür; k-lig'e ya da lider tablosuna yansımaz. Üye değilseniz yalnızca cihazınızda
              tutulur, sunucuya gönderilmez
            </li>
            <li>
              Arkadaşlık bağlantıları (kiminle arkadaş olduğunuz, gönderdiğiniz/aldığınız
              arkadaşlık istekleri, davet linkinizin kullanım verisi)
            </li>
            <li>
              Rastgele Oyuncu ilanı açarsanız takma adınız ve profil fotoğrafınız, ilan yayındayken
              giriş yapmış TÜM üyelere görünür (yalnızca arkadaşlarınıza değil); ilan dolunca ya da
              7 gün sonunda kalkar
            </li>
            <li>Canlı oyunlarda gönderdiğiniz oyun içi sohbet mesajları</li>
            <li>Sohbet Kuralları'nı kabul ettiğiniz tarih ve kabul ettiğiniz kural sürümü</li>
            <li>
              Otomatik süzgecin yıldızla gizlediği sohbet mesajlarının orijinal hâli — yalnızca
              şikâyet incelemesi için saklanır ve yalnızca yöneticiler görebilir
            </li>
            <li>
              "Görüş Bildir" formundan ilettiğiniz mesajlar ve size yanıt verebilmemiz için
              formda belirttiğiniz e-posta adresi — girişsiz (misafir) gönderdiğinizde de
              saklanır
            </li>
            <li>
              Kimleri engellediğiniz ve bir Canlı oyunda gönderdiğiniz uygunsuz paylaşım
              şikayetleri (şikayetin nedeni dahil)
            </li>
            <li>
              Bir oyunu hangi istemciden oynadığınız (web sitesi ya da mobil uygulama) — yalnızca
              hangi platformun ne kadar kullanıldığını ölçmek için; cihaz kimliği, marka/model ya
              da işletim sistemi sürümü gibi hiçbir ek bilgi toplanmaz
            </li>
            <li>
              Siteye ilk gelişinizde kullandığınız tanıtım bağlantısının kaynak etiketi (ör.
              bir sosyal medya paylaşımı) — yalnızca hangi kanalın ne kadar üye getirdiğini ve o
              kanaldan gelenlerin ne kadar oyun oynadığını ölçmek için. Hesabınıza kayıt anında
              tek seferlik yazılır ve sonradan değişmez; ayrıca yapay zekaya karşı oynanan bir
              oyunun başlangıç ve bitiş sayacına da eklenir. Bağlantı yoksa "direkt" olarak
              kaydedilir. Android'de bu etiket, siteden Google Play'e geçtiğinizde Play'in
              kurulum yönlendirme bilgisiyle (Install Referrer) uygulamaya da taşınır; yalnızca
              kanal ölçümü içindir, kimliğinizi ya da reklam kimliğinizi içermez. Bu etiket, aşağıda anlatılan anonim ziyaretçi sayacındaki kayıtlarla
              EŞLEŞTİRİLMEZ
            </li>
            <li>
              <strong>Yalnızca mobil uygulamada:</strong> bildirimlere izin verirseniz,
              cihazınızın bildirim adresi (Google tarafından cihaz başına üretilen, adınızı ya da
              e-postanızı taşımayan bir kod) hesabınızla birlikte saklanır — yalnızca size
              bildirim gönderebilmek için. Bildirimleri telefonunuzun ayarlarından kapatırsanız
              ya da çıkış yaparsanız bu kayıt silinir; uygulamayı kaldırdığınızda da ilk
              gönderim denemesinde geçersiz sayılıp silinir
            </li>
          </ul>
        </Section>

        <Section title="3. Verilerin Kullanım Amacı ve Hukuki Sebebi">
          <P>
            Verileriniz, hesap oluştururken verdiğiniz açık rızanıza (KVKK m.5/1) ve hizmetin
            sunulabilmesi için sözleşmenin kurulması/ifasına (KVKK m.5/2-c) dayanılarak, yalnızca
            şu amaçlarla işlenir:
          </P>
          <ul className="text-xs font-sans text-text leading-relaxed list-disc list-inside flex flex-col gap-1">
            <li>Hesap oluşturma ve kimlik doğrulama</li>
            <li>Lider tablosu ve skor kartı gösterimi</li>
            <li>Oyun deneyiminin kişiselleştirilmesi</li>
            <li>Hesap güvenliği ve destek hizmetleri</li>
            <li>
              Üyeliğiniz başladığında bir hoş geldiniz e-postası; bir arkadaşlık isteği ya da Canlı
              oyun daveti aldığınızda size e-posta ile bildirim gönderilmesi — bunlar hizmetin
              işleyişine dair işlemsel bildirimlerdir, pazarlama onayı gerektirmez ve pazarlama
              onayınızdan bağımsız olarak gönderilir
            </li>
            <li>Yalnızca ayrıca onay verdiyseniz: pazarlama/tanıtım amaçlı iletişim</li>
          </ul>
        </Section>

        <Section title="4. Veri Paylaşımı ve Aktarım">
          <P>
            Kişisel verileriniz üçüncü taraflara satış amacıyla kullanılmaz. Kayıt formundaki
            "Pazarlama iletişimi almayı kabul ediyorum" kutusunu işaretlerseniz, size pazarlama/
            tanıtım amaçlı iletişim gönderilebilir — bu kutu isteğe bağlıdır, işaretlemeseniz de
            hizmeti eksiksiz kullanabilirsiniz; bu onayı Hesap Ayarları'ndaki aynı onay kutusundan
            istediğiniz zaman verebilir ya da geri çekebilirsiniz. Hizmetin sunulabilmesi için dört
            altyapı sağlayıcısından yararlanılır: veritabanı, kimlik doğrulama ve dosya
            saklama için <strong>Supabase</strong>; e-posta bildirimlerinin (kayıt onayı, şifre
            sıfırlama, arkadaşlık/oyun daveti, süre uyarısı, destek yanıtı) gönderilmesi için
            <strong>Brevo</strong> — bu kapsamda yalnızca adınız/takma isminiz ve e-posta
            adresiniz iletilir; sitenin ve uygulamanın yayınlanması için <strong>Vercel</strong>;
            mobil uygulamada anlık bildirim gönderimi ve kullanım istatistikleri için
            <strong>Google (Firebase)</strong> — bu kapsamda cihazınızın bildirim adresi
            (cihaz başına üretilen, kimliğinizi taşımayan bir kod) ve uygulama kullanım
            olayları iletilir.
            Bu sağlayıcıların sunucuları yurt dışında bulunabilir. Böyle bir
            durumda aktarım, KVKK m.9'da aranan (yeterli korumanın bulunduğu ülke veya uygun
            güvencelerin sağlanması gibi) şartlara uygun şekilde yapılır. Yasal zorunluluk halinde
            yetkili makamlarla paylaşım yapılabilir.
          </P>
          <P>
            Bunun yanında, adınız/takma isminiz, profil fotoğrafınız ve oyun istatistikleriniz
            k-lig (lider tablosu) ve arkadaşlık arama özelliği aracılığıyla diğer KAYITLI
            kullanıcılara görünür olur; e-posta adresiniz hiçbir zaman başka bir kullanıcıya
            gösterilmez. Bir oyunu paylaşmayı seçerseniz, o oyunun tahtası ve oyuncu
            isimleri/puanları giriş yapmamış ziyaretçiler dahil herkese açık bir bağlantı
            üzerinden görülebilir hale gelir; bu paylaşım geri alınamaz. Canlı oyunlarda
            gönderdiğiniz oyun içi sohbet mesajları o oyundaki diğer katılımcılara gerçek
            zamanlı olarak görünür ve oyun bittikten sonra da saklanır; bu yazışmalar
            YALNIZCA o oyunun katılımcılarına ve (şikayet incelemesi amacıyla) yönetici
            ekibine açıktır — oyunun skoru ve tahtası tüm kayıtlı kullanıcılara görünür
            olsa bile sohbet içeriği görünmez.
          </P>
          <P>
            Kimi engellediğiniz diğer katılımcılara gösterilmez; yalnızca engellediğiniz kişi size
            oyun daveti ya da arkadaşlık isteği göndermeyi denerse, engellendiğini belirten bir
            uyarı görür. Gönderdiğiniz uygunsuz paylaşım şikayetleri yalnızca inceleme amacıyla yönetici ekibiyle paylaşılır;
            şikayet edilen kullanıcıya şikayet edildiği, kimin şikayet ettiği ya da şikayetin içeriği
            hiçbir şekilde bildirilmez.
          </P>
        </Section>

        <Section title="5. Veri Saklama Süresi">
          <P>
            Verileriniz hesabınız aktif olduğu sürece saklanır. Hesabınızı dilediğiniz zaman
            <strong> Hesap Ayarları &rsaquo; Hesabımı Sil</strong> adımıyla kendiniz
            silebilirsiniz; bu işlem onayladığınız anda uygulanır, geri alınamaz ve
            hesabınıza bağlı tüm kişisel verilerinizi (profiliniz, oyun kayıtlarınız ve
            istatistikleriniz, k-lig puanınız, Hamle Avı, Harf Ağı ve Kelime Avı rekorlarınız ile görülen ve çözdüğünüz
            Hamle Avı bulmaca listeniz, arkadaşlık bağlarınız, gönderdiğiniz oyun içi
            mesajlar, davetleriniz, geri bildirimleriniz ve profil fotoğrafınız) kapsar.
            Tek istisna, birlikte oynadığınız diğer oyuncuların bitmiş oyun kayıtlarıdır:
            onlar başka kullanıcıların kendi verisi olduğu için silinmez, ancak o kayıtlarda
            görünen adınız "Silinmiş oyuncu" olarak değiştirilir ve kaydın silinen
            hesabınızla bağlantısı kalmaz. Dilerseniz silme talebinizi 8. bölümdeki
            "Görüş Bildir" kanalından da iletebilirsiniz; bu yolla iletilen
            talepler en geç {SILME_SURESI_GUN} gün içinde sonuçlandırılır.
          </P>
          <P>
            Kayıt sırasında e-posta adresinizi doğrulamazsanız hesabınız tamamlanmamış
            sayılır: yaklaşık 20 saat sonra size bir hatırlatma e-postası gönderilir ve
            48 saat içinde hâlâ doğrulanmamışsa hesap ile birlikte o ana kadar
            oluşturulmuş kayıtlar silinir. Dilediğiniz zaman aynı e-posta adresi ve aynı
            takma adla yeniden kayıt olabilirsiniz.
          </P>
        </Section>

        <Section title="6. Çerezler ve Yerel Depolama">
          <P>
            Kelimeki, HTTP çerezi (cookie) kullanmaz. Bunun yerine oturumunuzu açık tutmak, oyun
            ilerlemenizi kaydetmek ve tercihlerinizi hatırlamak için tarayıcınızın yerel depolama
            alanı (localStorage/sessionStorage) kullanılır; bu veriler cihazınızda tutulur ve
            sunucularımıza otomatik gönderilmez. İstisna: misafir (girişsiz) oynadığınız bir
            oyunun sonucu, bağlantı yoksa ya da henüz hesabınız yoksa geçici olarak bu yerel
            depoda bekletilir; aynı cihazda daha sonra giriş yapar ya da kayıt olursanız bu
            bekleyen sonuçlar otomatik olarak hesabınıza aktarılıp sunucuya gönderilir. Reklam
            veya pazarlama amaçlı herhangi bir çerez ya da izleme teknolojisi kullanılmamaktadır.
            Kaç benzersiz ziyaretçimiz olduğunu, hangi cihaz/işletim sistemlerinden geldiğimizi
            ve kaç kişinin oyuna başladığını anlayabilmek için cihazınızda rastgele, kimliğinizle
            hiçbir şekilde ilişkilendirilmeyen anonim bir kod üretilir. Bu kod on üç durumda
            sunucuya iletilir: (1) HER ziyarette — oturum açık olsun olmasın — işletim sistemi
            tipiyle (iOS/Android/masaüstü) ve, tarayıcınızdan elde edilebiliyorsa, işletim
            sistemi sürümü/cihaz modeliyle birlikte (bu ikisi bazı tarayıcı ve cihazlarda hiç
            elde edilemez, o durumda boş kalır); girişsiz (misafir) bir ziyaretteyseniz ayrıca
            varsa bir paylaşım linkindeki kaynak etiketi de eklenir. (2) Yapay zekaya karşı bir
            oyun başlattığınızda oyuncu sayısı ve varsa kaynak etiketiyle birlikte — bu kayıt
            girişli olsanız da tutulur. (3) Uygulamada beklenmedik bir hata oluştuğunda: hatayı
            bulup düzeltebilmemiz için hatanın teknik açıklaması, oluştuğu yerin teknik izi,
            kullandığınız sürüm ve platform (web/uygulama) aynı anonim kodla birlikte
            kaydedilir. Bu kayıtlar hesabınıza bağlanmaz ve yalnızca arıza gidermek için
            tutulur; bulunduğunuz sayfanın adresi kaydedilirken davet bağlantısı gibi kişiye
            özel kısımlar temizlenir. Teknik hata açıklamaları çok nadiren yazdığınız bir metin
            parçasını içerebilir. (4) Yapay zekaya karşı bir oyunu BİTİRDİĞİNİZDE — yalnızca
            girişsiz (misafir) oynuyorsanız — oyunun süresi, oyuncu sayısı ve varsa kaynak
            etiketiyle birlikte; böylece kaç FARKLI cihazın oyunu tamamladığını sayabiliyoruz.
            Girişliyken oyun kaydı hesabınıza bağlı tutulduğundan anonim kod O KAYDA HİÇ
            YAZILMAZ (ikisi aynı kayıtta asla bulunmaz; bunu sunucu da zorunlu kılar); girişli
            bitiş için anonim kodla yalnızca aşağıdaki (7) numaralı, hesaptan bağımsız kayıt
            tutulur. (5) Oyunu
            tanıtan kısa turu açtığınızda, bitirdiğinizde ya da atladığınızda: turun hangi
            adımında ayrıldığınız, turu kendinizin mi başlattığı ve platform bilgisi anonim
            kodla birlikte kaydedilir; böylece tanıtımın işe yarayıp yaramadığını
            ölçebiliyoruz. (6) Hesap açtığınızda ve (7) girişliyken yapay zekaya karşı bir
            oyunu bitirdiğinizde: yalnızca olayın türü, platform (web/iOS/Android), uygulamadan
            geliyorsa uygulama sürümü ve olayın GÜNÜ anonim kodla birlikte kaydedilir. Bu iki
            kayda hesap kimliğiniz YAZILMAZ ve saat tutulmaz — yalnızca gün tutulduğu için kayıt,
            hesabınızın açıldığı anla da eşleştirilemez; böylece yeni gelenlerin kaçının üye
            olup oynamayı sürdürdüğünü kişileri tanımadan sayabiliyoruz. (8) Siteyi (web)
            girişsiz (misafir) ziyaret ederken: ziyaretinizin hangi adımda sona erdiği
            (karşılama sayfasında, uygulama ekranında, bir oyunda ya da mağaza bağlantısında), mağaza
            bağlantısına dokunup dokunmadığınız, oturumun süresi ve varsa kaynak etiketi anonim
            kodla birlikte kaydedilir; böylece ziyaretçilerin hangi noktada ayrıldığını ve
            reklamdan gelenlerin kaçının mağazaya gittiğini kişileri tanımadan sayabiliyoruz.
            (9) Hamle Avı'nda bir bulmacayı bulduğunuzda, süre dolduğunda ya da bulmaca
            sürerken çıktığınızda: bulmacanın numarası, sonucu (buldu / bulamadı / çıktı), geçen
            süre, o ana kadarki seriniz, girişli olup olmadığınız, platform (web/iOS/Android) ve
            uygulamadan geliyorsa uygulama sürümü anonim kodla birlikte kaydedilir; böylece
            bulmacaların ne kadar zor olduğunu kişileri tanımadan ölçebiliyoruz.
            (10) Başlattığınız bir oyunda 5. hamlenizi yaptığınızda (cihaz başına yalnızca bir
            kez, girişli olsanız da): yalnızca olayın türü, platform (web/iOS/Android),
            uygulamadan geliyorsa uygulama sürümü ve olayın GÜNÜ anonim kodla birlikte
            kaydedilir; hesap kimliğiniz yazılmaz ve saat tutulmaz. Böylece oyuna başlayanların
            kaçının oyunu gerçekten sürdürdüğünü kişileri tanımadan ölçebiliyoruz.
            (11) Kelime Avı'nı ilk kez başlattığınızda (cihaz başına yalnızca bir kez, girişli
            olsanız da): yalnızca olayın türü, platform (web/iOS/Android), uygulamadan
            geliyorsa uygulama sürümü ve olayın GÜNÜ anonim kodla birlikte kaydedilir; hesap
            kimliğiniz yazılmaz, saat tutulmaz, bulduğunuz ya da bulamadığınız kelime
            kaydedilmez. Böylece Kelime Avı'nı kaç kişinin denediğini kişileri tanımadan
            ölçebiliyoruz.
            (12) Kelime Avı'nda bir kelimeyi bulduğunuzda, bulamadığınızda (altı hamle ya da
            süre dolduğunda), kelimeyi pas geçtiğinizde ya da tur sürerken çıktığınızda: sonucu
            (buldu / bulamadı / pas / çıktı), o ana kadar yaptığınız tahmin sayısı, geçen süre,
            o ana kadarki seriniz, girişli olup olmadığınız, platform (web/iOS/Android) ve
            uygulamadan geliyorsa uygulama sürümü anonim kodla birlikte kaydedilir; hesap
            kimliğiniz yazılmaz ve kelimenin kendisi kaydedilmez. Böylece Kelime Avı'nın ne
            kadar zor olduğunu kişileri tanımadan ölçebiliyoruz.
            (13) Harf Ağı'nda bir tur bittiğinde (süre dolduğunda ya da Bitir'e bastığınızda)
            ya da tur sürerken çıktığınızda: tahta boyutu (4×4 / 5×5), sonucu (süre doldu /
            bitirildi / çıktı), bulduğunuz kelime sayısı, puanınız, en uzun kelimenizin harf
            sayısı, tahtadaki toplam kelime sayısı, geçen süre, rekor kırıp kırmadığınız,
            girişli olup olmadığınız, platform (web/iOS/Android) ve uygulamadan geliyorsa
            uygulama sürümü anonim kodla birlikte kaydedilir; hesap kimliğiniz yazılmaz,
            bulduğunuz kelimeler ve tahtadaki harfler kaydedilmez. Böylece Harf Ağı'nın ne
            kadar zor olduğunu kişileri tanımadan ölçebiliyoruz.
            Bu on üç kaydın
            hiçbirinde anonim kod ile hesap kimliğiniz BİR ARADA YER ALMAZ: girişli
            olsanız bile bu veriler hiçbir üçüncü tarafla paylaşılmaz ve hesabınızla asla
            eşleştirilmez. Yazı tipleri de dahil tüm statik
            içerikler kendi sunucularımızdan sağlanır; üçüncü taraf (ör. Google Fonts) çağrısı
            yapılmaz.
          </P>
        </Section>

        <Section title="7. KVKK Kapsamındaki Haklarınız">
          <P>KVKK m.11 uyarınca aşağıdaki haklara sahipsiniz:</P>
          <ul className="text-xs font-sans text-text leading-relaxed list-disc list-inside flex flex-col gap-1">
            <li>Kişisel verilerinizin işlenip işlenmediğini öğrenme</li>
            <li>İşlenmişse buna ilişkin bilgi talep etme</li>
            <li>İşlenme amacını ve amacına uygun kullanılıp kullanılmadığını öğrenme</li>
            <li>Yurt içinde/yurt dışında aktarıldığı üçüncü kişileri bilme</li>
            <li>Eksik veya yanlış işlenmişse düzeltilmesini isteme</li>
            <li>Silinmesini veya yok edilmesini talep etme</li>
            <li>Düzeltme/silme işlemlerinin verilerin aktarıldığı üçüncü kişilere bildirilmesini isteme</li>
            <li>Otomatik sistemlerle analiz edilmesi sonucu aleyhinize çıkan bir sonuca itiraz etme</li>
            <li>Kanuna aykırı işleme nedeniyle uğradığınız zararın giderilmesini talep etme</li>
          </ul>
        </Section>

        <Section title="8. Başvuru Usulü ve Kurul'a Şikayet Hakkı">
          <P>
            Yukarıdaki haklarınızı kullanmak için{' '}
            {contact}{' '}
            üzerinden başvurabilirsiniz. Başvurunuz niteliğine göre en geç {SILME_SURESI_GUN} gün içinde ücretsiz
            olarak sonuçlandırılır. Başvurunuzun reddedilmesi, yetersiz bulunması veya süresinde
            cevap verilmemesi halinde Kişisel Verileri Koruma Kurulu'na şikayette bulunma
            hakkınız bulunmaktadır.
          </P>
        </Section>
      </div>
  );
}

export function TermsBody({ contact }: { contact: ReactNode }) {
  return (
      <div className="flex flex-col gap-5">
        <P>
          Kelimeki'ye kaydolarak aşağıdaki koşulları okuduğunuzu ve kabul ettiğinizi beyan edersiniz.
          Son güncelleme: 12 Ekim 2026.
        </P>

        <Section title="1. Hizmet Sağlayıcı ve Kapsam">
          <P>
            Kelimeki, herhangi bir şirket ya da tüzel kişilik bulunmaksızın, bağımsız bir geliştirici
            tarafından bireysel olarak geliştirilmekte ve işletilmektedir; faaliyet merkezi
            Sarıyer, İstanbul'dur. Hizmet, Türkçe kelimelerle oynanan çevrimiçi bir kelime
            oyunudur ve oyun tahtası, Yapay Zeka'ya karşı ya da arkadaşlarınla gerçek zamanlı
            oynanan Canlı oyun, oyun içi mesajlaşma, lider tablosu (k-lig), arkadaşlık ve
            kullanıcı hesabı özelliklerini kapsar. Rastgele Oyuncu ilanı açtığınızda takma adınız ve
            profil fotoğrafınız giriş yapmış tüm üyelere görünür; tanımadığınız kişilerle de 3.
            bölümdeki kurallar geçerlidir. Hizmet ücretsizdir ve herhangi bir bildirimde bulunmaksızın değiştirilebilir
            ya da sonlandırılabilir.
          </P>
        </Section>

        <Section title="2. Hesap Sorumluluğu">
          <P>
            Kayıt sırasında verdiğiniz bilgilerin doğru ve güncel olması zorunludur. Hesap
            güvenliğinizden yalnızca siz sorumlusunuz; şifrenizi kimseyle paylaşmayınız. Hesabınızı
            başkasına devredemezsiniz. Hesabınızı dilediğiniz zaman Hesap Ayarları'ndan kendiniz
            silebilirsiniz; silme kalıcıdır ve geri alınamaz, kapsamı Gizlilik Politikası'nın 5.
            bölümünde açıklanmıştır.
          </P>
        </Section>

        <Section title="3. Kabul Edilemez Kullanım">
          <P>
            Kelimeki'de aşağıdaki davranışlara sıfır tolerans uygulanır:
          </P>
          <ul className="text-xs font-sans text-text leading-relaxed list-disc list-inside flex flex-col gap-1">
            <li>Otomatik araçlar veya botlar aracılığıyla oyun oynamak</li>
            <li>Sistemi manipüle etmeye veya güvenlik açıklarını istismar etmeye çalışmak</li>
            <li>Başkasının hesabına yetkisiz erişim sağlamaya çalışmak</li>
            <li>Arkadaşlık isteklerini veya davet linkini spam, taciz ya da istenmeyen toplu davet amacıyla kullanmak</li>
            <li>
              Oyun içi mesajlaşmada, takma adda veya profil fotoğrafında şunları paylaşmak:
              <ul className="list-[circle] list-inside pl-4 mt-1 flex flex-col gap-0.5">
                <li>cinsel ya da müstehcen içerik,</li>
                <li>hakaret, aşağılama, küfür,</li>
                <li>din, dil, ırk, etnik köken, cinsiyet, cinsel yönelim ya da engellilik temelinde nefret söylemi veya ayrımcılık,</li>
                <li>tehdit, şiddete teşvik, taciz ya da ısrarlı rahatsız etme,</li>
                <li>başkasına ait kişisel bilgileri (adres, telefon, fotoğraf vb.) izinsiz paylaşmak,</li>
                <li>reşit olmayanlara yönelik her türlü uygunsuz içerik ya da iletişim,</li>
                <li>spam, reklam, dolandırıcılık veya hukuka aykırı herhangi bir içerik.</li>
              </ul>
            </li>
          </ul>
        </Section>

        <Section title="4. Hesap Askıya Alma">
          <P>
            Yukarıdaki kurallara aykırı davranış tespit edilmesi durumunda hesabınız önceden
            bildirim yapılmaksızın askıya alınabilir veya silinebilir.
          </P>
        </Section>

        <Section title="5. Sorumluluk Sınırlaması">
          <P>
            Kelimeki, hizmet kesintileri, veri kayıpları veya üçüncü taraf hizmetlerinden
            kaynaklanan zararlardan sorumlu değildir. Hizmet "olduğu gibi" sunulmaktadır.
          </P>
          <P>
            Oyun içi mesajlaşma, aynı Canlı oyunda oynayan kullanıcılar arasında açıktır; oyuncuların
            birbiriyle arkadaş olması gerekmez (ör. Rastgele Oyuncu ilanıyla başlayan oyunlar).
            Dilediğiniz kişiyi sessize alabilir ya da şikayet edebilirsiniz. Mesajlar bir kişi tarafından önceden okunmaz; 3. bölümde sayılan
            uygunsuz ifadeler otomatik bir süzgeçle yıldızla (*) gizlenir ve süzgece
            takılan takma isimler kabul edilmez. Hiçbir süzgeç kusursuz değildir.{' '}
            <strong>
              Bir mesajın içeriğinden ve doğurabileceği her türlü hukuki sonuçtan mesajı gönderen
              kullanıcı sorumludur.
            </strong>{' '}
            Uygunsuz bir mesajla karşılaşan kullanıcı, sohbet ekranındaki ayarlardan o kişiyi
            engelleyebilir ve şikâyet edebilir. Bize ulaşan şikâyetler incelenir. 3. bölüme aykırı
            içerik kaldırılabilir ve gönderenin hesabı önceden bildirim yapılmaksızın askıya
            alınabilir veya silinebilir. Yasal olarak zorunlu hâllerde ilgili bilgiler yetkili
            mercilerle paylaşılabilir.
          </P>
        </Section>

        <Section title="6. Değişiklikler">
          <P>
            Bu koşullar zaman zaman güncellenebilir. Değişiklikler yayımlandıktan sonra hizmeti
            kullanmaya devam etmeniz, güncel koşulları kabul ettiğiniz anlamına gelir.
          </P>
        </Section>

        <Section title="7. İletişim">
          <P>
            Sorularınız için:{' '}
            {contact}
          </P>
        </Section>
      </div>
  );
}
