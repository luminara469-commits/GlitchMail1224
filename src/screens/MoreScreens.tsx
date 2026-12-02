import React, { useEffect, useRef, useState } from 'react';
import {
  ArrowLeftRight,
  Bell,
  BookOpen,
  Calendar,
  Camera,
  Flame,
  HelpCircle,
  History,
  LogOut,
  MailCheck,
  MessageSquare,
  Moon,
  Send,
  ShieldCheck,
  Tag,
  Target,
  Trophy,
  Users,
  Wallet,
} from 'lucide-react';
import {
  AnimBar,
  Avatar,
  ChoiceChip,
  ConfirmModal,
  EmptyState,
  GButton,
  GCard,
  GField,
  GhostButton,
  Hero,
  ModalShell,
  Notice,
  SectionTitle,
  SkeletonBlock,
  SkeletonList,
  SubScaffold,
  Tile,
} from '../components/Ui';
import { useApp } from '../context/AppContext';
import { APP_VERSION_CODE, APP_VERSION_NAME, ThemeChoice } from '../store';
import { rp } from '../theme';
import { MenuGrid, MenuGridItem } from './HomeScreen';

/* ---------- Misi & Streak ---------- */

export const MisiScreen: React.FC<{ onBack: () => void }> = ({ onBack }) => {
  const vm = useApp();
  const m = vm.data['misi']?.mission as Record<string, any> | undefined;

  return (
    <SubScaffold title="Misi & Streak" onBack={onBack}>
      {!m ? (
        <SkeletonList count={2} height={160} />
      ) : (
        <>
          {!m.daily_on && !m.streak_on && (
            <GCard>
              <EmptyState icon={Target} text="Belum ada misi aktif. Nantikan dari Owner!" />
            </GCard>
          )}
          {m.daily_on && (() => {
            const n = Math.max(1, Number(m.daily_n ?? 1));
            const today = Number(m.today ?? 0);
            const done = Boolean(m.daily_done);
            return (
              <GCard riseIndex={0}>
                <div className="flex items-center gap-3">
                  <Tile icon={Calendar} tone="blue" size="sm" />
                  <h3 className="font-extrabold text-base text-[var(--gm-ink)]">Misi harian</h3>
                </div>
                <p className="mt-2.5 text-[13px] text-[var(--gm-ink2)]">
                  Dapatkan {n} setoran disetujui hari ini → bonus {rp(Number(m.daily_bonus ?? 0))}
                </p>
                <div className="mt-2.5">
                  <AnimBar progress={today / n} />
                </div>
                <p className="mt-1.5 text-xs text-[var(--gm-mute)]">
                  {today} / {n} hari ini
                </p>
                <div className="mt-3">
                  <GButton
                    disabled={done || today < n || vm.busy}
                    onClick={() => void vm.act('misi_claim', { claim: 'daily' }, ['misi'], 'Bonus diklaim')}
                  >
                    {done ? 'Sudah diklaim hari ini' : 'Klaim bonus'}
                  </GButton>
                </div>
              </GCard>
            );
          })()}

          {m.streak_on && (() => {
            const days = Math.max(1, Number(m.streak_days ?? 1));
            const streak = Number(m.streak ?? 0);
            const r = streak % days;
            const cur = r !== 0 ? r : streak >= days ? days : 0;
            const can = Boolean(m.streak_can);
            return (
              <GCard riseIndex={1}>
                <div className="flex items-center gap-3">
                  <Tile icon={Flame} tone="amber" size="sm" />
                  <h3 className="font-extrabold text-base text-[var(--gm-ink)]">Streak harian</h3>
                </div>
                <p className="mt-2.5 text-[13px] text-[var(--gm-ink2)]">
                  Ada setoran disetujui {days} hari berturut-turut → bonus {rp(Number(m.streak_bonus ?? 0))}
                </p>
                <div className="mt-2.5">
                  <AnimBar progress={cur / days} />
                </div>
                <p className="mt-1.5 text-xs text-[var(--gm-mute)]">
                  Streak kamu sekarang: {streak} hari. Streak putus kalau satu hari tanpa setoran disetujui.
                </p>
                <div className="mt-3">
                  <GButton
                    disabled={!can || vm.busy}
                    onClick={() => void vm.act('misi_claim', { claim: 'streak' }, ['misi'], 'Bonus diklaim')}
                  >
                    {can ? 'Klaim bonus streak' : 'Belum tercapai'}
                  </GButton>
                </div>
              </GCard>
            );
          })()}
        </>
      )}
    </SubScaffold>
  );
};

