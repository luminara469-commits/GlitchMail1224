import React, { useState } from 'react';
import { AlertTriangle, Eye, EyeOff, Layers, Lock, Mail, Send, Wrench } from 'lucide-react';
import {
  AnimBar,
  GButton,
  GCard,
  GField,
  GhostButton,
  Hero,
  Notice,
  SectionTitle,
  SkeletonBlock,
  StatusTag,
  SubScaffold,
  Tile,
  EmptyState,
} from '../components/Ui';
import { useApp } from '../context/AppContext';
import { rp, TILE_STYLES } from '../theme';

export const SubmissionRow: React.FC<{ email: string; time: string; status: string }> = ({
  email,
  time,
  status,
}) => (
  <div className="flex items-center gap-3">
    <Tile icon={Mail} tone="blue" size="sm" />
    <div className="min-w-0 flex-1">
      <p className="font-mono font-semibold text-[13px] text-[var(--gm-ink)] truncate">{email}</p>
      <p className="text-[11px] text-[var(--gm-mute)]">{time}</p>
    </div>
    <StatusTag status={status} />
  </div>
);

const QuotaCard: React.FC<{ rows: Record<string, any>[] }> = ({ rows }) => {
  if (rows.length === 0) return null;
  return (
    <GCard riseIndex={1}>
      <SectionTitle text="Kuota setoran" />
      <div className="flex flex-col gap-3 mt-3">
        {rows.map((r, i) => {
          const used = Number(r.used ?? 0);
          const limit = Math.max(1, Number(r.limit ?? 1));
          return (
            <div key={i}>
              <div className="flex items-center justify-between text-[13px]">
                <span className="text-[var(--gm-ink2)]">{String(r.label ?? '')}</span>
                <span className="font-bold text-[var(--gm-ink)] tabular-nums">
                  {used} / {limit}
                </span>
              </div>
              <div className="mt-1.5">
                <AnimBar progress={used / limit} tone={used >= limit ? 'rose' : 'brand'} />
              </div>
              <p className="text-[11px] text-[var(--gm-mute)] mt-1">Reset {String(r.reset ?? '')}</p>
            </div>
          );
        })}
      </div>
    </GCard>
  );
};

export const StorScreen: React.FC = () => {
  const vm = useApp();
  const d = vm.data['stor_info'];
  const [email, setEmail] = useState('');
  const [secret, setSecret] = useState('');
  const [hide, setHide] = useState(false);

  if (!d) {
    return (
      <div className="flex flex-col gap-3.5">
        <Hero icon={Send} title="Stor Gmail" sub="Kirim pengajuan, tunggu di-ACC, saldo langsung bertambah." tone="blue" />
        <SkeletonBlock height={120} />
        <SkeletonBlock height={320} />
      </div>
    );
  }

  const emergency = d.emergency ? String(d.emergency) : null;
  const mt = d.maintenance as Record<string, any> | null | undefined;
  const blocked = d.blocked ? String(d.blocked) : null;
  const locked = Boolean(emergency || mt || blocked);
  const quota: Record<string, any>[] = Array.isArray(d.quota) ? d.quota : [];
  const recent: Record<string, any>[] = Array.isArray(d.recent) ? d.recent : [];

  return (
    <div className="flex flex-col gap-3.5">
      <Hero
        icon={Send}
        title="Stor Gmail"
        sub="Kirim pengajuan, tunggu di-ACC, saldo langsung bertambah."
        tone="blue"
      />
      {emergency && <Notice text={emergency} tone="rose" icon={AlertTriangle} />}
      {mt && (
        <Notice
          text={`${String(mt.title ?? '')}. ${String(mt.message ?? '')} Saldo dan penarikan tetap bisa dipakai.`}
          tone="amber"
          icon={Wrench}
        />
      )}
      {blocked && <Notice text={`Batas setoran tercapai. ${blocked}`} tone="rose" icon={Lock} />}

      <QuotaCard rows={quota} />

      {!locked && (
        <GCard riseIndex={2}>
          <div className="flex items-center justify-between gap-2">
            <SectionTitle text="Form Setoran" />
            <span className={`px-2.5 py-1 rounded-full text-[11px] font-bold ${TILE_STYLES.green.bg} ${TILE_STYLES.green.fg}`}>
              {rp(Number(d.price ?? 0))} / setoran
            </span>
          </div>

          {d.note && String(d.note).trim() && (
            <div className="mt-2.5">
              <Notice text={String(d.note)} />
            </div>
          )}

          <div className="mt-3 flex flex-col gap-2.5">
            <GField
              value={email}
              onChange={(v) => setEmail(v.trim())}
              label="Email pengajuan"
              icon={Mail}
              type="email"
            />
            <GField
              value={secret}
              onChange={setSecret}
              label="Password setoran"
              icon={Lock}
              type={hide ? 'password' : 'text'}
              trailing={
                <button
                  type="button"
                  onClick={() => setHide((h) => !h)}
                  aria-label="Tampilkan/sembunyikan"
                  className="w-10 h-10 flex items-center justify-center text-[var(--gm-mute)] hover:text-[var(--gm-ink)] cursor-pointer"
                >
                  {hide ? <Eye className="w-4 h-4" /> : <EyeOff className="w-4 h-4" />}
                </button>
              }
            />
            <p className="text-xs text-[var(--gm-mute)]">
              Password terlihat saat diketik dan dapat dilihat Owner, Admin, dan Reseller untuk verifikasi. Minimal 8 karakter.
            </p>
            <div className="mt-1">
              <GButton
                disabled={vm.busy || !email.includes('@') || secret.length < 8}
                onClick={() => {
                  void vm.act(
                    'stor_submit',
                    { email, secret },
                    ['stor_info', 'history'],
                    'Setoran terkirim',
                    true,
                    'app.php',
                    () => {
                      setEmail('');
                      setSecret('');
                    },
                  );
                }}
              >
                Kirim Pengajuan
              </GButton>
            </div>
          </div>
        </GCard>
      )}

      {!d.bulk_maintenance && (
        <GhostButton onClick={() => vm.open('StorBulk')}>
          <Layers className="w-4 h-4 text-[var(--gm-brand)]" />
          <span className="text-[var(--gm-brand)]">Setor banyak sekaligus</span>
        </GhostButton>
      )}

      <GCard riseIndex={4}>
        <SectionTitle text="Setoran terakhir" className="mb-2.5" />
        {recent.length === 0 ? (
          <EmptyState icon={Mail} text="Belum ada setoran. Pengajuan pertamamu akan muncul di sini." />
        ) : (
          <div className="flex flex-col gap-2.5">
            {recent.map((r, i) => (
              <SubmissionRow
                key={i}
                email={String(r.email ?? '')}
                time={String(r.time ?? '')}
                status={String(r.status ?? '')}
              />
            ))}
          </div>
        )}
      </GCard>
    </div>
  );
};

