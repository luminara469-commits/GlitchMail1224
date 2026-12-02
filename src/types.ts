export type AuthMode = 'login' | 'register' | 'verify' | 'forgot_email' | 'forgot_reset';

export type RouteName =
  | 'Notifs'
  | 'Harga'
  | 'Rules'
  | 'Leaderboard'
  | 'Faq'
  | 'Misi'
  | 'Telegram'
  | 'AutoWd'
  | 'Verify'
  | 'Referral'
  | 'StorBulk'
  | 'MemberChat'
  | 'Staff'
  | 'StaffReview'
  | 'StaffWd'
  | 'StaffChat'
  | 'StaffChatRoom'
  | 'StaffAppeals'
  | 'StaffUsers'
  | 'StaffAnn'
  | 'StaffBlacklist'
  | 'StaffAudit'
  | 'StaffStats'
  | 'Panel';

export interface PanelRef {
  key: string;
  query: string;
}

export interface ServerState {
  serverOn: boolean;
  title: string;
  message: string;
  untilTs: number | null;
  nowTs: number;
  countdown: boolean;
  minCode: number;
  latestCode: number;
  updateUrl: string;
  updateMsg: string;
  fetchedAtMs: number;
}

export type ScreenState =
  | { kind: 'loading' }
  | { kind: 'offline'; message: string }
  | { kind: 'maintenance'; state: ServerState }
  | { kind: 'update'; state: ServerState }
  | { kind: 'login' }
  | { kind: 'main' };

export interface NotifItem {
  id: number;
  title: string;
  body: string;
  time: string;
  read: boolean;
}

export interface DialogInfo {
  title: string;
  message: string;
  ok: boolean;
}

export interface ChatStateData {
  msgs: Record<string, any>[];
  lastId: number;
  raw: Record<string, any> | null;
  info: Record<string, any> | null;
  error: string | null;
}

export type TileToneName =
  | 'blue'
  | 'sky'
  | 'amber'
  | 'violet'
  | 'rose'
  | 'indigo'
  | 'green'
  | 'teal'
  | 'slate';

export type ApiResult =
  | { kind: 'ok'; json: Record<string, any> }
  | { kind: 'maintenance'; state: ServerState }
  | { kind: 'update_required'; state: ServerState }
  | { kind: 'unauthorized' }
  | { kind: 'error'; code: string; message: string };

export type DlResult =
  | { kind: 'file'; blob: Blob; name: string; mime: string }
  | { kind: 'fail'; result: ApiResult };
