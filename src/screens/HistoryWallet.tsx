import React, { useEffect, useState } from 'react';
import {
  AlertTriangle,
  ArrowDown,
  ArrowUp,
  Circle,
  Gift,
  History,
  Mail,
  Receipt,
  RotateCcw,
  Wallet,
} from 'lucide-react';
import { fetchAuthAssetBlobUrl } from '../api';
import {
  AnimBar,
  ChoiceChip,
  EmptyState,
  GButton,
  GCard,
  GField,
  Hero,
  ModalShell,
  Notice,
  SectionTitle,
  Segmented,
  SkeletonBlock,
  SkeletonList,
  StatusTag,
  Tile,
  useCountUp,
} from '../components/Ui';
import { useApp } from '../context/AppContext';
import { rp } from '../theme';
import { SubmissionRow } from './StorScreens';

export const AuthImage: React.FC<{ url: string; alt: string; className?: string }> = ({
  url,
  alt,
  className = '',
}) => {
  const [blobUrl, setBlobUrl] = useState<string | null>(null);
  const [failed, setFailed] = useState(false);

  useEffect(() => {
    let active = true;
    let created: string | null = null;
    setFailed(false);
    setBlobUrl(null);
    fetchAuthAssetBlobUrl(url)
      .then((u) => {
        if (active) {
          created = u;
          setBlobUrl(u);
        } else {
          URL.revokeObjectURL(u);
        }
      })
      .catch(() => {
        if (active) setFailed(true);
      });
    return () => {
      active = false;
      if (created) URL.revokeObjectURL(created);
    };
  }, [url]);

  if (failed) {
    return (
      <div className={`p-6 rounded-2xl bg-[var(--gm-bg)] text-center text-xs text-[var(--gm-mute)] ${className}`}>
        Gambar tidak bisa dimuat.
      </div>
    );
  }
  if (!blobUrl) {
    return <SkeletonBlock height={200} />;
  }
  return <img src={blobUrl} alt={alt} className={className} />;
};

const AppealDialog: React.FC<{ id: number; onClose: () => void }> = ({ id, onClose }) => {
  const vm = useApp();
  const [msg, setMsg] = useState('');
  return (
    <ModalShell onClose={onClose}>
      <div className="p-5">
        <h3 className="font-extrabold text-lg text-[var(--gm-ink)]">Ajukan banding</h3>
        <p className="text-[13px] text-[var(--gm-mute)] mt-0.5">
          Jelaskan kenapa setoran ini seharusnya diterima.
        </p>
        <div className="mt-3">
          <GField
            value={msg}
            onChange={(v) => setMsg(v.slice(0, 300))}
            label="Alasan banding"
            multiline
          />
        </div>
        <div className="mt-3.5">
          <GButton
            disabled={vm.busy || msg.trim().length < 5}
            onClick={() => {
              void vm.act('appeal', { id, message: msg }, ['history'], 'Banding terkirim', true, 'app.php', onClose);
            }}
          >
            Kirim banding
          </GButton>
          <button
            type="button"
            onClick={onClose}
            className="mt-2 w-full py-2 text-sm font-semibold text-[var(--gm-mute)] cursor-pointer"
          >
            Batal
          </button>
        </div>
      </div>
    </ModalShell>
  );
};

export const ProofDialog: React.FC<{ url: string; onClose: () => void }> = ({ url, onClose }) => (
  <ModalShell onClose={onClose}>
    <div className="p-3">
      <AuthImage url={url} alt="Bukti transfer" className="w-full rounded-2xl object-contain max-h-[70vh]" />
      <button
        type="button"
        onClick={onClose}
        className="mt-2 w-full py-2.5 text-sm font-bold text-[var(--gm-brand)] cursor-pointer"
      >
        Tutup
      </button>
    </div>
  </ModalShell>
);

