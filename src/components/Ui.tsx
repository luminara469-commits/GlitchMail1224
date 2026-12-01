import React, { useEffect, useState } from 'react';
import { ArrowLeft, CheckCircle2, AlertCircle, Info, LucideIcon } from 'lucide-react';
import { statusInfo, TILE_STYLES } from '../theme';
import { DialogInfo, TileToneName } from '../types';

export function useCountUp(target: number): number {
  const [val, setVal] = useState(0);
  useEffect(() => {
    const start = val;
    const diff = target - start;
    if (diff === 0) {
      setVal(target);
      return;
    }
    const dur = 750;
    const t0 = performance.now();
    let raf = 0;
    const step = (now: number) => {
      const p = Math.min(1, (now - t0) / dur);
      const eased = 1 - Math.pow(1 - p, 3);
      setVal(Math.round(start + diff * eased));
      if (p < 1) raf = requestAnimationFrame(step);
    };
    raf = requestAnimationFrame(step);
    return () => cancelAnimationFrame(raf);
  }, [target]);
  return val;
}

export const GCard: React.FC<{
  children: React.ReactNode;
  className?: string;
  onClick?: () => void;
  riseIndex?: number;
}> = ({ children, className = '', onClick, riseIndex }) => {
  const Tag = onClick ? 'button' : 'div';
  const style = riseIndex !== undefined ? { animationDelay: `${Math.min(riseIndex * 55, 360)}ms` } : undefined;
  return (
    <Tag
      type={onClick ? 'button' : undefined}
      onClick={onClick}
      style={style}
      className={`w-full text-left rounded-[24px] bg-[var(--gm-card)] border border-[var(--gm-line)] p-4 ${
        riseIndex !== undefined ? 'gm-rise' : ''
      } ${onClick ? 'cursor-pointer active:scale-[0.985] transition-transform duration-150' : ''} ${className}`}
    >
      {children}
    </Tag>
  );
};

export const Tile: React.FC<{
  icon: LucideIcon;
  tone: TileToneName;
  size?: 'sm' | 'md' | 'lg' | 'xl';
}> = ({ icon: Icon, tone, size = 'md' }) => {
  const st = TILE_STYLES[tone] ?? TILE_STYLES.blue;
  const dims =
    size === 'sm'
      ? 'w-10 h-10 rounded-[13px]'
      : size === 'lg'
        ? 'w-14 h-14 rounded-[18px]'
        : size === 'xl'
          ? 'w-16 h-16 rounded-[21px]'
          : 'w-[46px] h-[46px] rounded-[15px]';
  const iconCls =
    size === 'sm' ? 'w-5 h-5' : size === 'lg' ? 'w-7 h-7' : size === 'xl' ? 'w-8 h-8' : 'w-[22px] h-[22px]';
  return (
    <div className={`shrink-0 flex items-center justify-center ${dims} ${st.bg} ${st.fg}`}>
      <Icon className={iconCls} strokeWidth={2.2} />
    </div>
  );
};

export const GButton: React.FC<{
  children: React.ReactNode;
  disabled?: boolean;
  color?: 'brand' | 'green' | 'rose' | 'violet' | 'mute';
  onClick?: () => void;
  type?: 'button' | 'submit';
  className?: string;
}> = ({ children, disabled = false, color = 'brand', onClick, type = 'button', className = '' }) => {
  const bgCls = disabled
    ? 'bg-slate-300 dark:bg-slate-700 text-white/80 cursor-not-allowed'
    : color === 'green'
      ? 'bg-[#059669] hover:bg-[#047857] text-white'
      : color === 'rose'
        ? 'bg-[#DC2644] hover:bg-[#be1e39] text-white'
        : color === 'violet'
          ? 'bg-[#9333EA] hover:bg-[#7e22ce] text-white'
          : color === 'mute'
            ? 'bg-[#64748B] hover:bg-[#475569] text-white'
            : 'bg-[#2563EB] hover:bg-[#1d4ed8] text-white';

  return (
    <button
      type={type}
      disabled={disabled}
      onClick={onClick}
      className={`w-full min-h-[48px] px-4 py-3 rounded-2xl font-bold text-sm transition-all duration-150 active:scale-[0.98] cursor-pointer whitespace-nowrap flex items-center justify-center gap-2 ${bgCls} ${className}`}
    >
      {children}
    </button>
  );
};

