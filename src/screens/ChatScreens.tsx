import React, { useEffect, useRef, useState } from 'react';
import { ArrowLeft, Image as ImageIcon, MoreVertical, Pause, Play, Send } from 'lucide-react';
import { fetchAuthAssetBlobUrl, siteUrl } from '../api';
import { Avatar, ConfirmModal, EmptyState, GCard, Notice, SectionTitle, SkeletonList, SubScaffold } from '../components/Ui';
import { useApp } from '../context/AppContext';
import { ChatStateData } from '../types';
import { AuthImage } from './HistoryWallet';

const AudioBubble: React.FC<{ url: string; dur: number; mine: boolean }> = ({ url, dur, mine }) => {
  const vm = useApp();
  const [playing, setPlaying] = useState(false);
  const audioRef = useRef<HTMLAudioElement | null>(null);
  const blobUrlRef = useRef<string | null>(null);

  useEffect(() => {
    return () => {
      audioRef.current?.pause();
      if (blobUrlRef.current) URL.revokeObjectURL(blobUrlRef.current);
    };
  }, []);

  const toggle = async () => {
    try {
      if (playing && audioRef.current) {
        audioRef.current.pause();
        setPlaying(false);
        return;
      }
      if (!audioRef.current) {
        const blobUrl = await fetchAuthAssetBlobUrl(url);
        blobUrlRef.current = blobUrl;
        const audio = new Audio(blobUrl);
        audio.onended = () => setPlaying(false);
        audioRef.current = audio;
      }
      await audioRef.current.play();
      setPlaying(true);
    } catch {
      vm.showToast('Pesan suara tidak bisa diputar.');
    }
  };

  return (
    <button
      type="button"
      onClick={() => void toggle()}
      className={`flex items-center gap-1.5 cursor-pointer ${mine ? 'text-white' : 'text-[var(--gm-brand)]'}`}
    >
      {playing ? <Pause className="w-4 h-4" /> : <Play className="w-4 h-4" />}
      <span className="text-[13px] font-semibold">Pesan suara · {dur}s</span>
    </button>
  );
};

const ChatBubble: React.FC<{ m: Record<string, any> }> = ({ m }) => {
  const who = String(m.who ?? '');
  if (who === 'sys') {
    return (
      <div className="w-full py-1.5 flex justify-center">
        <span className="px-3 py-1 rounded-full bg-[var(--gm-seg-bg)] text-[var(--gm-mute)] text-[11px] text-center">
          {String(m.body ?? '')}
        </span>
      </div>
    );
  }

  const mine = who === 'me';
  const kind = String(m.kind ?? 'text');
  const radiusCls = mine ? 'rounded-[18px] rounded-br-[4px]' : 'rounded-[18px] rounded-bl-[4px]';

  return (
    <div className={`w-full py-1 flex items-end gap-2 ${mine ? 'justify-end' : 'justify-start'}`}>
      {!mine && (
        <Avatar
          name={String(m.name ?? m.ini ?? 'S')}
          url={siteUrl(m.av)}
          size={30}
        />
      )}
      <div className={`max-w-[78%] sm:max-w-[320px] flex flex-col ${mine ? 'items-end' : 'items-start'}`}>
        <div
          className={`${radiusCls} ${
            mine ? 'gm-grad text-white' : 'bg-[var(--gm-card)] border border-[var(--gm-line)] text-[var(--gm-ink)]'
          } ${kind === 'image' ? 'p-1' : 'px-3 py-2.5'}`}
        >
          {kind === 'image' ? (
            siteUrl(m.url) && (
              <AuthImage
                url={siteUrl(m.url)!}
                alt="Lampiran chat"
                className="max-w-[230px] max-h-[280px] rounded-[14px] object-cover"
              />
            )
          ) : kind === 'audio' ? (
            siteUrl(m.url) && <AudioBubble url={siteUrl(m.url)!} dur={Number(m.dur ?? 0)} mine={mine} />
          ) : (
            <p className="text-sm whitespace-pre-wrap break-words">{String(m.body ?? '')}</p>
          )}
        </div>
        <span className="text-[10px] text-[var(--gm-mute)] mt-0.5 px-1">{String(m.t ?? '')}</span>
      </div>
    </div>
  );
};

