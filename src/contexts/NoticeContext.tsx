import React, { createContext, useCallback, useContext, useEffect, useRef, useState } from 'react';
import { AlertCircle, CheckCircle2, Info, X } from 'lucide-react';

type NoticeKind = 'success' | 'error' | 'info';

interface Notice {
  id: number;
  message: string;
  kind: NoticeKind;
}

interface NoticeContextValue {
  notify: (message: string, kind?: NoticeKind) => void;
}

const NoticeContext = createContext<NoticeContextValue | null>(null);

const noticeStyles: Record<NoticeKind, { icon: React.ReactNode; className: string }> = {
  success: {
    icon: <CheckCircle2 className="size-5 shrink-0" aria-hidden="true" />,
    className: 'border-emerald-200 bg-emerald-50 text-emerald-900',
  },
  error: {
    icon: <AlertCircle className="size-5 shrink-0" aria-hidden="true" />,
    className: 'border-red-200 bg-red-50 text-red-900',
  },
  info: {
    icon: <Info className="size-5 shrink-0" aria-hidden="true" />,
    className: 'border-indigo-200 bg-white text-gray-900',
  },
};

export function NoticeProvider({ children }: { children: React.ReactNode }) {
  const [notices, setNotices] = useState<Notice[]>([]);
  const nextId = useRef(0);
  const timers = useRef(new Map<number, ReturnType<typeof setTimeout>>());

  const dismiss = useCallback((id: number) => {
    const timer = timers.current.get(id);
    if (timer) clearTimeout(timer);
    timers.current.delete(id);
    setNotices((current) => current.filter((notice) => notice.id !== id));
  }, []);

  const notify = useCallback((message: string, kind: NoticeKind = 'info') => {
    const id = ++nextId.current;
    setNotices((current) => [...current.slice(-3), { id, message, kind }]);
    timers.current.set(id, setTimeout(() => dismiss(id), kind === 'error' ? 7000 : 4500));
  }, [dismiss]);

  useEffect(() => () => {
    timers.current.forEach(clearTimeout);
    timers.current.clear();
  }, []);

  return (
    <NoticeContext.Provider value={{ notify }}>
      {children}
      <div className="pointer-events-none fixed right-4 top-4 z-[100] flex w-[min(24rem,calc(100vw-2rem))] flex-col gap-2 sm:right-6 sm:top-6" aria-label="Notificaciones">
        {notices.map((notice) => {
          const style = noticeStyles[notice.kind];
          return (
            <div
              key={notice.id}
              role={notice.kind === 'error' ? 'alert' : 'status'}
              aria-live={notice.kind === 'error' ? 'assertive' : 'polite'}
              className={`pointer-events-auto flex items-start gap-3 rounded-lg border px-4 py-3 text-sm shadow-lg ${style.className}`}
            >
              {style.icon}
              <p className="min-w-0 flex-1 leading-5">{notice.message}</p>
              <button
                type="button"
                onClick={() => dismiss(notice.id)}
                aria-label="Cerrar notificación"
                className="-mr-1 -mt-1 inline-flex size-7 shrink-0 items-center justify-center rounded-md opacity-70 transition-opacity hover:opacity-100 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-indigo-500"
              >
                <X className="size-4" aria-hidden="true" />
              </button>
            </div>
          );
        })}
      </div>
    </NoticeContext.Provider>
  );
}

export function useNotice() {
  const context = useContext(NoticeContext);
  if (!context) throw new Error('useNotice debe usarse dentro de NoticeProvider');
  return context;
}