/* ---------- Tarik Terjadwal ---------- */

const AutoWdForm: React.FC<{ d: Record<string, any> }> = ({ d }) => {
  const vm = useApp();
  const methods: string[] = Array.isArray(d.methods) ? d.methods.map(String) : [];
  const cfg = d.config as Record<string, any> | null | undefined;
  const [method, setMethod] = useState('');
  const [account, setAccount] = useState('');
  const [accountName, setAccountName] = useState('');
  const [day, setDay] = useState('1');
  const [minAmt, setMinAmt] = useState('0');

  useEffect(() => {
    const m = cfg?.method && methods.includes(String(cfg.method)) ? String(cfg.method) : methods[0] ?? '';
    setMethod(m);
    setAccount(String(cfg?.account ?? ''));
    setAccountName(String(cfg?.account_name ?? ''));
    setDay(String(cfg?.day ?? 1));
    setMinAmt(String(cfg?.min_amount ?? d.min_withdraw ?? 0));
  }, [d]);

  return (
    <GCard riseIndex={1}>
      {cfg && cfg.is_on && (
        <div className="mb-3">
          <Notice
            text={`Aktif: tiap tanggal ${Number(cfg.day ?? 1)} bila saldo ≥ ${rp(Number(cfg.min_amount ?? 0))} ke ${String(
              cfg.method ?? '',
            )} ${String(cfg.account ?? '')}${
              cfg.account_name && String(cfg.account_name).trim() ? ` a.n. ${String(cfg.account_name)}` : ''
            }.`}
            tone="green"
          />
        </div>
      )}
      <p className="font-bold text-[13px] text-[var(--gm-ink2)] mb-1.5">Metode</p>
      <div className="flex gap-2 overflow-x-auto pb-1 mb-3">
        {methods.map((m) => (
          <ChoiceChip key={m} text={m} selected={method === m} onClick={() => setMethod(m)} />
        ))}
      </div>
      <div className="flex flex-col gap-2.5">
        <GField
          value={accountName}
          onChange={(v) => setAccountName(v.slice(0, 100))}
          label="Atas nama (sesuai rekening / e-wallet)"
        />
        <GField
          value={account}
          onChange={(v) => setAccount(v.replace(/[^0-9+]/g, '').slice(0, 30))}
          label="Nomor rekening / e-wallet"
        />
        <GField
          value={day}
          onChange={(v) => setDay(v.replace(/\D/g, '').slice(0, 2))}
          label="Tanggal tiap bulan (1-28)"
        />
        <GField
          value={minAmt}
          onChange={(v) => setMinAmt(v.replace(/\D/g, '').slice(0, 10))}
          label="Saldo minimal (Rp)"
        />
      </div>
      <div className="mt-3.5">
        <GButton
          disabled={vm.busy || account.length < 5 || accountName.trim().length < 2 || !method}
          onClick={() => {
            void vm.act(
              'autowd_save',
              {
                method,
                account,
                account_name: accountName.trim(),
                day: Number(day || '1') || 1,
                min_amount: Number(minAmt || '0') || 0,
              },
              ['autowd'],
              'Tersimpan',
            );
          }}
        >
          Simpan
        </GButton>
        {cfg && cfg.is_on && (
          <button
            type="button"
            onClick={() => void vm.act('autowd_off', {}, ['autowd'], 'Dimatikan')}
            className="mt-2 w-full py-2 text-sm font-bold text-[var(--gm-rose)] cursor-pointer"
          >
            Matikan tarik terjadwal
          </button>
        )}
      </div>
    </GCard>
  );
};

