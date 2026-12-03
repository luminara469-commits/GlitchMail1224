import React, { useRef, useState } from 'react';
import {
  Ban,
  BarChart3,
  Check,
  CheckCircle2,
  ClipboardList,
  Clock,
  FileWarning,
  Megaphone,
  MessageSquare,
  Search,
  ShieldCheck,
  Users,
  Wallet,
  X,
} from 'lucide-react';
import {
  Avatar,
  ChoiceChip,
  ConfirmModal,
  EmptyState,
  GButton,
  GCard,
  GField,
  ModalShell,
  Notice,
  SectionTitle,
  Segmented,
  SkeletonList,
  StatusTag,
  SubScaffold,
  Tile,
} from '../components/Ui';
import { useApp } from '../context/AppContext';
import { rp } from '../theme';
import { AuthImage, ProofDialog } from './HistoryWallet';

const StaffMiniBtn: React.FC<{
  label: string;
  tone?: 'brand' | 'green' | 'rose' | 'mute';
  disabled?: boolean;
  onClick: () => void;
}> = ({ label, tone = 'brand', disabled = false, onClick }) => {
  const cls =
    tone === 'green'
      ? 'bg-[#059669] text-white'
      : tone === 'rose'
        ? 'bg-[#DC2644] text-white'
        : tone === 'mute'
          ? 'bg-slate-500 text-white'
          : 'bg-[#2563EB] text-white';
  return (
    <button
      type="button"
      disabled={disabled}
      onClick={onClick}
      className={`px-3 py-2 rounded-xl text-xs font-bold cursor-pointer active:scale-95 transition-transform disabled:opacity-50 ${cls}`}
    >
      {label}
    </button>
  );
};

/* ---------- Staff Hub ---------- */

export const StaffHubScreen: React.FC<{ onBack: () => void }> = ({ onBack }) => {
  const vm = useApp();
  const ov = vm.data['s_overview'];
  const counts = (ov?.counts ?? {}) as Record<string, any>;
  const role = vm.staffRole;

  const cards = [
    {
      title: 'Review Setoran',
      sub: `${Number(counts.review ?? 0)} menunggu`,
      icon: ClipboardList,
      tone: 'amber' as const,
      onClick: () => vm.open('StaffReview'),
    },
    {
      title: 'Proses Withdraw',
      sub: `${Number(counts.withdrawals ?? 0)} menunggu`,
      icon: Wallet,
      tone: 'green' as const,
      onClick: () => vm.open('StaffWd'),
    },
    {
      title: 'Live Chat Staf',
      sub: `${Number(counts.chat_waiting ?? 0)} antrean`,
      icon: MessageSquare,
      tone: 'blue' as const,
      onClick: () => vm.open('StaffChat'),
    },
    {
      title: 'Banding Setoran',
      sub: `${Number(counts.appeals ?? 0)} masuk`,
      icon: FileWarning,
      tone: 'rose' as const,
      onClick: () => vm.open('StaffAppeals'),
    },
    {
      title: 'Daftar Member',
      sub: 'Kelola & blokir akun',
      icon: Users,
      tone: 'indigo' as const,
      onClick: () => vm.open('StaffUsers'),
    },
    {
      title: 'Pengumuman',
      sub: 'Banner beranda',
      icon: Megaphone,
      tone: 'violet' as const,
      onClick: () => vm.open('StaffAnn'),
    },
    ...(role === 'owner'
      ? [
          {
            title: 'Blacklist',
            sub: 'Email / domain terlarang',
            icon: Ban,
            tone: 'rose' as const,
            onClick: () => vm.open('StaffBlacklist'),
          },
          {
            title: 'Audit Log',
            sub: 'Aktivitas staf & sistem',
            icon: ShieldCheck,
            tone: 'slate' as const,
            onClick: () => vm.open('StaffAudit'),
          },
          {
            title: 'Statistik',
            sub: 'Ringkasan sistem',
            icon: BarChart3,
            tone: 'teal' as const,
            onClick: () => vm.open('StaffStats'),
          },
        ]
      : []),
  ];

  return (
    <SubScaffold title={`Panel Staf (${role.toUpperCase()})`} onBack={onBack}>
      <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
        {cards.map((c, idx) => (
          <GCard key={c.title} riseIndex={idx} onClick={c.onClick}>
            <div className="flex items-center gap-3">
              <Tile icon={c.icon} tone={c.tone} />
              <div className="min-w-0 flex-1">
                <p className="font-bold text-sm text-[var(--gm-ink)]">{c.title}</p>
                <p className="text-xs text-[var(--gm-mute)] mt-0.5">{c.sub}</p>
              </div>
            </div>
          </GCard>
        ))}
      </div>
    </SubScaffold>
  );
};

