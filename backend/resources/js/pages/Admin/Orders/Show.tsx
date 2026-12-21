import { Form, Head, Link } from '@inertiajs/react';
import { useState } from 'react';

import Card, { Fact } from '@/components/orders/Card';
import DeliveryCard, { type Delivery } from '@/components/orders/DeliveryCard';
import StageTrack, { type HistoryEvent } from '@/components/orders/StageTrack';
import StagePill from '@/components/StagePill';
import AdminLayout from '@/layouts/AdminLayout';
import { formatDate, formatEdition, formatJob, formatLabels, formatNaira, stageLabels } from '@/lib/format';

interface Props {
    order: {
        id: string;
        reference: string;
        edition: number | null;
        job: number | null;
        status: string;
        stage: string | null;
        total: number;
        method: string;
        email: string;
        placedAt: string;
        paidAt: string | null;
        arrival: string | null;
    };
    delivery: Delivery;
    book: { title: string; subtitle: string | null; format: string; pages: number; printScore: number };
    customer: { id: string; name: string; contact: string; contactType: string; paidOrders: number };
    history: HistoryEvent[];
    stages: string[];
}

const time = new Intl.DateTimeFormat('en-GB', { day: 'numeric', month: 'short', hour: '2-digit', minute: '2-digit' });

/** One order: what to make, where it goes, its payment and history. */
export default function Show({ order, delivery, book, customer, history, stages }: Props) {
    const paid = order.status === 'paid' && order.stage !== null;
    const title = book.title || 'Untitled';

    return (
        <AdminLayout title="Order">
            <Head title={`${formatJob(order.job)} ${title} · Keepsake Admin`} />
            <Link href="/admin/orders" className="text-[13px] text-ink-soft underline-offset-4 hover:underline">
                ← Orders
            </Link>
            <div className="mt-3 flex flex-wrap items-end justify-between gap-4">
                <div>
                    <p className="eyebrow text-ink-muted">
                        {order.job == null
                            ? formatEdition(order.edition)
                            : `${formatJob(order.job)} · Their ${formatEdition(order.edition)}`}
                    </p>
                    <h1 className="display mt-1">{title}</h1>
                </div>
                <StagePill status={order.status} stage={order.stage} />
            </div>
            {paid && (
                <div className="mt-4 flex flex-wrap gap-3">
                    <Link
                        href={`/admin/orders/${order.id}/job`}
                        className="rounded-full bg-ink px-5 py-2.5 text-[14px] text-on-ink"
                    >
                        Job sheet and packing slip
                    </Link>
                    <a
                        href={`/admin/orders/${order.id}/photos`}
                        className="rounded-full border border-ink px-5 py-2.5 text-[14px]"
                        download
                    >
                        Download photos
                    </a>
                </div>
            )}

            <div className="mt-6">
                {paid ? (
                    <StageTrack
                        orderId={order.id}
                        stages={stages}
                        stage={order.stage ?? stages[0]}
                        paidAt={order.paidAt}
                        history={history}
                    />
                ) : (
                    <p className="rounded-lg border border-dashed border-line px-5 py-4 text-ink-soft">
                        Waiting for payment. It moves to Printing once Paystack confirms it.
                    </p>
                )}
            </div>

            <div className="mt-6 grid gap-4 lg:grid-cols-2">
                <Card title="The book">
                    <dl>
                        <Fact label="Title">{title}</Fact>
                        {book.subtitle && <Fact label="Subtitle">{book.subtitle}</Fact>}
                        <Fact label="Format">{formatLabels[book.format] ?? book.format}</Fact>
                        <Fact label="Pages">{book.pages}</Fact>
                        <Fact label="Print check">{book.printScore}%</Fact>
                    </dl>
                </Card>

                <DeliveryCard
                    orderId={order.id}
                    delivery={delivery}
                    editable={paid && (order.stage === 'printing' || order.stage === 'binding')}
                />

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
                        <Fact label={customer.contactType === 'phone' ? 'Phone' : 'Email'}>{customer.contact}</Fact>
                        <Fact label="Receipt to">{order.email}</Fact>
                        <Fact label="Paid orders">{customer.paidOrders}</Fact>
                    </dl>
                </Card>

                <Card title="Payment">
                    <dl>
                        <Fact label="Total">{formatNaira(order.total)}</Fact>
                        <Fact label="Placed">{formatDate(order.placedAt)}</Fact>
                        <Fact label="Paid">{order.paidAt ? formatDate(order.paidAt) : 'Not yet'}</Fact>
                        <Fact label="Reference">
                            <CopyText text={order.reference} />
                        </Fact>
                    </dl>
                    <a
                        href="https://dashboard.paystack.com/#/transactions"
                        target="_blank"
                        rel="noreferrer"
                        className="mt-3 inline-block text-[13px] text-ink-soft underline underline-offset-4"
                    >
                        Open Paystack (search the reference for refunds)
                    </a>
                </Card>

                {paid && <ArrivalCard id={order.id} arrival={order.arrival} delivered={order.stage === 'delivered'} />}

                <Card title="History">
                    <ol className="space-y-2">
                        <HistoryLine at={order.placedAt} text="Placed by the customer" />
                        {order.paidAt && <HistoryLine at={order.paidAt} text="Paid · Printing" />}
                        {history.map((e, i) => (
                            <HistoryLine key={i} at={e.at} text={`${describe(e)} · ${e.by}`} />
                        ))}
                    </ol>
                </Card>
            </div>
        </AdminLayout>
    );
}

