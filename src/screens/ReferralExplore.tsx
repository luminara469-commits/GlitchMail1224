import React, { useState } from 'react';
import { BookOpen, CheckCircle2, ChevronDown, Gift, HelpCircle, Tag, Trophy, Users } from 'lucide-react';
import {
  Avatar,
  EmptyState,
  GButton,
  GCard,
  GhostButton,
  Hero,
  Notice,
  SectionTitle,
  Segmented,
  SkeletonBlock,
  SkeletonList,
  StatusTag,
  SubScaffold,
  Tile,
  useCountUp,
} from '../components/Ui';
import { useApp } from '../context/AppContext';
import { rp, TILE_STYLES } from '../theme';

/* ---------- Referral ---------- */

const StepRow: React.FC<{ n: string; title: string; text: string }> = ({ n, title, text }) => (
  <div className="flex items-start gap-3">
    <div className={`w-[30px] h-[30px] rounded-full flex items-center justify-center font-extrabold text-sm shrink-0 ${TILE_STYLES.violet.bg} ${TILE_STYLES.violet.fg}`}>
      {n}
    </div>
    <div>
      <p className="font-bold text-[var(--gm-ink)] text-sm">{title}</p>
      <p className="text-xs text-[var(--gm-mute)]">{text}</p>
    </div>
  </div>
);

export const ReferralScreen: React.FC<{ onBack: () => void }> = ({ onBack }) => {
  const vm = useApp();
  const d = vm.data['referral'];
  const refAmt = useCountUp(Number(d?.ref_balance ?? 0));

  const pct = Number(d?.percent ?? 0);
  const ref = Number(d?.ref_balance ?? 0);
  const paid = Number(d?.paid ?? 0);
  const link = String(d?.link ?? '');
  const shareText = String(d?.share_text ?? link);
  const friends: Record<string, any>[] = Array.isArray(d?.friends) ? d.friends : [];

  return (
    <SubScaffold title="Referral" onBack={onBack}>
      {!d ? (
        <>
          <SkeletonBlock height={200} />
          <SkeletonBlock height={150} />
        </>
      ) : (
        <>
          <div className="gm-rise rounded-[26px] gm-ref-grad p-5 text-white flex flex-col items-center text-center">
            <Gift className="w-11 h-11" />
            <h2 className="mt-2 font-extrabold text-lg tracking-tight">PROGRAM REFERRAL REWARD</h2>
            <p className="mt-1 text-[13px] text-white/90">
              Dapatkan {pct}% bonus dari setoran pertama teman!
            </p>
          </div>

          <GCard riseIndex={1}>
            <div className="flex flex-col gap-2.5">
              <StepRow n="1" title="Bagikan link" text="Undang teman lewat link referral kamu." />
              <StepRow n="2" title="Teman stor Gmail" text="Teman daftar dan mengirim stor Gmail pertamanya." />
              <StepRow
                n="3"
                title="Bonus otomatis"
                text={`${pct}% hasil stor pertama teman masuk ke saldo referral. Stor selanjutnya milik teman 100%.`}
              />
            </div>
          </GCard>

          <GCard riseIndex={2}>
            <p className="text-xs text-[var(--gm-mute)]">Saldo referral (belum diklaim)</p>
            <p className="text-[28px] font-extrabold text-[var(--gm-ink)] tabular-nums mt-0.5">{rp(refAmt)}</p>
            <p className="text-xs text-[var(--gm-mute)]">
              Klaim untuk memasukkan ke saldo utama, baru bisa ditarik ke e-wallet.
            </p>
            <div className="mt-3">
              <GButton
                color="violet"
                disabled={ref <= 0 || vm.busy}
                onClick={() => void vm.act('claim_referral', {}, ['referral', 'wallet'], 'Bonus diklaim')}
              >
                Klaim ke Saldo Utama
              </GButton>
            </div>
          </GCard>

          <GCard riseIndex={3}>
            <p className="text-xs text-[var(--gm-mute)]">Total bonus referral (sepanjang waktu)</p>
            <p className="text-[22px] font-extrabold text-[#9333EA] dark:text-[#C084FC] tabular-nums mt-0.5">
              {rp(Number(d.total ?? 0))}
            </p>
            <p className="text-xs text-[var(--gm-mute)] mt-0.5">
              {paid > 0 ? `${paid} teman sudah memberi bonus.` : 'Belum ada teman yang menyetor.'}
            </p>
          </GCard>

          <GCard riseIndex={4}>
            <SectionTitle text="Link referral kamu" />
            <div className="mt-2 rounded-[14px] bg-[var(--gm-bg)] p-3 font-mono text-xs text-[var(--gm-ink2)] break-all">
              {link}
            </div>
            <div className="mt-2.5 grid grid-cols-2 gap-2.5">
              <GhostButton
                onClick={() => {
                  void navigator.clipboard?.writeText(link);
                  vm.showToast('Link disalin.');
                }}
              >
                Salin
              </GhostButton>
              <GhostButton
                onClick={async () => {
                  if (navigator.share) {
                    try {
                      await navigator.share({ text: shareText });
                      return;
                    } catch {
                      // fallback copy
                    }
                  }
                  void navigator.clipboard?.writeText(shareText);
                  vm.showToast('Teks undangan disalin.');
                }}
              >
                Bagikan
              </GhostButton>
            </div>
          </GCard>

          <GCard riseIndex={5}>
            <SectionTitle text="Daftar undangan teman" className="mb-2.5" />
            {friends.length === 0 ? (
              <EmptyState icon={Users} text="Belum ada teman bergabung." />
            ) : (
              <div className="flex flex-col gap-3">
                {friends.map((f, i) => (
                  <div key={i} className="flex items-center gap-3">
                    <Avatar name={String(f.name ?? '')} size={40} />
                    <div className="min-w-0 flex-1">
                      <p className="font-semibold text-[var(--gm-ink)] text-sm truncate">{String(f.name ?? '')}</p>
                      <p className="text-[11px] text-[var(--gm-mute)]">Bergabung {String(f.joined ?? '')}</p>
                    </div>
                    {f.bonus == null ? (
                      <StatusTag status="pending" />
                    ) : (
                      <span className={`px-2.5 py-1 rounded-full text-[11px] font-bold ${TILE_STYLES.green.bg} ${TILE_STYLES.green.fg}`}>
                        +{rp(Number(f.bonus ?? 0))}
                      </span>
                    )}
                  </div>
                ))}
              </div>
            )}
          </GCard>
        </>
      )}
    </SubScaffold>
  );
};

