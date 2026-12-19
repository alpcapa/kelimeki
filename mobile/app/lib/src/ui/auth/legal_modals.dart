// Kullanım Koşulları + Gizlilik Politikası — web'deki metnin portu.
//
// KAYNAK: `src/legal/LegalContent.tsx` (23 Ağustos 2026'da
// `TermsModal.tsx`/`PrivacyModal.tsx`ten oraya taşındı — aynı metni artık
// `/gizlilik/` ve `/kullanim-kosullari/` statik sayfaları da tüketiyor).
// `test/legal_text_test.dart` tazeliği o dosyaya karşı ölçüyor.
//
// METİNLER WEB'DEN BİREBİR KOPYALANMIŞTIR — hukuki metin özetlenmez,
// yeniden yazılmaz (HelpModal'daki aynı kural). Web metni değişirse buraya
// da aynen taşınmalı. Web'de her iki modal da "Görüş Bildir formu" linkiyle
// FeedbackModal açar — o form henüz portlanmadı (Supabase'e yazıyor, auth
// fazının sonraki parçası); link burada dürüst "kelimeki.com üzerinden"
// diyaloğu gösterir, metnin kendisi değişmez.
import 'package:flutter/material.dart';

import '../game/modal_shell.dart';
import '../tokens.dart';

const Color _text = kText;
const Color _accent = kAccent;
const Color _border = kBorder;

Future<void> showTermsModal(BuildContext context, {VoidCallback? onFeedback}) =>
    showDialog<void>(
        context: context,
        builder: (context) => TermsModal(onFeedback: onFeedback));

Future<void> showPrivacyModal(BuildContext context,
        {VoidCallback? onFeedback}) =>
    showDialog<void>(
        context: context,
        builder: (context) => PrivacyModal(onFeedback: onFeedback));

// ── Ortak metin parçaları (web Section/P/liste) ───────────────────────────

const TextStyle _pStyle = TextStyle(fontSize: 12, height: 1.625, color: _text);

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Section(this.title, this.children);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.only(bottom: 4),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: _border)),
          ),
          child: Text(
            title,
            style: const TextStyle(
              fontFamily: 'SpaceMono',
              fontSize: 11,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w700,
              color: _accent,
            ),
          ),
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          children[i],
        ],
      ],
    );
  }
}

class _P extends StatelessWidget {
  final String text;
  const _P(this.text);
  @override
  Widget build(BuildContext context) => Text(text, style: _pStyle);
}

/// Kalın bir cümle taşıyan paragraf (web `<P>` içinde `<strong>`).
class _PRich extends StatelessWidget {
  final List<InlineSpan> spans;
  const _PRich(this.spans);
  @override
  Widget build(BuildContext context) =>
      Text.rich(TextSpan(style: _pStyle, children: spans));
}

class _Bullets extends StatelessWidget {
  final List<String> items;
  const _Bullets(this.items);
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('•  ', style: _pStyle),
              Expanded(child: Text(items[i], style: _pStyle)),
            ],
          ),
        ],
      ],
    );
  }
}

/// "Sorularınız için: Görüş Bildir formu" satırı — link kısmı tıklanabilir.
class _FeedbackLinkLine extends StatelessWidget {
  final String prefix;
  final String suffix;

  /// "Görüş Bildir formu"nu açan callback — AuthModal kurar (kendisi
  /// FeedbackModal'ı auth+repo ile açar); null ise link ölü görünmesin
  /// diye satır DÜZ METİN olarak çizilir (yalnızca modalın doğrudan,
  /// callback'siz kurulduğu test/önizleme durumları).
  final VoidCallback? onTap;

  const _FeedbackLinkLine({required this.prefix, this.suffix = '', this.onTap});

  @override
  Widget build(BuildContext context) {
    if (onTap == null) {
      // Ölü (tıklanamaz) bir link göstermektense düz metin.
      return Text('${prefix}Görüş Bildir formu$suffix', style: _pStyle);
    }
    return Text.rich(
      TextSpan(children: [
        TextSpan(text: prefix, style: _pStyle),
        // ⚠ BİLİNÇLİ İSTİSNA — 48px dokunma hedefi UYGULANMADI (24 Ağustos
        // 2026): bu link akan bir PARAGRAFIN içinde (`WidgetSpan`), yani
        // kutusunu büyütmek satır yüksekliğini büyütür ve paragrafı
        // aralıklı/bozuk gösterir. Metin içi bir bağlantıda asgariyi
        // dayatmak, düzeltmekten çok bozar. Aynı forma Setup'ın altındaki
        // "Görüş Bildir" yolundan da (48px'lik hedefle) ulaşılıyor.
        WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: GestureDetector(
            onTap: onTap,
            child: Text(
              'Görüş Bildir formu',
              style: _pStyle.copyWith(
                fontFamily: 'SpaceMono',
                color: _accent,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ),
        TextSpan(text: suffix, style: _pStyle),
      ]),
    );
  }
}

class _StackedSections extends StatelessWidget {
  final List<Widget> children;
  const _StackedSections(this.children);
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(height: 20),
          children[i],
        ],
      ],
    );
  }
}

