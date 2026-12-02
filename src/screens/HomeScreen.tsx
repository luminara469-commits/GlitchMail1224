import React, { useEffect, useState } from 'react';
import {
  AlertTriangle,
  BookOpen,
  Calendar,
  Eye,
  EyeOff,
  Flame,
  HelpCircle,
  History,
  Info,
  LucideIcon,
  Megaphone,
  MessageSquare,
  RefreshCw,
  Send,
  ShieldCheck,
  Tag,
  Target,
  Trophy,
  Users,
  Wallet,
  Wrench,
} from 'lucide-react';
import { AnimBar, GCard, Notice, SectionTitle, SkeletonBlock, Tile, useCountUp } from '../components/Ui';
import { useApp } from '../context/AppContext';
import { rp } from '../theme';
import { TileToneName } from '../types';

export interface MenuGridItem {
  icon: LucideIcon;
  tone: TileToneName;
  label: string;
  onClick: () => void;
}

export const MenuGrid: React.FC<{ items: MenuGridItem[] }> = ({ items }) => (
  <div className="grid grid-cols-4 gap-x-2 gap-y-4">
    {items.map((m, idx) => {
      const Icon = m.icon;
      return (
        <button
          key={`${m.label}-${idx}`}
          type="button"
          onClick={m.onClick}
          className="flex flex-col items-center text-center group cursor-pointer active:scale-95 transition-transform"
        >
          <Tile icon={Icon} tone={m.tone} />
          <span className="mt-1.5 text-[11px] font-medium text-[var(--gm-ink2)] leading-tight line-clamp-1">
            {m.label}
          </span>
        </button>
      );
    })}
  </div>
);

const InfoRow: React.FC<{ icon: LucideIcon; tone: TileToneName; text: string }> = ({ icon, tone, text }) => (
  <div className="flex items-center gap-3">
    <Tile icon={icon} tone={tone} size="sm" />
    <p className="text-[13px] text-[var(--gm-ink2)] flex-1">{text}</p>
  </div>
);

const Banners: React.FC<{ items: Record<string, any>[] }> = ({ items }) => {
  const [page, setPage] = useState(0);

  useEffect(() => {
    setPage(0);
  }, [items.length]);

  useEffect(() => {
    if (items.length <= 1) return;
    const t = window.setInterval(() => {
      setPage((p) => (p + 1) % items.length);
    }, 5000);
    return () => window.clearInterval(t);
  }, [items.length]);

  if (items.length === 0) return null;
  const x = items[page] ?? items[0];
  const url = String(x.button_url ?? '');
  const label = String(x.button_text ?? '');

  return (
    <div className="gm-rise">
      <div className="w-full rounded-[24px] gm-grad p-4 text-white">
        <div className="flex items-start gap-3">
          <div className="w-10 h-10 rounded-[14px] bg-white/20 flex items-center justify-center shrink-0">
            <Megaphone className="w-5 h-5 text-white" />
          </div>
          <div className="min-w-0 flex-1">
            <h3 className="font-extrabold text-[15px] leading-snug">{String(x.title ?? '')}</h3>
            <p className="text-[13px] text-white/90 mt-0.5 leading-relaxed">{String(x.message ?? '')}</p>
          </div>
        </div>
        {url.trim() && label.trim() && (
          <div className="mt-3">
            <button
              type="button"
              onClick={() => window.open(url, '_blank', 'noopener,noreferrer')}
              className="px-4 py-2.5 rounded-[14px] bg-[var(--gm-card)] text-[var(--gm-brand)] font-bold text-[13px] cursor-pointer active:scale-95 transition-transform"
            >
              {label}
            </button>
          </div>
        )}
      </div>
      {items.length > 1 && (
        <div className="flex items-center justify-center gap-1.5 mt-2">
          {items.map((_, i) => (
            <button
              key={i}
              type="button"
              aria-label={`Banner ${i + 1}`}
              onClick={() => setPage(i)}
              className={`h-[7px] rounded-full transition-all cursor-pointer ${
                i === page ? 'w-[18px] bg-[var(--gm-brand)]' : 'w-[7px] bg-[var(--gm-line)]'
              }`}
            />
          ))}
        </div>
      )}
    </div>
  );
};