export const GhostButton: React.FC<{
  children: React.ReactNode;
  disabled?: boolean;
  danger?: boolean;
  onClick?: () => void;
  className?: string;
}> = ({ children, disabled = false, danger = false, onClick, className = '' }) => (
  <button
    type="button"
    disabled={disabled}
    onClick={onClick}
    className={`w-full min-h-[48px] px-4 py-3 rounded-2xl font-bold text-sm border transition-all duration-150 active:scale-[0.98] cursor-pointer flex items-center justify-center gap-2 ${
      danger
        ? 'border-[#DC2644] text-[#DC2644] dark:text-[#FF5A78] hover:bg-[#DC2644]/5'
        : 'border-[var(--gm-line)] text-[var(--gm-ink)] bg-[var(--gm-card)] hover:bg-black/5 dark:hover:bg-white/5'
    } disabled:opacity-50 disabled:cursor-not-allowed ${className}`}
  >
    {children}
  </button>
);

export const GField: React.FC<{
  value: string;
  onChange: (v: string) => void;
  label: string;
  icon?: LucideIcon;
  type?: string;
  multiline?: boolean;
  trailing?: React.ReactNode;
  placeholder?: string;
  autoComplete?: string;
}> = ({
  value,
  onChange,
  label,
  icon: Icon,
  type = 'text',
  multiline = false,
  trailing,
  placeholder,
  autoComplete,
}) => (
  <div className="w-full">
    <label className="block text-xs font-semibold text-[var(--gm-ink2)] mb-1.5">{label}</label>
    <div className="relative flex items-center rounded-2xl border border-[var(--gm-line)] bg-[var(--gm-card)] focus-within:border-[var(--gm-brand)] transition-colors">
      {Icon && (
        <div className="pl-3.5 text-[var(--gm-mute)] shrink-0">
          <Icon className="w-4 h-4" />
        </div>
      )}
      {multiline ? (
        <textarea
          value={value}
          onChange={(e) => onChange(e.target.value)}
          rows={4}
          placeholder={placeholder ?? label}
          className={`w-full bg-transparent py-3 text-sm text-[var(--gm-ink)] placeholder:text-[var(--gm-mute)] focus:outline-none resize-y ${
            Icon ? 'pl-2.5' : 'pl-3.5'
          } ${trailing ? 'pr-2' : 'pr-3.5'}`}
        />
      ) : (
        <input
          type={type}
          value={value}
          onChange={(e) => onChange(e.target.value)}
          placeholder={placeholder ?? label}
          autoComplete={autoComplete}
          className={`w-full bg-transparent py-3 text-sm text-[var(--gm-ink)] placeholder:text-[var(--gm-mute)] focus:outline-none ${
            Icon ? 'pl-2.5' : 'pl-3.5'
          } ${trailing ? 'pr-2' : 'pr-3.5'}`}
        />
      )}
      {trailing && <div className="pr-1.5 shrink-0">{trailing}</div>}
    </div>
  </div>
);

export const ChoiceChip: React.FC<{
  text: string;
  selected: boolean;
  onClick: () => void;
}> = ({ text, selected, onClick }) => (
  <button
    type="button"
    onClick={onClick}
    className={`px-3.5 py-2 rounded-[14px] text-[13px] font-semibold border transition-colors whitespace-nowrap shrink-0 cursor-pointer ${
      selected
        ? 'bg-[var(--gm-brand)] border-[var(--gm-brand)] text-white'
        : 'bg-[var(--gm-card)] border-[var(--gm-line)] text-[var(--gm-ink2)] hover:border-[var(--gm-brand)]/40'
    }`}
  >
    {text}
  </button>
);

export const StatusTag: React.FC<{ status: string }> = ({ status }) => {
  const info = statusInfo(status);
  const st = TILE_STYLES[info.tone];
  return (
    <span className={`inline-flex items-center px-2.5 py-1 rounded-full text-[11px] font-bold whitespace-nowrap ${st.bg} ${st.fg}`}>
      {info.label}
    </span>
  );
};

export const SectionTitle: React.FC<{ text: string; className?: string }> = ({ text, className = '' }) => (
  <h2 className={`font-extrabold text-base text-[var(--gm-ink)] ${className}`}>{text}</h2>
);