function ArrivalCard({ id, arrival, delivered }: { id: string; arrival: string | null; delivered: boolean }) {
    return (
        <Card title="Arrives">
            {delivered ? (
                <p>Delivered. It was due {formatDate(arrival)}.</p>
            ) : (
                <Form action={`/admin/orders/${id}`} method="patch" options={{ preserveScroll: true }}>
                    {({ processing, errors }) => (
                        <>
                            <label htmlFor="arrival" className="text-ink-soft">
                                The day we promise the customer
                            </label>
                            <div className="mt-2 flex flex-wrap gap-2">
                                <input
                                    id="arrival"
                                    type="date"
                                    name="arrival"
                                    defaultValue={arrival ?? ''}
                                    required
                                    className="rounded-full border border-line bg-card px-4 py-2"
                                />
                                <button
                                    type="submit"
                                    disabled={processing}
                                    className="rounded-full border border-line px-4 py-2 hover:bg-sunken disabled:opacity-60"
                                >
                                    Save date
                                </button>
                            </div>
                            {errors.arrival && <p className="mt-2 text-[13px] text-accent">{errors.arrival}</p>}
                        </>
                    )}
                </Form>
            )}
        </Card>
    );
}

function HistoryLine({ at, text }: { at: string; text: string }) {
    return (
        <li className="flex gap-3">
            <span className="w-28 shrink-0 text-ink-muted">{time.format(new Date(at))}</span>
            <span>{text}</span>
        </li>
    );
}

function CopyText({ text }: { text: string }) {
    const [copied, setCopied] = useState(false);
    return (
        <button
            type="button"
            onClick={() => {
                void navigator.clipboard?.writeText(text).then(() => setCopied(true));
            }}
            title="Copy"
            className="font-mono text-[12px] break-all underline-offset-4 hover:underline"
        >
            {copied ? 'Copied' : text}
        </button>
    );
}

const emailLabels: Record<string, string> = {
    shipping: 'on its way',
    delivered: 'it has arrived',
    arrival: 'new arrival day',
    address: 'new address',
};

function describe(e: HistoryEvent): string {
    switch (e.kind) {
        case 'stage':
            return `Moved to ${stageLabels[e.value]}`;
        case 'arrival':
            return `Arrival set to ${formatDate(e.value)}`;
        case 'address':
            return `Address changed to ${e.value}`;
        case 'email':
            return `Emailed the buyer: ${emailLabels[e.value] ?? e.value}`;
    }
}