const QuickAction: React.FC<{ icon: LucideIcon; label: string; onClick: () => void }> = ({
  icon: Icon,
  label,
  onClick,
}) => (
  <button
    type="button"
    onClick={onClick}
    className="flex flex-col items-center w-[72px] cursor-pointer active:scale-95 transition-transform"
  >
    <div className="w-[50px] h-[50px] rounded-[17px] bg-white/20 flex items-center justify-center text-white">
      <Icon className="w-5 h-5" />
    </div>
    <span className="mt-1.5 text-[11px] font-semibold text-white whitespace-nowrap">{label}</span>
  </button>
);

const BalanceCard: React.FC<{ h: Record<string, any> }> = ({ h }) => {
  const vm = useApp();
  const [hide, setHide] = useState(false);
  const shown = useCountUp(Number(h.balance ?? 0));
  const name = String(h.user?.name ?? '').trim() || '...';

  return (
    <div className="gm-rise relative overflow-hidden rounded-[26px] gm-grad p-5 text-white shadow-lg shadow-blue-600/15">
      <div className="pointer-events-none absolute -top-24 -right-24 w-64 h-64 rounded-full bg-white/10" />
      <div className="pointer-events-none absolute -bottom-16 -left-16 w-44 h-44 rounded-full bg-white/10" />

      <div className="relative flex items-center justify-between">
        <span className="font-bold text-sm">Halo, {name}</span>
        <button
          type="button"
          onClick={() => void vm.refreshHome()}
          aria-label="Muat ulang"
          className="w-10 h-10 -mr-2 rounded-full flex items-center justify-center hover:bg-white/10 cursor-pointer"
        >
          <RefreshCw className="w-4 h-4 text-white" />
        </button>
      </div>

      <p className="relative text-[13px] text-white/80 mt-1">Saldo tersedia</p>
      <div className="relative flex items-center justify-between gap-2 mt-0.5">
        <p className="text-[32px] leading-tight font-extrabold tabular-nums">
          {hide ? 'Rp ••••••' : rp(shown)}
        </p>
        <button
          type="button"
          onClick={() => setHide((v) => !v)}
          aria-label="Sembunyikan saldo"
          className="w-10 h-10 -mr-2 rounded-full flex items-center justify-center hover:bg-white/10 cursor-pointer"
        >
          {hide ? <EyeOff className="w-5 h-5 text-white" /> : <Eye className="w-5 h-5 text-white" />}
        </button>
      </div>

      <div className="relative mt-4 flex items-center justify-between gap-2">
        <QuickAction icon={Send} label="Stor Gmail" onClick={() => vm.selectTab(2)} />
        <QuickAction icon={Wallet} label="Tarik Saldo" onClick={() => vm.selectTab(3)} />
        <QuickAction icon={History} label="Riwayat" onClick={() => vm.selectTab(1)} />
        <QuickAction icon={Users} label="Referral" onClick={() => vm.open('Referral')} />
      </div>
    </div>
  );
};

const StaffSummaryCard: React.FC = () => {
  const vm = useApp();
  const c = vm.data['s_overview']?.counts;
  return (
    <GCard riseIndex={2} onClick={() => vm.open('Staff')}>
      <div className="flex items-center gap-3">
        <Tile icon={ShieldCheck} tone="indigo" />
        <div className="min-w-0 flex-1">
          <h3 className="font-extrabold text-[var(--gm-ink)]">Panel Staf</h3>
          <p className="text-xs text-[var(--gm-mute)] mt-0.5 truncate">
            {c
              ? `${Number(c.review ?? 0)} setoran · ${Number(c.withdrawals ?? 0)} withdraw · ${Number(c.chat_waiting ?? 0)} chat menunggu`
              : 'Ketuk untuk membuka'}
          </p>
        </div>
        {vm.staffBadge > 0 && (
          <span className="px-2.5 py-0.5 rounded-full bg-[var(--gm-rose)] text-white font-bold text-xs tabular-nums">
            {vm.staffBadge}
          </span>
        )}
      </div>
    </GCard>
  );
};