const ChatFrame: React.FC<{
  title: string;
  sub: string;
  avatarName: string;
  avatarUrl: string | null;
  onBack: () => void;
  rightSlot?: React.ReactNode;
  notice: string | null;
  st: ChatStateData;
  inputEnabled: boolean;
  hint: string;
  onSend: (text: string) => void;
  onImage: (file: File) => void;
}> = ({ title, sub, avatarName, avatarUrl, onBack, rightSlot, notice, st, inputEnabled, hint, onSend, onImage }) => {
  const [text, setText] = useState('');
  const endRef = useRef<HTMLDivElement | null>(null);
  const fileRef = useRef<HTMLInputElement | null>(null);

  useEffect(() => {
    endRef.current?.scrollIntoView({ behavior: 'smooth' });
  }, [st.msgs.length]);

  const handleSend = () => {
    if (!inputEnabled || !text.trim()) return;
    onSend(text.trim());
    setText('');
  };

  return (
    <div className="h-screen flex flex-col bg-[var(--gm-bg)]">
      <header className="bg-[var(--gm-card)] border-b border-[var(--gm-line)] px-2 py-2 flex items-center gap-2 shrink-0">
        <button
          type="button"
          onClick={onBack}
          aria-label="Kembali"
          className="w-10 h-10 rounded-xl flex items-center justify-center text-[var(--gm-ink)] hover:bg-black/5 dark:hover:bg-white/5 cursor-pointer"
        >
          <ArrowLeft className="w-5 h-5" />
        </button>
        <Avatar name={avatarName} url={avatarUrl} size={40} />
        <div className="min-w-0 flex-1">
          <p className="font-extrabold text-[var(--gm-ink)] text-base truncate">{title}</p>
          <p className="text-xs text-[var(--gm-mute)] truncate">{sub}</p>
        </div>
        {rightSlot}
      </header>

      {notice && (
        <div className="p-3 max-w-3xl w-full mx-auto">
          <Notice text={notice} tone="amber" />
        </div>
      )}

      <div className="flex-1 overflow-y-auto px-3 py-3 max-w-3xl w-full mx-auto">
        {st.msgs.map((m) => (
          <ChatBubble key={String(m.id)} m={m} />
        ))}
        <div ref={endRef} />
      </div>

      <div className="bg-[var(--gm-card)] border-t border-[var(--gm-line)] px-2.5 py-2 shrink-0">
        <div className="max-w-3xl mx-auto flex items-center gap-2">
          <input
            ref={fileRef}
            type="file"
            accept="image/*"
            className="hidden"
            onChange={(e) => {
              const f = e.target.files?.[0];
              e.target.value = '';
              if (f) onImage(f);
            }}
          />
          <button
            type="button"
            disabled={!inputEnabled}
            onClick={() => fileRef.current?.click()}
            aria-label="Kirim foto"
            className={`w-10 h-10 rounded-xl flex items-center justify-center cursor-pointer disabled:cursor-not-allowed ${
              inputEnabled ? 'text-[var(--gm-brand)] hover:bg-blue-500/10' : 'text-[var(--gm-mute)]'
            }`}
          >
            <ImageIcon className="w-5 h-5" />
          </button>
          <input
            type="text"
            value={text}
            disabled={!inputEnabled}
            onChange={(e) => setText(e.target.value.slice(0, 1000))}
            onKeyDown={(e) => {
              if (e.key === 'Enter' && !e.shiftKey) {
                e.preventDefault();
                handleSend();
              }
            }}
            placeholder={hint}
            className="flex-1 rounded-[22px] border border-[var(--gm-line)] bg-[var(--gm-bg)] px-4 py-2.5 text-sm text-[var(--gm-ink)] placeholder:text-[var(--gm-mute)] focus:outline-none focus:border-[var(--gm-brand)]"
          />
          <button
            type="button"
            disabled={!inputEnabled || !text.trim()}
            onClick={handleSend}
            aria-label="Kirim"
            className={`w-[44px] h-[44px] rounded-full flex items-center justify-center text-white shrink-0 transition-transform active:scale-95 ${
              inputEnabled && text.trim()
                ? 'gm-grad cursor-pointer'
                : 'bg-[var(--gm-line)] cursor-not-allowed'
            }`}
          >
            <Send className="w-4 h-4" />
          </button>
        </div>
      </div>
    </div>
  );
};