export const AutoWdScreen: React.FC<{ onBack: () => void }> = ({ onBack }) => {
  const vm = useApp();
  const d = vm.data['autowd'];
  return (
    <SubScaffold title="Tarik Terjadwal" onBack={onBack}>
      <Hero
        icon={Calendar}
        title="Tarik Terjadwal"
        sub="Saldo otomatis diajukan tarik tiap tanggal pilihanmu."
        tone="green"
      />
      {!d ? (
        <SkeletonBlock height={300} />
      ) : (
        <>
          {!d.feature_on && <Notice text="Fitur ini sedang dimatikan oleh Owner." tone="amber" />}
          <AutoWdForm d={d} />
        </>
      )}
    </SubScaffold>
  );
};

/* ---------- Verifikasi Email ---------- */

export const VerifyScreen: React.FC<{ onBack: () => void }> = ({ onBack }) => {
  const vm = useApp();
  const d = vm.data['verify_status'];
  const [code, setCode] = useState('');

  return (
    <SubScaffold title="Verifikasi Email" onBack={onBack}>
      <Hero icon={MailCheck} title="Verifikasi Email" sub={String(d?.email ?? '')} tone="sky" />
      {!d ? (
        <SkeletonBlock height={180} />
      ) : d.verified ? (
        <GCard riseIndex={1}>
          <Notice text="Email kamu sudah terverifikasi." tone="green" />
        </GCard>
      ) : (
        <GCard riseIndex={1}>
          {d.required && (
            <div className="mb-2.5">
              <Notice text="Owner mewajibkan verifikasi email sebelum menarik saldo." tone="amber" />
            </div>
          )}
          <p className="text-[13px] text-[var(--gm-ink2)]">
            Kami kirim kode 6 digit ke {String(d.email ?? '')}. Cek juga folder spam.
          </p>
          <div className="mt-3">
            <GButton disabled={vm.busy} onClick={() => void vm.act('verify_send', {}, [], 'Kode dikirim')}>
              Kirim kode ke email
            </GButton>
          </div>
          <div className="mt-4">
            <GField
              value={code}
              onChange={(v) => setCode(v.replace(/\D/g, '').slice(0, 6))}
              label="Kode 6 digit"
            />
          </div>
          <div className="mt-3">
            <GButton
              color="green"
              disabled={vm.busy || code.length !== 6}
              onClick={() => {
                void vm.act(
                  'verify_check',
                  { code },
                  ['verify_status'],
                  'Terverifikasi',
                  true,
                  'app.php',
                  () => setCode(''),
                );
              }}
            >
              Verifikasi
            </GButton>
          </div>
        </GCard>
      )}
    </SubScaffold>
  );
};

/* ---------- Telegram ---------- */

export const TelegramScreen: React.FC<{ onBack: () => void }> = ({ onBack }) => {
  const vm = useApp();
  const d = vm.data['telegram'];

  return (
    <SubScaffold title="Telegram" onBack={onBack}>
      <Hero
        icon={Send}
        title="Telegram"
        sub="Terima kabar setoran & withdraw langsung di Telegram."
        tone="indigo"
      />
      {!d ? (
        <SkeletonBlock height={180} />
      ) : !d.feature_on ? (
        <GCard riseIndex={1}>
          <Notice text="Fitur ini belum diaktifkan oleh Owner." tone="amber" />
        </GCard>
      ) : d.linked ? (
        <GCard riseIndex={1}>
          <Notice text="Terhubung. Notifikasi dikirim ke Telegram kamu." tone="green" />
          <div className="mt-3">
            <GhostButton danger onClick={() => void vm.act('tg_unlink', {}, ['telegram'], 'Terputus')}>
              Putuskan Telegram
            </GhostButton>
          </div>
        </GCard>
      ) : (
        <GCard riseIndex={1}>
          <p className="text-[13px] text-[var(--gm-ink2)]">Tekan tombol, lalu di Telegram tekan Start.</p>
          {d.link && (
            <div className="mt-3">
              <GButton onClick={() => window.open(String(d.link), '_blank', 'noopener,noreferrer')}>
                Hubungkan Telegram
              </GButton>
            </div>
          )}
          <p className="mt-3 text-xs text-[var(--gm-mute)]">Atau kirim manual ke bot:</p>
          <div className="mt-1.5 rounded-[14px] bg-[var(--gm-bg)] p-3 font-mono text-[13px] text-[var(--gm-ink2)]">
            /start {String(d.code ?? '')}
          </div>
          <div className="mt-2 flex gap-4">
            <button
              type="button"
              onClick={() => {
                void navigator.clipboard?.writeText('/start ' + String(d.code ?? ''));
                vm.showToast('Disalin.');
              }}
              className="text-sm font-bold text-[var(--gm-brand)] cursor-pointer py-1"
            >
              Salin
            </button>
            <button
              type="button"
              onClick={() => void vm.act('tg_newcode', {}, ['telegram'], 'Kode baru dibuat')}
              className="text-sm font-bold text-[var(--gm-brand)] cursor-pointer py-1"
            >
              Buat kode baru
            </button>
          </div>
        </GCard>
      )}
    </SubScaffold>
  );
};