export const HistoryScreen: React.FC = () => {
  const vm = useApp();
  const d = vm.data['history'];
  const [seg, setSeg] = useState(0);
  const [appealFor, setAppealFor] = useState<number | null>(null);
  const [proof, setProof] = useState<string | null>(null);

  const subs: Record<string, any>[] = Array.isArray(d?.submissions) ? d.submissions : [];
  const wds: Record<string, any>[] = Array.isArray(d?.withdrawals) ? d.withdrawals : [];

  return (
    <div className="flex flex-col gap-3.5">
      <Hero
        icon={History}
        title="Riwayat"
        sub="Semua riwayat setoran dan penarikan saldo kamu."
        tone="indigo"
      />
      <Segmented options={['Setoran Gmail', 'Penarikan']} selected={seg} onSelect={setSeg} />

      {!d ? (
        <SkeletonList count={4} />
      ) : seg === 0 ? (
        <div className="flex flex-col gap-2.5">
          {subs.length === 0 ? (
            <GCard>
              <EmptyState icon={Mail} text="Belum ada riwayat setoran." />
            </GCard>
          ) : (
            subs.map((r, i) => (
              <GCard key={r.id ?? i} riseIndex={i}>
                <SubmissionRow
                  email={String(r.email ?? '')}
                  time={String(r.time ?? '')}
                  status={String(r.status ?? '')}
                />
                {r.reason && (
                  <p className="mt-2 text-xs text-[var(--gm-rose)]">Alasan: {String(r.reason)}</p>
                )}
                {r.appeal && (
                  <p className="mt-1 text-xs text-[#E08A00] dark:text-[#FFB84D]">
                    Banding: {String(r.appeal)}
                  </p>
                )}
                {r.can_appeal && (
                  <button
                    type="button"
                    onClick={() => setAppealFor(Number(r.id))}
                    className="mt-2 text-xs font-bold text-[var(--gm-brand)] hover:underline cursor-pointer"
                  >
                    Ajukan banding
                  </button>
                )}
              </GCard>
            ))
          )}
        </div>
      ) : (
        <div className="flex flex-col gap-2.5">
          {wds.length === 0 ? (
            <GCard>
              <EmptyState icon={Wallet} text="Belum ada penarikan." />
            </GCard>
          ) : (
            wds.map((r, i) => (
              <GCard key={r.id ?? i} riseIndex={i}>
                <div className="flex items-center gap-3">
                  <Tile icon={Wallet} tone="green" size="sm" />
                  <div className="min-w-0 flex-1">
                    <p className="font-bold text-[var(--gm-ink)]">{String(r.method ?? '')}</p>
                    {r.account_name && String(r.account_name).trim() && (
                      <p className="text-xs text-[var(--gm-ink2)]">a.n. {String(r.account_name)}</p>
                    )}
                    <p className="font-mono text-xs text-[var(--gm-ink2)]">{String(r.account ?? '')}</p>
                    <p className="text-[11px] text-[var(--gm-mute)]">{String(r.time ?? '')}</p>
                  </div>
                  <div className="flex flex-col items-end shrink-0">
                    <span className="font-extrabold text-[var(--gm-ink)] tabular-nums">
                      {rp(Number(r.amount ?? 0))}
                    </span>
                    <div className="mt-1">
                      <StatusTag status={String(r.status ?? '')} />
                    </div>
                  </div>
                </div>
                {r.reason && (
                  <p className="mt-2 text-xs text-[var(--gm-rose)]">Alasan: {String(r.reason)}</p>
                )}
                {r.proof_url && (
                  <button
                    type="button"
                    onClick={() => setProof(String(r.proof_url))}
                    className="mt-2 text-xs font-bold text-[var(--gm-brand)] hover:underline cursor-pointer"
                  >
                    Lihat bukti transfer
                  </button>
                )}
              </GCard>
            ))
          )}
        </div>
      )}

      {appealFor !== null && <AppealDialog id={appealFor} onClose={() => setAppealFor(null)} />}
      {proof && <ProofDialog url={proof} onClose={() => setProof(null)} />}
    </div>
  );
};

