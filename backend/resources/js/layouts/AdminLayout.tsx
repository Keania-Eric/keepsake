import { Form, Link, usePage } from '@inertiajs/react';
import { useEffect, useState, type ReactNode } from 'react';

import AdminIcon from '@/components/AdminIcon';
import type { SharedProps } from '@/types';

type IconName = Parameters<typeof AdminIcon>[0]['name'];

interface NavItem {
    label: string;
    href: string;
    icon: IconName;
    /** Planned for the MVP, not built yet. */
    soon?: boolean;
    adminOnly?: boolean;
}

const nav: NavItem[] = [
    { label: 'Dashboard', href: '/admin', icon: 'dashboard' },
    { label: 'Orders', href: '/admin/orders', icon: 'orders' },
    { label: 'Support', href: '/admin/support', icon: 'support', soon: true },
    { label: 'Customers', href: '/admin/customers', icon: 'customers', soon: true },
    { label: 'Prices', href: '/admin/prices', icon: 'prices', adminOnly: true },
    { label: 'Team', href: '/admin/staff', icon: 'team', adminOnly: true },
    { label: 'Settings', href: '/admin/settings', icon: 'settings', soon: true },
];

const collapsedKey = 'admin.sidebar.collapsed';

/**
 * The admin's frame: the app's linen paper and brown lettering, navigation
 * on the left. The hamburger folds the sidebar to icons on a computer and
 * opens it as a drawer on a phone.
 */
export default function AdminLayout({ title, children }: { title: string; children: ReactNode }) {
    const { props, flash, url } = usePage<SharedProps>();
    const staff = props.auth?.staff;
    const toast = (flash as Record<string, unknown> | undefined)?.toast;
    const [open, setOpen] = useState(false);
    const [collapsed, setCollapsed] = useState(false);
    const [wide, setWide] = useState(true);

    useEffect(() => {
        const query = window.matchMedia('(min-width: 1024px)');
        const update = () => {
            setWide(query.matches);
            if (query.matches) setOpen(false);
        };
        update();
        query.addEventListener('change', update);
        return () => query.removeEventListener('change', update);
    }, []);

    useEffect(() => {
        try {
            setCollapsed(localStorage.getItem(collapsedKey) === '1');
        } catch {
            // Private windows may refuse storage: start expanded.
        }
    }, []);

    useEffect(() => {
        if (!open) return;
        const close = (e: KeyboardEvent) => e.key === 'Escape' && setOpen(false);
        window.addEventListener('keydown', close);
        return () => window.removeEventListener('keydown', close);
    }, [open]);

    function toggle() {
        if (wide) {
            const next = !collapsed;
            setCollapsed(next);
            try {
                localStorage.setItem(collapsedKey, next ? '1' : '0');
            } catch {
                // Not remembered; fine.
            }
        } else {
            setOpen(!open);
        }
    }

    const path = url.split('?')[0];
    const active = (href: string) => (href === '/admin' ? path === '/admin' : path.startsWith(href));
    const narrow = collapsed && !open;

    return (
        <div className="paper min-h-screen font-sans">
            {open && (
                <button
                    type="button"
                    aria-label="Close menu"
                    onClick={() => setOpen(false)}
                    className="fixed inset-0 z-30 bg-ink/30 lg:hidden"
                />
            )}
            <aside
                className={`fixed inset-y-0 left-0 z-40 flex flex-col border-r border-line bg-sheet/95 backdrop-blur transition-[width,transform] duration-200 ${
                    open ? 'translate-x-0' : '-translate-x-full'
                } w-64 lg:translate-x-0 ${narrow ? 'lg:w-[72px]' : 'lg:w-60'}`}
                aria-label="Admin"
                // Off screen on a phone until opened: keep it out of reach.
                inert={!wide && !open}
            >
                <div className="flex h-16 items-center gap-2 px-5">
                    <Link href="/admin" className="flex items-baseline gap-2 overflow-hidden whitespace-nowrap">
                        <span className="font-serif text-2xl leading-none">{narrow ? 'K' : 'Keepsake'}</span>
                        {!narrow && <span className="eyebrow text-ink-muted">Admin</span>}
                    </Link>
                    <button
                        type="button"
                        onClick={() => setOpen(false)}
                        aria-label="Close menu"
                        className="ml-auto rounded-full p-1.5 text-ink-soft hover:bg-sunken lg:hidden"
                    >
                        <AdminIcon name="close" />
                    </button>
                </div>
                <nav className="flex flex-1 flex-col gap-1 px-3 py-2">
                    {nav
                        .filter((item) => !item.adminOnly || staff?.role === 'admin')
                        .map((item) =>
                            item.soon ? (
                                <span
                                    key={item.href}
                                    title={narrow ? `${item.label} (soon)` : undefined}
                                    className="flex h-10 items-center gap-3 rounded-full px-3 text-ink-faint"
                                >
                                    <AdminIcon name={item.icon} className="shrink-0" />
                                    {!narrow && (
                                        <>
                                            <span>{item.label}</span>
                                            <span className="ml-auto text-[11px] tracking-wide uppercase">Soon</span>
                                        </>
                                    )}
                                </span>
                            ) : (
                                <Link
                                    key={item.href}
                                    href={item.href}
                                    onClick={() => setOpen(false)}
                                    title={narrow ? item.label : undefined}
                                    aria-current={active(item.href) ? 'page' : undefined}
                                    className={`flex h-10 items-center gap-3 rounded-full px-3 ${
                                        active(item.href) ? 'bg-ink text-on-ink' : 'text-ink-soft hover:bg-sunken'
                                    }`}
                                >
                                    <AdminIcon name={item.icon} className="shrink-0" />
                                    {!narrow && <span>{item.label}</span>}
                                </Link>
                            ),
                        )}
                </nav>
                {staff && (
                    <div className="border-t border-line px-3 py-3">
                        {!narrow && (
                            <div className="truncate px-3 pb-2 text-[13px] text-ink-muted">
                                {staff.name || staff.email}
                            </div>
                        )}
                        <Form action="/admin/logout" method="post">
                            <button
                                type="submit"
                                title={narrow ? 'Sign out' : undefined}
                                className="flex h-10 w-full items-center gap-3 rounded-full px-3 text-ink-soft hover:bg-sunken"
                            >
                                <AdminIcon name="signOut" className="shrink-0" />
                                {!narrow && <span>Sign out</span>}
                            </button>
                        </Form>
                    </div>
                )}
            </aside>

            <div className={`transition-[padding] duration-200 ${narrow ? 'lg:pl-[72px]' : 'lg:pl-60'}`}>
                <header className="sticky top-0 z-20 flex h-16 items-center gap-3 border-b border-line bg-paper/80 px-4 backdrop-blur sm:px-6">
                    <button
                        type="button"
                        onClick={toggle}
                        aria-label="Menu"
                        aria-expanded={open || !collapsed}
                        className="rounded-full p-2 text-ink hover:bg-sunken"
                    >
                        <AdminIcon name="menu" />
                    </button>
                    <span className="text-[15px] font-medium">{title}</span>
                </header>
                <main className="mx-auto max-w-6xl px-4 py-8 sm:px-6">{children}</main>
            </div>

            {typeof toast === 'string' && (
                <div
                    role="status"
                    className="fixed inset-x-4 bottom-4 z-50 mx-auto max-w-md rounded-lg bg-ink px-4 py-3 text-sm text-on-ink shadow-lg"
                >
                    {toast}
                </div>
            )}
        </div>
    );
}