/* ---------- Review Setoran ---------- */

export const StaffReviewScreen: React.FC<{ onBack: () => void }> = ({ onBack }) => {
  const vm = useApp();
  const [filter, setFilter] = useState<'pending' | 'approved' | 'rejected' | 'all'>('pending');
  const [selected, setSelected] = useState<number[]>([]);
  const [rejectNote, setRejectNote] = useState('');
  const [rejectTarget, setRejectTarget] = useState<number[] | null>(null);
  const d = vm.data['s_review'];
  const rows: Record<string, any>[] = Array.isArray(d?.rows) ? d.rows : [];

  const switchFilter = (f: typeof filter) => {
    setFilter(f);
    setSelected([]);
    void vm.sload('review', `&status=${f}`);
  };

  const toggle = (id: number) => {
    setSelected((prev) => (prev.includes(id) ? prev.filter((x) => x !== id) : [...prev, id]));
  };

  return (
    <SubScaffold title="Review Setoran" onBack={onBack}>
      <div className="flex gap-2 overflow-x-auto pb-1">
        {(['pending', 'approved', 'rejected', 'all'] as const).map((f) => (
          <ChoiceChip key={f} text={f.toUpperCase()} selected={filter === f} onClick={() => switchFilter(f)} />
        ))}
      </div>

      {selected.length > 0 && (
        <GCard>
          <div className="flex flex-wrap items-center justify-between gap-2">
            <span className="text-xs font-bold text-[var(--gm-ink)]">{selected.length} dipilih</span>
            <div className="flex gap-2">
              <StaffMiniBtn
                label="ACC Massal"
                tone="green"
                onClick={() =>
                  void vm.sact('review_bulk', { ids: selected, status: 'approved' }, ['review', 'overview'], 'Disetujui', () =>
                    setSelected([]),
                  )
                }
              />
              <StaffMiniBtn
                label="Tolak Massal"
                tone="rose"
                onClick={() => setRejectTarget(selected)}
              />
            </div>
          </div>
        </GCard>
      )}

      {!d ? (
        <SkeletonList count={4} height={96} />
      ) : rows.length === 0 ? (
        <GCard>
          <EmptyState icon={CheckCircle2} text="Tidak ada data setoran pada filter ini." />
        </GCard>
      ) : (
        rows.map((r, i) => {
          const id = Number(r.id);
          const st = String(r.status ?? 'pending');
          const picked = selected.includes(id);
          return (
            <GCard key={id || i} riseIndex={i}>
              <div className="flex items-start justify-between gap-2">
                <div className="min-w-0">
                  <p className="font-mono text-sm font-bold text-[var(--gm-ink)] break-all">{String(r.email ?? '')}</p>
                  <p className="text-xs text-[var(--gm-mute)] mt-0.5">
                    {String(r.user_name ?? '-')} · {String(r.created_at ?? '')}
                  </p>
                </div>
                <StatusTag status={st} />
              </div>
              {st === 'pending' && (
                <div className="mt-3 flex flex-wrap items-center gap-2">
                  <button
                    type="button"
                    onClick={() => toggle(id)}
                    className={`px-3 py-1.5 rounded-xl text-xs font-semibold border cursor-pointer ${
                      picked
                        ? 'bg-[var(--gm-brand)] text-white border-[var(--gm-brand)]'
                        : 'border-[var(--gm-line)] text-[var(--gm-ink2)]'
                    }`}
                  >
                    {picked ? 'Dipilih' : 'Pilih'}
                  </button>
                  <StaffMiniBtn
                    label="Setujui"
                    tone="green"
                    onClick={() => void vm.sact('review_act', { id, status: 'approved' }, ['review', 'overview'], 'Setoran ACC')}
                  />
                  <StaffMiniBtn label="Tolak" tone="rose" onClick={() => setRejectTarget([id])} />
                </div>
              )}
            </GCard>
          );
        })
      )}

      {rejectTarget && (
        <ModalShell onClose={() => setRejectTarget(null)}>
          <div className="p-5 flex flex-col gap-3">
            <SectionTitle text="Alasan Penolakan" />
            <GField value={rejectNote} onChange={setRejectNote} label="Catatan (opsional)" multiline />
            <div className="flex justify-end gap-2">
              <StaffMiniBtn label="Batal" tone="mute" onClick={() => setRejectTarget(null)} />
              <StaffMiniBtn
                label="Kirim Penolakan"
                tone="rose"
                onClick={() => {
                  const ids = rejectTarget;
                  setRejectTarget(null);
                  const note = rejectNote.trim();
                  setRejectNote('');
                  if (ids.length === 1) {
                    void vm.sact('review_act', { id: ids[0], status: 'rejected', note }, ['review', 'overview'], 'Ditolak');
                  } else {
                    void vm.sact(
                      'review_bulk',
                      { ids, status: 'rejected', note },
                      ['review', 'overview'],
                      'Ditolak',
                      () => setSelected([]),
                    );
                  }
                }}
              />
            </div>
          </div>
        </ModalShell>
      )}
    </SubScaffold>
  );
};

