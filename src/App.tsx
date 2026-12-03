import React, { useEffect } from 'react';
import {
  Bell,
  History,
  Home,
  Mail,
  MessageSquare,
  Plus,
  ShieldCheck,
  User,
  Wallet,
} from 'lucide-react';
import { Avatar, GButton, ModalShell, ResultDialog, SectionTitle } from './components/Ui';
import { AppProvider, useApp } from './context/AppContext';
import { AuthScreen } from './screens/AuthScreens';
import { MemberChatScreen, StaffInboxScreen, StaffRoomScreen } from './screens/ChatScreens';
import { HistoryScreen, WalletScreen } from './screens/HistoryWallet';
import { HomeScreen } from './screens/HomeScreen';
import {
  AutoWdScreen,
  MisiScreen,
  NotifScreen,
  ProfileScreen,
  TelegramScreen,
  VerifyScreen,
  WelcomeDialog,
} from './screens/MoreScreens';
import { PanelScreen } from './screens/PanelScreen';
import { FaqScreen, HargaScreen, LeaderboardScreen, ReferralScreen, RulesScreen } from './screens/ReferralExplore';
import {
  StaffAnnScreen,
  StaffAppealsScreen,
  StaffAuditScreen,
  StaffBlacklistScreen,
  StaffHubScreen,
  StaffReviewScreen,
  StaffStatsScreen,
  StaffUsersScreen,
  StaffWdScreen,
} from './screens/StaffScreens';
import { LoadingScreen, MaintenanceScreen, OfflineScreen, UpdateScreen } from './screens/StatusScreens';
import { StorBulkScreen, StorScreen } from './screens/StorScreens';
import { RouteName } from './types';

const RouteView: React.FC<{ route: RouteName; onBack: () => void }> = ({ route, onBack }) => {
  switch (route) {
    case 'Notifs':
      return <NotifScreen onBack={onBack} />;
    case 'Harga':
      return <HargaScreen onBack={onBack} />;
    case 'Rules':
      return <RulesScreen onBack={onBack} />;
    case 'Leaderboard':
      return <LeaderboardScreen onBack={onBack} />;
    case 'Faq':
      return <FaqScreen onBack={onBack} />;
    case 'Misi':
      return <MisiScreen onBack={onBack} />;
    case 'Telegram':
      return <TelegramScreen onBack={onBack} />;
    case 'AutoWd':
      return <AutoWdScreen onBack={onBack} />;
    case 'Verify':
      return <VerifyScreen onBack={onBack} />;
    case 'Referral':
      return <ReferralScreen onBack={onBack} />;
    case 'StorBulk':
      return <StorBulkScreen onBack={onBack} />;
    case 'MemberChat':
      return <MemberChatScreen onBack={onBack} />;
    case 'Staff':
      return <StaffHubScreen onBack={onBack} />;
    case 'StaffReview':
      return <StaffReviewScreen onBack={onBack} />;
    case 'StaffWd':
      return <StaffWdScreen onBack={onBack} />;
    case 'StaffChat':
      return <StaffInboxScreen onBack={onBack} />;
    case 'StaffChatRoom':
      return <StaffRoomScreen onBack={onBack} />;
    case 'StaffAppeals':
      return <StaffAppealsScreen onBack={onBack} />;
    case 'StaffUsers':
      return <StaffUsersScreen onBack={onBack} />;
    case 'StaffAnn':
      return <StaffAnnScreen onBack={onBack} />;
    case 'StaffBlacklist':
      return <StaffBlacklistScreen onBack={onBack} />;
    case 'StaffAudit':
      return <StaffAuditScreen onBack={onBack} />;
    case 'StaffStats':
      return <StaffStatsScreen onBack={onBack} />;
    case 'Panel':
      return <PanelScreen onBack={onBack} />;
    default:
      return null;
  }
};

