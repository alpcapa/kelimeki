// Kelimeki — `sifre.kelimeki.com`: web'den istenen şifre sıfırlama linkinin sayfası.
// Neden ayrı adres: `utils/passwordHost.ts`. Oyun, PWA ve ziyaret ölçümü burada
// YÜKLENMEZ; tek iş yeni şifreyi almak.
import { useEffect, useState } from 'react';
import { LogoMark } from './LogoMark';
import { ResetPasswordModal } from './ResetPasswordModal';
import { supabase } from '../lib/supabase';
import { PASSWORD_DONE_URL } from '../utils/passwordHost';

type Durum = 'bekliyor' | 'form' | 'kapatildi' | 'gecersiz';

const btn =
  'btn-raised rounded-md px-4 py-2.5 text-xs font-bold uppercase tracking-[1.5px] active:scale-[0.97] transition-transform';

export function PasswordResetPage() {
  const [durum, setDurum] = useState<Durum>('bekliyor');

  useEffect(() => {
    if (!supabase) {
      setDurum('gecersiz');
      return;
    }
    let iptal = false;
    // `getSession` URL'deki kurtarma token'ının işlenmesini bekler. Oturum
    // depoda kaldığından sayfa yenilenince de form açılır.
    supabase.auth
      .getSession()
      .then(({ data }) => {
        if (!iptal) setDurum(data.session ? 'form' : 'gecersiz');
      })
      .catch(() => {
        if (!iptal) setDurum('gecersiz');
      });
    return () => {
      iptal = true;
    };
  }, []);

  // Kurtarma oturumu bu adreste bırakılmaz; kişi ana siteye yeni şifresiyle girer.
  const siteyeDon = async () => {
    try {
      await supabase?.auth.signOut({ scope: 'local' });
    } catch {
      // Çıkış başarısız olsa da dönüş engellenmemeli.
    }
    window.location.replace(PASSWORD_DONE_URL);
  };

  return (
    // Pencere açıkken logo ÜSTTE: ortada kalsa pencerenin arkasında kaybolur.
    <div
      className={`min-h-[100dvh] w-full flex flex-col items-center gap-6 px-6 text-center ${
        durum === 'form' ? 'justify-start pt-[10vh]' : 'justify-center'
      }`}
    >
      <LogoMark height={52} />
      {durum === 'form' && (
        <ResetPasswordModal
          onDone={() => void siteyeDon()}
          onDismiss={() => setDurum('kapatildi')}
          doneNote="Yeni şifrenle giriş yapabilirsin."
          doneLabel="Giriş Yap"
        />
      )}
      {durum === 'kapatildi' && (
        <>
          <p className="text-sm text-text">Şifren henüz değişmedi.</p>
          <div className="flex gap-3">
            <button type="button" onClick={() => void siteyeDon()} className={`${btn} bg-panel text-text`}>
              Vazgeç
            </button>
            <button type="button" onClick={() => setDurum('form')} className={`${btn} bg-accent text-white`}>
              Yeni Şifre Belirle
            </button>
          </div>
        </>
      )}
      {durum === 'gecersiz' && (
        <>
          <p className="text-sm text-text max-w-[300px]">
            Bu bağlantı geçersiz ya da süresi dolmuş. Giriş ekranındaki &quot;Şifremi unuttum&quot; ile
            yeni bir bağlantı isteyebilirsin.
          </p>
          <button type="button" onClick={() => void siteyeDon()} className={`${btn} bg-accent text-white`}>
            Giriş Ekranına Git
          </button>
        </>
      )}
    </div>
  );
}
