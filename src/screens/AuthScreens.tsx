import React, { useEffect, useRef, useState } from 'react';
import { Eye, EyeOff, Gift, Lock, Mail, User } from 'lucide-react';
import { GButton, GCard, GField, GhostButton, Notice } from '../components/Ui';
import { useApp } from '../context/AppContext';

const AuthShell: React.FC<{
  title: string;
  lead: string;
  children: React.ReactNode;
}> = ({ title, lead, children }) => (
  <div className="min-h-screen bg-[var(--gm-bg)] flex items-center justify-center p-6">
    <div className="w-full max-w-md flex flex-col items-center">
      <div className="gm-rise w-[72px] h-[72px] rounded-[24px] gm-grad flex items-center justify-center shadow-lg shadow-blue-600/20">
        <Mail className="w-8 h-8 text-white" />
      </div>
      <h1 className="gm-rise mt-4 text-[22px] font-extrabold text-[var(--gm-ink)] text-center">{title}</h1>
      <p className="gm-rise mt-1 text-sm text-[var(--gm-mute)] text-center">{lead}</p>
      <div className="w-full mt-6">
        <GCard riseIndex={2}>{children}</GCard>
      </div>
    </div>
  </div>
);

const PassField: React.FC<{
  value: string;
  onChange: (v: string) => void;
  label: string;
  autoComplete?: string;
}> = ({ value, onChange, label, autoComplete }) => {
  const [show, setShow] = useState(false);
  return (
    <GField
      value={value}
      onChange={onChange}
      label={label}
      icon={Lock}
      type={show ? 'text' : 'password'}
      autoComplete={autoComplete}
      trailing={
        <button
          type="button"
          onClick={() => setShow((s) => !s)}
          aria-label="Tampilkan password"
          className="w-10 h-10 flex items-center justify-center text-[var(--gm-mute)] hover:text-[var(--gm-ink)] cursor-pointer"
        >
          {show ? <EyeOff className="w-4 h-4" /> : <Eye className="w-4 h-4" />}
        </button>
      }
    />
  );
};

const AuthMessages: React.FC = () => {
  const { authInfo, loginError } = useApp();
  return (
    <>
      {authInfo && (
        <div className="mt-3">
          <Notice text={authInfo} tone="green" />
        </div>
      )}
      {loginError && <p className="mt-3 text-[13px] font-medium text-[var(--gm-rose)]">{loginError}</p>}
    </>
  );
};

const GoogleDividerButton: React.FC<{ label: string }> = ({ label }) => {
  const { googleClientId, isDark, loginBusy, loginWithGoogle, renderGoogleButton } = useApp();
  const btnRef = useRef<HTMLDivElement | null>(null);
  const [rendered, setRendered] = useState(false);

  useEffect(() => {
    if (!googleClientId || !btnRef.current) return;
    let attempts = 0;
    const tryRender = () => {
      if (!btnRef.current) return true;
      const ok = renderGoogleButton(btnRef.current, isDark);
      if (ok) {
        setRendered(true);
        return true;
      }
      return false;
    };
    if (tryRender()) return;
    const id = window.setInterval(() => {
      attempts++;
      if (tryRender() || attempts > 20) {
        window.clearInterval(id);
      }
    }, 300);
    return () => window.clearInterval(id);
  }, [googleClientId, isDark, renderGoogleButton]);

  if (!googleClientId) return null;
  return (
    <>
      <div className="my-3.5 flex items-center gap-3">
        <div className="flex-1 h-px bg-[var(--gm-line)]" />
        <span className="text-xs text-[var(--gm-mute)]">atau</span>
        <div className="flex-1 h-px bg-[var(--gm-line)]" />
      </div>
      <div ref={btnRef} className={rendered ? 'flex justify-center min-h-[44px]' : 'h-0 overflow-hidden opacity-0 pointer-events-none'} />
      {!rendered && (
        <GhostButton disabled={loginBusy} onClick={loginWithGoogle}>
          <span className="w-6 h-6 rounded-full bg-[var(--gm-card)] border border-[var(--gm-line)] flex items-center justify-center text-[#4285F4] font-extrabold text-sm">
            G
          </span>
          <span>{label}</span>
        </GhostButton>
      )}
    </>
  );
};

function useCooldown(trigger: string): number {
  const [left, setLeft] = useState(60);
  useEffect(() => {
    setLeft(60);
  }, [trigger]);
  useEffect(() => {
    if (left <= 0) return;
    const t = window.setTimeout(() => setLeft((v) => v - 1), 1000);
    return () => window.clearTimeout(t);
  }, [left]);
  return left;
}