const WithdrawDialog: React.FC<{ d: Record<string, any>; onClose: () => void }> = ({ d, onClose }) => {
  const vm = useApp();
  const methods: string[] = Array.isArray(d.methods) ? d.methods.map(String) : [];
  const [method, setMethod] = useState(methods[0] ?? '');
  const [accountName, setAccountName] = useState('');
  const [account, setAccount] = useState('');
  const [amount, setAmount] = useState('');

  const avail = Math.max(0, Number(d.balance ?? 0) - Number(d.held ?? 0));
  const min = Number(d.min_withdraw ?? 0);
  const amt = Number(amount || '0');

  return (
    <ModalShell onClose={onClose}>
      <div className="p-5 flex flex-col gap-3">
        <div>
          <h3 className="font-extrabold text-xl text-[var(--gm-ink)]">Tarik Saldo</h3>
          <p className="text-[13px] text-[var(--gm-mute)]">Bisa ditarik sekarang: {rp(avail)}</p>
        </div>

        <div>
          <p className="font-bold text-[13px] text-[var(--gm-ink2)] mb-1.5">Metode</p>
          <div className="flex gap-2 overflow-x-auto pb-1">
            {methods.map((m) => (
              <ChoiceChip key={m} text={m} selected={method === m} onClick={() => setMethod(m)} />
            ))}
          </div>
        </div>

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
          value={amount}
          onChange={(v) => setAmount(v.replace(/\D/g, '').slice(0, 12))}
          label="Nominal (Rp)"
        />
        <div className="flex gap-2">
          <ChoiceChip text="Minimal" selected={false} onClick={() => setAmount(String(min))} />
          <ChoiceChip text="Semua" selected={false} onClick={() => setAmount(String(avail))} />
        </div>

        <div className="mt-1">
          <GButton
            color="green"
            disabled={
              vm.busy ||
              account.length < 5 ||
              accountName.trim().length < 2 ||
              amt < min ||
              amt <= 0 ||
              !method
            }
            onClick={() => {
              void vm.act(
                'withdraw',
                { method, account, account_name: accountName.trim(), amount: amt },
                ['wallet', 'history'],
                'Penarikan diajukan',
                true,
                'app.php',
                onClose,
              );
            }}
          >
            Ajukan Penarikan
          </GButton>
          <button
            type="button"
            onClick={onClose}
            className="mt-2 w-full py-2 text-sm font-semibold text-[var(--gm-mute)] cursor-pointer"
          >
            Batal
          </button>
        </div>
      </div>
    </ModalShell>
  );
};

