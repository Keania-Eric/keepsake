import { Head, Link } from '@inertiajs/react';

import Card, { Fact } from '@/components/orders/Card';
import StagePill from '@/components/StagePill';
import AdminLayout from '@/layouts/AdminLayout';
import { formatDate, formatEdition, formatNaira } from '@/lib/format';
import { reasonLabels, statusLabels } from '@/lib/support';

interface Order {
    id: string;
    edition: number | null;
    title: string;
    recipient: string;
    isGift: boolean;
    status: string;
    stage: string | null;
    total: number;
    placedAt: string;
    paidAt: string | null;
}

interface Report {
    id: string;
    reason: string;
    message: string;
    status: string;
    at: string;
}

interface Props {
    customer: { id: string; name: string; contact: string; contactType: string; joinedAt: string };
    stats: { paidOrders: number; spent: number; books: number };
    orders: Order[];
    reports: Report[];
}

/** One customer: how to reach them, what they've ordered, what they've reported. */
export default function CustomerShow({ customer, stats, orders, reports }: Props) {
    const phone = customer.contactType === 'phone';

    return (
        <AdminLayout title="Customers">
            <Head title={`${customer.name} · Customers · Keepsake Admin`} />
            <Link href="/admin/customers" className="text-[13.5px] text-ink-soft hover:underline">
                ← Customers
            </Link>
            <p className="eyebrow mt-3 text-ink-muted">Joined {formatDate(customer.joinedAt)}</p>
            <h1 className="display mt-2 break-words">{customer.name}</h1>

            <div className="mt-6 grid gap-5 lg:grid-cols-[minmax(0,1fr)_minmax(0,20rem)]">
                <div className="grid content-start gap-5">
                    <Card title="Orders">
                        {orders.length === 0 ? (
                            <p className="text-ink-soft">No orders yet.</p>
                        ) : (
                            <ul className="divide-y divide-line-soft">
                                {orders.map((o) => (
                                    <li key={o.id}>
                                        <Link
                                            href={`/admin/orders/${o.id}`}
                                            className="flex flex-wrap items-center justify-between gap-x-4 gap-y-1 py-2.5 hover:underline"
                                        >
                                            <span>
                                                {o.edition !== null && `${formatEdition(o.edition)} `}
                                                {o.title || 'Untitled'}
                                                <span className="text-ink-muted">
                                                    {' '}
                                                    · {o.isGift ? `Gift to ${o.recipient}` : 'For themselves'} ·{' '}
                                                    {formatDate(o.paidAt ?? o.placedAt)}
                                                </span>
                                            </span>
                                            <span className="flex items-center gap-3">
                                                <span className="tabular-nums">{formatNaira(o.total)}</span>
                                                <StagePill status={o.status} stage={o.stage} />
                                            </span>
                                        </Link>
                                    </li>
                                ))}
                            </ul>
                        )}
                    </Card>

                    <Card title="Problem reports">
                        {reports.length === 0 ? (
                            <p className="text-ink-soft">None.</p>
                        ) : (
                            <ul className="divide-y divide-line-soft">
                                {reports.map((r) => (
                                    <li key={r.id}>
                                        <Link href={`/admin/support/${r.id}`} className="block py-2.5 hover:underline">
                                            <span className="font-medium">{reasonLabels[r.reason] ?? r.reason}</span>
                                            <span className="text-ink-muted">
                                                {' '}
                                                · {statusLabels[r.status] ?? r.status} · {formatDate(r.at)}
                                            </span>
                                            <p className="line-clamp-1 text-ink-soft">{r.message}</p>
                                        </Link>
                                    </li>
                                ))}
                            </ul>
                        )}
                    </Card>
                </div>

                <div className="grid content-start gap-5">
                    <Card title="Contact">
                        <dl>
                            <Fact label={phone ? 'Phone' : 'Email'}>
                                <a
                                    href={phone ? `tel:${customer.contact}` : `mailto:${customer.contact}`}
                                    className="break-all underline-offset-4 hover:underline"
                                >
                                    {customer.contact}
                                </a>
                            </Fact>
                        </dl>
                    </Card>
                    <Card title="So far">
                        <dl>
                            <Fact label="Paid orders">{stats.paidOrders}</Fact>
                            <Fact label="Spent">{stats.spent > 0 ? formatNaira(stats.spent) : '—'}</Fact>
                            <Fact label="Books started">{stats.books}</Fact>
                        </dl>
                    </Card>
                </div>
            </div>
        </AdminLayout>
    );
}
