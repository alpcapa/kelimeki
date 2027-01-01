// Kelimeki — `sifre.kelimeki.com` açılışı (bkz. utils/passwordHost.ts).
// `boot.tsx`ten ayrı: oyun paketi, service worker ve sözlük burada yüklenmez.
import { StrictMode } from 'react';
import { createRoot } from 'react-dom/client';
import { ErrorBoundary } from './components/ErrorBoundary';
import { PasswordResetPage } from './components/PasswordResetPage';
import { installGlobalErrorReporting, reportClientError } from './utils/errorReporting';
import { setErrorMessageReporter } from './utils/errorMessage';

export function mountPassword(): void {
  installGlobalErrorReporting();
  setErrorMessageReporter((err, context) => reportClientError(err, 'manual', context));
  createRoot(document.getElementById('root')!).render(
    <StrictMode>
      <ErrorBoundary>
        <PasswordResetPage />
      </ErrorBoundary>
    </StrictMode>,
  );
}