// ── Kullanım Koşulları ────────────────────────────────────────────────────

class TermsModal extends StatelessWidget {
  final VoidCallback? onFeedback;
  const TermsModal({super.key, this.onFeedback});

  @override
  Widget build(BuildContext context) {
    return KModal(
      title: 'Kullanım Koşulları',
      child: _StackedSections([
        const _P(
            "Kelimeki'ye kaydolarak aşağıdaki koşulları okuduğunuzu ve kabul "
            'ettiğinizi beyan edersiniz. Son güncelleme: 12 Ekim 2026.'),
        const _Section('1. Hizmet Sağlayıcı ve Kapsam', [
          _P('Kelimeki, herhangi bir şirket ya da tüzel kişilik '
              'bulunmaksızın, bağımsız bir geliştirici tarafından bireysel '
              'olarak geliştirilmekte ve işletilmektedir; faaliyet merkezi '
              "Sarıyer, İstanbul'dur. Hizmet, Türkçe kelimelerle oynanan "
              'çevrimiçi bir kelime oyunudur ve oyun tahtası, Yapay Zeka\'ya '
              'karşı ya da arkadaşlarınla gerçek zamanlı oynanan Canlı oyun, '
              'oyun içi mesajlaşma, lider tablosu (k-lig), arkadaşlık ve '
              'kullanıcı hesabı özelliklerini kapsar. Rastgele Oyuncu ilanı '
              'açtığınızda takma adınız ve profil fotoğrafınız giriş yapmış '
              'tüm üyelere görünür; tanımadığınız kişilerle de 3. bölümdeki '
              'kurallar geçerlidir. Hizmet '
              'ücretsizdir ve herhangi bir bildirimde bulunmaksızın '
              'değiştirilebilir ya da sonlandırılabilir.'),
        ]),
        const _Section('2. Hesap Sorumluluğu', [
          _P('Kayıt sırasında verdiğiniz bilgilerin doğru ve güncel olması '
              'zorunludur. Hesap güvenliğinizden yalnızca siz sorumlusunuz; '
              'şifrenizi kimseyle paylaşmayınız. Hesabınızı başkasına '
              'devredemezsiniz. Hesabınızı dilediğiniz zaman Hesap '
              'Ayarları\'ndan kendiniz silebilirsiniz; silme kalıcıdır ve '
              'geri alınamaz, kapsamı Gizlilik Politikası\'nın 5. bölümünde '
              'açıklanmıştır.'),
        ]),
        const _Section('3. Kabul Edilemez Kullanım', [
          _P("Kelimeki'de aşağıdaki davranışlara sıfır tolerans uygulanır:"),
          _Bullets([
            'Otomatik araçlar veya botlar aracılığıyla oyun oynamak',
            'Sistemi manipüle etmeye veya güvenlik açıklarını istismar '
                'etmeye çalışmak',
            'Başkasının hesabına yetkisiz erişim sağlamaya çalışmak',
            'Arkadaşlık isteklerini veya davet linkini spam, taciz ya da '
                'istenmeyen toplu davet amacıyla kullanmak',
            // Web'de iç içe bir liste (`list-[circle]`); burada alt
            // maddeler aynı madde içinde ◦ ile satır satır.
            'Oyun içi mesajlaşmada, takma adda veya profil fotoğrafında '
                'şunları paylaşmak:\n'
                '◦ cinsel ya da müstehcen içerik,\n'
                '◦ hakaret, aşağılama, küfür,\n'
                '◦ din, dil, ırk, etnik köken, cinsiyet, cinsel yönelim ya da '
                'engellilik temelinde nefret söylemi veya ayrımcılık,\n'
                '◦ tehdit, şiddete teşvik, taciz ya da ısrarlı rahatsız '
                'etme,\n'
                '◦ başkasına ait kişisel bilgileri (adres, telefon, fotoğraf '
                'vb.) izinsiz paylaşmak,\n'
                '◦ reşit olmayanlara yönelik her türlü uygunsuz içerik ya da '
                'iletişim,\n'
                '◦ spam, reklam, dolandırıcılık veya hukuka aykırı herhangi '
                'bir içerik.',
          ]),
        ]),
        const _Section('4. Hesap Askıya Alma', [
          _P('Yukarıdaki kurallara aykırı davranış tespit edilmesi durumunda '
              'hesabınız önceden bildirim yapılmaksızın askıya alınabilir '
              'veya silinebilir.'),
        ]),
        const _Section('5. Sorumluluk Sınırlaması', [
          _P('Kelimeki, hizmet kesintileri, veri kayıpları veya üçüncü taraf '
              'hizmetlerinden kaynaklanan zararlardan sorumlu değildir. '
              'Hizmet "olduğu gibi" sunulmaktadır.'),
          _PRich([
            TextSpan(
                text: 'Oyun içi mesajlaşma, aynı Canlı oyunda oynayan '
                    'kullanıcılar arasında açıktır; oyuncuların birbiriyle '
                    'arkadaş olması gerekmez (ör. Rastgele Oyuncu ilanıyla '
                    'başlayan oyunlar). Dilediğiniz kişiyi sessize alabilir '
                    'ya da şikayet edebilirsiniz. Mesajlar bir '
                    'kişi tarafından önceden okunmaz; 3. bölümde sayılan '
                    'uygunsuz ifadeler otomatik bir süzgeçle yıldızla (*) '
                    'gizlenir ve süzgece takılan takma isimler kabul edilmez. '
                    'Hiçbir süzgeç kusursuz değildir. '),
            TextSpan(
                text: 'Bir mesajın içeriğinden ve doğurabileceği her türlü '
                    'hukuki sonuçtan mesajı gönderen kullanıcı sorumludur.',
                style: TextStyle(fontWeight: FontWeight.bold)),
            TextSpan(
                text: ' Uygunsuz bir mesajla karşılaşan kullanıcı, sohbet '
                    'ekranındaki ayarlardan o kişiyi engelleyebilir ve '
                    'şikâyet edebilir. Bize ulaşan şikâyetler incelenir. 3. '
                    'bölüme aykırı içerik kaldırılabilir ve gönderenin '
                    'hesabı önceden bildirim yapılmaksızın askıya alınabilir '
                    'veya silinebilir. Yasal olarak zorunlu hâllerde ilgili '
                    'bilgiler yetkili mercilerle paylaşılabilir.'),
          ]),
        ]),
        const _Section('6. Değişiklikler', [
          _P('Bu koşullar zaman zaman güncellenebilir. Değişiklikler '
              'yayımlandıktan sonra hizmeti kullanmaya devam etmeniz, güncel '
              'koşulları kabul ettiğiniz anlamına gelir.'),
        ]),
        _Section('7. İletişim', [
          _FeedbackLinkLine(prefix: 'Sorularınız için: ', onTap: onFeedback),
        ]),
      ]),
    );
  }
}