/* ---------- Leaderboard ---------- */

const Podium: React.FC<{ top: Record<string, any>[] }> = ({ top }) => {
  const order = [top[1], top[0], top[2]];
  const heights = [70, 100, 54];
  const colors = ['#94A3B8', '#F5B301', '#D08040'];

  return (
    <div className="grid grid-cols-3 items-end gap-2 pt-2">
      {order.map((r, i) => (
        <div key={i} className="flex flex-col items-center">
          <Avatar
            name={String(r.name ?? '')}
            url={r.avatar_url ? String(r.avatar_url) : null}
            size={i === 1 ? 56 : 46}
          />
          <p className="mt-1.5 font-bold text-xs text-[var(--gm-ink)] truncate max-w-full">
            {String(r.name ?? '')}
          </p>
          <p className="text-[11px] text-[var(--gm-mute)]">{Number(r.count ?? 0)} setoran</p>
          <div
            style={{ height: heights[i], backgroundColor: colors[i] }}
            className="mt-1.5 w-full rounded-t-[14px] flex items-start justify-center pt-2 text-white font-extrabold text-[22px] transition-all duration-700"
          >
            {Number(r.rank ?? 0)}
          </div>
        </div>
      ))}
    </div>
  );
};

const RankRow: React.FC<{
  rank: number;
  name: string;
  avatar: string | null;
  sub: string;
  me: boolean;
  level: string | null;
}> = ({ rank, name, avatar, sub, me, level }) => (
  <div className={`flex items-center gap-3 rounded-2xl p-2 ${me ? TILE_STYLES.blue.bg : ''}`}>
    <span className="w-6 text-center font-extrabold text-[var(--gm-mute)] tabular-nums">{rank}</span>
    <Avatar name={name} url={avatar} size={40} />
    <div className="min-w-0 flex-1">
      <p className="font-bold text-sm text-[var(--gm-ink)] truncate">
        {name}
        {me ? '  (kamu)' : ''}
      </p>
      <p className="text-[11px] text-[var(--gm-mute)]">
        {[level, sub].filter(Boolean).join(' · ')}
      </p>
    </div>
  </div>
);

