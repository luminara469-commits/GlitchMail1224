import React, { createContext, useCallback, useContext, useEffect, useMemo, useRef, useState } from 'react';
import { api, parseState, resizeImageJpeg } from '../api';
import { APP_VERSION_CODE, REMOTE_BASE_URL, store, ThemeChoice } from '../store';
import {
  ApiResult,
  AuthMode,
  ChatStateData,
  DialogInfo,
  DlResult,
  NotifItem,
  PanelRef,
  RouteName,
  ScreenState,
} from '../types';

declare global {
  interface Window {
    google?: {
      accounts?: {
        id?: {
          initialize: (cfg: {
            client_id: string;
            callback: (resp: { credential?: string }) => void;
            use_fedcm_for_prompt?: boolean;
            use_fedcm_for_button?: boolean;
            itp_support?: boolean;
          }) => void;
          prompt: (momentListener?: (notification: {
            isNotDisplayed?: () => boolean;
            isSkippedMoment?: () => boolean;
          }) => void) => void;
          renderButton?: (el: HTMLElement, opts: Record<string, any>) => void;
        };
      };
    };
  }
}

function isFedCmAllowed(): boolean {
  try {
    const docAny = document as any;
    if (docAny.permissionsPolicy?.allowsFeature) {
      return Boolean(docAny.permissionsPolicy.allowsFeature('identity-credentials-get'));
    }
    if (docAny.featurePolicy?.allowsFeature) {
      return Boolean(docAny.featurePolicy.allowsFeature('identity-credentials-get'));
    }
    return window.self === window.top;
  } catch {
    return false;
  }
}

interface LoadMeta {
  ep: string;
  key: string;
  extra: string;
}

const emptyChat = (): ChatStateData => ({
  msgs: [],
  lastId: 0,
  raw: null,
  info: null,
  error: null,
});

function applyChatJson(prev: ChatStateData, j: Record<string, any>): ChatStateData {
  const info = (j.thread as Record<string, any> | null) ?? null;
  const status = String(info?.status ?? '');
  if (!info || status === 'closed') {
    return {
      msgs: [],
      lastId: 0,
      raw: j,
      info,
      error: null,
    };
  }
  const existingIds = new Set(prev.msgs.map((m) => Number(m.id)));
  const nextMsgs = [...prev.msgs];
  let maxId = prev.lastId;
  const incoming: Record<string, any>[] = Array.isArray(j.messages) ? j.messages : [];
  for (const m of incoming) {
    const id = Number(m.id);
    if (!existingIds.has(id)) {
      nextMsgs.push(m);
      existingIds.add(id);
    }
    if (id > maxId) maxId = id;
  }
  return {
    msgs: nextMsgs,
    lastId: maxId,
    raw: j,
    info,
    error: null,
  };
}

function getDeviceName(): string {
  const ua = navigator.userAgent || '';
  if (/Android/i.test(ua)) return 'Web Android';
  if (/iPhone|iPad|iPod/i.test(ua)) return 'Web iOS';
  if (/Mac/i.test(ua)) return 'Web macOS';
  if (/Windows/i.test(ua)) return 'Web Windows';
  if (/Linux/i.test(ua)) return 'Web Linux';
  return 'Web Browser';
}

interface AppContextValue {
  screen: ScreenState;
  loginBusy: boolean;
  loginError: string | null;
  need2fa: boolean;
  themeMode: ThemeChoice;
  isDark: boolean;
  setTheme: (m: ThemeChoice) => void;
  googleClientId: string | null;
  pendingGoogle: string | null;
  authMode: AuthMode;
  authEmail: string;
  authInfo: string | null;
  setAuthMode: (m: AuthMode) => void;
  tab: number;
  stack: RouteName[];
  data: Record<string, Record<string, any>>;
  home: Record<string, any> | undefined;
  unread: number;
  notifs: NotifItem[];
  busy: boolean;
  dialog: DialogInfo | null;
  bulkReport: Record<string, any> | null;
  setBulkReport: (v: Record<string, any> | null) => void;
  panelStack: PanelRef[];
  panelErr: Record<string, string>;
  panelStore: (r: PanelRef) => string;
  welcomeVisible: boolean;
  dismissWelcome: () => void;
  memberChat: ChatStateData;
  staffChat: ChatStateData;
  staffThreadId: number;
  staffRole: string;
  isStaff: boolean;
  staffBadge: number;
  toastMessage: string | null;
  showToast: (msg: string) => void;
  authToken: () => string | null;
  dismissDialog: () => void;
  showError: (title: string, msg: string) => void;
  start: () => void;
  login: (email: string, password: string, code: string) => Promise<void>;
  loginWithGoogle: () => void;
  renderGoogleButton: (el: HTMLElement, dark: boolean) => boolean;
  handleGoogleCredential: (idToken: string) => Promise<void>;
  googleSubmit2fa: (code: string) => Promise<void>;
  register: (name: string, email: string, password: string, ref: string) => Promise<void>;
  verifyRegister: (code: string) => Promise<void>;
  resendRegisterCode: () => Promise<void>;
  forgotSend: (email: string) => Promise<void>;
  forgotResend: () => Promise<void>;
  forgotReset: (code: string, password: string, password2: string) => Promise<void>;
  logout: () => Promise<void>;
  selectTab: (i: number) => void;
  open: (r: RouteName) => void;
  openChatRoom: (threadId: number) => void;
  back: () => boolean;
  refreshHome: () => Promise<void>;
  load: (key: string, extra?: string, ep?: string, storeKey?: string) => Promise<void>;
  sload: (key: string, extra?: string) => Promise<void>;
  openMenu: (key: string) => void;
  openPanel: (key: string, query?: string) => void;
  loadPanel: (r: PanelRef) => Promise<void>;
  panelNavigate: (query: string) => void;
  panelAct: (r: PanelRef, doName: string, body: Record<string, any>) => Promise<void>;
  panelDownload: (r: PanelRef, kind: string, params: Record<string, string>) => Promise<void>;
  panelDecrypt: (file: File, password: string) => Promise<void>;
  switchView: (view: string) => Promise<void>;
  loadNotifs: () => Promise<void>;
  markAllRead: () => Promise<void>;
  act: (
    action: string,
    body?: Record<string, any>,
    refresh?: string[],
    successTitle?: string,
    showDialog?: boolean,
    ep?: string,
    onOk?: (j: Record<string, any>) => void,
  ) => Promise<void>;
  sact: (
    action: string,
    body?: Record<string, any>,
    refresh?: string[],
    successTitle?: string,
    onOk?: (j: Record<string, any>) => void,
  ) => Promise<void>;
  upload: (
    ep: string,
    action: string,
    fields: Record<string, string>,
    fileField: string,
    file: File,
    refresh?: string[],
    successTitle?: string,
    showDialog?: boolean,
    onOk?: (j: Record<string, any>) => void,
  ) => Promise<void>;
  chatPoll: (staff: boolean, open?: boolean) => Promise<void>;
  chatSend: (staff: boolean, text: string) => Promise<void>;
  chatImage: (staff: boolean, file: File) => Promise<void>;
  chatEnd: () => Promise<void>;
  loadThreads: () => Promise<void>;
  staffClaim: (id: number, openAfter: boolean) => Promise<void>;
  staffRoomAction: (a: string) => Promise<void>;
}