/* ---------- Notifikasi ---------- */

export const NotifScreen: React.FC<{ onBack: () => void }> = ({ onBack }) => {
  const vm = useApp();
  return (
    <SubScaffold title="Notifikasi" onBack={onBack}>
      {vm.unread > 0 && (
        <div className="flex justify-start">
          <button
            type="button"
            onClick={() => void vm.markAllRead()}
            className="text-sm font-bold text-[var(--gm-brand)] hover:underline cursor-pointer"
          >
            Tandai semua dibaca
          </button>
        </div>
      )}
      {vm.notifs.length === 0 ? (
        <GCard>
          <EmptyState icon={Bell} text="Belum ada notifikasi." />
        </GCard>
      ) : (
        vm.notifs.map((n, i) => (
          <GCard key={n.id} riseIndex={i}>
            <div className="flex items-start gap-3">
              <Tile icon={Bell} tone={n.read ? 'slate' : 'blue'} size="sm" />
              <div className="min-w-0 flex-1">
                <p className={`text-[var(--gm-ink)] ${n.read ? 'font-medium' : 'font-extrabold'}`}>{n.title}</p>
                {n.body && <p className="text-[13px] text-[var(--gm-ink2)] mt-0.5">{n.body}</p>}
                <p className="text-[11px] text-[var(--gm-mute)] mt-1">{n.time}</p>
              </div>
            </div>
          </GCard>
        ))
      )}
    </SubScaffold>
  );
};

/* ---------- ViewSwitch, Theme & Welcome Dialogs ---------- */

const ViewSwitchDialog: React.FC<{ views: string[]; current: string; onDismiss: () => void }> = ({
  views,
  current,
  onDismiss,
}) => {
  const vm = useApp();
  return (
    <ModalShell onClose={onDismiss}>
      <div className="p-6">
        <h3 className="font-extrabold text-lg text-[var(--gm-ink)]">Ganti Tampilan</h3>
        <p className="mt-1 text-xs text-[var(--gm-mute)]">
          Menu dan fitur mengikuti tampilan yang dipilih, sama seperti di website.
        </p>
        <div className="mt-3 flex flex-col gap-1">
          {views.map((v) => (
            <button
              key={v}
              type="button"
              onClick={() => {
                onDismiss();
                if (v !== current) void vm.switchView(v);
              }}
              className="w-full flex items-center gap-3 px-2 py-2.5 rounded-xl hover:bg-black/5 dark:hover:bg-white/5 cursor-pointer"
            >
              <span
                className={`w-4 h-4 rounded-full border-2 flex items-center justify-center ${
                  v === current ? 'border-[var(--gm-brand)]' : 'border-[var(--gm-mute)]'
                }`}
              >
                {v === current && <span className="w-2 h-2 rounded-full bg-[var(--gm-brand)]" />}
              </span>
              <span className="text-[15px] text-[var(--gm-ink)] capitalize">{v}</span>
            </button>
          ))}
        </div>
        <div className="mt-4 flex justify-end">
          <button
            type="button"
            onClick={onDismiss}
            className="px-4 py-2 text-sm font-bold text-[var(--gm-brand)] cursor-pointer"
          >
            Tutup
          </button>
        </div>
      </div>
    </ModalShell>
  );
};

