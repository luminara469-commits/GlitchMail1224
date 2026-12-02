import React, { useEffect, useState } from 'react';
import { CloudOff, Mail, RefreshCw, Download, Wrench, LucideIcon } from 'lucide-react';
import { remainingSec } from '../api';
import { GButton, GCard, Tile } from '../components/Ui';
import { ServerState, TileToneName } from '../types';

export const LoadingScreen: React.FC = () => (
  <div className="min-h-screen gm-grad flex items-center justify-center p-6">
    <div className="gm-load-breathe flex flex-col items-center text-white">
      <Mail className="w-14 h-14" strokeWidth={2} />
      <span className="mt-3 text-[28px] font-extrabold tracking-tight">Glitch Mail</span>
    </div>
  </div>
);

export const InfoScreen: React.FC<{
  icon: LucideIcon;
  tone: TileToneName;
  title: string;
  message: string;
  countdown?: string | null;
  actionLabel?: string | null;
  onAction: () => void;
}> = ({ icon, tone, title, message, countdown, actionLabel, onAction }) => (
  <div className="min-h-screen bg-[var(--gm-bg)] flex items-center justify-center p-6">
    <div className="w-full max-w-md">
      <GCard riseIndex={0}>
        <div className="flex flex-col items-center text-center py-2">
          <Tile icon={icon} tone={tone} size="xl" />
          <h1 className="mt-4 text-xl font-extrabold text-[var(--gm-ink)]">{title}</h1>
          <p className="mt-2 text-sm text-[var(--gm-ink2)] leading-relaxed">{message}</p>
          {countdown && (
            <div className="mt-4">
              <p className="text-xs text-[var(--gm-mute)]">Perkiraan selesai</p>
              <p className="text-[28px] font-extrabold font-mono tabular-nums text-[var(--gm-brand)]">
                {countdown}
              </p>
            </div>
          )}
          {actionLabel && (
            <div className="mt-5 w-full">
              <GButton onClick={onAction}>{actionLabel}</GButton>
            </div>
          )}
        </div>
      </GCard>
    </div>
  </div>
);

export const OfflineScreen: React.FC<{ message: string; onRetry: () => void }> = ({ message, onRetry }) => (
  <InfoScreen
    icon={CloudOff}
    tone="slate"
    title="Tidak ada koneksi"
    message={message}
    actionLabel="Coba lagi"
    onAction={onRetry}
  />
);

export const MaintenanceScreen: React.FC<{ state: ServerState; onRetry: () => void }> = ({ state, onRetry }) => {
  const [tick, setTick] = useState(0);
  useEffect(() => {
    const id = window.setInterval(() => setTick((t) => t + 1), 1000);
    return () => window.clearInterval(id);
  }, [state]);

  const rem = state.countdown ? remainingSec(state) : null;
  void tick;
  const text =
    rem != null
      ? [
          String(Math.floor(rem / 3600)).padStart(2, '0'),
          String(Math.floor((rem % 3600) / 60)).padStart(2, '0'),
          String(rem % 60).padStart(2, '0'),
        ].join(':')
      : null;

  return (
    <InfoScreen
      icon={Wrench}
      tone="rose"
      title={state.title.trim() || 'Aplikasi sedang maintenance'}
      message={state.message}
      countdown={text}
      actionLabel="Cek lagi"
      onAction={onRetry}
    />
  );
};

export const UpdateScreen: React.FC<{ state: ServerState }> = ({ state }) => (
  <InfoScreen
    icon={Download}
    tone="blue"
    title="Pembaruan diperlukan"
    message={state.updateMsg.trim() || 'Versi baru aplikasi tersedia. Perbarui untuk melanjutkan.'}
    actionLabel={state.updateUrl.trim() ? 'Perbarui sekarang' : null}
    onAction={() => {
      if (state.updateUrl.trim()) {
        window.open(state.updateUrl, '_blank', 'noopener,noreferrer');
      }
    }}
  />
);

export { RefreshCw };
