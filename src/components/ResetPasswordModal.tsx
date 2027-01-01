// Kelimeki — şifre sıfırlama bağlantısı tıklanınca açılan "yeni şifre belirle" ekranı
import { useState } from 'react';
import { Modal } from './Modal';
import { setNewPassword, friendlyAuthMessage } from '../lib/api';
import { friendlyErrorMessage, GENERIC_ERROR_NOTICE } from '../utils/errorMessage';

interface ResetPasswordModalProps {
  onDone: () => void;
  /** Şifre kaydedilmeden kapatılırsa; verilmezse `onDone`. */
  onDismiss?: () => void;
  /** Başarı ekranının ek satırı ve düğmesi (`sifre.kelimeki.com`). */
  doneNote?: string;
  doneLabel?: string;
}

export function ResetPasswordModal({ onDone, onDismiss, doneNote, doneLabel = 'Kapat' }: ResetPasswordModalProps) {
  const [password, setPassword] = useState('');
  const [confirm, setConfirm] = useState('');
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [done, setDone] = useState(false);

  const submit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);
    // 8 = Supabase Auth "Minimum password length" (AuthModal'daki not).
    if (password.length < 8) {
      setError('Yeni şifre en az 8 karakter olmalı.');
      return;
    }
    if (password !== confirm) {
      setError('Şifreler eşleşmiyor.');
      return;
    }
    setBusy(true);
    try {
      const { error } = await setNewPassword(password);
      if (error) throw error;
      setDone(true);
    } catch (err) {
      setError(
        friendlyAuthMessage(err) ??
          friendlyErrorMessage(err, { surface: 'sifre-sifirlama', fallback: GENERIC_ERROR_NOTICE }),
      );
    } finally {
      setBusy(false);
    }
  };

  const inputCls =
    'w-full bg-bg border border-border rounded-md px-3 py-2 text-sm text-text outline-none focus:border-accent transition-colors';

  // Sıfırlama bağlantısı tıklandığında zaten bir recovery oturumu (useAuth'taki
  // `user`) açılmış oluyor — burada ayrıca bir "giriş yap" adımı yok, "Kapat"a
  // basılınca onDone() recovery ekranını kapatır ve uygulama o mevcut oturumla
  // (giriş yapılmış olarak) render edilir.
  if (done) {
    return (
      <Modal title="Yeni Şifre Belirle" onClose={onDone}>
        <div className="flex flex-col gap-3">
          <p className="text-green text-sm font-mono">Şifren başarıyla değiştirildi.</p>
          {doneNote && <p className="text-xs text-muted font-mono">{doneNote}</p>}
          <button
            type="button"
            onClick={onDone}
            className="btn-raised bg-accent text-white rounded-md py-2.5 text-xs font-bold uppercase tracking-[1.5px] active:scale-[0.97] transition-transform"
          >
            {doneLabel}
          </button>
        </div>
      </Modal>
    );
  }

  return (
    <Modal title="Yeni Şifre Belirle" onClose={onDismiss ?? onDone}>
      <form onSubmit={submit} className="flex flex-col gap-3">
        <p className="text-xs text-muted font-mono">
          Hesabın için yeni bir şifre belirle.
        </p>
        <input
          className={inputCls}
          type="password"
          placeholder="Yeni şifre"
          value={password}
          onChange={(e) => setPassword(e.target.value)}
          required
          minLength={8}
          autoComplete="new-password"
          autoFocus
        />
        <p className="-mt-2 text-[10px] text-muted font-mono">En az 8 karakter olmalı.</p>
        <input
          className={inputCls}
          type="password"
          placeholder="Yeni şifre (tekrar)"
          value={confirm}
          onChange={(e) => setConfirm(e.target.value)}
          required
          autoComplete="new-password"
        />

        {error && <p className="text-red text-xs font-mono">{error}</p>}

        <button
          type="submit"
          disabled={busy}
          className="btn-raised bg-accent text-white rounded-md py-2.5 text-xs font-bold uppercase tracking-[1.5px] active:scale-[0.97] transition-transform disabled:opacity-50"
        >
          {busy ? '...' : 'Şifreyi Kaydet'}
        </button>
      </form>
    </Modal>
  );
}