/* ---------- Staff Withdrawals ---------- */

export const StaffWdScreen: React.FC<{ onBack: () => void }> = ({ onBack }) => {
  const vm = useApp();
  const [filter, setFilter] = useState<'pending' | 'processing' | 'paid' | 'rejected' | 'all'>('pending');
  const [proofView, setProofView] = useState<string | null>(null);
  const [proofFiles, setProofFiles] = useState<Record<number, File>>({});
  const targetIdRef = useRef<number>(0);
  const fileRef = useRef<HTMLInputElement | null>(null);
  const d = vm.data['s_wd'];
  const rows: Record<string, any>[] = Array.isArray(d?.rows) ? d.rows : [];

  const switchFilter = (f: typeof filter) => {
    setFilter(f);
    void vm.sload('wd', `&status=${f}`);
  };

  return (
    <SubScaffold title="Proses Withdraw" onBack={onBack}>
      <input
        ref={fileRef}
        type="file"
        accept="image/*"
        className="hidden"
        onChange={(e) => {
          const f = e.target.files?.[0];
          e.target.value = '';
          const id = targetIdRef.current;
          if (f && id > 0) setProofFiles((prev) => ({ ...prev, [id]: f }));
        }}
      />

      <div className="flex gap-2 overflow-x-auto pb-1">
        {(['pending', 'processing', 'paid', 'rejected', 'all'] as const).map((f) => (
          <ChoiceChip key={f} text={f.toUpperCase()} selected={filter === f} onClick={() => switchFilter(f)} />
        ))}
      </div>

      {!d ? (
        <SkeletonList count={4} height={110} />
      ) : rows.length === 0 ? (
        <GCard>
          <EmptyState icon={Wallet} text="Tidak ada pengajuan withdraw pada filter ini." />
        </GCard>
      ) : (
        rows.map((r, i) => {
          const id = Number(r.id);
          const st = String(r.status ?? 'pending');
          const pFile = proofFiles[id];
          const pUrl = r.proof ? String(r.proof) : '';
          return (
            <GCard key={id || i} riseIndex={i}>
              <div className="flex items-start justify-between gap-2">
                <div>
                  <p className="font-extrabold text-base text-[var(--gm-ink)]">{rp(Number(r.amount ?? 0))}</p>
                  <p className="text-xs font-semibold text-[var(--gm-ink2)] mt-0.5">
                    {String(r.user_name ?? '-')} · {String(r.method ?? '')} · {String(r.target ?? '')}
                  </p>
                  <p className="text-[11px] text-[var(--gm-mute)] mt-0.5">{String(r.created_at ?? '')}</p>
                </div>
                <StatusTag status={st} />
              </div>

              {pUrl && (
                <button
                  type="button"
                  onClick={() => setProofView(pUrl)}
                  className="mt-2.5 inline-flex items-center gap-1.5 text-xs font-bold text-[var(--gm-brand)] cursor-pointer"
                >
                  Lihat bukti transfer
                </button>
              )}

              {(st === 'pending' || st === 'processing') && (
                <div className="mt-3 flex flex-wrap gap-2">
                  {st === 'pending' && (
                    <StaffMiniBtn
                      label="Proses"
                      tone="brand"
                      onClick={() => void vm.sact('wd_act', { id, action: 'processing' }, ['wd', 'overview'], 'Diproses')}
                    />
                  )}
                  <StaffMiniBtn
                    label={pFile ? 'Bukti dipilih ✓' : 'Pilih Bukti'}
                    tone="mute"
                    onClick={() => {
                      targetIdRef.current = id;
                      fileRef.current?.click();
                    }}
                  />
                  <StaffMiniBtn
                    label="Dibayar"
                    tone="green"
                    onClick={() => {
                      if (pFile) {
                        void vm.upload('staff.php', 'wd_act', { id: String(id), action: 'paid' }, 'proof', pFile, ['s_wd'], 'Dibayar');
                      } else {
                        void vm.sact('wd_act', { id, action: 'paid' }, ['wd', 'overview'], 'Dibayar');
                      }
                    }}
                  />
                  <StaffMiniBtn
                    label="Tolak"
                    tone="rose"
                    onClick={() => void vm.sact('wd_act', { id, action: 'rejected' }, ['wd', 'overview'], 'Ditolak')}
                  />
                </div>
              )}
            </GCard>
          );
        })
      )}

      {proofView && <ProofDialog url={proofView} onClose={() => setProofView(null)} />}
    </SubScaffold>
  );
};