/* ---------- Live Chat Member ---------- */

export const MemberChatScreen: React.FC<{ onBack: () => void }> = ({ onBack }) => {
  const vm = useApp();
  const st = vm.memberChat;
  const [menu, setMenu] = useState(false);
  const [confirmEnd, setConfirmEnd] = useState(false);

  useEffect(() => {
    void vm.chatPoll(false, true);
    const id = window.setInterval(() => {
      void vm.chatPoll(false, true);
    }, 2500);
    return () => window.clearInterval(id);
  }, []);

  const info = st.info;
  const status = String(info?.status ?? '');
  const raw = st.raw;
  const maint = Boolean(raw?.maint);
  const online = Number(raw?.online ?? 0);

  const sub = st.error
    ? 'Tidak tersedia'
    : status === 'waiting'
      ? `Antrean ke-${Number(info?.position ?? 0)} · estimasi ${Number(info?.est_min ?? 0)} menit`
      : status === 'active'
        ? info?.typing
          ? 'sedang mengetik…'
          : `Terhubung dengan ${String(info?.staff_name ?? '')}`
        : online > 0
          ? `${online} staf online`
          : 'Tim support';

  const greeting = String(raw?.greeting ?? '');
  const notice =
    st.error ??
    (maint
      ? 'Live chat sedang maintenance. Coba lagi nanti.'
      : !status || status === 'closed'
        ? greeting.trim() || 'Tulis pesan untuk memulai chat dengan tim kami.'
        : null);

  return (
    <>
      <ChatFrame
        title={status === 'active' ? String(info?.staff_name ?? 'Live Chat') : 'Live Chat Support'}
        sub={sub}
        avatarName={String(info?.staff_name ?? 'S')}
        avatarUrl={siteUrl(info?.staff_av)}
        onBack={onBack}
        rightSlot={
          status === 'active' || status === 'waiting' ? (
            <div className="relative">
              <button
                type="button"
                onClick={() => setMenu((v) => !v)}
                aria-label="Menu"
                className="w-10 h-10 rounded-xl flex items-center justify-center text-[var(--gm-ink)] hover:bg-black/5 dark:hover:bg-white/5 cursor-pointer"
              >
                <MoreVertical className="w-5 h-5" />
              </button>
              {menu && (
                <div className="absolute right-0 mt-1 w-40 rounded-2xl bg-[var(--gm-card)] border border-[var(--gm-line)] shadow-xl py-1 z-40">
                  <button
                    type="button"
                    onClick={() => {
                      setMenu(false);
                      setConfirmEnd(true);
                    }}
                    className="w-full text-left px-4 py-2.5 text-sm font-semibold text-[var(--gm-rose)] hover:bg-rose-500/10 cursor-pointer"
                  >
                    Akhiri chat
                  </button>
                </div>
              )}
            </div>
          ) : null
        }
        notice={notice}
        st={st}
        inputEnabled={!st.error && !maint}
        hint="Tulis pesan…"
        onSend={(t) => void vm.chatSend(false, t)}
        onImage={(f) => void vm.chatImage(false, f)}
      />

      {confirmEnd && (
        <ConfirmModal
          title="Akhiri chat?"
          message="Riwayat chat ini akan dihapus dan percakapan baru mulai dari nol."
          confirmLabel="Akhiri"
          danger
          onConfirm={() => void vm.chatEnd()}
          onDismiss={() => setConfirmEnd(false)}
        />
      )}
    </>
  );
};

/* ---------- Live Chat Staf ---------- */

