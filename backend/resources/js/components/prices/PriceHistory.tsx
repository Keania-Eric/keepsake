import { show } from '@/components/prices/ConfirmPrices';
import { fields, type PriceList } from '@/lib/prices';

export interface Version extends PriceList {
    savedAt: string;
    by: string;
}

const when = new Intl.DateTimeFormat('en-GB', {
    day: 'numeric',
    month: 'short',
    year: 'numeric',
    hour: '2-digit',
    minute: '2-digit',
});

/** Each saved version and what it changed from the one before. */
export default function PriceHistory({ versions }: { versions: Version[] }) {
    return (
        <section aria-labelledby="price-history" className="mt-10">
            <h2 id="price-history" className="title">
                History
            </h2>
            <ol className="mt-4 divide-y divide-line-soft rounded-lg border border-line bg-card/60">
                {versions.map((v, i) => {
                    const before = versions[i + 1];
                    const changes = before ? fields.filter((f) => before[f.key] !== v[f.key]) : [];
                    return (
                        <li key={v.savedAt + i} className="px-4 py-3 text-[14px]">
                            <div className="flex flex-wrap justify-between gap-2">
                                <span className="font-medium">
                                    {i === 0 ? 'In force since ' : ''}
                                    {when.format(new Date(v.savedAt))}
                                </span>
                                <span className="text-ink-muted">{v.by}</span>
                            </div>
                            {before ? (
                                <ul className="mt-1 text-[13px] text-ink-soft">
                                    {changes.map((f) => (
                                        <li key={f.key}>
                                            {f.label}: {show(before, f)} → {show(v, f)}
                                        </li>
                                    ))}
                                </ul>
                            ) : (
                                <p className="mt-1 text-[13px] text-ink-muted">The first price list.</p>
                            )}
                        </li>
                    );
                })}
            </ol>
        </section>
    );
}