export const ThemeDialog: React.FC<{ onDismiss: () => void }> = ({ onDismiss }) => {
  const vm = useApp();
  const options: [ThemeChoice, string][] = [
    ['auto', 'Otomatis (ikut sistem)'],
    ['dark', 'Gelap'],
    ['light', 'Terang'],
  ];
  return (
    <ModalShell onClose={onDismiss}>
      <div className="p-6">
        <h3 className="font-extrabold text-lg text-[var(--gm-ink)]">Tema</h3>
        <div className="mt-3 flex flex-col gap-1">
          {options.map(([k, l]) => (
            <button
              key={k}
              type="button"
              onClick={() => {
                vm.setTheme(k);
                onDismiss();
              }}
              className="w-full flex items-center gap-3 px-2 py-2.5 rounded-xl hover:bg-black/5 dark:hover:bg-white/5 cursor-pointer"
            >
              <span
                className={`w-4 h-4 rounded-full border-2 flex items-center justify-center ${
                  vm.themeMode === k ? 'border-[var(--gm-brand)]' : 'border-[var(--gm-mute)]'
                }`}
              >
                {vm.themeMode === k && <span className="w-2 h-2 rounded-full bg-[var(--gm-brand)]" />}
              </span>
              <span className="text-[15px] text-[var(--gm-ink)]">{l}</span>
            </button>
          ))}
        </div>
        <div className="mt-4 flex justify-end">
          <button
            type="button"
            onClick={onDismiss}
            className="px-4 py-2 text-sm font-bold text-[var(--gm-brand)] cursor-pointer"
          >
            Tutup
          </button>
        </div>
      </div>
    </ModalShell>
  );
};

export const WelcomeDialog: React.FC = () => {
  const vm = useApp();
  const pct = Number(vm.home?.welcome?.percent ?? 50);
  return (
    <ModalShell onClose={vm.dismissWelcome}>
      <div className="p-6">
        <h3 className="font-extrabold text-lg text-[var(--gm-ink)]">Ajak Teman, Dapat Bonus</h3>
        <p className="mt-2 text-sm text-[var(--gm-ink2)] leading-relaxed">
          Bagikan kode referral kamu. Setiap teman yang mendaftar dan setoran pertamanya disetujui, kamu dapat bonus{' '}
          {pct}% dari setoran pertamanya langsung ke saldo.
        </p>
        <div className="mt-5 flex justify-end gap-2">
          <button
            type="button"
            onClick={vm.dismissWelcome}
            className="px-4 py-2 text-sm font-semibold text-[var(--gm-mute)] cursor-pointer"
          >
            Nanti
          </button>
          <button
            type="button"
            onClick={() => {
              vm.dismissWelcome();
              vm.open('Referral');
            }}
            className="px-4 py-2 text-sm font-bold text-[var(--gm-brand)] cursor-pointer"
          >
            Lihat Referral
          </button>
        </div>
      </div>
    </ModalShell>
  );
};

/* ---------- Saya / Profile ---------- */