export const Hero: React.FC<{
  icon: LucideIcon;
  title: string;
  sub?: string;
  tone: TileToneName;
}> = ({ icon, title, sub, tone }) => (
  <div className="flex items-center gap-3.5">
    <Tile icon={icon} tone={tone} size="lg" />
    <div className="min-w-0">
      <h1 className="text-[22px] leading-tight font-extrabold text-[var(--gm-ink)]">{title}</h1>
      {sub && <p className="text-[13px] text-[var(--gm-mute)] mt-0.5">{sub}</p>}
    </div>
  </div>
);

export const Notice: React.FC<{
  text: string;
  tone?: TileToneName;
  icon?: LucideIcon;
}> = ({ text, tone = 'blue', icon: Icon = Info }) => {
  const st = TILE_STYLES[tone] ?? TILE_STYLES.blue;
  return (
    <div className={`w-full rounded-[18px] p-3.5 flex items-start gap-2.5 ${st.bg}`}>
      <Icon className={`w-5 h-5 shrink-0 mt-0.5 ${st.fg}`} />
      <p className="text-[13px] leading-relaxed text-[var(--gm-ink2)]">{text}</p>
    </div>
  );
};

export const EmptyState: React.FC<{
  icon: LucideIcon;
  text: string;
}> = ({ icon, text }) => (
  <div className="w-full py-7 flex flex-col items-center justify-center text-center gap-2.5">
    <Tile icon={icon} tone="slate" size="lg" />
    <p className="text-[13px] text-[var(--gm-mute)] max-w-xs">{text}</p>
  </div>
);

export const Avatar: React.FC<{
  name: string;
  url?: string | null;
  size?: number;
}> = ({ name, url, size = 44 }) => {
  const [imgErr, setImgErr] = useState(false);
  const initial = (name.trim().charAt(0) || 'G').toUpperCase();
  const radius = Math.round(size / 3);
  return (
    <div
      style={{ width: size, height: size, borderRadius: radius }}
      className="gm-grad shrink-0 overflow-hidden flex items-center justify-center text-white font-bold select-none"
    >
      {url && !imgErr ? (
        <img
          src={url}
          alt={name}
          referrerPolicy="no-referrer"
          onError={() => setImgErr(true)}
          className="w-full h-full object-cover"
        />
      ) : (
        <span style={{ fontSize: Math.round(size * 0.4) }}>{initial}</span>
      )}
    </div>
  );
};

export const AnimBar: React.FC<{
  progress: number;
  tone?: 'brand' | 'rose' | 'amber';
}> = ({ progress, tone = 'brand' }) => {
  const pct = Math.max(0, Math.min(100, progress * 100));
  const fillCls =
    tone === 'rose'
      ? 'bg-[#DC2644]'
      : tone === 'amber'
        ? 'bg-[#E08A00]'
        : 'gm-grad';
  return (
    <div className="w-full h-2.5 rounded-full bg-[var(--gm-line)] overflow-hidden">
      <div
        className={`h-full rounded-full transition-all duration-700 ease-out ${fillCls}`}
        style={{ width: `${pct}%` }}
      />
    </div>
  );
};

export const SkeletonBlock: React.FC<{ height?: number }> = ({ height = 90 }) => (
  <div style={{ height }} className="w-full rounded-[24px] gm-shimmer" />
);

export const SkeletonList: React.FC<{ count?: number; height?: number }> = ({ count = 3, height = 84 }) => (
  <div className="flex flex-col gap-3">
    {Array.from({ length: count }).map((_, i) => (
      <SkeletonBlock key={i} height={height} />
    ))}
  </div>
);

export const Segmented: React.FC<{
  options: string[];
  selected: number;
  onSelect: (idx: number) => void;
}> = ({ options, selected, onSelect }) => (
  <div className="w-full rounded-2xl bg-[var(--gm-seg-bg)] p-1 grid" style={{ gridTemplateColumns: `repeat(${options.length}, minmax(0, 1fr))` }}>
    {options.map((opt, idx) => (
      <button
        key={opt}
        type="button"
        onClick={() => onSelect(idx)}
        className={`h-10 rounded-xl text-[13px] font-bold transition-all duration-150 cursor-pointer whitespace-nowrap px-2 ${
          idx === selected
            ? 'bg-[var(--gm-card)] text-[var(--gm-brand)] shadow-sm'
            : 'text-[var(--gm-mute)] hover:text-[var(--gm-ink)]'
        }`}
      >
        {opt}
      </button>
    ))}
  </div>
);