export const LeaderboardScreen: React.FC<{ onBack: () => void }> = ({ onBack }) => {
  const vm = useApp();
  const d = vm.data['leaderboard'];
  const keys = ['week', 'month', 'all'];
  const [idx, setIdx] = useState(1);

  const rw: number[] = Array.isArray(d?.reward) ? d.reward.map(Number) : [];
  const top: Record<string, any>[] = Array.isArray(d?.top) ? d.top : [];
  const refs: Record<string, any>[] = Array.isArray(d?.referrers) ? d.referrers : [];

  return (
    <SubScaffold title="Leaderboard" onBack={onBack}>
      <Hero icon={Trophy} title="Leaderboard" sub="Penyetor dan referrer terbaik Glitch Mail." tone="rose" />
      <Segmented
        options={['Mingguan', 'Bulanan', 'Semua waktu']}
        selected={idx}
        onSelect={(i) => {
          setIdx(i);
          void vm.load('leaderboard', '&p=' + keys[i]);
        }}
      />

      {!d ? (
        <SkeletonList count={4} height={70} />
      ) : (
        <>
          {rw.length >= 3 && (
            <Notice
              text={`Hadiah: juara 1 ${rp(rw[0])}, juara 2 ${rp(rw[1])}, juara 3 ${rp(
                rw[2],
              )}. Dibayar Owner ke saldo setelah periode berakhir.`}
              tone="amber"
              icon={Gift}
            />
          )}

          <GCard riseIndex={1}>
            <SectionTitle text="Top Penyetor Gmail" />
            <p className="text-xs text-[var(--gm-mute)] mt-0.5 mb-3">{String(d.period_note ?? '')}</p>
            {top.length === 0 ? (
              <EmptyState icon={Trophy} text="Belum ada setoran disetujui pada periode ini." />
            ) : (
              <>
                {top.length >= 3 && <Podium top={top.slice(0, 3)} />}
                <div className="flex flex-col gap-2 mt-2.5">
                  {top.slice(top.length >= 3 ? 3 : 0).map((r, i) => (
                    <RankRow
                      key={i}
                      rank={Number(r.rank ?? 0)}
                      name={String(r.name ?? '')}
                      avatar={r.avatar_url ? String(r.avatar_url) : null}
                      sub={`${Number(r.count ?? 0)} setoran`}
                      me={Boolean(r.me)}
                      level={r.level ? String(r.level) : null}
                    />
                  ))}
                </div>
              </>
            )}
          </GCard>

          <GCard riseIndex={2}>
            <SectionTitle text="Top Referrer" className="mb-2.5" />
            {refs.length === 0 ? (
              <EmptyState icon={Users} text="Belum ada referrer." />
            ) : (
              <div className="flex flex-col gap-2.5">
                {refs.map((r, i) => (
                  <RankRow
                    key={i}
                    rank={Number(r.rank ?? 0)}
                    name={String(r.name ?? '')}
                    avatar={r.avatar_url ? String(r.avatar_url) : null}
                    sub={`${rp(Number(r.total ?? 0))} · ${Number(r.friends ?? 0)} teman`}
                    me={Boolean(r.me)}
                    level={null}
                  />
                ))}
              </div>
            )}
          </GCard>
        </>
      )}
    </SubScaffold>
  );
};

/* ---------- Harga, Rules, FAQ ---------- */

const FactRow: React.FC<{ text: string }> = ({ text }) => (
  <div className="flex items-start gap-2">
    <CheckCircle2 className="w-[18px] h-[18px] text-[var(--gm-green)] shrink-0 mt-0.5" />
    <p className="text-[13px] text-[var(--gm-ink2)]">{text}</p>
  </div>
);