const MainShell: React.FC = () => {
  const vm = useApp();
  const topRoute = vm.stack[vm.stack.length - 1];
  const u = vm.home?.user as Record<string, any> | undefined;
  const userName = String(u?.name ?? 'Glitch Mail');
  const avatarUrl = u?.avatar_url ? String(u.avatar_url) : null;

  if (topRoute) {
    return <RouteView route={topRoute} onBack={() => vm.back()} />;
  }

  return (
    <div className="min-h-screen bg-[var(--gm-bg)] flex flex-col">
      <header className="sticky top-0 z-30 bg-[var(--gm-card)]/95 backdrop-blur-md border-b border-[var(--gm-line)] px-4 py-2.5">
        <div className="max-w-3xl mx-auto flex items-center justify-between gap-3">
          <div className="flex items-center gap-2.5 min-w-0">
            <div className="w-9 h-9 rounded-xl gm-grad flex items-center justify-center text-white shrink-0">
              <Mail className="w-5 h-5" />
            </div>
            <div className="min-w-0">
              <p className="font-extrabold text-sm text-[var(--gm-ink)] leading-tight">Glitch Mail</p>
              <p className="text-[11px] text-[var(--gm-mute)] truncate">Halo, {userName}</p>
            </div>
          </div>

          <div className="flex items-center gap-1.5">
            {vm.isStaff ? (
              <button
                type="button"
                onClick={() => vm.open('Staff')}
                aria-label="Panel Staf"
                className="relative w-10 h-10 rounded-xl flex items-center justify-center text-[var(--gm-brand)] hover:bg-black/5 dark:hover:bg-white/5 cursor-pointer"
              >
                <ShieldCheck className="w-5 h-5" />
                {vm.staffBadge > 0 && (
                  <span className="absolute top-1 right-1 min-w-[16px] h-4 px-1 rounded-full bg-[#DC2644] text-white text-[10px] font-bold flex items-center justify-center">
                    {vm.staffBadge}
                  </span>
                )}
              </button>
            ) : (
              <button
                type="button"
                onClick={() => vm.open('MemberChat')}
                aria-label="Live Chat"
                className="w-10 h-10 rounded-xl flex items-center justify-center text-[var(--gm-brand)] hover:bg-black/5 dark:hover:bg-white/5 cursor-pointer"
              >
                <MessageSquare className="w-5 h-5" />
              </button>
            )}

            <button
              type="button"
              onClick={() => vm.open('Notifs')}
              aria-label="Notifikasi"
              className="relative w-10 h-10 rounded-xl flex items-center justify-center text-[var(--gm-ink)] hover:bg-black/5 dark:hover:bg-white/5 cursor-pointer"
            >
              <Bell className="w-5 h-5" />
              {vm.unread > 0 && (
                <span className="absolute top-1 right-1 min-w-[16px] h-4 px-1 rounded-full bg-[#DC2644] text-white text-[10px] font-bold flex items-center justify-center">
                  {vm.unread}
                </span>
              )}
            </button>

            <button
              type="button"
              onClick={() => vm.selectTab(4)}
              aria-label="Profil"
              className="cursor-pointer rounded-xl"
            >
              <Avatar name={userName} url={avatarUrl} size={36} />
            </button>
          </div>
        </div>
      </header>

      <main className="flex-1 w-full max-w-3xl mx-auto p-4 pb-24">
        {vm.tab === 0 && <HomeScreen />}
        {vm.tab === 1 && <HistoryScreen />}
        {vm.tab === 2 && <StorScreen />}
        {vm.tab === 3 && <WalletScreen />}
        {vm.tab === 4 && <ProfileScreen />}
      </main>

      <nav className="fixed bottom-0 inset-x-0 z-30 bg-[var(--gm-card)]/95 backdrop-blur-md border-t border-[var(--gm-line)] px-2 py-1.5">
        <div className="max-w-3xl mx-auto grid grid-cols-5 items-center">
          {[
            { idx: 0, label: 'Beranda', icon: Home },
            { idx: 1, label: 'Riwayat', icon: History },
            { idx: 2, label: 'Stor', icon: Plus, fab: true },
            { idx: 3, label: 'Dompet', icon: Wallet },
            { idx: 4, label: 'Saya', icon: User },
          ].map((item) => {
            const Icon = item.icon;
            const active = vm.tab === item.idx;
            if (item.fab) {
              return (
                <button
                  key={item.idx}
                  type="button"
                  onClick={() => vm.selectTab(item.idx)}
                  className="flex flex-col items-center justify-center -mt-5 cursor-pointer"
                >
                  <span className="w-12 h-12 rounded-2xl gm-grad text-white shadow-lg flex items-center justify-center active:scale-95 transition-transform">
                    <Icon className="w-6 h-6" />
                  </span>
                  <span className="text-[10px] font-bold mt-1 text-[var(--gm-brand)]">{item.label}</span>
                </button>
              );
            }
            return (
              <button
                key={item.idx}
                type="button"
                onClick={() => vm.selectTab(item.idx)}
                className={`flex flex-col items-center justify-center py-1.5 rounded-xl cursor-pointer ${
                  active ? 'text-[var(--gm-brand)]' : 'text-[var(--gm-mute)]'
                }`}
              >
                <Icon className="w-5 h-5" />
                <span className="text-[10px] font-bold mt-0.5">{item.label}</span>
              </button>
            );
          })}
        </div>
      </nav>
    </div>
  );
};

const RootRouter: React.FC = () => {
  const vm = useApp();

  useEffect(() => {
    document.documentElement.classList.toggle('dark', vm.isDark);
  }, [vm.isDark]);

  return (
    <>
      {vm.screen.kind === 'loading' && <LoadingScreen />}
      {vm.screen.kind === 'offline' && <OfflineScreen message={vm.screen.message} onRetry={vm.start} />}
      {vm.screen.kind === 'maintenance' && <MaintenanceScreen state={vm.screen.state} onRetry={vm.start} />}
      {vm.screen.kind === 'update' && <UpdateScreen state={vm.screen.state} />}
      {vm.screen.kind === 'login' && <AuthScreen />}
      {vm.screen.kind === 'main' && <MainShell />}

      {vm.dialog && <ResultDialog info={vm.dialog} onDismiss={vm.dismissDialog} />}
      {vm.welcomeVisible && <WelcomeDialog />}

      {vm.bulkReport && (
        <ModalShell onClose={() => vm.setBulkReport(null)}>
          <div className="p-5 flex flex-col gap-3">
            <SectionTitle text="Ringkasan Stor Bulk" />
            <p className="text-sm text-[var(--gm-ink2)]">
              Diterima: <b>{Number(vm.bulkReport.ok_count ?? 0)}</b> · Dilewati:{' '}
              <b>{Number(vm.bulkReport.skip_count ?? 0)}</b>
            </p>
            <GButton onClick={() => vm.setBulkReport(null)}>Tutup</GButton>
          </div>
        </ModalShell>
      )}

      {vm.toastMessage && (
        <div className="fixed bottom-20 left-1/2 -translate-x-1/2 z-50 px-4 py-2 rounded-full bg-slate-900 text-white text-xs font-bold shadow-lg pointer-events-none">
          {vm.toastMessage}
        </div>
      )}
    </>
  );
};

export default function App() {
  return (
    <AppProvider>
      <RootRouter />
    </AppProvider>
  );
}