export const SubScaffold: React.FC<{
  title: string;
  onBack: () => void;
  children: React.ReactNode;
}> = ({ title, onBack, children }) => (
  <div className="min-h-screen bg-[var(--gm-bg)] flex flex-col">
    <header className="sticky top-0 z-30 bg-[var(--gm-card)]/95 backdrop-blur-md border-b border-[var(--gm-line)] px-3 py-2 flex items-center gap-2">
      <button
        type="button"
        onClick={onBack}
        aria-label="Kembali"
        className="w-11 h-11 rounded-xl flex items-center justify-center text-[var(--gm-ink)] hover:bg-black/5 dark:hover:bg-white/5 cursor-pointer"
      >
        <ArrowLeft className="w-5 h-5" />
      </button>
      <h1 className="font-extrabold text-lg text-[var(--gm-ink)] truncate">{title}</h1>
    </header>
    <main className="flex-1 w-full max-w-3xl mx-auto p-4 flex flex-col gap-3.5 pb-12">
      {children}
    </main>
  </div>
);

export const ModalShell: React.FC<{
  onClose: () => void;
  children: React.ReactNode;
  maxWidthClass?: string;
}> = ({ onClose, children, maxWidthClass = 'max-w-md' }) => (
  <div
    className="fixed inset-0 z-50 bg-black/50 backdrop-blur-sm flex items-center justify-center p-4"
    onClick={onClose}
  >
    <div
      className={`w-full ${maxWidthClass} rounded-[28px] bg-[var(--gm-card)] border border-[var(--gm-line)] shadow-2xl max-h-[90vh] overflow-y-auto`}
      onClick={(e) => e.stopPropagation()}
    >
      {children}
    </div>
  </div>
);

export const ResultDialog: React.FC<{
  info: DialogInfo;
  onDismiss: () => void;
}> = ({ info, onDismiss }) => {
  const st = info.ok ? TILE_STYLES.green : TILE_STYLES.rose;
  return (
    <ModalShell onClose={onDismiss}>
      <div className="p-6 flex flex-col items-center text-center">
        <div className={`w-[76px] h-[76px] rounded-full flex items-center justify-center ${st.bg} ${st.fg}`}>
          {info.ok ? <CheckCircle2 className="w-10 h-10" /> : <AlertCircle className="w-10 h-10" />}
        </div>
        <h3 className="mt-4 font-extrabold text-xl text-[var(--gm-ink)]">{info.title}</h3>
        <p className="mt-1.5 text-sm text-[var(--gm-ink2)]">{info.message}</p>
        <div className="mt-5 w-full">
          <GButton color={info.ok ? 'green' : 'brand'} onClick={onDismiss}>
            OK
          </GButton>
        </div>
      </div>
    </ModalShell>
  );
};

export const ConfirmModal: React.FC<{
  title?: string;
  message: string;
  confirmLabel?: string;
  danger?: boolean;
  onConfirm: () => void;
  onDismiss: () => void;
}> = ({ title = 'Konfirmasi', message, confirmLabel = 'Ya', danger = false, onConfirm, onDismiss }) => (
  <ModalShell onClose={onDismiss}>
    <div className="p-6">
      <h3 className="font-extrabold text-lg text-[var(--gm-ink)]">{title}</h3>
      <p className="mt-2 text-sm text-[var(--gm-ink2)]">{message}</p>
      <div className="mt-5 flex justify-end gap-2">
        <button
          type="button"
          onClick={onDismiss}
          className="px-4 py-2.5 rounded-xl text-sm font-semibold text-[var(--gm-mute)] hover:bg-black/5 dark:hover:bg-white/5 cursor-pointer"
        >
          Batal
        </button>
        <button
          type="button"
          onClick={() => {
            onDismiss();
            onConfirm();
          }}
          className={`px-4 py-2.5 rounded-xl text-sm font-bold cursor-pointer ${
            danger ? 'text-[var(--gm-rose)] hover:bg-rose-500/10' : 'text-[var(--gm-brand)] hover:bg-blue-500/10'
          }`}
        >
          {confirmLabel}
        </button>
      </div>
    </div>
  </ModalShell>
);
