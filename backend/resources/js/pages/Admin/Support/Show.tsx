import { Form, Head, Link } from '@inertiajs/react';

import Card, { Fact } from '@/components/orders/Card';
import StagePill from '@/components/StagePill';
import AdminLayout from '@/layouts/AdminLayout';
import { formatEdition } from '@/lib/format';
import { reasonLabels, statusLabels } from '@/lib/support';

interface Props {
    report: { id: string; reason: string; message: string; status: string; at: string };
    customer: { id: string; name: string; contact: string; contactType: string };
    order: { id: string; edition: number | null; title: string; stage: string | null; status: string } | null;
    notes: { kind: string; body: string; by: string; at: string }[];
    statuses: string[];
}

const when = new Intl.DateTimeFormat('en-GB', { day: 'numeric', month: 'short', hour: '2-digit', minute: '2-digit' });

/** One report: what the customer wrote, how to reach them, and the team's notes. */
export default function SupportShow({ report, customer, order, notes, statuses }: Props) {
    const reach = customer.contactType === 'phone' ? `tel:${customer.contact}` : `mailto:${customer.contact}`;

    return (
        <AdminLayout title="Support">
            <Head title={`${reasonLabels[report.reason] ?? report.reason} · Support · Keepsake Admin`} />
            <Link href="/admin/support" className="text-[13px] text-ink-soft underline-offset-4 hover:underline">
                ← Support
            </Link>
            <p className="eyebrow mt-3 text-ink-muted">{when.format(new Date(report.at))}</p>
            <h1 className="display mt-1">{reasonLabels[report.reason] ?? report.reason}</h1>

            <div className="mt-6 grid gap-4 lg:grid-cols-[1fr_20rem]">
                <div className="space-y-4">
                    <section className="rounded-lg border border-line bg-card p-5">
                        <h2 className="eyebrow text-ink-muted">{customer.name} wrote</h2>
                        <p className="mt-3 whitespace-pre-line text-[15px]">{report.message}</p>
                    </section>

                    <Card title="Notes (the customer doesn't see these)">
                        {notes.length > 0 && (
                            <ol className="mb-4 space-y-3">
                                {notes.map((n, i) => (
                                    <li key={i} className={n.kind === 'status' ? 'text-ink-muted' : ''}>
                                        <p className="text-[12.5px] text-ink-muted">
                                            {n.by} · {when.format(new Date(n.at))}
                                        </p>
                                        <p className="whitespace-pre-line">
                                            {n.kind === 'status'
                                                ? `Marked ${statusLabels[n.body]?.toLowerCase()}`
                                                : n.body}
                                        </p>
                                    </li>
                                ))}
                            </ol>
                        )}
                        <Form
                            action={`/admin/support/${report.id}/notes`}
                            method="post"
                            resetOnSuccess
                            options={{ preserveScroll: true }}
                        >
                            {({ processing, errors }) => (
                                <>
                                    <label htmlFor="body" className="sr-only">
                                        Add a note
                                    </label>
                                    <textarea
                                        id="body"
                                        name="body"
                                        rows={3}
                                        required
                                        maxLength={2000}
                                        placeholder="What you did or promised: “Called her, rider goes back tomorrow.”"
                                        className="w-full rounded-md border border-line bg-card px-3 py-2"
                                    />
                                    {errors.body && <p className="mt-1 text-[13px] text-accent">{errors.body}</p>}
                                    <button
                                        type="submit"
                                        disabled={processing}
                                        className="mt-2 rounded-full border border-ink px-4 py-2 text-[14px] disabled:opacity-60"
                                    >
                                        Add note
                                    </button>
                                </>
                            )}
                        </Form>
                    </Card>
                </div>

                <div className="space-y-4">
                    <Card title="Status">
                        <Form action={`/admin/support/${report.id}`} method="patch" options={{ preserveScroll: true }}>
                            {({ processing }) => (
                                <div className="flex flex-wrap gap-2">
                                    {statuses.map((s) => (
                                        <button
                                            key={s}
                                            type="submit"
                                            name="status"
                                            value={s}
                                            disabled={processing || s === report.status}
                                            aria-pressed={s === report.status}
                                            className={`rounded-full border px-3.5 py-1.5 text-[13.5px] ${
                                                s === report.status
                                                    ? 'border-ink bg-ink text-on-ink'
                                                    : 'border-line text-ink-soft hover:bg-sunken'
                                            }`}
                                        >
                                            {statusLabels[s]}
                                        </button>
                                    ))}
                                </div>
                            )}
                        </Form>
                    </Card>

                    <Card title="Customer">
                        <dl>
                            <Fact label="Name">
                                <Link
                                    href={`/admin/customers/${customer.id}`}
                                    className="underline-offset-4 hover:underline"
                                >
                                    {customer.name}
                                </Link>
                            </Fact>
                            <Fact label={customer.contactType === 'phone' ? 'Phone' : 'Email'}>
                                <a href={reach} className="underline-offset-4 hover:underline">
                                    {customer.contact}
                                </a>
                            </Fact>
                        </dl>
                    </Card>

                    {order && (
                        <Card title="About the order">
                            <Link
                                href={`/admin/orders/${order.id}`}
                                className="flex items-center justify-between gap-3 hover:underline"
                            >
                                <span>
                                    {formatEdition(order.edition)} {order.title || 'Untitled'}
                                </span>
                                <StagePill status={order.status} stage={order.stage} />
                            </Link>
                        </Card>
                    )}
                </div>
            </div>
        </AdminLayout>
    );
}