export const ProfileScreen: React.FC = () => {
  const vm = useApp();
  const h = vm.home;
  const [confirmLogout, setConfirmLogout] = useState(false);
  const [showViews, setShowViews] = useState(false);
  const [showTheme, setShowTheme] = useState(false);
  const fileRef = useRef<HTMLInputElement | null>(null);

  const u = h?.user as Record<string, any> | undefined;
  const role = String(u?.role ?? 'member');
  const myViews: string[] = Array.isArray(u?.views) ? u.views.map(String) : [];
  const channel = h?.channel_url ? String(h.channel_url) : '';

  const menuItems: MenuGridItem[] = [
    { icon: History, tone: 'indigo', label: 'Riwayat', onClick: () => vm.selectTab(1) },
    { icon: Wallet, tone: 'green', label: 'Dompet', onClick: () => vm.selectTab(3) },
    { icon: Tag, tone: 'amber', label: 'Harga', onClick: () => vm.open('Harga') },
    { icon: BookOpen, tone: 'sky', label: 'Rules', onClick: () => vm.open('Rules') },
    { icon: Trophy, tone: 'rose', label: 'Leaderboard', onClick: () => vm.open('Leaderboard') },
    { icon: HelpCircle, tone: 'teal', label: 'FAQ', onClick: () => vm.open('Faq') },
    { icon: Target, tone: 'amber', label: 'Misi', onClick: () => vm.open('Misi') },
    { icon: Users, tone: 'violet', label: 'Referral', onClick: () => vm.open('Referral') },
    { icon: Calendar, tone: 'green', label: 'Tarik Jadwal', onClick: () => vm.open('AutoWd') },
    { icon: MailCheck, tone: 'sky', label: 'Verifikasi', onClick: () => vm.open('Verify') },
    { icon: Send, tone: 'blue', label: 'Telegram', onClick: () => vm.open('Telegram') },
    { icon: Bell, tone: 'indigo', label: 'Notifikasi', onClick: () => vm.open('Notifs') },
    vm.isStaff
      ? { icon: ShieldCheck, tone: 'indigo', label: 'Panel Staf', onClick: () => vm.open('Staff') }
      : { icon: MessageSquare, tone: 'blue', label: 'Live Chat', onClick: () => vm.open('MemberChat') },
    { icon: Moon, tone: 'slate', label: 'Tema', onClick: () => setShowTheme(true) },
    ...(myViews.length > 1
      ? [{ icon: ArrowLeftRight, tone: 'violet' as const, label: 'Tampilan', onClick: () => setShowViews(true) }]
      : []),
  ];

  return (
    <div className="flex flex-col gap-3.5">
      <input
        ref={fileRef}
        type="file"
        accept="image/*"
        className="hidden"
        onChange={(e) => {
          const f = e.target.files?.[0];
          e.target.value = '';
          if (f) void vm.upload('staff.php', 'avatar', {}, 'avatar', f, [], 'Foto profil diperbarui');
        }}
      />

      {!h ? (
        <SkeletonBlock height={100} />
      ) : (
        <>
          <GCard riseIndex={0}>
            <div className="flex items-center gap-3.5">
              <button
                type="button"
                onClick={() => fileRef.current?.click()}
                className="relative cursor-pointer shrink-0"
                title="Ganti foto profil"
              >
                <Avatar name={String(u?.name ?? '')} url={u?.avatar_url ? String(u.avatar_url) : null} size={64} />
                <span className="absolute -bottom-0.5 -right-0.5 w-[22px] h-[22px] rounded-full bg-[var(--gm-card)] p-[2px] flex items-center justify-center">
                  <span className="w-full h-full rounded-full bg-[var(--gm-brand)] flex items-center justify-center text-white">
                    <Camera className="w-3 h-3" />
                  </span>
                </span>
              </button>
              <div className="min-w-0">
                <p className="font-extrabold text-lg text-[var(--gm-ink)] truncate">{String(u?.name ?? '-')}</p>
                <p className="text-[13px] text-[var(--gm-mute)] truncate">{String(u?.email ?? '')}</p>
                <p className="text-xs font-bold text-[var(--gm-brand)] capitalize mt-0.5">{role}</p>
              </div>
            </div>
          </GCard>

          {role !== 'member' && (
            <Notice
              text="Akun staf: buka Panel Staf (ikon perisai di atas) untuk ACC setoran, withdraw, live chat, dan kelola."
              tone="blue"
            />
          )}
        </>
      )}

      <GCard riseIndex={1}>
        <SectionTitle text="Menu" className="mb-3" />
        <MenuGrid items={menuItems} />
      </GCard>

      {channel && (
        <GhostButton onClick={() => window.open(channel, '_blank', 'noopener,noreferrer')}>
          <span className="text-[var(--gm-brand)]">Buka Channel</span>
        </GhostButton>
      )}

      <GhostButton danger onClick={() => setConfirmLogout(true)}>
        <LogOut className="w-4 h-4" />
        <span>Keluar</span>
      </GhostButton>

      <p className="text-center text-xs text-[var(--gm-mute)]">
        Versi {APP_VERSION_NAME} ({APP_VERSION_CODE})
      </p>

      {showViews && <ViewSwitchDialog views={myViews} current={role} onDismiss={() => setShowViews(false)} />}
      {showTheme && <ThemeDialog onDismiss={() => setShowTheme(false)} />}
      {confirmLogout && (
        <ConfirmModal
          title="Keluar dari akun?"
          message="Kamu perlu masuk lagi untuk memakai aplikasi."
          confirmLabel="Keluar"
          danger
          onConfirm={() => void vm.logout()}
          onDismiss={() => setConfirmLogout(false)}
        />
      )}
    </div>
  );
};