export const HargaScreen: React.FC<{ onBack: () => void }> = ({ onBack }) => {
  const vm = useApp();
  const d = vm.data['harga'];
  const price = useCountUp(Number(d?.price ?? 0));
  const tiers: Record<string, any>[] = Array.isArray(d?.tiers) ? d.tiers : [];

  return (
    <SubScaffold title="Harga" onBack={onBack}>
      {!d ? (
        <SkeletonBlock height={220} />
      ) : (
        <GCard riseIndex={0}>
          <div className="flex flex-col items-center text-center">
            <Tile icon={Tag} tone="amber" size="xl" />
            <p className="mt-2.5 text-xs font-bold text-[var(--gm-mute)]">
              HARGA PER AKUN{d.level_on ? ` · LEVEL ${String(d.level_name ?? '').toUpperCase()}` : ''}
            </p>
            <p className="text-4xl font-extrabold text-[var(--gm-brand)] tabular-nums mt-0.5">{rp(price)}</p>
            <p className="text-xs text-[var(--gm-mute)]">Berapa pun jumlah setoranmu</p>
          </div>

          <div className="mt-4 flex flex-col gap-2">
            {tiers.map((t, i) => (
              <FactRow
                key={i}
                text={`${String(t.name ?? '')}: ${Number(t.at ?? 0)} setoran disetujui → harga +${Number(t.pct ?? 0)}%`}
              />
            ))}
            <FactRow text="Saldo bertambah otomatis setelah setoran di-ACC." />
            <FactRow text={`Minimal penarikan ${rp(Number(d.min_withdraw ?? 0))}.`} />
            <FactRow text={`Undang teman, dapat ${Number(d.referral_percent ?? 0)}% bonus dari setoran pertamanya.`} />
          </div>

          <div className="mt-4">
            <GButton onClick={() => vm.selectTab(2)}>Stor Gmail Sekarang</GButton>
          </div>
        </GCard>
      )}
    </SubScaffold>
  );
};

export const RulesScreen: React.FC<{ onBack: () => void }> = ({ onBack }) => {
  const vm = useApp();
  const d = vm.data['rules'];
  const rules: Record<string, any>[] = Array.isArray(d?.rules) ? d.rules : [];

  return (
    <SubScaffold title="Rules" onBack={onBack}>
      {!d ? (
        <SkeletonList count={3} height={130} />
      ) : rules.length === 0 ? (
        <GCard>
          <EmptyState icon={BookOpen} text="Rules belum diisi oleh Owner." />
        </GCard>
      ) : (
        rules.map((r, i) => (
          <GCard key={i} riseIndex={i}>
            <h3 className="font-extrabold text-base text-[var(--gm-ink)]">{String(r.title ?? '')}</h3>
            <div className="mt-2 flex flex-col gap-2">
              {(Array.isArray(r.lines) ? r.lines : []).map((l: string, j: number) => (
                <div key={j} className="flex items-start gap-2 text-[13px] text-[var(--gm-ink2)]">
                  <span className="text-[var(--gm-brand)] font-bold">•</span>
                  <span>{String(l)}</span>
                </div>
              ))}
            </div>
          </GCard>
        ))
      )}
    </SubScaffold>
  );
};

export const FaqScreen: React.FC<{ onBack: () => void }> = ({ onBack }) => {
  const vm = useApp();
  const d = vm.data['faq'];
  const [open, setOpen] = useState(-1);
  const rows: Record<string, any>[] = Array.isArray(d?.faq) ? d.faq : [];

  return (
    <SubScaffold title="FAQ" onBack={onBack}>
      {!d ? (
        <SkeletonList count={4} height={70} />
      ) : rows.length === 0 ? (
        <GCard>
          <EmptyState icon={HelpCircle} text="FAQ belum diisi oleh Owner." />
        </GCard>
      ) : (
        rows.map((f, i) => {
          const isOpen = open === i;
          return (
            <GCard key={i} riseIndex={i} onClick={() => setOpen(isOpen ? -1 : i)}>
              <div className="flex items-center justify-between gap-2">
                <p className="font-bold text-[var(--gm-ink)] text-sm">{String(f.q ?? '')}</p>
                <ChevronDown
                  className={`w-5 h-5 text-[var(--gm-mute)] shrink-0 transition-transform duration-200 ${
                    isOpen ? 'rotate-180' : ''
                  }`}
                />
              </div>
              {isOpen && <p className="mt-2 text-[13px] text-[var(--gm-ink2)] leading-relaxed">{String(f.a ?? '')}</p>}
            </GCard>
          );
        })
      )}
    </SubScaffold>
  );
};
