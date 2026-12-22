import React, { createContext, useCallback, useContext, useEffect, useMemo, useState } from 'react';
import type { AuthUser } from '../types/telemetry';
import { API_ENABLED, ApiError, apiRequest, getErrorMessage } from './apiClient';

interface DemoAccountRecord extends AuthUser {
  password: string;
}

/**
 * Akun contoh untuk mode demo (VITE_API_URL kosong). Bukan akun asli: hanya membuka data
 * contoh di browser. Saat API aktif, login selalu lewat POST /api/login di server Laravel.
 */
export const DEMO_ACCOUNTS: DemoAccountRecord[] = [
  {
    id: 1,
    name: 'Admin KKN Organik',
    email: 'admin@kkn.desa',
    password: 'admin123',
    role: 'admin'
  },
  {
    id: 2,
    name: 'Petugas Lapangan 01',
    email: 'petugas@kkn.desa',
    password: 'petugas123',
    role: 'petugas'
  }
];

const DEMO_SESSION_KEY = 'komposter_pintar_demo_auth';
const API_SESSION_KEY = 'komposter_pintar_api_auth';
const SESSION_KEY = API_ENABLED ? API_SESSION_KEY : DEMO_SESSION_KEY;

interface Session {
  user: AuthUser;
  /** Token Sanctum; null pada mode demo. */
  token: string | null;
}

function isStaff(user: { email?: unknown; role?: unknown } | null | undefined): user is AuthUser {
  return (
    typeof user?.email === 'string' && (user.role === 'admin' || user.role === 'petugas')
  );
}

function loadSavedSession(): Session | null {
  try {
    const raw = window.sessionStorage.getItem(SESSION_KEY);
    if (!raw) return null;
    const parsed = JSON.parse(raw) as Partial<Session> | null;
    if (!parsed || !isStaff(parsed.user)) return null;
    const token = typeof parsed.token === 'string' ? parsed.token : null;
    if (API_ENABLED && !token) return null;
    return { user: parsed.user, token };
  } catch {
    return null;
  }
}

function saveSession(session: Session | null): void {
  try {
    if (session) window.sessionStorage.setItem(SESSION_KEY, JSON.stringify(session));
    else window.sessionStorage.removeItem(SESSION_KEY);
  } catch {
    // Ignore storage quota / private mode restriction
  }
}

/** Hapus token di server. Gagal pun tidak menghalangi pengguna keluar. */
function revokeToken(token: string): void {
  apiRequest('/logout', { method: 'POST', token }).catch(() => undefined);
}

interface AuthResult {
  ok: boolean;
  error?: string;
}

interface AuthContextValue {
  user: AuthUser | null;
  token: string | null;
  isAuthenticated: boolean;
  /** Pesan untuk halaman login, mis. setelah sesi berakhir. */
  notice: string | null;
  login: (email: string, password: string) => Promise<AuthResult>;
  logout: () => void;
  /** Dipanggil saat server menolak token (401). */
  expireSession: () => void;
}

const AuthContext = createContext<AuthContextValue | null>(null);

function loginDemo(email: string, password: string): Session | null {
  const matched = DEMO_ACCOUNTS.find((acc) => acc.email === email && acc.password === password);
  if (!matched) return null;
  const { id, name, role } = matched;
  return { user: { id, name, email: matched.email, role }, token: null };
}

export const AuthProvider: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  const [session, setSession] = useState<Session | null>(() => loadSavedSession());
  const [notice, setNotice] = useState<string | null>(null);

  const applySession = useCallback((next: Session | null, nextNotice: string | null = null) => {
    setSession(next);
    setNotice(nextNotice);
    saveSession(next);
  }, []);

  const expireSession = useCallback(() => {
    applySession(null, 'Sesi Anda sudah berakhir. Silakan masuk kembali.');
  }, [applySession]);

  const token = session?.token ?? null;

  // Token tersimpan bisa sudah dicabut atau rolenya berubah: cocokkan dengan server.
  // Bila server tidak terjangkau, sesi dibiarkan; setiap penyimpanan tetap diperiksa server.
  useEffect(() => {
    if (!token) return;
    let active = true;
    apiRequest<{ user: AuthUser }>('/me', { token })
      .then(({ user }) => {
        if (!active) return;
        if (isStaff(user)) applySession({ user, token });
        else applySession(null, 'Akun ini tidak lagi memiliki akses input.');
      })
      .catch((err) => {
        if (active && err instanceof ApiError && err.status === 401) expireSession();
      });
    return () => {
      active = false;
    };
  }, [token, applySession, expireSession]);

  const login = useCallback(
    async (email: string, password: string): Promise<AuthResult> => {
      const cleanEmail = email.trim().toLowerCase();

      if (!API_ENABLED) {
        const demo = loginDemo(cleanEmail, password);
        if (!demo) {
          return {
            ok: false,
            error:
              'Email atau kata sandi tidak cocok. Gunakan akun Admin atau Petugas yang terdaftar.'
          };
        }
        applySession(demo);
        return { ok: true };
      }

      try {
        const result = await apiRequest<{ token: string; user: AuthUser }>('/login', {
          method: 'POST',
          body: { email: cleanEmail, password }
        });
        if (!isStaff(result.user)) {
          revokeToken(result.token);
          return {
            ok: false,
            error: 'Akun ini hanya bisa melihat data. Minta admin memberi akses petugas.'
          };
        }
        applySession({ user: result.user, token: result.token });
        return { ok: true };
      } catch (err) {
        return { ok: false, error: getErrorMessage(err) };
      }
    },
    [applySession]
  );

  const logout = useCallback(() => {
    if (token) revokeToken(token);
    applySession(null);
  }, [token, applySession]);

  const value = useMemo<AuthContextValue>(
    () => ({
      user: session?.user ?? null,
      token,
      isAuthenticated: session !== null,
      notice,
      login,
      logout,
      expireSession
    }),
    [session, token, notice, login, logout, expireSession]
  );

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
};

export function useAuth(): AuthContextValue {
  const ctx = useContext(AuthContext);
  if (!ctx) throw new Error('useAuth must be used within AuthProvider');
  return ctx;
}