/* ---------- Appeals ---------- */

export const StaffAppealsScreen: React.FC<{ onBack: () => void }> = ({ onBack }) => {
  const vm = useApp();
  const d = vm.data['s_appeals'];
  const rows: Record<string, any>[] = Array.isArray(d?.rows) ? d.rows : [];
  return (
    <SubScaffold title="Banding Setoran" onBack={onBack}>
      {!d ? (
        <SkeletonList count={3} height={96} />
      ) : rows.length === 0 ? (
        <GCard>
          <EmptyState icon={FileWarning} text="Belum ada banding masuk." />
        </GCard>
      ) : (
        rows.map((r, i) => {
          const id = Number(r.id);
          return (
            <GCard key={id || i} riseIndex={i}>
              <p className="font-mono text-sm font-bold text-[var(--gm-ink)]">{String(r.email ?? '')}</p>
              <p className="text-xs text-[var(--gm-ink2)] mt-1">{String(r.reason ?? r.message ?? '')}</p>
              <div className="mt-3 flex gap-2">
                <StaffMiniBtn
                  label="Terima Banding"
                  tone="green"
                  onClick={() => void vm.sact('appeal_act', { id, action: 'approve' }, ['appeals', 'overview'], 'Banding diterima')}
                />
                <StaffMiniBtn
                  label="Tolak"
                  tone="rose"
                  onClick={() => void vm.sact('appeal_act', { id, action: 'reject' }, ['appeals', 'overview'], 'Banding ditolak')}
                />
              </div>
            </GCard>
          );
        })
      )}
    </SubScaffold>
  );
};

/* ---------- Users ---------- */