export const HomeScreen: React.FC = () => {
  const vm = useApp();
  const h = vm.home;

  if (!h) {
    return (
      <div className="flex flex-col gap-3.5">
        <SkeletonBlock height={170} />
        <SkeletonBlock height={90} />
        <SkeletonBlock height={160} />
      </div>
    );
  }

  const announcements: Record<string, any>[] = Array.isArray(h.announcements) ? h.announcements : [];
  const promo = h.promo as Record<string, any> | null | undefined;
  const level = h.level as Record<string, any> | null | undefined;

  const menuItems: MenuGridItem[] = [
    { icon: Send, tone: 'blue', label: 'Stor Gmail', onClick: () => vm.selectTab(2) },
    { icon: Tag, tone: 'amber', label: 'Harga', onClick: () => vm.open('Harga') },
    { icon: BookOpen, tone: 'sky', label: 'Rules', onClick: () => vm.open('Rules') },
    { icon: Users, tone: 'violet', label: 'Referral', onClick: () => vm.open('Referral') },
    { icon: Trophy, tone: 'rose', label: 'Leaderboard', onClick: () => vm.open('Leaderboard') },
    { icon: HelpCircle, tone: 'teal', label: 'FAQ', onClick: () => vm.open('Faq') },
    { icon: Target, tone: 'amber', label: 'Misi', onClick: () => vm.open('Misi') },
    { icon: Calendar, tone: 'green', label: 'Tarik Jadwal', onClick: () => vm.open('AutoWd') },
    ...(vm.isStaff
      ? []
      : [{ icon: MessageSquare, tone: 'blue' as TileToneName, label: 'Live Chat', onClick: () => vm.open('MemberChat') }]),
  ];

  return (
    <div className="flex flex-col gap-3.5">
      {h.emergency && <Notice text={String(h.emergency)} tone="rose" icon={AlertTriangle} />}
      {h.maintenance && (
        <Notice
          text={`${String(h.maintenance.title ?? '')}. ${String(h.maintenance.message ?? '')}`}
          tone="amber"
          icon={Wrench}
        />
      )}

      <Banners items={announcements} />
      <BalanceCard h={h} />
      {vm.isStaff && <StaffSummaryCard />}

      {promo && (
        <GCard riseIndex={2}>
          <div className="flex items-center gap-3">
            <Tile icon={Flame} tone="amber" />
            <div className="min-w-0">
              <p className="font-bold text-[var(--gm-ink)]">{String(promo.title ?? '')}</p>
              <p className="text-xs text-[var(--gm-mute)]">
                Harga setoran +{Number(promo.pct ?? 0)}% · berakhir {String(promo.ends_at ?? '')}
              </p>
            </div>
          </div>
        </GCard>
      )}

      {level && (
        <GCard riseIndex={3}>
          <p className="font-extrabold text-[var(--gm-brand)] text-base">
            Level {String(level.name ?? '')}
          </p>
          <p className="text-[13px] text-[var(--gm-mute)] mt-0.5">
            {Number(level.count ?? 0)} setoran disetujui
            {Number(level.pct ?? 0) > 0 ? ` · harga +${Number(level.pct)}%` : ''}
          </p>
          {Number(level.next_at ?? 0) > 0 && level.next_name && (
            <div className="mt-2.5">
              <AnimBar progress={Number(level.count ?? 0) / Number(level.next_at)} />
              <p className="text-xs text-[var(--gm-mute)] mt-1.5">
                {Math.max(0, Number(level.next_at) - Number(level.count ?? 0))} setoran lagi menuju{' '}
                {String(level.next_name)}
              </p>
            </div>
          )}
        </GCard>
      )}

      <GCard riseIndex={4}>
        <SectionTitle text="Menu cepat" className="mb-3" />
        <MenuGrid items={menuItems} />
      </GCard>

      <GCard riseIndex={5}>
        <div className="flex flex-col gap-3">
          <InfoRow icon={Info} tone="blue" text={`Proses penarikan: ${String(h.withdraw_note ?? '')}`} />
          <InfoRow
            icon={Tag}
            tone="green"
            text={`Harga ${rp(Number(h.price ?? 0))} per akun, berapa pun jumlah setoranmu.`}
          />
          <InfoRow
            icon={Wallet}
            tone="violet"
            text={`Minimal penarikan ${rp(Number(h.min_withdraw ?? 0))}.`}
          />
        </div>
      </GCard>
    </div>
  );
};