const ThreadRow: React.FC<{
  t: Record<string, any>;
  action: string;
  btnColor: 'brand' | 'green' | 'amber';
  riseIndex: number;
  onClick: () => void;
}> = ({ t, action, btnColor, riseIndex, onClick }) => {
  const unread = Number(t.unread ?? 0);
  const staff = String(t.staff_name ?? '');
  const btnCls =
    btnColor === 'green'
      ? 'bg-[#059669]'
      : btnColor === 'amber'
        ? 'bg-[#E08A00]'
        : 'bg-[#2563EB]';
  return (
    <GCard riseIndex={riseIndex}>
      <div className="flex items-center gap-3">
        <Avatar name={String(t.name ?? '')} url={siteUrl(t.av)} size={44} />
        <div className="min-w-0 flex-1">
          <div className="flex items-center gap-1.5">
            <p className="font-bold text-[var(--gm-ink)] text-sm truncate">{String(t.name ?? '')}</p>
            {unread > 0 && (
              <span className="px-1.5 py-0.5 rounded-full bg-[var(--gm-rose)] text-white text-[10px] font-bold">
                {unread}
              </span>
            )}
          </div>
          <p className="text-xs text-[var(--gm-mute)] truncate">
            {String(t.preview ?? '').trim() || String(t.email ?? '')}
          </p>
          <p className="text-[11px] text-[var(--gm-mute)]">
            sejak {String(t.since ?? '')}
            {staff && t.status === 'active' ? ` · ${staff}` : ''}
          </p>
        </div>
        <button
          type="button"
          onClick={onClick}
          className={`px-3.5 py-2 rounded-xl text-white font-bold text-xs cursor-pointer shrink-0 ${btnCls}`}
        >
          {action}
        </button>
      </div>
    </GCard>
  );
};

export const StaffInboxScreen: React.FC<{ onBack: () => void }> = ({ onBack }) => {
  const vm = useApp();
  const d = vm.data['s_threads'];

  useEffect(() => {
    const id = window.setInterval(() => {
      void vm.loadThreads();
    }, 4000);
    return () => window.clearInterval(id);
  }, []);

  const waiting: Record<string, any>[] = Array.isArray(d?.waiting) ? d.waiting : [];
  const mine: Record<string, any>[] = Array.isArray(d?.mine) ? d.mine : [];
  const others: Record<string, any>[] = Array.isArray(d?.others) ? d.others : [];

  return (
    <SubScaffold title="Live Chat" onBack={onBack}>
      {!d ? (
        <SkeletonList count={3} height={80} />
      ) : (
        <>
          <Notice
            text={`${Number(d.online ?? 0)} staf online · maksimal ${Number(d.max ?? 0)} chat sekaligus per staf.`}
            tone="blue"
          />

          <SectionTitle text={`Menunggu antrean (${waiting.length})`} />
          {waiting.length === 0 ? (
            <GCard>
              <EmptyState icon={Send} text="Tidak ada antrean. Semua sudah ditangani." />
            </GCard>
          ) : (
            waiting.map((t, i) => (
              <ThreadRow
                key={t.id ?? i}
                t={t}
                action="Ambil"
                btnColor="brand"
                riseIndex={i}
                onClick={() => void vm.staffClaim(Number(t.id), true)}
              />
            ))
          )}

          <SectionTitle text={`Chat saya (${mine.length})`} />
          {mine.length === 0 ? (
            <GCard>
              <EmptyState icon={Send} text="Belum ada chat yang kamu tangani." />
            </GCard>
          ) : (
            mine.map((t, i) => (
              <ThreadRow
                key={t.id ?? i}
                t={t}
                action="Buka"
                btnColor="green"
                riseIndex={i}
                onClick={() => vm.openChatRoom(Number(t.id))}
              />
            ))
          )}

          {d.can_all && (
            <>
              <SectionTitle text={`Ditangani staf lain (${others.length})`} />
              {others.map((t, i) => (
                <ThreadRow
                  key={t.id ?? i}
                  t={t}
                  action="Ambil alih"
                  btnColor="amber"
                  riseIndex={i}
                  onClick={() => void vm.staffClaim(Number(t.id), true)}
                />
              ))}
            </>
          )}
        </>
      )}
    </SubScaffold>
  );
};

