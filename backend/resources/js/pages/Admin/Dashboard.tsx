import { Head, Link } from '@inertiajs/react';

import AdminLayout from '@/layouts/AdminLayout';
import { formatDate, formatEdition, formatLabels, formatNaira, stageLabels } from '@/lib/format';

interface Stats {
    customers: number;
    books: number;
    booksOrdered: number;
    orders: number;
    awaitingPayment: number;
    revenue: number;
    toFulfil: number;
    byStage: Record<string, number>;
}

interface Row {
    id: string;
    edition: number | null;
    title: string;
    format: string;
    pages: number;
    recipient: string;
    city: string;
    isGift: boolean;
    stage: string | null;
    paidAt: string | null;
    arrival: string | null;
}

interface Props {
    stats: Stats;
    toFulfil: Row[];
}

const count = new Intl.NumberFormat('en-NG');

/** The admin's home: the business at a glance, and what to make next. */
export default function Dashboard({ stats, toFulfil }: Props) {
    return (
        <AdminLayout title="Dashboard">
            <Head title="Dashboard · Keepsake Admin" />
            <p className="eyebrow text-ink-muted">At a glance</p>
            <h1 className="display mt-2">Dashboard</h1>

            <section className="mt-8 grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-5" aria-label="Figures">
                <Stat
                    label="Amount made"
                    value={formatNaira(stats.revenue)}
                    note="Paid orders, before Paystack fees"
                    className="sm:col-span-2 xl:col-span-1"
                />
                <Stat
                    label="Orders"
                    value={count.format(stats.orders)}
                    note={`${count.format(stats.awaitingPayment)} awaiting payment`}
                    href="/admin/orders"
                />
                <Stat
                    label="Pending fulfilment"
                    value={count.format(stats.toFulfil)}
                    note={['printing', 'binding', 'shipping']
                        .map((s) => `${stats.byStage[s] ?? 0} ${stageLabels[s].toLowerCase()}`)
                        .join(' · ')}
                    accent={stats.toFulfil > 0}
                />
                <Stat
                    label="Books"
                    value={count.format(stats.books)}
                    note={`${count.format(stats.booksOrdered)} ordered`}
                />
                <Stat label="Customers" value={count.format(stats.customers)} note="App accounts" />
            </section>

            <section className="mt-10" aria-labelledby="next-up">
                <div className="flex items-baseline justify-between gap-4">
                    <h2 id="next-up" className="title">
                        Next up at the bindery
                    </h2>
                    {stats.toFulfil > toFulfil.length && (
                        <Link href="/admin/orders" className="text-sm text-ink-soft underline-offset-4 hover:underline">
                            All {stats.toFulfil}
                        </Link>
                    )}
                </div>
                {toFulfil.length === 0 ? (
                    <p className="mt-4 rounded-lg border border-dashed border-line px-6 py-10 text-center text-ink-soft">
                        Nothing waiting. Every paid order has been delivered.
                    </p>
                ) : (
                    <ul className="mt-4 divide-y divide-line-soft rounded-lg border border-line bg-card/60">
                        {toFulfil.map((o) => (
                            <li
                                key={o.id}
                                className="flex flex-wrap items-center gap-x-6 gap-y-1 px-4 py-3 text-[13.5px]"
                            >
                                <span className="w-16 font-serif text-[17px] whitespace-nowrap">
                                    {formatEdition(o.edition)}
                                </span>
                                <span className="min-w-40 flex-1">
                                    <Link
                                        href={`/admin/orders/${o.id}`}
                                        className="font-medium underline-offset-4 hover:underline"
                                    >
                                        {o.title || 'Untitled'}
                                    </Link>
                                    <span className="text-ink-muted">
                                        {' '}
                                        · {formatLabels[o.format] ?? o.format}, {o.pages} pages
                                    </span>
                                </span>
                                <span className="text-ink-soft">
                                    {o.isGift ? 'Gift to ' : 'To '}
                                    {o.recipient}, {o.city}
                                </span>
                                <span className="rounded-full bg-accent-tint px-2.5 py-1 text-accent">
                                    {stageLabels[o.stage ?? ''] ?? o.stage}
                                </span>
                                <span className="whitespace-nowrap text-ink-muted">
                                    Paid {formatDate(o.paidAt)} · due {formatDate(o.arrival)}
                                </span>
                            </li>
                        ))}
                    </ul>
                )}
            </section>
        </AdminLayout>
    );
}

function Stat({
    label,
    value,
    note,
    href,
    accent = false,
    className = '',
}: {
    label: string;
    value: string;
    note: string;
    href?: string;
    accent?: boolean;
    className?: string;
}) {
    const body = (
        <>
            <div className="text-[13px] text-ink-soft">{label}</div>
            <div className={`mt-2 font-serif text-[34px] leading-none ${accent ? 'text-accent' : ''}`}>{value}</div>
            <div className="mt-2 text-[12.5px] text-ink-muted">{note}</div>
        </>
    );
    const box = `block rounded-lg border border-line bg-card/60 px-5 py-4 ${className}`;
    return href ? (
        <Link href={href} className={`${box} hover:bg-card`}>
            {body}
        </Link>
    ) : (
        <div className={box}>{body}</div>
    );
}