export const StorBulkScreen: React.FC<{ onBack: () => void }> = ({ onBack }) => {
  const vm = useApp();
  const d = vm.data['stor_info'];
  const [text, setText] = useState('');
  const max = Number(d?.bulk_max ?? 30);
  const mt = d?.bulk_maintenance as Record<string, any> | null | undefined;
  const report = vm.bulkReport;

  return (
    <SubScaffold title="Setor Massal" onBack={onBack}>
      <Hero icon={Layers} title="Setor Massal" sub="Tempel banyak email sekaligus, satu baris satu akun." tone="blue" />
      {mt && <Notice text={`${String(mt.title ?? '')}. ${String(mt.message ?? '')}`} tone="amber" icon={Wrench} />}

      {report && (
        <GCard riseIndex={0}>
          <Notice
            text={`${Array.isArray(report.ok_list) ? report.ok_list.length : 0} berhasil dikirim, ${
              Array.isArray(report.bad_list) ? report.bad_list.length : 0
            } gagal.`}
            tone={Array.isArray(report.bad_list) && report.bad_list.length === 0 ? 'green' : 'amber'}
          />
          {Array.isArray(report.bad_list) &&
            report.bad_list.map((b: Record<string, any>, idx: number) => (
              <p key={idx} className="mt-2 text-xs text-[var(--gm-rose)] font-mono">
                {String(b.item ?? '')} — {String(b.why ?? '')}
              </p>
            ))}
        </GCard>
      )}

      <GCard riseIndex={1}>
        <GField
          value={text}
          onChange={setText}
          label={`Daftar email & password (maks. ${max} baris)`}
          multiline
        />
        <p className="mt-1.5 text-xs text-[var(--gm-mute)]">
          Satu akun per baris: email lalu password, dipisah spasi, koma, atau |. Password minimal 8 karakter. Email yang sudah pernah disetor dan melebihi kuota akan dilewati.
        </p>
        <div className="mt-3.5">
          <GButton
            disabled={vm.busy || !text.trim() || Boolean(mt)}
            onClick={() => {
              void vm.act(
                'stor_bulk',
                { bulk: text },
                ['stor_info', 'history'],
                'Berhasil',
                false,
                'app.php',
                (j) => {
                  vm.setBulkReport(j);
                  const bad: Record<string, any>[] = Array.isArray(j.bad_list) ? j.bad_list : [];
                  setText(bad.map((b) => String(b.item ?? '')).join('\n'));
                },
              );
            }}
          >
            Kirim Semua
          </GButton>
        </div>
      </GCard>
    </SubScaffold>
  );
};