const LoginScreen: React.FC = () => {
  const vm = useApp();
  const [email, setEmail] = useState('');
  const [pass, setPass] = useState('');
  const [code, setCode] = useState('');
  const [showPass, setShowPass] = useState(false);

  const googleStep = vm.pendingGoogle !== null;
  const canGo = googleStep ? code.length === 6 : email.trim().length > 0 && pass.length > 0;

  const onSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (!canGo || vm.loginBusy) return;
    if (googleStep) void vm.googleSubmit2fa(code);
    else void vm.login(email, pass, code);
  };

  return (
    <div className="min-h-screen bg-[var(--gm-bg)] flex items-center justify-center p-6">
      <div className="w-full max-w-md flex flex-col items-center">
        <div className="gm-rise w-[72px] h-[72px] rounded-[24px] gm-grad flex items-center justify-center shadow-lg shadow-blue-600/20">
          <Mail className="w-8 h-8 text-white" />
        </div>
        <h1 className="gm-rise mt-4 text-[22px] font-extrabold text-[var(--gm-ink)] text-center">
          Selamat datang kembali
        </h1>
        <p className="gm-rise mt-1 text-sm text-[var(--gm-mute)] text-center">Masuk ke panel untuk melanjutkan.</p>

        <div className="w-full mt-6">
          <GCard riseIndex={2}>
            <form onSubmit={onSubmit} className="flex flex-col">
              {googleStep ? (
                <Notice
                  text="Akun staf ini memakai verifikasi 2 langkah. Masukkan kode 6 digit dari aplikasi authenticator."
                  tone="blue"
                />
              ) : (
                <div className="flex flex-col gap-3">
                  <GField
                    value={email}
                    onChange={setEmail}
                    label="Email panel"
                    icon={Mail}
                    type="email"
                    autoComplete="email"
                  />
                  <GField
                    value={pass}
                    onChange={setPass}
                    label="Password panel"
                    icon={Lock}
                    type={showPass ? 'text' : 'password'}
                    autoComplete="current-password"
                    trailing={
                      <button
                        type="button"
                        onClick={() => setShowPass((s) => !s)}
                        aria-label="Tampilkan password"
                        className="w-10 h-10 flex items-center justify-center text-[var(--gm-mute)] hover:text-[var(--gm-ink)] cursor-pointer"
                      >
                        {showPass ? <EyeOff className="w-4 h-4" /> : <Eye className="w-4 h-4" />}
                      </button>
                    }
                  />
                  <div className="flex justify-end -mt-1">
                    <button
                      type="button"
                      onClick={() => vm.setAuthMode('forgot_email')}
                      className="text-xs font-bold text-[var(--gm-brand)] hover:underline py-1 cursor-pointer"
                    >
                      Lupa password?
                    </button>
                  </div>
                </div>
              )}

              {vm.need2fa && (
                <div className="mt-3">
                  <GField
                    value={code}
                    onChange={(v) => setCode(v.replace(/\D/g, '').slice(0, 6))}
                    label="Kode 2FA (6 digit)"
                    type="text"
                  />
                </div>
              )}

              <AuthMessages />

              <div className="mt-4">
                <GButton type="submit" disabled={vm.loginBusy || !canGo}>
                  {vm.loginBusy ? 'Memproses...' : 'Masuk'}
                </GButton>
              </div>

              {!googleStep && <GoogleDividerButton label="Masuk dengan Google" />}
            </form>
          </GCard>
        </div>

        <button
          type="button"
          onClick={() => vm.setAuthMode('register')}
          className="mt-4 text-sm font-bold text-[var(--gm-brand)] hover:underline py-2 cursor-pointer"
        >
          Belum punya akun? Daftar
        </button>
      </div>
    </div>
  );
};

const RegisterScreen: React.FC = () => {
  const vm = useApp();
  const [name, setName] = useState('');
  const [email, setEmail] = useState('');
  const [pass, setPass] = useState('');
  const [ref, setRef] = useState('');

  const ok = name.trim().length > 0 && email.trim().length > 0 && pass.length >= 8;

  const onSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (!ok || vm.loginBusy) return;
    void vm.register(name, email, pass, ref);
  };

  return (
    <AuthShell title="Buat akun panel" lead="Daftar gratis dan mulai setor dalam hitungan menit.">
      <form onSubmit={onSubmit} className="flex flex-col gap-3">
        <GField value={name} onChange={setName} label="Nama" icon={User} autoComplete="name" />
        <GField value={email} onChange={setEmail} label="Email panel" icon={Mail} type="email" autoComplete="email" />
        <PassField value={pass} onChange={setPass} label="Password panel (min. 8 karakter)" autoComplete="new-password" />
        <GField
          value={ref}
          onChange={(v) => setRef(v.replace(/[^a-zA-Z0-9]/g, '').slice(0, 12))}
          label="Kode referral (opsional)"
          icon={Gift}
        />
        <AuthMessages />
        <div className="mt-1">
          <GButton type="submit" disabled={vm.loginBusy || !ok}>
            {vm.loginBusy ? 'Memproses...' : 'Daftar'}
          </GButton>
        </div>
        <GoogleDividerButton label="Daftar dengan Google" />
        <button
          type="button"
          onClick={() => vm.setAuthMode('login')}
          className="mt-1 w-full text-center text-sm font-bold text-[var(--gm-brand)] hover:underline py-2 cursor-pointer"
        >
          Sudah punya akun? Masuk
        </button>
      </form>
    </AuthShell>
  );
};