export const WalletScreen: React.FC = () => {
  const vm = useApp();
  const d = vm.data['wallet'];
  const [showWd, setShowWd] = useState(false);
  const shown = useCountUp(Number(d?.balance ?? 0));

  if (!d) {
    return (
      <div className="flex flex-col gap-3.5">
        <SkeletonBlock height={130} />
        <SkeletonBlock height={120} />
        <SkeletonList count={3} height={64} />
      </div>
    );
  }

  const bal = Number(d.balance ?? 0);
  const min = Number(d.min_withdraw ?? 0);
  const held = Number(d.held ?? 0);
  const kurang = Math.max(0, min - bal);
  const ref = Number(d.ref_balance ?? 0);
  const tx: Record<string, any>[] = Array.isArray(d.transactions) ? d.transactions : [];

  return (
    <div className="flex flex-col gap-3.5">
      <div className="gm-rise relative overflow-hidden rounded-[26px] gm-grad p-5 text-white shadow-lg shadow-blue-600/15">
        <div className="pointer-events-none absolute -top-20 -right-20 w-56 h-56 rounded-full bg-white/10" />
        <div className="pointer-events-none absolute -bottom-16 -left-16 w-40 h-40 rounded-full bg-white/10" />
        <p className="relative text-[13px] text-white/85">Saldo utama</p>
        <p className="relative text-[34px] leading-tight font-extrabold tabular-nums mt-0.5">{rp(shown)}</p>
        {d.note && String(d.note).trim() && (
          <p className="relative text-xs text-white/85 mt-1">Proses penarikan: {String(d.note)}</p>
        )}
      </div>

      {d.emergency && <Notice text={String(d.emergency)} tone="rose" icon={AlertTriangle} />}

      <GCard riseIndex={1}>
        <SectionTitle text="Status penarikan" />
        <div className="mt-2.5">
          {kurang > 0 ? (
            <>
              <AnimBar progress={min > 0 ? bal / min : 1} />
              <p className="mt-2 text-[13px] text-[var(--gm-ink2)]">
                Kurang {rp(kurang)} lagi untuk bisa tarik saldo (minimal {rp(min)}).
              </p>
            </>
          ) : (
            <>
              <p className="text-[13px] text-[var(--gm-ink2)]">
                Saldo sudah memenuhi minimal penarikan {rp(min)}.
              </p>
              {held > 0 && (
                <div className="mt-2">
                  <Notice
                    text={`${rp(held)} masih ditahan ${Number(d.hold_hours ?? 0)} jam setelah setoran disetujui.`}
                    tone="amber"
                  />
                </div>
              )}
              <div className="mt-3.5">
                <GButton color="green" onClick={() => setShowWd(true)}>
                  Tarik Saldo
                </GButton>
              </div>
            </>
          )}
        </div>
      </GCard>

      {ref > 0 && (
        <GCard riseIndex={2}>
          <div className="flex items-center gap-3">
            <Tile icon={Gift} tone="violet" />
            <div className="min-w-0 flex-1">
              <p className="text-xs text-[var(--gm-mute)]">Saldo referral belum diklaim</p>
              <p className="font-extrabold text-lg text-[var(--gm-ink)] tabular-nums">{rp(ref)}</p>
            </div>
            <button
              type="button"
              onClick={() => vm.open('Referral')}
              className="px-3 py-2 font-bold text-sm text-[#9333EA] dark:text-[#C084FC] cursor-pointer"
            >
              Klaim
            </button>
          </div>
        </GCard>
      )}

      <GCard riseIndex={3}>
        <SectionTitle text="Mutasi saldo" className="mb-2.5" />
        {tx.length === 0 ? (
          <EmptyState icon={Receipt} text="Belum ada mutasi saldo." />
        ) : (
          <div className="flex flex-col gap-3">
            {tx.map((t, i) => {
              const amt = Number(t.amount ?? 0);
              const type = String(t.type ?? '');
              const icon =
                type === 'deposit'
                  ? ArrowDown
                  : type === 'withdrawal'
                    ? ArrowUp
                    : type === 'referral_claim'
                      ? Gift
                      : type === 'refund'
                        ? RotateCcw
                        : Circle;
              const tone =
                type === 'deposit'
                  ? 'green'
                  : type === 'withdrawal'
                    ? 'rose'
                    : type === 'referral_claim'
                      ? 'violet'
                      : type === 'refund'
                        ? 'amber'
                        : 'slate';
              return (
                <div key={i} className="flex items-center gap-3">
                  <Tile icon={icon} tone={tone} size="sm" />
                  <div className="min-w-0 flex-1">
                    <p className="font-semibold text-sm text-[var(--gm-ink)] truncate">
                      {String(t.detail ?? '')}
                    </p>
                    <p className="text-[11px] text-[var(--gm-mute)]">{String(t.time ?? '')}</p>
                  </div>
                  <span
                    className={`font-extrabold text-sm tabular-nums whitespace-nowrap ${
                      amt >= 0 ? 'text-[var(--gm-green)]' : 'text-[var(--gm-rose)]'
                    }`}
                  >
                    {(amt >= 0 ? '+' : '−') + rp(Math.abs(amt))}
                  </span>
                </div>
              );
            })}
          </div>
        )}
      </GCard>

      {showWd && <WithdrawDialog d={d} onClose={() => setShowWd(false)} />}
    </div>
  );
};
