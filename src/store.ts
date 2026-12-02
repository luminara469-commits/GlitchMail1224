export const APP_VERSION_CODE = 11;
export const APP_VERSION_NAME = '3.3.1';
export const REMOTE_BASE_URL = 'https://glitchmods.com/Setoremail/';

export type ThemeChoice = 'auto' | 'dark' | 'light';

const TOKEN_KEY = 'gm_token';
const WELCOME_KEY = 'gm_welcome_done';
const THEME_KEY = 'gm_theme';

export const store = {
  get token(): string | null {
    try {
      return localStorage.getItem(TOKEN_KEY);
    } catch {
      return null;
    }
  },
  set token(v: string | null) {
    try {
      if (v == null) {
        localStorage.removeItem(TOKEN_KEY);
      } else {
        localStorage.setItem(TOKEN_KEY, v);
        localStorage.setItem(WELCOME_KEY, 'false');
      }
    } catch {
      // ignore storage errors
    }
  },

  get welcomeDone(): boolean {
    try {
      return localStorage.getItem(WELCOME_KEY) === 'true';
    } catch {
      return false;
    }
  },
  set welcomeDone(v: boolean) {
    try {
      localStorage.setItem(WELCOME_KEY, v ? 'true' : 'false');
    } catch {
      // ignore
    }
  },

  get theme(): ThemeChoice {
    try {
      const t = localStorage.getItem(THEME_KEY);
      if (t === 'dark' || t === 'light' || t === 'auto') return t;
    } catch {
      // ignore
    }
    return 'auto';
  },
  set theme(v: ThemeChoice) {
    try {
      localStorage.setItem(THEME_KEY, v);
    } catch {
      // ignore
    }
  },
};