export const StaffRoomScreen: React.FC<{ onBack: () => void }> = ({ onBack }) => {
  const vm = useApp();
  const st = vm.staffChat;
  const [menu, setMenu] = useState(false);
  const [confirm, setConfirm] = useState<'release' | 'close' | null>(null);

  useEffect(() => {
    void vm.chatPoll(true, true);
    const id = window.setInterval(() => {
      void vm.chatPoll(true, true);
    }, 2500);
    return () => window.clearInterval(id);
  }, [vm.staffThreadId]);

  const info = st.info;
  const myId = Number(vm.home?.user?.id ?? -1);
  const status = String(info?.status ?? '');
  const mine = Boolean(info && status === 'active' && info.staff_id != null && Number(info.staff_id) === myId);

  const sub = !info
    ? 'Memuat…'
    : info.typing
      ? 'sedang mengetik…'
      : status === 'waiting'
        ? `Menunggu diambil · ${String(info.email ?? '')}`
        : String(info.email ?? '');

  const notice =
    st.error ??
    (info && !mine && status !== 'waiting'
      ? 'Chat ini ditangani staf lain.'
      : status === 'waiting'
        ? 'Ambil chat ini dulu untuk membalas.'
        : null);

  return (
    <>
      <ChatFrame
        title={String(info?.name ?? 'Chat')}
        sub={sub}
        avatarName={String(info?.name ?? '?')}
        avatarUrl={siteUrl(info?.av)}
        onBack={onBack}
        rightSlot={
          <div className="flex items-center gap-1">
            {status === 'waiting' && (
              <button
                type="button"
                onClick={() => void vm.staffClaim(vm.staffThreadId, false)}
                className="px-3 py-1.5 text-xs font-bold text-[var(--gm-brand)] cursor-pointer"
              >
                Ambil
              </button>
            )}
            <div className="relative">
              <button
                type="button"
                onClick={() => setMenu((v) => !v)}
                aria-label="Menu"
                className="w-10 h-10 rounded-xl flex items-center justify-center text-[var(--gm-ink)] hover:bg-black/5 dark:hover:bg-white/5 cursor-pointer"
              >
                <MoreVertical className="w-5 h-5" />
              </button>
              {menu && (
                <div className="absolute right-0 mt-1 w-48 rounded-2xl bg-[var(--gm-card)] border border-[var(--gm-line)] shadow-xl py-1 z-40">
                  <button
                    type="button"
                    onClick={() => {
                      setMenu(false);
                      setConfirm('release');
                    }}
                    className="w-full text-left px-4 py-2.5 text-sm font-semibold text-[var(--gm-ink)] hover:bg-black/5 dark:hover:bg-white/5 cursor-pointer"
                  >
                    Kembalikan ke antrean
                  </button>
                  <button
                    type="button"
                    onClick={() => {
                      setMenu(false);
                      setConfirm('close');
                    }}
                    className="w-full text-left px-4 py-2.5 text-sm font-semibold text-[var(--gm-rose)] hover:bg-rose-500/10 cursor-pointer"
                  >
                    Akhiri chat
                  </button>
                </div>
              )}
            </div>
          </div>
        }
        notice={notice}
        st={st}
        inputEnabled={!st.error && mine}
        hint={mine ? 'Balas pesan…' : 'Ambil chat dulu untuk membalas'}
        onSend={(t) => void vm.chatSend(true, t)}
        onImage={(f) => void vm.chatImage(true, f)}
      />

      {confirm && (
        <ConfirmModal
          title={confirm === 'close' ? 'Akhiri chat?' : 'Kembalikan ke antrean?'}
          message={
            confirm === 'close' ? 'Semua pesan chat ini dihapus.' : 'Staf lain bisa mengambil chat ini.'
          }
          confirmLabel="Ya"
          danger
          onConfirm={() => void vm.staffRoomAction(confirm)}
          onDismiss={() => setConfirm(null)}
        />
      )}
    </>
  );
};