const AppContext = createContext<AppContextValue | null>(null);

export const AppProvider: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  const [screen, setScreen] = useState<ScreenState>({ kind: 'loading' });
  const [loginBusy, setLoginBusy] = useState(false);
  const [loginError, setLoginError] = useState<string | null>(null);
  const [need2fa, setNeed2fa] = useState(false);
  const [themeMode, setThemeMode] = useState<ThemeChoice>(() => store.theme);
  const [systemDark, setSystemDark] = useState<boolean>(() =>
    typeof window !== 'undefined' && window.matchMedia
      ? window.matchMedia('(prefers-color-scheme: dark)').matches
      : false,
  );
  const [googleClientId, setGoogleClientId] = useState<string | null>(null);
  const [pendingGoogle, setPendingGoogle] = useState<string | null>(null);
  const pendingGoogleKindRef = useRef<'id_token' | 'ticket'>('ticket');

  const [authMode, setAuthModeState] = useState<AuthMode>('login');
  const [authEmail, setAuthEmail] = useState('');
  const [authInfo, setAuthInfo] = useState<string | null>(null);

  const [tab, setTab] = useState(0);
  const [stack, setStack] = useState<RouteName[]>([]);
  const [data, setData] = useState<Record<string, Record<string, any>>>({});
  const loadMetaRef = useRef<Record<string, LoadMeta>>({});

  const [unread, setUnread] = useState(0);
  const [notifs, setNotifs] = useState<NotifItem[]>([]);
  const [busy, setBusy] = useState(false);
  const busyRef = useRef(false);
  const [dialog, setDialog] = useState<DialogInfo | null>(null);
  const [bulkReport, setBulkReport] = useState<Record<string, any> | null>(null);

  const [panelStack, setPanelStack] = useState<PanelRef[]>([]);
  const [panelErr, setPanelErr] = useState<Record<string, string>>({});
  const [welcomeVisible, setWelcomeVisible] = useState(false);

  const [memberChat, setMemberChat] = useState<ChatStateData>(emptyChat);
  const memberChatRef = useRef<ChatStateData>(memberChat);
  memberChatRef.current = memberChat;

  const [staffChat, setStaffChat] = useState<ChatStateData>(emptyChat);
  const staffChatRef = useRef<ChatStateData>(staffChat);
  staffChatRef.current = staffChat;

  const [staffThreadId, setStaffThreadId] = useState(0);
  const staffThreadIdRef = useRef(0);
  staffThreadIdRef.current = staffThreadId;

  const [toastMessage, setToastMessage] = useState<string | null>(null);
  const toastTimerRef = useRef<number | null>(null);

  const screenRef = useRef<ScreenState>(screen);
  screenRef.current = screen;

  const showToast = useCallback((msg: string) => {
    setToastMessage(msg);
    if (toastTimerRef.current) window.clearTimeout(toastTimerRef.current);
    toastTimerRef.current = window.setTimeout(() => setToastMessage(null), 2600);
  }, []);

  useEffect(() => {
    if (!window.matchMedia) return;
    const mq = window.matchMedia('(prefers-color-scheme: dark)');
    const onChange = (e: MediaQueryListEvent) => setSystemDark(e.matches);
    mq.addEventListener('change', onChange);
    return () => mq.removeEventListener('change', onChange);
  }, []);

  const isDark = themeMode === 'dark' ? true : themeMode === 'light' ? false : systemDark;

  useEffect(() => {
    document.documentElement.classList.toggle('dark', isDark);
  }, [isDark]);

  const setTheme = useCallback((m: ThemeChoice) => {
    setThemeMode(m);
    store.theme = m;
  }, []);

  const panelStore = useCallback((r: PanelRef) => 'p_' + r.key + r.query, []);

  const home = data['home'];
  const staffRole = String(home?.user?.role ?? 'member');
  const isStaff = staffRole === 'owner' || staffRole === 'admin' || staffRole === 'reseller';
  const isStaffRef = useRef(isStaff);
  isStaffRef.current = isStaff;

  const staffBadge = useMemo(() => {
    const c = data['s_overview']?.counts;
    if (!c) return 0;
    return Number(c.review ?? 0) + Number(c.withdrawals ?? 0) + Number(c.appeals ?? 0) + Number(c.chat_waiting ?? 0);
  }, [data]);

  const localLogout = useCallback((message: string | null) => {
    store.token = null;
    setData({});
    loadMetaRef.current = {};
    setUnread(0);
    setNotifs([]);
    setStack([]);
    setPanelStack([]);
    setPanelErr({});
    setWelcomeVisible(false);
    setMemberChat(emptyChat());
    setStaffChat(emptyChat());
    setTab(0);
    setNeed2fa(false);
    setPendingGoogle(null);
    setDialog(null);
    setBulkReport(null);
    setLoginError(message);
    setScreen({ kind: 'login' });
  }, []);

  const gate = useCallback(
    (r: ApiResult): { kind: 'ok'; json: Record<string, any> } | null => {
      if (r.kind === 'ok') return r;
      if (r.kind === 'maintenance') {
        setScreen({ kind: 'maintenance', state: r.state });
        return null;
      }
      if (r.kind === 'update_required') {
        setScreen({ kind: 'update', state: r.state });
        return null;
      }
      if (r.kind === 'unauthorized') {
        localLogout('Sesi berakhir. Silakan masuk lagi.');
        return null;
      }
      if (r.kind === 'error' && r.code === 'blocked') {
        localLogout(r.message);
      }
      return null;
    },
    [localLogout],
  );

  const load = useCallback(
    async (key: string, extra = '', ep = 'app.php', storeKey = key) => {
      loadMetaRef.current[storeKey] = { ep, key, extra };
      const res = await api.call(`${ep}?a=${key}${extra}`);
      const ok = gate(res);
      if (!ok) return;
      setData((prev) => ({ ...prev, [storeKey]: ok.json }));
    },
    [gate],
  );

  const sload = useCallback(
    async (key: string, extra = '') => {
      await load(key, extra, 'staff.php', `s_${key}`);
    },
    [load],
  );

  const reload = useCallback(
    async (storeKey: string) => {
      const meta = loadMetaRef.current[storeKey];
      if (!meta) {
        await load(storeKey);
      } else {
        await load(meta.key, meta.extra, meta.ep, storeKey);
      }
    },
    [load],
  );

  const refreshHome = useCallback(async () => {
    const res = await api.call('app.php?a=home');
    const ok = gate(res);
    if (!ok) return;
    setData((prev) => ({ ...prev, home: ok.json }));
    setUnread(Number(ok.json.unread ?? 0));
    const role = String(ok.json.user?.role ?? 'member');
    const staffNow = role === 'owner' || role === 'admin' || role === 'reseller';
    if (staffNow) {
      setData((prev) => {
        if (!prev['s_overview']) {
          void sload('overview');
        }
        return prev;
      });
    }
    const w = ok.json.welcome;
    if (!store.welcomeDone && !staffNow && w?.on) {
      store.welcomeDone = true;
      setWelcomeVisible(true);
    } else if (!store.welcomeDone && staffNow) {
      store.welcomeDone = true;
    }
  }, [gate, sload]);

  const loadNotifs = useCallback(async () => {
    const res = await api.call('notifications.php');
    const ok = gate(res);
    if (!ok) return;
    const rawItems: Record<string, any>[] = Array.isArray(ok.json.items) ? ok.json.items : [];
    setNotifs(
      rawItems.map((o) => ({
        id: Number(o.id),
        title: String(o.title ?? ''),
        body: o.body ? String(o.body) : '',
        time: String(o.created_at ?? ''),
        read: Number(o.is_read ?? 0) === 1,
      })),
    );
    setUnread(Number(ok.json.unread ?? 0));
  }, [gate]);

  const enterApp = useCallback(() => {
    if (!store.token) {
      setScreen({ kind: 'login' });
    } else {
      setScreen({ kind: 'main' });
      void refreshHome();
      void loadNotifs();
    }
  }, [loadNotifs, refreshHome]);

  const checkStatus = useCallback(
    async (initial: boolean) => {
      const r = await api.call('app_status.php', null, false);
      if (r.kind === 'ok') {
        const s = parseState(r.json.state);
        const cid = typeof r.json.google_client_id === 'string' && r.json.google_client_id.trim()
          ? r.json.google_client_id.trim()
          : null;
        setGoogleClientId(cid);
        if (!s.serverOn) {
          setScreen({ kind: 'maintenance', state: s });
        } else if (s.minCode > APP_VERSION_CODE) {
          setScreen({ kind: 'update', state: s });
        } else {
          const cur = screenRef.current.kind;
          if (cur === 'maintenance' || cur === 'update' || cur === 'loading' || cur === 'offline') {
            enterApp();
          }
        }
      } else if (r.kind === 'maintenance') {
        setScreen({ kind: 'maintenance', state: r.state });
      } else if (r.kind === 'update_required') {
        setScreen({ kind: 'update', state: r.state });
      } else if (r.kind === 'error') {
        if (initial || screenRef.current.kind === 'loading') {
          setScreen({ kind: 'offline', message: r.message });
        }
      }
    },
    [enterApp],
  );

  const start = useCallback(() => {
    setScreen({ kind: 'loading' });
    void checkStatus(true);
  }, [checkStatus]);

  useEffect(() => {
    start();
  }, [start]);

  useEffect(() => {
    let tick = 0;
    let cancelled = false;
    let timerId: number;

    const loop = async () => {
      const delayMs = screenRef.current.kind === 'maintenance' ? 15_000 : 30_000;
      timerId = window.setTimeout(async () => {
        if (cancelled) return;
        tick++;
        await checkStatus(false);
        if (screenRef.current.kind === 'main') {
          await refreshHome();
          if (isStaffRef.current) await sload('overview');
          if (tick % 2 === 0) await loadNotifs();
        }
        if (!cancelled) loop();
      }, delayMs);
    };

    loop();
    return () => {
      cancelled = true;
      window.clearTimeout(timerId);
    };
  }, [checkStatus, loadNotifs, refreshHome, sload]);

  const finishLogin = useCallback(
    (json: Record<string, any>) => {
      store.token = String(json.token);
      setNeed2fa(false);
      setPendingGoogle(null);
      setAuthModeState('login');
      enterApp();
    },
    [enterApp],
  );

  const login = useCallback(
    async (email: string, password: string, code: string) => {
      if (loginBusy) return;
      setLoginBusy(true);
      setLoginError(null);
      setPendingGoogle(null);
      const body: Record<string, any> = {
        email: email.trim(),
        password,
        device_name: getDeviceName(),
      };
      if (code.trim()) body.code = code.trim();
      const r = await api.call('login.php', body, false);
      if (r.kind === 'ok') {
        finishLogin(r.json);
      } else if (r.kind === 'maintenance') {
        setScreen({ kind: 'maintenance', state: r.state });
      } else if (r.kind === 'update_required') {
        setScreen({ kind: 'update', state: r.state });
      } else if (r.kind === 'error') {
        if (r.code === 'need_2fa') setNeed2fa(true);
        setLoginError(r.message);
      } else {
        setLoginError('Gagal masuk.');
      }
      setLoginBusy(false);
    },
    [finishLogin, loginBusy],
  );

  const googleExchange = useCallback(
    async (value: string, kind: 'id_token' | 'ticket', code: string) => {
      const body: Record<string, any> = {
        [kind]: value,
        device_name: getDeviceName(),
      };
      if (code.trim()) body.code = code.trim();
      const r = await api.call('google_login.php', body, false);
      if (r.kind === 'ok') {
        finishLogin(r.json);
      } else if (r.kind === 'maintenance') {
        setScreen({ kind: 'maintenance', state: r.state });
      } else if (r.kind === 'update_required') {
        setScreen({ kind: 'update', state: r.state });
      } else if (r.kind === 'error') {
        if (r.code === 'need_2fa') {
          setNeed2fa(true);
          setPendingGoogle(value);
          pendingGoogleKindRef.current = kind;
        }
        setLoginError(r.message);
      } else {
        setLoginError('Gagal masuk.');
      }
    },
    [finishLogin],
  );

  const handleGoogleCredential = useCallback(
    async (idToken: string) => {
      if (loginBusy) return;
      setLoginBusy(true);
      setLoginError(null);
      await googleExchange(idToken, 'id_token', '');
      setLoginBusy(false);
    },
    [googleExchange, loginBusy],
  );

  const renderGoogleButton = useCallback(
    (el: HTMLElement, dark: boolean): boolean => {
      if (!googleClientId) return false;
      const gsi = window.google?.accounts?.id;
      if (!gsi?.renderButton) return false;
      const fedcmOk = isFedCmAllowed();
      gsi.initialize({
        client_id: googleClientId,
        use_fedcm_for_prompt: fedcmOk,
        use_fedcm_for_button: false,
        itp_support: true,
        callback: (resp) => {
          if (resp.credential) {
            void handleGoogleCredential(resp.credential);
          } else {
            setLoginError('Login Google dibatalkan atau gagal.');
          }
        },
      });
      el.innerHTML = '';
      gsi.renderButton(el, {
        type: 'standard',
        theme: dark ? 'filled_black' : 'outline',
        size: 'large',
        text: 'signin_with',
        shape: 'pill',
        width: Math.max(240, Math.min(360, el.clientWidth || 320)),
        use_fedcm_for_button: false,
      });
      return true;
    },
    [googleClientId, handleGoogleCredential],
  );

  const loginWithGoogle = useCallback(() => {
    if (loginBusy) return;
    if (!googleClientId) {
      setLoginError('Login Google belum diaktifkan di website.');
      return;
    }
    const gsi = window.google?.accounts?.id;
    if (!gsi) {
      setLoginError('Layanan Google Sign-In sedang dimuat. Silakan coba lagi sebentar.');
      return;
    }
    setLoginError(null);
    if (!isFedCmAllowed()) {
      setLoginError('Gunakan tombol Google resmi di atas atau buka halaman ini langsung di tab browser untuk login Google.');
      return;
    }
    gsi.initialize({
      client_id: googleClientId,
      use_fedcm_for_prompt: true,
      itp_support: true,
      callback: (resp) => {
        if (resp.credential) {
          void handleGoogleCredential(resp.credential);
        } else {
          setLoginError('Login Google tidak mengembalikan token.');
        }
      },
    });
    gsi.prompt((notification) => {
      if (notification?.isNotDisplayed?.() || notification?.isSkippedMoment?.()) {
        setLoginError('Prompt Google tidak dapat ditampilkan di browser ini.');
      }
    });
  }, [googleClientId, handleGoogleCredential, loginBusy]);

  const googleSubmit2fa = useCallback(
    async (code: string) => {
      if (!pendingGoogle || loginBusy) return;
      setLoginBusy(true);
      setLoginError(null);
      await googleExchange(pendingGoogle, pendingGoogleKindRef.current, code);
      setLoginBusy(false);
    },
    [googleExchange, loginBusy, pendingGoogle],
  );

  const setAuthMode = useCallback((m: AuthMode) => {
    setAuthModeState(m);
    setLoginError(null);
    setAuthInfo(null);
    setNeed2fa(false);
    setPendingGoogle(null);
  }, []);

  const authFail = useCallback((r: ApiResult) => {
    if (r.kind === 'maintenance') setScreen({ kind: 'maintenance', state: r.state });
    else if (r.kind === 'update_required') setScreen({ kind: 'update', state: r.state });
    else if (r.kind === 'error') setLoginError(r.message);
    else setLoginError('Terjadi kesalahan. Coba lagi.');
  }, []);

  const register = useCallback(
    async (name: string, email: string, password: string, ref: string) => {
      if (loginBusy) return;
      setLoginBusy(true);
      setLoginError(null);
      setAuthInfo(null);
      const r = await api.call(
        'register.php',
        {
          name: name.trim(),
          email: email.trim(),
          password,
          ref: ref.trim(),
          device_name: getDeviceName(),
        },
        false,
      );
      if (r.kind === 'ok') {
        if (r.json.need_verify) {
          setAuthEmail(email.trim().toLowerCase());
          setAuthModeState('verify');
          setAuthInfo(String(r.json.message ?? ''));
        } else {
          finishLogin(r.json);
        }
      } else {
        authFail(r);
      }
      setLoginBusy(false);
    },
    [authFail, finishLogin, loginBusy],
  );

  const verifyRegister = useCallback(
    async (code: string) => {
      if (loginBusy) return;
      setLoginBusy(true);
      setLoginError(null);
      setAuthInfo(null);
      const r = await api.call(
        'register_verify.php',
        { email: authEmail, code: code.trim(), device_name: getDeviceName() },
        false,
      );
      if (r.kind === 'ok') finishLogin(r.json);
      else authFail(r);
      setLoginBusy(false);
    },
    [authEmail, authFail, finishLogin, loginBusy],
  );

  const resendRegisterCode = useCallback(async () => {
    if (loginBusy) return;
    setLoginBusy(true);
    setLoginError(null);
    setAuthInfo(null);
    const r = await api.call('register_verify.php', { email: authEmail, action: 'resend' }, false);
    if (r.kind === 'ok') setAuthInfo(String(r.json.message ?? ''));
    else authFail(r);
    setLoginBusy(false);
  }, [authEmail, authFail, loginBusy]);

  const forgotSend = useCallback(
    async (email: string) => {
      if (loginBusy) return;
      setLoginBusy(true);
      setLoginError(null);
      setAuthInfo(null);
      const r = await api.call('forgot.php', { email: email.trim(), action: 'send' }, false);
      if (r.kind === 'ok') {
        setAuthEmail(email.trim().toLowerCase());
        setAuthModeState('forgot_reset');
        setAuthInfo(String(r.json.message ?? ''));
      } else {
        authFail(r);
      }
      setLoginBusy(false);
    },
    [authFail, loginBusy],
  );

  const forgotResend = useCallback(async () => {
    if (loginBusy) return;
    setLoginBusy(true);
    setLoginError(null);
    setAuthInfo(null);
    const r = await api.call('forgot.php', { email: authEmail, action: 'send' }, false);
    if (r.kind === 'ok') setAuthInfo('Jika email terdaftar, kode baru sudah dikirim.');
    else authFail(r);
    setLoginBusy(false);
  }, [authEmail, authFail, loginBusy]);

  const forgotReset = useCallback(
    async (code: string, password: string, password2: string) => {
      if (password.length < 8) {
        setLoginError('Password baru minimal 8 karakter.');
        return;
      }
      if (password !== password2) {
        setLoginError('Konfirmasi password tidak sama.');
        return;
      }
      if (loginBusy) return;
      setLoginBusy(true);
      setLoginError(null);
      setAuthInfo(null);
      const r = await api.call(
        'forgot.php',
        { email: authEmail, action: 'reset', code: code.trim(), password },
        false,
      );
      if (r.kind === 'ok') {
        setAuthModeState('login');
        setAuthInfo('Password berhasil diubah. Silakan masuk.');
      } else {
        authFail(r);
      }
      setLoginBusy(false);
    },
    [authEmail, authFail, loginBusy],
  );

  const logout = useCallback(async () => {
    await api.call('logout.php', {});
    localLogout(null);
  }, [localLogout]);

  const loadThreads = useCallback(async () => {
    await load('threads', '', 'chat.php', 's_threads');
  }, [load]);

  const loadPanel = useCallback(
    async (r: PanelRef) => {
      const st = panelStore(r);
      setPanelErr((prev) => {
        const copy = { ...prev };
        delete copy[st];
        return copy;
      });
      loadMetaRef.current[st] = { ep: 'panel.php', key: r.key, extra: r.query };
      const res = await api.call(`panel.php?a=${r.key}${r.query}`);
      if (res.kind === 'ok') {
        setData((prev) => ({ ...prev, [st]: res.json }));
      } else if (res.kind === 'error') {
        setPanelErr((prev) => ({ ...prev, [st]: res.message }));
      } else {
        gate(res);
      }
    },
    [gate, panelStore],
  );

  const openPanel = useCallback(
    (key: string, query = '') => {
      const r: PanelRef = { key, query };
      setPanelStack((prev) => [...prev, r]);
      setStack((prev) => [...prev, 'Panel']);
      void loadPanel(r);
    },
    [loadPanel],
  );

  const panelNavigate = useCallback(
    (query: string) => {
      setPanelStack((prev) => {
        if (prev.length === 0) return prev;
        const cur = prev[prev.length - 1];
        const nextRef: PanelRef = {
          key: cur.key,
          query: query.trim() ? `&${query}` : '',
        };
        const updated = [...prev.slice(0, -1), nextRef];
        void loadPanel(nextRef);
        return updated;
      });
    },
    [loadPanel],
  );

  const selectTab = useCallback(
    (i: number) => {
      setStack([]);
      setPanelStack([]);
      setTab(i);
      if (i === 0 || i === 4) {
        void refreshHome();
        if (isStaffRef.current) void sload('overview');
      } else if (i === 1) {
        void load('history');
      } else if (i === 2) {
        void load('stor_info');
      } else if (i === 3) {
        void load('wallet');
      }
    },
    [load, refreshHome, sload],
  );

  const open = useCallback(
    (r: RouteName) => {
      setStack((prev) => [...prev, r]);
      switch (r) {
        case 'Notifs':
          void loadNotifs();
          break;
        case 'Harga':
          void load('harga');
          break;
        case 'Rules':
          void load('rules');
          break;
        case 'Leaderboard':
          void load('leaderboard');
          break;
        case 'Faq':
          void load('faq');
          break;
        case 'Misi':
          void load('misi');
          break;
        case 'Telegram':
          void load('telegram');
          break;
        case 'AutoWd':
          void load('autowd');
          break;
        case 'Verify':
          void load('verify_status');
          break;
        case 'Referral':
          void load('referral');
          break;
        case 'StorBulk':
          setBulkReport(null);
          void load('stor_info');
          break;
        case 'MemberChat':
          setMemberChat(emptyChat());
          break;
        case 'Staff':
          void sload('overview');
          break;
        case 'StaffReview':
          void sload('review', '&status=pending');
          break;
        case 'StaffWd':
          void sload('wd');
          break;
        case 'StaffChat':
          void loadThreads();
          break;
        case 'StaffAppeals':
          void sload('appeals');
          break;
        case 'StaffUsers':
          void sload('users');
          break;
        case 'StaffAnn':
          void sload('ann');
          break;
        case 'StaffBlacklist':
          void sload('blacklist');
          break;
        case 'StaffAudit':
          void sload('audit');
          break;
        case 'StaffStats':
          void sload('stats');
          break;
        default:
          break;
      }
    },
    [load, loadNotifs, loadThreads, sload],
  );

  const openChatRoom = useCallback((threadId: number) => {
    setStaffThreadId(threadId);
    setStaffChat(emptyChat());
    setStack((prev) => [...prev, 'StaffChatRoom']);
  }, []);

  const back = useCallback(() => {
    let popped = false;
    setStack((prev) => {
      if (prev.length === 0) return prev;
      popped = true;
      const gone = prev[prev.length - 1];
      if (gone === 'Panel') {
        setPanelStack((ps) => (ps.length > 0 ? ps.slice(0, -1) : ps));
      }
      return prev.slice(0, -1);
    });
    return popped;
  }, []);

  const openMenu = useCallback(
    (key: string) => {
      switch (key) {
        case 'review':
          open('StaffReview');
          break;
        case 'withdrawals':
          open('StaffWd');
          break;
        case 'chat_admin':
          open('StaffChat');
          break;
        case 'banding':
          open('StaffAppeals');
          break;
        case 'users':
          open('StaffUsers');
          break;
        case 'pengumuman':
          open('StaffAnn');
          break;
        case 'stats':
          open('StaffStats');
          break;
        case 'kelola_blacklist':
          open('StaffBlacklist');
          break;
        case 'audit':
          open('StaffAudit');
          break;
        default:
          openPanel(key);
          break;
      }
    },
    [open, openPanel],
  );

  const handleActResult = useCallback(
    (
      r: ApiResult,
      refresh: string[],
      successTitle: string,
      showDialog: boolean,
      onOk?: (j: Record<string, any>) => void,
    ) => {
      if (r.kind === 'ok') {
        if (showDialog) {
          setDialog({ title: successTitle, message: String(r.json.message ?? ''), ok: true });
        }
        refresh.forEach((k) => void reload(k));
        void refreshHome();
        if (isStaffRef.current) void sload('overview');
        onOk?.(r.json);
      } else if (r.kind === 'error') {
        setDialog({ title: 'Tidak bisa diproses', message: r.message, ok: false });
      } else {
        gate(r);
      }
    },
    [gate, refreshHome, reload, sload],
  );

  const act = useCallback(
    async (
      action: string,
      body: Record<string, any> = {},
      refresh: string[] = [],
      successTitle = 'Berhasil',
      showDialog = true,
      ep = 'app.php',
      onOk?: (j: Record<string, any>) => void,
    ) => {
      if (busyRef.current) return;
      busyRef.current = true;
      setBusy(true);
      try {
        const res = await api.call(`${ep}?a=${action}`, body);
        handleActResult(res, refresh, successTitle, showDialog, onOk);
      } finally {
        busyRef.current = false;
        setBusy(false);
      }
    },
    [handleActResult],
  );

  const sact = useCallback(
    async (
      action: string,
      body: Record<string, any> = {},
      refresh: string[] = [],
      successTitle = 'Berhasil',
      onOk?: (j: Record<string, any>) => void,
    ) => {
      await act(
        action,
        body,
        refresh.map((k) => `s_${k}`),
        successTitle,
        true,
        'staff.php',
        onOk,
      );
    },
    [act],
  );

  const upload = useCallback(
    async (
      ep: string,
      action: string,
      fields: Record<string, string>,
      fileField: string,
      file: File,
      refresh: string[] = [],
      successTitle = 'Berhasil',
      showDialog = true,
      onOk?: (j: Record<string, any>) => void,
    ) => {
      if (busyRef.current) return;
      busyRef.current = true;
      setBusy(true);
      try {
        const maxDim = fileField === 'avatar' ? 640 : 1600;
        const blob = await resizeImageJpeg(file, maxDim);
        if (!blob) {
          setDialog({ title: 'Tidak bisa diproses', message: 'Foto tidak bisa dibaca.', ok: false });
          return;
        }
        const res = await api.multipart(`${ep}?a=${action}`, fields, fileField, 'foto.jpg', blob);
        handleActResult(res, refresh, successTitle, showDialog, onOk);
      } finally {
        busyRef.current = false;
        setBusy(false);
      }
    },
    [handleActResult],
  );

  const panelAct = useCallback(
    async (r: PanelRef, doName: string, body: Record<string, any>) => {
      await act(`${r.key}&do=${doName}`, body, [panelStore(r)], 'Berhasil', true, 'panel.php');
    },
    [act, panelStore],
  );

  const triggerDownload = useCallback(
    (r: DlResult, refresh: PanelRef | null) => {
      if (r.kind === 'file') {
        const url = URL.createObjectURL(r.blob);
        const a = document.createElement('a');
        a.href = url;
        a.download = r.name;
        document.body.appendChild(a);
        a.click();
        a.remove();
        window.setTimeout(() => URL.revokeObjectURL(url), 5000);
        showToast('File siap: ' + r.name);
        if (refresh) void reload(panelStore(refresh));
      } else {
        if (r.result.kind === 'error') {
          setDialog({ title: 'Unduhan gagal', message: r.result.message, ok: false });
        } else {
          gate(r.result);
        }
      }
    },
    [gate, panelStore, reload, showToast],
  );

  const panelDownload = useCallback(
    async (r: PanelRef, kind: string, params: Record<string, string>) => {
      if (busyRef.current) return;
      busyRef.current = true;
      setBusy(true);
      try {
        const q = Object.entries(params)
          .map(([k, v]) => `&${encodeURIComponent(k)}=${encodeURIComponent(v)}`)
          .join('');
        const res = await api.download(`panel_dl.php?k=${encodeURIComponent(kind)}${q}`);
        triggerDownload(res, r);
      } finally {
        busyRef.current = false;
        setBusy(false);
      }
    },
    [triggerDownload],
  );

  const panelDecrypt = useCallback(
    async (file: File, password: string) => {
      if (busyRef.current) return;
      busyRef.current = true;
      setBusy(true);
      try {
        const res = await api.download(
          'panel_dl.php?k=backup_decrypt',
          { field: 'gmb', name: file.name || 'backup.gmb', file },
          { pw: password },
        );
        triggerDownload(res, null);
      } finally {
        busyRef.current = false;
        setBusy(false);
      }
    },
    [triggerDownload],
  );

  const switchView = useCallback(
    async (view: string) => {
      await act('switch_view', { view }, [], 'Tampilan diganti', true, 'app.php', () => {
        setStack([]);
        setPanelStack([]);
        setData((prev) => {
          const copy = { ...prev };
          delete copy['s_overview'];
          return copy;
        });
        setTab(0);
        void refreshHome();
      });
    },
    [act, refreshHome],
  );

  const markAllRead = useCallback(async () => {
    const res = await api.call('notifications.php', { action: 'read_all' });
    gate(res);
    await loadNotifs();
  }, [gate, loadNotifs]);

  /* ---------- Live Chat ---------- */

  const chatPoll = useCallback(
    async (staff: boolean, open = false) => {
      const cur = staff ? staffChatRef.current : memberChatRef.current;
      const q = staff
        ? `chat.php?a=poll&as=staff&thread=${staffThreadIdRef.current}&after=${cur.lastId}`
        : `chat.php?a=poll&after=${cur.lastId}` + (open ? '&open=1' : '');
      const r = await api.call(q);
      const setter = staff ? setStaffChat : setMemberChat;
      if (r.kind === 'ok') {
        setter((prev) => applyChatJson(prev, r.json));
      } else if (r.kind === 'error') {
        setter((prev) => ({
          ...prev,
          error: r.code === 'off' ? 'Live chat sedang dimatikan.' : r.message,
        }));
      } else {
        gate(r);
      }
    },
    [gate],
  );

  const chatFields = (staff: boolean, a: string): Record<string, string> => {
    const f: Record<string, string> = { a };
    if (staff) {
      f['as'] = 'staff';
      f['thread'] = String(staffThreadIdRef.current);
    }
    return f;
  };

  const chatSend = useCallback(
    async (staff: boolean, text: string) => {
      const f = chatFields(staff, 'send');
      f['body'] = text;
      const r = await api.form('chat.php', f);
      if (r.kind === 'ok') {
        await chatPoll(staff, true);
      } else if (r.kind === 'error') {
        setDialog({ title: 'Tidak bisa diproses', message: r.message, ok: false });
      } else {
        gate(r);
      }
    },
    [chatPoll, gate],
  );

  const chatImage = useCallback(
    async (staff: boolean, file: File) => {
      const blob = await resizeImageJpeg(file, 1280);
      if (!blob) {
        setDialog({ title: 'Tidak bisa diproses', message: 'Foto tidak bisa dibaca.', ok: false });
        return;
      }
      const f = chatFields(staff, 'upload');
      f['kind'] = 'image';
      const r = await api.multipart('chat.php', f, 'file', 'foto.jpg', blob);
      if (r.kind === 'ok') {
        await chatPoll(staff, true);
      } else if (r.kind === 'error') {
        setDialog({ title: 'Tidak bisa diproses', message: r.message, ok: false });
      } else {
        gate(r);
      }
    },
    [chatPoll, gate],
  );

  const chatEnd = useCallback(async () => {
    const r = await api.form('chat.php', chatFields(false, 'end'));
    if (r.kind === 'ok') {
      await chatPoll(false, true);
    } else if (r.kind === 'error') {
      setDialog({ title: 'Tidak bisa diproses', message: r.message, ok: false });
    } else {
      gate(r);
    }
  }, [chatPoll, gate]);

  const staffClaim = useCallback(
    async (id: number, openAfter: boolean) => {
      const r = await api.form('chat.php', { a: 'claim', thread: String(id) });
      if (r.kind === 'ok') {
        await loadThreads();
        await sload('overview');
        if (openAfter) openChatRoom(id);
      } else if (r.kind === 'error') {
        setDialog({ title: 'Tidak bisa diproses', message: r.message, ok: false });
      } else {
        gate(r);
      }
    },
    [gate, loadThreads, openChatRoom, sload],
  );

  const staffRoomAction = useCallback(
    async (a: string) => {
      const r = await api.form('chat.php', chatFields(true, a));
      if (r.kind === 'ok') {
        back();
        await loadThreads();
        await sload('overview');
      } else if (r.kind === 'error') {
        setDialog({ title: 'Tidak bisa diproses', message: r.message, ok: false });
      } else {
        gate(r);
      }
    },
    [back, gate, loadThreads, sload],
  );

  const value: AppContextValue = {
    screen,
    loginBusy,
    loginError,
    need2fa,
    themeMode,
    isDark,
    setTheme,
    googleClientId,
    pendingGoogle,
    authMode,
    authEmail,
    authInfo,
    setAuthMode,
    tab,
    stack,
    data,
    home,
    unread,
    notifs,
    busy,
    dialog,
    bulkReport,
    setBulkReport,
    panelStack,
    panelErr,
    panelStore,
    welcomeVisible,
    dismissWelcome: () => setWelcomeVisible(false),
    memberChat,
    staffChat,
    staffThreadId,
    staffRole,
    isStaff,
    staffBadge,
    toastMessage,
    showToast,
    authToken: () => store.token,
    dismissDialog: () => setDialog(null),
    showError: (title, message) => setDialog({ title, message, ok: false }),
    start,
    login,
    loginWithGoogle,
    renderGoogleButton,
    handleGoogleCredential,
    googleSubmit2fa,
    register,
    verifyRegister,
    resendRegisterCode,
    forgotSend,
    forgotResend,
    forgotReset,
    logout,
    selectTab,
    open,
    openChatRoom,
    back,
    refreshHome,
    load,
    sload,
    openMenu,
    openPanel,
    loadPanel,
    panelNavigate,
    panelAct,
    panelDownload,
    panelDecrypt,
    switchView,
    loadNotifs,
    markAllRead,
    act,
    sact,
    upload,
    chatPoll,
    chatSend,
    chatImage,
    chatEnd,
    loadThreads,
    staffClaim,
    staffRoomAction,
  };

  return <AppContext.Provider value={value}>{children}</AppContext.Provider>;
};

export function useApp(): AppContextValue {
  const ctx = useContext(AppContext);
  if (!ctx) throw new Error('useApp must be used inside AppProvider');
  return ctx;
}