export const StaffUsersScreen: React.FC<{ onBack: () => void }> = ({ onBack }) => {
  const vm = useApp();
  const [q, setQ] = useState('');
  const d = vm.data['s_users'];
  const rows: Record<string, any>[] = Array.isArray(d?.rows) ? d.rows : [];

  return (
    <SubScaffold title="Daftar Member" onBack={onBack}>
      <GCard>
        <div className="flex gap-2 items-end">
          <div className="flex-1">
            <GField value={q} onChange={setQ} label="Cari nama / email" icon={Search} />
          </div>
          <StaffMiniBtn label="Cari" onClick={() => void vm.sload('users', `&q=${encodeURIComponent(q.trim())}`)} />
        </div>
      </GCard>

      {!d ? (
        <SkeletonList count={4} height={84} />
      ) : rows.length === 0 ? (
        <GCard>
          <EmptyState icon={Users} text="Tidak ada member ditemukan." />
        </GCard>
      ) : (
        rows.map((u, i) => {
          const id = Number(u.id);
          const blocked = Boolean(u.blocked || u.is_blocked);
          return (
            <GCard key={id || i} riseIndex={i}>
              <div className="flex items-center gap-3">
                <Avatar name={String(u.name ?? '')} url={u.avatar_url ? String(u.avatar_url) : null} size={42} />
                <div className="min-w-0 flex-1">
                  <p className="font-bold text-sm text-[var(--gm-ink)] truncate">{String(u.name ?? '-')}</p>
                  <p className="text-xs text-[var(--gm-mute)] truncate">{String(u.email ?? '')}</p>
                  <p className="text-xs font-semibold text-[var(--gm-brand)] mt-0.5">
                    Saldo {rp(Number(u.balance ?? 0))} · {String(u.role ?? 'member')}
                  </p>
                </div>
                <StaffMiniBtn
                  label={blocked ? 'Buka Blokir' : 'Blokir'}
                  tone={blocked ? 'green' : 'rose'}
                  onClick={() =>
                    void vm.sact('user_block', { id, block: blocked ? 0 : 1 }, ['users'], blocked ? 'Blokir dibuka' : 'Akun diblokir')
                  }
                />
              </div>
            </GCard>
          );
        })
      )}
    </SubScaffold>
  );
};

/* ---------- Announcements ---------- */

export const StaffAnnScreen: React.FC<{ onBack: () => void }> = ({ onBack }) => {
  const vm = useApp();
  const [title, setTitle] = useState('');
  const [body, setBody] = useState('');
  const d = vm.data['s_ann'];
  const rows: Record<string, any>[] = Array.isArray(d?.rows) ? d.rows : [];

  return (
    <SubScaffold title="Pengumuman" onBack={onBack}>
      <GCard>
        <div className="flex flex-col gap-3">
          <SectionTitle text="Tambah Pengumuman" />
          <GField value={title} onChange={setTitle} label="Judul" />
          <GField value={body} onChange={setBody} label="Isi pengumuman" multiline />
          <GButton
            disabled={!title.trim() || !body.trim() || vm.busy}
            onClick={() =>
              void vm.sact('ann_add', { title: title.trim(), body: body.trim() }, ['ann'], 'Pengumuman ditambah', () => {
                setTitle('');
                setBody('');
              })
            }
          >
            Terbitkan
          </GButton>
        </div>
      </GCard>

      {!d ? (
        <SkeletonList count={2} height={84} />
      ) : (
        rows.map((r, i) => {
          const id = Number(r.id);
          return (
            <GCard key={id || i} riseIndex={i}>
              <div className="flex items-start justify-between gap-2">
                <div>
                  <p className="font-bold text-sm text-[var(--gm-ink)]">{String(r.title ?? '')}</p>
                  <p className="text-xs text-[var(--gm-ink2)] mt-1">{String(r.body ?? '')}</p>
                </div>
                <StaffMiniBtn
                  label="Hapus"
                  tone="rose"
                  onClick={() => void vm.sact('ann_del', { id }, ['ann'], 'Pengumuman dihapus')}
                />
              </div>
            </GCard>
          );
        })
      )}
    </SubScaffold>
  );
};

