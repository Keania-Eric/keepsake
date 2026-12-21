import { Head, Link } from '@inertiajs/react';
import type { ReactNode } from 'react';

import AdminLayout from '@/layouts/AdminLayout';
import { formatEdition } from '@/lib/format';
import { reasonLabels, statusLabels } from '@/lib/support';

interface Row {
    id: string;
    reason: string;
    message: string;
    status: string;
    customer: string;
    edition: number | null;
    at: string;
}

interface Props {
    reports: {
        data: Row[];
        last_page: number;
        total: number;
        from: number | null;
        to: number | null;
        prev_page_url: string | null;
        next_page_url: string | null;
    };
    status: string;
    statuses: string[];
    counts: Record<string, number>;
}

const when = new Intl.DateTimeFormat('en-GB', { day: 'numeric', month: 'short', hour: '2-digit', minute: '2-digit' });

/** "Report a problem" from the app: open ones oldest first. */
export default function SupportIndex({ reports, status, statuses, counts }: Props) {
    return (
        <AdminLayout title="Support">
            <Head title="Support · Keepsake Admin" />
            <p className="eyebrow text-ink-muted">From the app's Help sheet</p>
            <h1 className="display mt-2">Support</h1>

            <nav className="mt-6 flex gap-2 overflow-x-auto pb-1" aria-label="Report status">
                {statuses.map((s) => (
                    <Link
                        key={s}
                        href="/admin/support"
                        data={{ status: s }}
                        className={`flex shrink-0 items-center gap-2 rounded-full border px-3.5 py-1.5 text-[13.5px] ${
                            s === status ? 'border-ink bg-ink text-on-ink' : 'border-line text-ink-soft hover:bg-sunken'
                        }`}
                    >
                        {statusLabels[s]}
                        <span className={s === status ? 'text-on-ink/70' : 'text-ink-muted'}>{counts[s] ?? 0}</span>
                    </Link>
                ))}
            </nav>

            {reports.data.length === 0 ? (
                <div className="mt-10 rounded-lg border border-dashed border-line px-6 py-16 text-center text-ink-soft">
                    {status === 'open' ? 'Nothing waiting. Every report has an answer.' : 'None here.'}
                </div>
            ) : (
                <ul className="mt-6 divide-y divide-line-soft rounded-lg border border-line bg-card/60">
                    {reports.data.map((r) => (
                        <li key={r.id}>
                            <Link href={`/admin/support/${r.id}`} className="block px-5 py-4 hover:bg-card/70">
                                <div className="flex flex-wrap items-baseline justify-between gap-x-4 gap-y-1">
                                    <span className="font-medium">
                                        {reasonLabels[r.reason] ?? r.reason}
                                        <span className="font-normal text-ink-soft">
                                            {' '}
                                            · {r.customer}
                                            {r.edition !== null && ` · ${formatEdition(r.edition)}`}
                                        </span>
                                    </span>
                                    <span className="text-[13px] text-ink-muted">{when.format(new Date(r.at))}</span>
                                </div>
                                <p className="mt-1 line-clamp-2 text-ink-soft">{r.message}</p>
                            </Link>
                        </li>
                    ))}
                </ul>
            )}

            {reports.last_page > 1 && (
                <nav className="mt-6 flex items-center justify-between text-sm text-ink-soft" aria-label="Pages">
                    <span>
                        {reports.from}–{reports.to} of {reports.total}
                    </span>
                    <span className="flex gap-2">
                        <PageLink href={reports.prev_page_url}>Previous</PageLink>
                        <PageLink href={reports.next_page_url}>Next</PageLink>
                    </span>
                </nav>
            )}
        </AdminLayout>
    );
}

function PageLink({ href, children }: { href: string | null; children: ReactNode }) {
    return href ? (
        <Link href={href} className="rounded-full border border-line px-3 py-1.5 text-ink hover:bg-sunken">
            {children}
        </Link>
    ) : (
        <span className="rounded-full border border-line-soft px-3 py-1.5 text-ink-faint">{children}</span>
    );
}
