'use client';

import { useSearchParams, useRouter } from 'next/navigation';
import { useRef, useState, useEffect } from 'react';
import { ViewerToolbar } from '@/components/viewer-toolbar';

export function ViewerContent() {
  const searchParams = useSearchParams();
  const router = useRouter();
  const iframeRef = useRef<HTMLIFrameElement>(null);

  const url = searchParams.get('url') ?? '';
  const site = searchParams.get('site') ?? '';
  const color = searchParams.get('color') ?? '#71717a';

  const [loading, setLoading] = useState(true);

  useEffect(() => {
    if (!url) router.replace('/');
  }, [url, router]);

  // 알 수 없는 차단 사이트 fallback: 10초 내 onLoad 없으면 외부 브라우저로 이동
  useEffect(() => {
    if (!url) return;
    const t = setTimeout(() => {
      if (loading) {
        window.open(url, '_blank', 'noopener,noreferrer');
        router.replace('/');
      }
    }, 10000);
    return () => clearTimeout(t);
  }, [url, loading, router]);

  if (!url) return null;

  return (
    <div
      className="viewer-page"
      style={{
        position: 'fixed',
        inset: 0,
        display: 'flex',
        flexDirection: 'column',
        background: 'var(--surface)',
        zIndex: 50,
      }}
    >
      <ViewerToolbar
        siteName={site}
        siteColor={color}
        url={url}
        onBack={() => router.replace('/')}
      />

      <div style={{ position: 'relative', flex: 1, overflow: 'hidden' }}>
        <iframe
          ref={iframeRef}
          src={url}
          onLoad={() => setLoading(false)}
          style={{
            position: 'absolute',
            inset: 0,
            width: '100%',
            height: '100%',
            border: 'none',
          }}
          title={site}
        />

        {loading && (
          <div
            style={{
              position: 'absolute',
              inset: 0,
              background: 'var(--surface)',
              zIndex: 1,
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
            }}
          >
            <span style={{ color: 'var(--fg-3)', fontSize: 14 }}>불러오는 중...</span>
          </div>
        )}
      </div>
    </div>
  );
}
