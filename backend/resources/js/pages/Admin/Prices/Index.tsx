import { Head, useForm } from '@inertiajs/react';
import { useState } from 'react';

import ConfirmPrices from '@/components/prices/ConfirmPrices';
import PriceHistory, { type Version } from '@/components/prices/PriceHistory';
import Field from '@/components/Field';
import AdminLayout from '@/layouts/AdminLayout';
import { formatNaira } from '@/lib/format';
import { examples, describe, fields, total, type Editable, type PriceList } from '@/lib/prices';

/** Admins change the price list; the app and new orders use it at once. */
export default function PricesIndex({ versions }: { versions: Version[] }) {
    const current = versions[0];
    const { data, setData, post, processing, errors, transform } = useForm<Record<Editable, string>>(
        Object.fromEntries(fields.map((f) => [f.key, String(current[f.key])])) as Record<Editable, string>,
    );
    const [confirming, setConfirming] = useState(false);

    const next: PriceList = {
        ...current,
        ...Object.fromEntries(fields.map((f) => [f.key, f.kind === 'text' ? data[f.key] : Number(data[f.key]) || 0])),
    } as PriceList;
    const changed = fields.filter((f) => String(current[f.key]) !== data[f.key].trim());

    function save() {
        // Numbers go as numbers; anything else as typed, for the server to reject.
        transform((d) =>
            Object.fromEntries(
                fields.map((f) => {
                    const v = d[f.key].trim();
                    const n = Number(v.replaceAll(',', ''));
                    return [f.key, f.kind === 'text' || v === '' || Number.isNaN(n) ? v : n];
                }),
            ),
        );
        post('/admin/prices', { preserveScroll: true, onFinish: () => setConfirming(false) });
    }

    return (
        <AdminLayout title="Prices">
            <Head title="Prices · Keepsake Admin" />
            <p className="eyebrow text-ink-muted">What buyers pay</p>
            <h1 className="display mt-2">Prices</h1>

            <form
                onSubmit={(e) => {
                    e.preventDefault();
                    if (changed.length > 0) setConfirming(true);
                }}
                className="mt-8 grid gap-4 lg:grid-cols-[1fr_320px]"
            >
                <div className="space-y-4">
                    <Section title="Books" note={`Each format's price includes ${current.included_pages} pages.`}>
                        {fields.slice(0, 3).map((f) => (
                            <PriceInput key={f.key} f={f} value={data[f.key]} error={errors[f.key]} set={setData} />
                        ))}
                    </Section>
                    <Section
                        title="Delivery"
                        note="Lagos is any city that starts with Lagos; elsewhere is the rest of Nigeria."
                    >
                        {fields.slice(3, 7).map((f) => (
                            <PriceInput key={f.key} f={f} value={data[f.key]} error={errors[f.key]} set={setData} />
                        ))}
                    </Section>
                    <Section
                        title="Dollar estimate"
                        note="Only for the estimate buyers abroad see. Every charge is in naira."
                    >
                        <PriceInput
                            f={fields[7]}
                            value={data.naira_per_usd}
                            error={errors.naira_per_usd}
                            set={setData}
                        />
                    </Section>
                </div>

                <aside className="space-y-4 lg:sticky lg:top-24 lg:self-start">
                    <section className="rounded-lg border border-line bg-card/60 p-5" aria-label="Worked example">
                        <h2 className="eyebrow text-ink-muted">Worked example</h2>
                        <ul className="mt-3 space-y-3 text-[14px]">
                            {examples.map((e) => (
                                <li key={describe(e)}>
                                    <div className="text-ink-soft">{describe(e)}</div>
                                    <div className="mt-0.5 tabular-nums">
                                        {formatNaira(total(current, e))}
                                        {total(next, e) !== total(current, e) && (
                                            <span className="text-accent"> → {formatNaira(total(next, e))}</span>
                                        )}
                                    </div>
                                </li>
                            ))}
                        </ul>
                    </section>
                    <button
                        type="submit"
                        disabled={changed.length === 0 || processing}
                        className="h-12 w-full rounded-full bg-ink text-[15px] font-medium text-on-ink disabled:opacity-40"
                    >
                        {changed.length === 0
                            ? 'No changes'
                            : `Review ${changed.length} change${changed.length > 1 ? 's' : ''}`}
                    </button>
                </aside>
            </form>

            {confirming && (
                <ConfirmPrices
                    current={current}
                    next={next}
                    changed={changed}
                    processing={processing}
                    onCancel={() => setConfirming(false)}
                    onConfirm={save}
                />
            )}

            <PriceHistory versions={versions} />
        </AdminLayout>
    );
}

function Section({ title, note, children }: { title: string; note: string; children: React.ReactNode }) {
    return (
        <section className="rounded-lg border border-line bg-card/60 p-5">
            <h2 className="title">{title}</h2>
            <p className="mt-1 text-[13px] text-ink-muted">{note}</p>
            <div className="mt-4 grid gap-5 sm:grid-cols-2">{children}</div>
        </section>
    );
}

function PriceInput({
    f,
    value,
    error,
    set,
}: {
    f: (typeof fields)[number];
    value: string;
    error?: string;
    set: (key: Editable, value: string) => void;
}) {
    const id = `price-${f.key}`;
    return (
        <Field id={id} label={f.label} error={error}>
            <div className="flex items-baseline gap-1">
                {f.kind !== 'text' && <span className="text-ink-muted">₦</span>}
                <input
                    id={id}
                    name={f.key}
                    value={value}
                    onChange={(e) => set(f.key, e.target.value)}
                    inputMode={f.kind === 'text' ? 'text' : f.kind === 'rate' ? 'decimal' : 'numeric'}
                    required
                    className="field tabular-nums"
                />
                {f.kind === 'rate' && <span className="whitespace-nowrap text-ink-muted">= $1</span>}
            </div>
        </Field>
    );
}