const VerifyEmailAuthScreen: React.FC = () => {
  const vm = useApp();
  const [code, setCode] = useState('');
  const cd = useCooldown(vm.authEmail);

  const onSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (code.length !== 6 || vm.loginBusy) return;
    void vm.verifyRegister(code);
  };

  return (
    <AuthShell
      title="Verifikasi email"
      lead={`Kami mengirim kode 6 digit ke ${vm.authEmail}. Cek juga folder spam.`}
    >
      <form onSubmit={onSubmit} className="flex flex-col gap-3">
        <GField
          value={code}
          onChange={(v) => setCode(v.replace(/\D/g, '').slice(0, 6))}
          label="Kode verifikasi (6 digit)"
        />
        <AuthMessages />
        <div className="mt-1">
          <GButton type="submit" disabled={vm.loginBusy || code.length !== 6}>
            {vm.loginBusy ? 'Memproses...' : 'Verifikasi & Buat Akun'}
          </GButton>
        </div>
        <button
          type="button"
          disabled={vm.loginBusy || cd > 0}
          onClick={() => void vm.resendRegisterCode()}
          className="w-full text-center text-sm font-bold text-[var(--gm-brand)] disabled:text-[var(--gm-mute)] py-2 cursor-pointer disabled:cursor-not-allowed"
        >
          {cd > 0 ? `Kirim ulang kode (${cd} dtk)` : 'Kirim ulang kode'}
        </button>
        <button
          type="button"
          onClick={() => vm.setAuthMode('register')}
          className="w-full text-center text-sm font-semibold text-[var(--gm-mute)] hover:underline py-1 cursor-pointer"
        >
          Ganti email / daftar ulang
        </button>
      </form>
    </AuthShell>
  );
};

const ForgotEmailScreen: React.FC = () => {
  const vm = useApp();
  const [email, setEmail] = useState(vm.authEmail);

  const onSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (!email.trim() || vm.loginBusy) return;
    void vm.forgotSend(email);
  };

  return (
    <AuthShell
      title="Lupa password"
      lead="Masukkan email akunmu. Kami kirim kode untuk membuat password baru."
    >
      <form onSubmit={onSubmit} className="flex flex-col gap-3">
        <GField value={email} onChange={setEmail} label="Email panel" icon={Mail} type="email" />
        <AuthMessages />
        <div className="mt-1">
          <GButton type="submit" disabled={vm.loginBusy || !email.trim()}>
            {vm.loginBusy ? 'Memproses...' : 'Kirim kode'}
          </GButton>
        </div>
        <button
          type="button"
          onClick={() => vm.setAuthMode('login')}
          className="w-full text-center text-sm font-bold text-[var(--gm-brand)] hover:underline py-2 cursor-pointer"
        >
          Kembali masuk
        </button>
      </form>
    </AuthShell>
  );
};

const ForgotResetScreen: React.FC = () => {
  const vm = useApp();
  const [code, setCode] = useState('');
  const [p1, setP1] = useState('');
  const [p2, setP2] = useState('');
  const cd = useCooldown(vm.authEmail);

  const onSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (code.length !== 6 || !p1 || vm.loginBusy) return;
    void vm.forgotReset(code, p1, p2);
  };

  return (
    <AuthShell
      title="Buat password baru"
      lead={`Jika ${vm.authEmail} terdaftar, kode 6 digit sudah dikirim. Cek juga folder spam.`}
    >
      <form onSubmit={onSubmit} className="flex flex-col gap-3">
        <GField
          value={code}
          onChange={(v) => setCode(v.replace(/\D/g, '').slice(0, 6))}
          label="Kode verifikasi (6 digit)"
        />
        <PassField value={p1} onChange={setP1} label="Password baru (min. 8 karakter)" />
        <PassField value={p2} onChange={setP2} label="Ulangi password baru" />
        <AuthMessages />
        <div className="mt-1">
          <GButton type="submit" disabled={vm.loginBusy || code.length !== 6 || !p1}>
            {vm.loginBusy ? 'Memproses...' : 'Simpan password baru'}
          </GButton>
        </div>
        <button
          type="button"
          disabled={vm.loginBusy || cd > 0}
          onClick={() => void vm.forgotResend()}
          className="w-full text-center text-sm font-bold text-[var(--gm-brand)] disabled:text-[var(--gm-mute)] py-2 cursor-pointer disabled:cursor-not-allowed"
        >
          {cd > 0 ? `Kirim ulang kode (${cd} dtk)` : 'Kirim ulang kode'}
        </button>
        <button
          type="button"
          onClick={() => vm.setAuthMode('login')}
          className="w-full text-center text-sm font-semibold text-[var(--gm-mute)] hover:underline py-1 cursor-pointer"
        >
          Kembali masuk
        </button>
      </form>
    </AuthShell>
  );
};

export const AuthScreen: React.FC = () => {
  const { authMode } = useApp();
  switch (authMode) {
    case 'register':
      return <RegisterScreen />;
    case 'verify':
      return <VerifyEmailAuthScreen />;
    case 'forgot_email':
      return <ForgotEmailScreen />;
    case 'forgot_reset':
      return <ForgotResetScreen />;
    default:
      return <LoginScreen />;
  }
};
