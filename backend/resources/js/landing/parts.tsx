import { useEffect, useState } from 'react';

import { almostReady } from './content';

export interface Stores {
    ios: string;
    android: string;
}

/** Three spines on a shelf + the Instrument Serif wordmark. */
export function Logo({ dark = false }: { dark?: boolean }) {
    const ink = dark ? '#fff' : '#1C1C1C';
    return (
        <a href="#top" className="flex items-center gap-2" aria-label="Keepsake, back to top">
            <svg width="22" height="22" viewBox="0 0 22 22" aria-hidden="true">
                <rect x="2" y="6" width="5" height="14" rx="1" fill="#C4532F" />
                <rect x="8" y="3" width="5" height="17" rx="1" fill={ink} />
                <rect x="14" y="6" width="7" height="14" rx="1" fill="#D9CFBD" />
                <rect x="1" y="20" width="20" height="1.2" fill={ink} />
            </svg>
            <span className="serif text-[24px] leading-none min-[1100px]:text-[27px]" style={{ color: ink }}>
                Keepsake
            </span>
        </a>
    );
}

function AppleIcon() {
    return (
        <svg width="20" height="24" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true">
            <path d="M12.152 6.896c-.948 0-2.415-1.078-3.96-1.04-2.04.027-3.91 1.183-4.961 3.014-2.117 3.675-.546 9.103 1.519 12.09 1.013 1.454 2.208 3.09 3.792 3.039 1.52-.065 2.09-.987 3.935-.987 1.831 0 2.35.987 3.96.948 1.637-.026 2.676-1.48 3.676-2.948 1.156-1.688 1.636-3.325 1.662-3.415-.039-.013-3.182-1.221-3.22-4.857-.026-3.04 2.48-4.494 2.597-4.559-1.429-2.09-3.623-2.324-4.39-2.376-2-.156-3.675 1.09-4.61 1.09zM15.53 3.83c.843-1.012 1.4-2.427 1.245-3.83-1.207.052-2.662.805-3.532 1.818-.78.896-1.454 2.338-1.273 3.714 1.338.104 2.715-.688 3.559-1.701" />
        </svg>
    );
}

function PlayIcon() {
    return (
        <svg width="20" height="22" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true">
            <path d="M22.018 13.298l-3.919 2.218-3.515-3.493 3.543-3.521 3.891 2.202a1.49 1.49 0 0 1 0 2.594zM1.337.924a1.486 1.486 0 0 0-.112.568v21.017c0 .217.045.419.124.6l11.155-11.087L1.337.924zm12.207 10.065l3.258-3.238L3.45.195a1.466 1.466 0 0 0-.946-.179l11.04 10.973zm0 2.067l-11 10.933c.298.036.612-.016.906-.183l13.324-7.54-3.23-3.21z" />
        </svg>
    );
}

/** Both store badges, the visitor's platform first. Until the store links
 *  are set (STORE_IOS_URL, STORE_ANDROID_URL) a tap says the app is almost ready. */
export function StoreBadges({
    stores,
    light = false,
    className = '',
}: {
    stores: Stores;
    light?: boolean;
    className?: string;
}) {
    const [androidFirst, setAndroidFirst] = useState(false);
    const [notice, setNotice] = useState(false);
    useEffect(() => setAndroidFirst(/android/i.test(navigator.userAgent)), []);

    const badge = (os: 'ios' | 'android') => {
        const url = stores[os];
        const label = os === 'ios' ? 'Download on the App Store' : 'Get it on Google Play';
        return (
            <a
                key={os}
                href={url || '#get-app'}
                aria-label={label}
                className={`lp-badge${light ? ' light' : ''}`}
                onClick={(e) => {
                    if (!url) {
                        e.preventDefault();
                        setNotice(true);
                    }
                }}
            >
                {os === 'ios' ? <AppleIcon /> : <PlayIcon />}
                <span>
                    <small>{os === 'ios' ? 'Download on the' : 'Get it on'}</small>
                    <b>{os === 'ios' ? 'App Store' : 'Google Play'}</b>
                </span>
            </a>
        );
    };
    const order: ('ios' | 'android')[] = androidFirst ? ['android', 'ios'] : ['ios', 'android'];

    return (
        <div className={className}>
            <div className="flex flex-wrap gap-[10px]">{order.map(badge)}</div>
            <p
                role="status"
                className="lp-note mt-3 min-h-[18px]"
                style={light ? { color: 'rgb(255 255 255 / 0.62)' } : undefined}
            >
                {notice ? almostReady : ''}
            </p>
        </div>
    );
}

function DownloadButton({ onClick }: { onClick?: () => void }) {
    return (
        <a href="#get-app" className="lp-download" onClick={onClick}>
            <span className="label">Download</span>
            <i>
                <svg
                    width="14"
                    height="14"
                    viewBox="0 0 14 14"
                    fill="none"
                    stroke="currentColor"
                    strokeWidth="1.7"
                    aria-hidden="true"
                >
                    <path d="M7 2v9M3 7.5 7 11.5l4-4" strokeLinecap="round" strokeLinejoin="round" />
                </svg>
            </i>
        </a>
    );
}

/** Fixed and transparent. Phones add a round menu button that opens a Paper panel. */
export function Nav({ stores, dark }: { stores: Stores; dark: boolean }) {
    const [open, setOpen] = useState(false);
    const close = () => setOpen(false);
    useEffect(() => {
        document.documentElement.style.overflow = open ? 'hidden' : '';
        return () => {
            document.documentElement.style.overflow = '';
        };
    }, [open]);

    return (
        <>
            <nav className={`lp-nav${dark && !open ? ' dark' : ''}`}>
                <div className="wrap flex w-full items-center justify-between">
                    <Logo dark={dark && !open} />
                    <div className="flex items-center gap-2">
                        <DownloadButton onClick={close} />
                        <button
                            type="button"
                            className="lp-menu-btn"
                            aria-expanded={open}
                            aria-label={open ? 'Close menu' : 'Open menu'}
                            onClick={() => setOpen(!open)}
                        >
                            <span />
                            <span />
                        </button>
                    </div>
                </div>
            </nav>
            {open && (
                <div className="lp-panel">
                    <a className="link" href="#how" onClick={close}>
                        How it works
                    </a>
                    <a className="link" href="#shelf" onClick={close}>
                        The shelf
                    </a>
                    <a className="link" href="#get-app" onClick={close}>
                        Get the app
                    </a>
                    <StoreBadges stores={stores} className="mt-8" />
                </div>
            )}
        </>
    );
}