// ── Gizlilik Politikası ───────────────────────────────────────────────────

class PrivacyModal extends StatelessWidget {
  final VoidCallback? onFeedback;
  const PrivacyModal({super.key, this.onFeedback});

  @override
  Widget build(BuildContext context) {
    return KModal(
      title: 'Gizlilik Politikası',
      child: _StackedSections([
        const _P('Kelimeki olarak gizliliğinize önem veriyoruz. Bu politika, '
            'hangi verileri topladığımızı, nasıl kullandığımızı ve '
            'haklarınızı açıklar. Son güncelleme: 19 Aralık 2026.'),
        const _Section('1. Veri Sorumlusu', [
          _P('Kelimeki, herhangi bir şirket ya da tüzel kişilik '
              'bulunmaksızın, bağımsız bir geliştirici tarafından bireysel '
              'olarak geliştirilmekte ve işletilmektedir; faaliyet merkezi '
              "Sarıyer, İstanbul'dur. 6698 sayılı Kişisel Verilerin Korunması "
              'Kanunu ("KVKK") anlamında veri sorumlusu bu bireysel '
              'geliştiricidir ve işbu politikada "Kelimeki" bu kapsamda '
              'anılmaktadır. Talep ve başvurularınız için 8. bölümdeki '
              'iletişim kanalını kullanabilirsiniz.'),
        ]),
        const _Section('2. Toplanan Veriler', [
          _P('Hesap oluştururken şu bilgileri topluyoruz:'),
          _Bullets([
            'Ad ve soyad (isteğe bağlı)',
            'E-posta adresi',
            'Takma isim (zorunlu — oyunlarda ve k-lig\'de herkese görünür)',
            'Cinsiyet (isteğe bağlı)',
            'Doğum tarihi (isteğe bağlı)',
            'Profil fotoğrafı (isteğe bağlı)',
            "Passkey kullanırsanız cihazınızın açık anahtarı ve passkey'in "
                'eklenme/son kullanım tarihi (isteğe bağlı; yüz/parmak izi '
                'verisi cihazınızdan çıkmaz)',
            'Pazarlama iletişimi onayı ve onay tarihi (isteğe bağlı)',
            'Hoş geldiniz mesajı, arkadaşlık isteği, oyun daveti ve süre '
                'uyarısı gibi işlemsel e-posta bildirimlerini alma tercihi',
            'Oyun istatistikleri (oynanan oyunlar, kazanma/kaybetme, puan '
                'geçmişi)',
            'Hamle Avı bulmacalarında ulaştığınız en yüksek seri (rekor), daha '
                'önce karşınıza çıkan bulmacaların numaraları ve bunlardan doğru '
                'hamlesini bulduklarınızın numaraları (çözdüğünüz bulmaca sayısı) '
                '— aynı bulmacayı size tekrar göstermemek ve rekorunuzu ile '
                'çözdüğünüz bulmaca sayınızı cihazlarınız arasında taşımak için. '
                "Bu bilgi yalnızca size görünür; k-lig'e ya da lider tablosuna "
                'yansımaz. Üye değilseniz yalnızca cihazınızda tutulur, '
                'sunucuya gönderilmez',
            "Harf Ağı ve Kelime Avı'nda ulaştığınız rekorlar (Harf Ağı'nda her "
                'tahta boyutu için puan, kelime sayısı ve en uzun kelimenizin '
                "harf sayısı; Kelime Avı'nda en uzun seri, seri içindeki ortalama "
                'tahmin sayısı ve toplam süre) — rekorunuzu cihazlarınız arasında '
                'taşımak için. Bulduğunuz kelimeler ve cevaplar kaydedilmez. Bu '
                "bilgi yalnızca size görünür; k-lig'e ya da lider tablosuna "
                'yansımaz. Üye değilseniz yalnızca cihazınızda tutulur, '
                'sunucuya gönderilmez',
            'Arkadaşlık bağlantıları (kiminle arkadaş olduğunuz, '
                'gönderdiğiniz/aldığınız arkadaşlık istekleri, davet '
                'linkinizin kullanım verisi)',
            'Rastgele Oyuncu ilanı açarsanız takma adınız ve profil '
                'fotoğrafınız, ilan yayındayken giriş yapmış TÜM üyelere '
                'görünür (yalnızca arkadaşlarınıza değil); ilan dolunca ya '
                'da 7 gün sonunda kalkar',
            'Canlı oyunlarda gönderdiğiniz oyun içi sohbet mesajları',
            "Sohbet Kuralları'nı kabul ettiğiniz tarih ve kabul ettiğiniz "
                'kural sürümü',
            'Otomatik süzgecin yıldızla gizlediği sohbet mesajlarının orijinal '
                'hâli — yalnızca şikâyet incelemesi için saklanır ve yalnızca '
                'yöneticiler görebilir',
            '"Görüş Bildir" formundan ilettiğiniz mesajlar ve size yanıt '
                'verebilmemiz için formda belirttiğiniz e-posta adresi — '
                'girişsiz (misafir) gönderdiğinizde de saklanır',
            'Kimleri engellediğiniz ve bir Canlı oyunda gönderdiğiniz '
                'uygunsuz paylaşım şikayetleri (şikayetin nedeni dahil)',
            'Bir oyunu hangi istemciden oynadığınız (web sitesi ya da mobil '
                'uygulama) — yalnızca hangi platformun ne kadar kullanıldığını '
                'ölçmek için; cihaz kimliği, marka/model ya da işletim sistemi '
                'sürümü gibi hiçbir ek bilgi toplanmaz',
            'Siteye ilk gelişinizde kullandığınız tanıtım bağlantısının kaynak '
                'etiketi (ör. bir sosyal medya paylaşımı) — yalnızca hangi '
                'kanalın ne kadar üye getirdiğini ve o kanaldan gelenlerin ne '
                'kadar oyun oynadığını ölçmek için. Hesabınıza kayıt anında tek '
                'seferlik yazılır ve sonradan değişmez; ayrıca yapay zekaya '
                'karşı oynanan bir oyunun başlangıç ve bitiş sayacına da '
                'eklenir. Bağlantı yoksa "direkt" olarak kaydedilir. '
                'Android\'de bu etiket, siteden Google Play\'e geçtiğinizde '
                'Play\'in kurulum yönlendirme bilgisiyle (Install Referrer) '
                'uygulamaya da taşınır; yalnızca kanal ölçümü içindir, '
                'kimliğinizi ya da reklam kimliğinizi içermez. Bu etiket, '
                'aşağıda anlatılan anonim ziyaretçi sayacındaki kayıtlarla '
                'EŞLEŞTİRİLMEZ',
          ]),
        ]),
        const _Section('3. Verilerin Kullanım Amacı ve Hukuki Sebebi', [
          _P('Verileriniz, hesap oluştururken verdiğiniz açık rızanıza '
              '(KVKK m.5/1) ve hizmetin sunulabilmesi için sözleşmenin '
              'kurulması/ifasına (KVKK m.5/2-c) dayanılarak, yalnızca şu '
              'amaçlarla işlenir:'),
          _Bullets([
            'Hesap oluşturma ve kimlik doğrulama',
            'Lider tablosu ve skor kartı gösterimi',
            'Oyun deneyiminin kişiselleştirilmesi',
            'Hesap güvenliği ve destek hizmetleri',
            'Üyeliğiniz başladığında bir hoş geldiniz e-postası; bir '
                'arkadaşlık isteği ya da Canlı oyun daveti aldığınızda size '
                'e-posta ile bildirim gönderilmesi — bunlar hizmetin '
                'işleyişine dair işlemsel bildirimlerdir, pazarlama onayı '
                'gerektirmez ve pazarlama onayınızdan bağımsız olarak '
                'gönderilir',
            'Yalnızca ayrıca onay verdiyseniz: pazarlama/tanıtım amaçlı '
                'iletişim',
          ]),
        ]),
        const _Section('4. Veri Paylaşımı ve Aktarım', [
          _P('Kişisel verileriniz üçüncü taraflara satış amacıyla '
              'kullanılmaz. Kayıt formundaki "Pazarlama iletişimi almayı '
              'kabul ediyorum" kutusunu işaretlerseniz, size pazarlama/'
              'tanıtım amaçlı iletişim gönderilebilir — bu kutu isteğe '
              'bağlıdır, işaretlemeseniz de hizmeti eksiksiz '
              'kullanabilirsiniz; bu onayı Hesap Ayarları\'ndaki aynı onay '
              'kutusundan istediğiniz zaman verebilir ya da geri '
              'çekebilirsiniz. Hizmetin sunulabilmesi için üç altyapı '
              'sağlayıcısından yararlanılır: veritabanı, kimlik doğrulama ve '
              'dosya saklama için Supabase; e-posta bildirimlerinin (kayıt '
              'onayı, şifre sıfırlama, arkadaşlık/oyun daveti, süre uyarısı, '
              'destek yanıtı) gönderilmesi için Brevo — bu kapsamda yalnızca '
              'adınız/takma isminiz ve e-posta adresiniz iletilir; sitenin ve '
              'uygulamanın yayınlanması için Vercel. Bu sağlayıcıların '
              'sunucuları yurt dışında bulunabilir. Böyle bir durumda '
              'aktarım, KVKK m.9\'da aranan '
              '(yeterli korumanın bulunduğu ülke veya uygun güvencelerin '
              'sağlanması gibi) şartlara uygun şekilde yapılır. Yasal '
              'zorunluluk halinde yetkili makamlarla paylaşım yapılabilir.'),
          _P('Bunun yanında, adınız/takma isminiz, profil fotoğrafınız ve '
              'oyun istatistikleriniz k-lig (lider tablosu) ve arkadaşlık '
              'arama özelliği aracılığıyla diğer KAYITLI kullanıcılara '
              'görünür olur; e-posta adresiniz hiçbir zaman başka bir '
              'kullanıcıya gösterilmez. Bir oyunu paylaşmayı seçerseniz, o '
              'oyunun tahtası ve oyuncu isimleri/puanları giriş yapmamış '
              'ziyaretçiler dahil herkese açık bir bağlantı üzerinden '
              'görülebilir hale gelir; bu paylaşım geri alınamaz. Canlı '
              'oyunlarda gönderdiğiniz oyun içi sohbet mesajları o oyundaki '
              'diğer katılımcılara gerçek zamanlı olarak görünür ve oyun '
              'bittikten sonra da saklanır; bu yazışmalar YALNIZCA o oyunun '
              'katılımcılarına ve (şikayet incelemesi amacıyla) yönetici '
              'ekibine açıktır — oyunun skoru ve tahtası tüm kayıtlı '
              'kullanıcılara görünür olsa bile sohbet içeriği görünmez.'),
          _P('Kimi engellediğiniz diğer katılımcılara gösterilmez; yalnızca '
              'engellediğiniz kişi size oyun daveti ya da arkadaşlık isteği '
              'göndermeyi denerse, engellendiğini belirten bir uyarı görür. '
              'Gönderdiğiniz uygunsuz paylaşım şikayetleri yalnızca inceleme amacıyla yönetici ekibiyle '
              'paylaşılır; şikayet edilen kullanıcıya şikayet edildiği, '
              'kimin şikayet ettiği ya da şikayetin içeriği hiçbir şekilde '
              'bildirilmez.'),
        ]),
        const _Section('5. Veri Saklama Süresi', [
          _P('Verileriniz hesabınız aktif olduğu sürece saklanır. Hesabınızı '
              'dilediğiniz zaman Hesap Ayarları › Hesabımı Sil adımıyla '
              'kendiniz silebilirsiniz; bu işlem onayladığınız anda '
              'uygulanır, geri alınamaz ve hesabınıza bağlı tüm kişisel '
              'verilerinizi (profiliniz, oyun kayıtlarınız ve '
              'istatistikleriniz, k-lig puanınız, Hamle Avı, Harf Ağı ve Kelime Avı rekorlarınız ile '
              'görülen ve çözdüğünüz Hamle Avı bulmaca listeniz, arkadaşlık bağlarınız, '
              'gönderdiğiniz oyun içi mesajlar, davetleriniz, '
              'geri bildirimleriniz ve profil fotoğrafınız) kapsar. Tek '
              'istisna, birlikte oynadığınız diğer oyuncuların bitmiş oyun '
              'kayıtlarıdır: onlar başka kullanıcıların kendi verisi olduğu '
              'için silinmez, ancak o kayıtlarda görünen adınız "Silinmiş '
              'oyuncu" olarak değiştirilir ve kaydın silinen hesabınızla '
              'bağlantısı kalmaz. Dilerseniz silme talebinizi 8. bölümdeki '
              '"Görüş Bildir" kanalından da iletebilirsiniz; bu yolla '
              'iletilen talepler en geç 30 gün içinde sonuçlandırılır.'),
          _P('Kayıt sırasında e-posta adresinizi doğrulamazsanız hesabınız '
              'tamamlanmamış sayılır: yaklaşık 20 saat sonra size bir '
              'hatırlatma e-postası gönderilir ve 48 saat içinde hâlâ '
              'doğrulanmamışsa hesap ile birlikte o ana kadar oluşturulmuş '
              'kayıtlar silinir. Dilediğiniz zaman aynı e-posta adresi ve '
              'aynı takma adla yeniden kayıt olabilirsiniz.'),
        ]),
        const _Section('6. Çerezler ve Yerel Depolama', [
          _P('Kelimeki, HTTP çerezi (cookie) kullanmaz. Bunun yerine '
              'oturumunuzu açık tutmak, oyun ilerlemenizi kaydetmek ve '
              'tercihlerinizi hatırlamak için tarayıcınızın yerel depolama '
              'alanı (localStorage/sessionStorage) kullanılır; bu veriler '
              'cihazınızda tutulur ve sunucularımıza otomatik gönderilmez. '
              'İstisna: misafir (girişsiz) oynadığınız bir oyunun sonucu, '
              'bağlantı yoksa ya da henüz hesabınız yoksa geçici olarak bu '
              'yerel depoda bekletilir; aynı cihazda daha sonra giriş yapar '
              'ya da kayıt olursanız bu bekleyen sonuçlar otomatik olarak '
              'hesabınıza aktarılıp sunucuya gönderilir. Reklam veya '
              'pazarlama amaçlı herhangi bir çerez ya da izleme teknolojisi '
              'kullanılmamaktadır. Kaç benzersiz ziyaretçimiz olduğunu, '
              'hangi cihaz/işletim sistemlerinden geldiğimizi ve kaç '
              'kişinin oyuna başladığını anlayabilmek için cihazınızda '
              'rastgele, kimliğinizle hiçbir şekilde ilişkilendirilmeyen '
              'anonim bir kod üretilir. Bu kod on üç durumda sunucuya '
              'iletilir: '
              '(1) HER ziyarette — oturum açık olsun olmasın — işletim '
              'sistemi tipiyle (iOS/Android/masaüstü) ve, tarayıcınızdan '
              'elde edilebiliyorsa, işletim sistemi sürümü/cihaz modeliyle '
              'birlikte (bu ikisi bazı tarayıcı ve cihazlarda hiç elde '
              'edilemez, o durumda boş kalır); girişsiz (misafir) bir '
              'ziyaretteyseniz ayrıca varsa bir paylaşım linkindeki kaynak '
              'etiketi de eklenir. (2) Yapay zekaya karşı bir oyun '
              'başlattığınızda oyuncu sayısı ve varsa kaynak etiketiyle '
              'birlikte — bu kayıt girişli olsanız da tutulur. (3) '
              'Uygulamada beklenmedik bir hata oluştuğunda: hatayı bulup '
              'düzeltebilmemiz için hatanın teknik açıklaması, oluştuğu '
              'yerin teknik izi, kullandığınız sürüm ve platform '
              '(web/uygulama) aynı anonim kodla birlikte kaydedilir. Bu '
              'kayıtlar hesabınıza bağlanmaz ve yalnızca arıza gidermek için '
              'tutulur; bulunduğunuz sayfanın adresi kaydedilirken davet '
              'bağlantısı gibi kişiye özel kısımlar temizlenir. Teknik hata '
              'açıklamaları çok nadiren yazdığınız bir metin parçasını '
              'içerebilir. (4) Yapay zekaya karşı bir oyunu BİTİRDİĞİNİZDE — '
              'yalnızca girişsiz (misafir) oynuyorsanız — oyunun süresi, '
              'oyuncu sayısı ve varsa kaynak etiketiyle birlikte; böylece kaç '
              'FARKLI cihazın oyunu tamamladığını sayabiliyoruz. Girişliyken '
              'oyun kaydı hesabınıza bağlı tutulduğundan anonim kod O KAYDA '
              'HİÇ YAZILMAZ (ikisi aynı kayıtta asla bulunmaz; bunu sunucu da '
              'zorunlu kılar); girişli bitiş için anonim kodla yalnızca '
              'aşağıdaki (7) numaralı, hesaptan bağımsız kayıt tutulur. (5) '
              'Oyunu tanıtan kısa turu açtığınızda, '
              'bitirdiğinizde ya da atladığınızda: turun hangi adımında '
              'ayrıldığınız, turu kendinizin mi başlattığı ve platform '
              'bilgisi anonim kodla birlikte kaydedilir; böylece tanıtımın '
              'işe yarayıp yaramadığını ölçebiliyoruz. (6) Hesap '
              'açtığınızda ve (7) girişliyken yapay zekaya karşı bir oyunu '
              'bitirdiğinizde: yalnızca olayın türü, platform '
              '(web/iOS/Android), uygulamadan geliyorsa uygulama sürümü ve '
              'olayın GÜNÜ anonim kodla birlikte kaydedilir. Bu iki kayda '
              'hesap kimliğiniz YAZILMAZ ve saat tutulmaz — yalnızca gün '
              'tutulduğu için kayıt, hesabınızın açıldığı anla da '
              'eşleştirilemez; böylece yeni gelenlerin kaçının üye olup '
              'oynamayı sürdürdüğünü kişileri tanımadan sayabiliyoruz. '
              '(8) Siteyi (web) girişsiz (misafir) ziyaret ederken: '
              'ziyaretinizin hangi adımda sona erdiği (karşılama sayfasında, '
              'uygulama ekranında, bir oyunda ya da mağaza bağlantısında), '
              'mağaza bağlantısına dokunup dokunmadığınız, oturumun süresi '
              've varsa kaynak etiketi anonim kodla birlikte kaydedilir; '
              'böylece ziyaretçilerin hangi noktada ayrıldığını ve '
              'reklamdan gelenlerin kaçının mağazaya gittiğini kişileri '
              'tanımadan sayabiliyoruz. '
              "(9) Hamle Avı'nda bir bulmacayı bulduğunuzda, süre "
              'dolduğunda ya da bulmaca sürerken çıktığınızda: bulmacanın '
              'numarası, sonucu (buldu / bulamadı / çıktı), geçen süre, o '
              'ana kadarki seriniz, girişli olup olmadığınız, platform '
              '(web/iOS/Android) ve uygulamadan geliyorsa uygulama sürümü '
              'anonim kodla birlikte kaydedilir; böylece bulmacaların ne '
              'kadar zor olduğunu kişileri tanımadan ölçebiliyoruz. '
              '(10) Başlattığınız bir oyunda 5. hamlenizi yaptığınızda '
              '(cihaz başına yalnızca bir kez, girişli olsanız da): yalnızca '
              'olayın türü, platform (web/iOS/Android), uygulamadan '
              'geliyorsa uygulama sürümü ve olayın GÜNÜ anonim kodla '
              'birlikte kaydedilir; hesap kimliğiniz yazılmaz ve saat '
              'tutulmaz. Böylece oyuna başlayanların kaçının oyunu '
              'gerçekten sürdürdüğünü kişileri tanımadan ölçebiliyoruz. '
              '(11) Kelime Avı\'nı ilk kez başlattığınızda (cihaz başına '
              'yalnızca bir kez, girişli olsanız da): yalnızca olayın türü, '
              'platform (web/iOS/Android), uygulamadan geliyorsa uygulama '
              'sürümü ve olayın GÜNÜ anonim kodla birlikte kaydedilir; hesap '
              'kimliğiniz yazılmaz, saat tutulmaz, bulduğunuz ya da '
              'bulamadığınız kelime kaydedilmez. Böylece Kelime Avı\'nı kaç '
              'kişinin denediğini kişileri tanımadan ölçebiliyoruz. '
              '(12) Kelime Avı\'nda bir kelimeyi bulduğunuzda, '
              'bulamadığınızda (altı hamle ya da süre dolduğunda), kelimeyi '
              'pas geçtiğinizde ya da tur sürerken çıktığınızda: sonucu '
              '(buldu / bulamadı / pas / çıktı), o ana kadar yaptığınız '
              'tahmin sayısı, geçen süre, o ana kadarki seriniz, girişli '
              'olup olmadığınız, platform (web/iOS/Android) ve uygulamadan '
              'geliyorsa uygulama sürümü anonim kodla birlikte kaydedilir; '
              'hesap kimliğiniz yazılmaz ve kelimenin kendisi kaydedilmez. '
              'Böylece Kelime Avı\'nın ne kadar zor olduğunu kişileri '
              'tanımadan ölçebiliyoruz. '
              '(13) Harf Ağı\'nda bir tur bittiğinde (süre dolduğunda ya da '
              'Bitir\'e bastığınızda) ya da tur sürerken çıktığınızda: tahta '
              'boyutu (4×4 / 5×5), sonucu (süre doldu / bitirildi / çıktı), '
              'bulduğunuz kelime sayısı, puanınız, en uzun kelimenizin harf '
              'sayısı, tahtadaki toplam kelime sayısı, geçen süre, rekor '
              'kırıp kırmadığınız, girişli olup olmadığınız, platform '
              '(web/iOS/Android) ve uygulamadan geliyorsa uygulama sürümü '
              'anonim kodla birlikte kaydedilir; hesap kimliğiniz yazılmaz, '
              'bulduğunuz kelimeler ve tahtadaki harfler kaydedilmez. Böylece '
              'Harf Ağı\'nın ne kadar zor olduğunu kişileri tanımadan '
              'ölçebiliyoruz. '
              'Bu on üç kaydın hiçbirinde anonim kod ile hesap '
              'kimliğiniz BİR ARADA YER ALMAZ: girişli olsanız bile bu '
              'veriler hiçbir üçüncü tarafla paylaşılmaz ve hesabınızla asla '
              'eşleştirilmez. Yazı '
              'tipleri de dahil tüm statik içerikler kendi sunucularımızdan '
              'sağlanır; üçüncü taraf (ör. Google Fonts) çağrısı yapılmaz.'),
        ]),
        const _Section('7. KVKK Kapsamındaki Haklarınız', [
          _P('KVKK m.11 uyarınca aşağıdaki haklara sahipsiniz:'),
          _Bullets([
            'Kişisel verilerinizin işlenip işlenmediğini öğrenme',
            'İşlenmişse buna ilişkin bilgi talep etme',
            'İşlenme amacını ve amacına uygun kullanılıp kullanılmadığını '
                'öğrenme',
            'Yurt içinde/yurt dışında aktarıldığı üçüncü kişileri bilme',
            'Eksik veya yanlış işlenmişse düzeltilmesini isteme',
            'Silinmesini veya yok edilmesini talep etme',
            'Düzeltme/silme işlemlerinin verilerin aktarıldığı üçüncü '
                'kişilere bildirilmesini isteme',
            'Otomatik sistemlerle analiz edilmesi sonucu aleyhinize çıkan '
                'bir sonuca itiraz etme',
            'Kanuna aykırı işleme nedeniyle uğradığınız zararın '
                'giderilmesini talep etme',
          ]),
        ]),
        _Section("8. Başvuru Usulü ve Kurul'a Şikayet Hakkı", [
          _FeedbackLinkLine(
            onTap: onFeedback,
            prefix: 'Yukarıdaki haklarınızı kullanmak için ',
            suffix: ' üzerinden başvurabilirsiniz. Başvurunuz niteliğine '
                'göre en geç 30 gün içinde ücretsiz olarak sonuçlandırılır. '
                'Başvurunuzun reddedilmesi, yetersiz bulunması veya '
                'süresinde cevap verilmemesi halinde Kişisel Verileri Koruma '
                "Kurulu'na şikayette bulunma hakkınız bulunmaktadır.",
          ),
        ]),
      ]),
    );
  }
}
