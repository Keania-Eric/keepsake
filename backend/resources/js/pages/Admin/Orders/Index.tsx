import { Head, Link, router } from '@inertiajs/react';
import { useEffect, useRef, useState } from 'react';

import StagePill from '@/components/StagePill';
import AdminLayout from '@/layouts/AdminLayout';
import { formatDate, formatEdition, formatJob, formatLabels, formatNaira, stageLabels } from '@/lib/format';

interface Row {
    id: string;
    reference: string;
    edition: number | null;
    job: number | null;
    title: string;
    format: string;
    pages: number;
    customer: string;
    recipient: string;
    city: string;
    isGift: boolean;
    status: string;
    stage: string | null;
    total: number;
    placedAt: string;
    paidAt: string | null;
    arrival: string | null;
}

interface Page<T> {
    data: T[];
    current_page: number;
    last_page: number;
    total: number;
    from: number | null;
    to: number | null;
    prev_page_url: string | null;
    next_page_url: string | null;
}

interface Props {
    orders: Page<Row>;
    tab: string;
    tabs: string[];
    counts: Record<string, number>;
    q: string;
}

const tabLabels: Record<string, string> = {
    paid: 'All paid',
    ...stageLabels,
    awaiting_payment: 'Awaiting payment',
};

/** Orders, newest first: by stage, searchable. */
export default function OrdersIndex({ orders, tab, tabs, counts, q }: Props) {
    const [search, setSearch] = useState(q);
    const first = useRef(true);

    // Search as the staff member types, without a reload per key.
    useEffect(() => {
        if (first.current) {
            first.current = false;
            return;
        }
        const id = setTimeout(() => {
            router.get('/admin/orders', { tab, q: search || undefined }, { preserveState: true, replace: true });
        }, 300);
        return () => clearTimeout(id);
    }, [search]);

    return (
        <AdminLayout title="Orders">
            <Head title="Orders · Keepsake Admin" />
            <div className="flex flex-wrap items-end justify-between gap-4">
                <div>
                    <p className="eyebrow text-ink-muted">Bindery</p>
                    <h1 className="display mt-2">Orders</h1>
                </div>
                <input
                    type="search"
                    value={search}
                    onChange={(e) => setSearch(e.target.value)}
                    placeholder="Search reference, email, name or phone"
                    aria-label="Search orders"
                    className="h-11 w-full rounded-full border border-line bg-card/70 px-4 text-[14.5px] placeholder:text-ink-faint focus:border-ink focus:outline-none sm:w-80"
                />
            </div>

            <nav className="mt-6 flex gap-2 overflow-x-auto pb-1" aria-label="Order stages">
                {tabs.map((t) => (
                    <Link
                        key={t}
                        href="/admin/orders"
                        data={{ tab: t, q: search || undefined }}
                        preserveState
                        className={`flex shrink-0 items-center gap-2 rounded-full border px-3.5 py-1.5 text-[13.5px] ${
                            t === tab ? 'border-ink bg-ink text-on-ink' : 'border-line text-ink-soft hover:bg-sunken'
                        }`}
                    >
                        {tabLabels[t] ?? t}
                        <span className={t === tab ? 'text-on-ink/70' : 'text-ink-muted'}>{counts[t] ?? 0}</span>
                    </Link>
                ))}
            </nav>

            {orders.data.length === 0 ? (
                <div className="mt-10 rounded-lg border border-dashed border-line px-6 py-16 text-center text-ink-soft">
                    {q ? `No orders match “${q}”.` : 'No orders here yet.'}
                </div>
            ) : (
                <div className="mt-6 overflow-x-auto rounded-lg border border-line bg-card/60">
                    <table className="w-full min-w-[860px] text-left text-[13.5px]">
                        <thead className="border-b border-line text-ink-muted">
                            <tr>
                                <Th>Job</Th>
                                <Th>Book</Th>
                                <Th>Customer</Th>
                                <Th>Deliver to</Th>
                                <Th>Stage</Th>
                                <Th className="text-right">Total</Th>
                                <Th>Placed</Th>
                                <Th>Arrives</Th>
                            </tr>
                        </thead>
                        <tbody>
                            {orders.data.map((o) => (
                                <tr key={o.id} className="border-b border-line-soft last:border-0 hover:bg-card/70">
                                    <Td className="whitespace-nowrap">
                                        <span className="font-serif text-[17px]">{formatJob(o.job)}</span>
                                        {o.edition != null && (
                                            <span className="block text-[12px] text-ink-muted">
                                                Their {formatEdition(o.edition)}
                                            </span>
                                        )}
                                    </Td>
                                    <Td>
                                        <Link
                                            href={`/admin/orders/${o.id}`}
                                            className="font-medium underline-offset-4 hover:underline"
                                        >
                                            {o.title || 'Untitled'}
                                        </Link>
                                        <div className="text-ink-muted">
                                            {formatLabels[o.format] ?? o.format} · {o.pages} pages
                                        </div>
                                    </Td>
                                    <Td>
                                        <div>{o.customer}</div>
                                        <div className="font-mono text-[12px] whitespace-nowrap text-ink-muted">
                                            {o.reference}
                                        </div>
                                    </Td>
                                    <Td>
                                        <div>
                                            {o.recipient}
                                            {o.isGift && (
                                                <span className="ml-2 rounded-full bg-accent-tint px-2 py-0.5 text-[11.5px] text-accent">
                                                    Gift
                                                </span>
                                            )}
                                        </div>
                                        <div className="text-ink-muted">{o.city}</div>
                                    </Td>
                                    <Td>
                                        <StagePill status={o.status} stage={o.stage} />
                                    </Td>
                                    <Td className="text-right whitespace-nowrap tabular-nums">
                                        {formatNaira(o.total)}
                                    </Td>
                                    <Td className="whitespace-nowrap">{formatDate(o.paidAt ?? o.placedAt)}</Td>
                                    <Td className="whitespace-nowrap">{formatDate(o.arrival)}</Td>
                                </tr>
                            ))}
                        </tbody>
                    </table>
                </div>
            )}

            {orders.last_page > 1 && (
                <nav className="mt-6 flex items-center justify-between text-sm text-ink-soft" aria-label="Pages">
                    <span>
                        {orders.from}–{orders.to} of {orders.total}
                    </span>
                    <span className="flex gap-2">
                        <PageLink href={orders.prev_page_url}>Previous</PageLink>
                        <PageLink href={orders.next_page_url}>Next</PageLink>
                    </span>
                </nav>
            )}
        </AdminLayout>
    );
}

function PageLink({ href, children }: { href: string | null; children: React.ReactNode }) {
    return href ? (
        <Link
            href={href}
            preserveState
            className="rounded-full border border-line px-3 py-1.5 text-ink hover:bg-sunken"
        >
            {children}
        </Link>
    ) : (
        <span className="rounded-full border border-line-soft px-3 py-1.5 text-ink-faint">{children}</span>
    );
}

function Th({ children, className = '' }: { children: React.ReactNode; className?: string }) {
    return <th className={`px-4 py-3 font-normal ${className}`}>{children}</th>;
}

function Td({ children, className = '' }: { children: React.ReactNode; className?: string }) {
    return <td className={`px-4 py-3 align-top ${className}`}>{children}</td>;
}