/* ---------- Blacklist ---------- */

export const StaffBlacklistScreen: React.FC<{ onBack: () => void }> = ({ onBack }) => {
  const vm = useApp();
  const [pattern, setPattern] = useState('');
  const d = vm.data['s_bl'];
  const rows: Record<string, any>[] = Array.isArray(d?.rows) ? d.rows : [];

  return (
    <SubScaffold title="Blacklist" onBack={onBack}>
      <GCard>
        <div className="flex gap-2 items-end">
          <div className="flex-1">
            <GField value={pattern} onChange={setPattern} label="Email / domain / kata" />
          </div>
          <StaffMiniBtn
            label="Tambah"
            onClick={() => {
              if (!pattern.trim()) return;
              void vm.sact('bl_add', { val: pattern.trim() }, ['bl'], 'Ditambahkan ke blacklist', () => setPattern(''));
            }}
          />
        </div>
      </GCard>

      {!d ? (
        <SkeletonList count={3} height={64} />
      ) : (
        rows.map((r, i) => {
          const id = Number(r.id);
          return (
            <GCard key={id || i} riseIndex={i}>
              <div className="flex items-center justify-between gap-2">
                <span className="font-mono text-sm text-[var(--gm-ink)]">{String(r.val ?? r.pattern ?? '')}</span>
                <StaffMiniBtn label="Hapus" tone="rose" onClick={() => void vm.sact('bl_del', { id }, ['bl'], 'Dihapus')} />
              </div>
            </GCard>
          );
        })
      )}
    </SubScaffold>
  );
};

/* ---------- Audit Log ---------- */

export const StaffAuditScreen: React.FC<{ onBack: () => void }> = ({ onBack }) => {
  const vm = useApp();
  const d = vm.data['s_audit'];
  const rows: Record<string, any>[] = Array.isArray(d?.rows) ? d.rows : [];
  return (
    <SubScaffold title="Audit Log" onBack={onBack}>
      {!d ? (
        <SkeletonList count={4} height={72} />
      ) : rows.length === 0 ? (
        <GCard>
          <EmptyState icon={Clock} text="Belum ada catatan audit." />
        </GCard>
      ) : (
        rows.map((r, i) => (
          <GCard key={r.id ?? i} riseIndex={i}>
            <p className="font-semibold text-sm text-[var(--gm-ink)]">{String(r.action ?? r.msg ?? '')}</p>
            <p className="text-xs text-[var(--gm-mute)] mt-0.5">
              {String(r.actor ?? r.user_name ?? '-')} · {String(r.created_at ?? '')}
            </p>
          </GCard>
        ))
      )}
    </SubScaffold>
  );
};

/* ---------- Stats ---------- */

export const StaffStatsScreen: React.FC<{ onBack: () => void }> = ({ onBack }) => {
  const vm = useApp();
  const d = vm.data['s_stats'];
  const items: Record<string, any>[] = Array.isArray(d?.items) ? d.items : [];
  return (
    <SubScaffold title="Statistik Sistem" onBack={onBack}>
      {!d ? (
        <SkeletonList count={3} height={84} />
      ) : items.length === 0 ? (
        <GCard>
          <pre className="text-xs font-mono text-[var(--gm-ink2)] whitespace-pre-wrap">{JSON.stringify(d, null, 2)}</pre>
        </GCard>
      ) : (
        <div className="grid grid-cols-2 gap-3">
          {items.map((it, i) => (
            <GCard key={i} riseIndex={i}>
              <p className="text-xs text-[var(--gm-mute)]">{String(it.label ?? '')}</p>
              <p className="text-lg font-extrabold text-[var(--gm-ink)] mt-1">{String(it.value ?? '')}</p>
            </GCard>
          ))}
        </div>
      )}
    </SubScaffold>
  );
};

export { Check, ConfirmModal, X };
