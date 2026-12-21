import type { ReactNode } from 'react';

/** A titled panel on the order page. */
export default function Card({ title, children }: { title: string; children: ReactNode }) {
    return (
        <section className="rounded-lg border border-line bg-card/60 p-5">
            <h2 className="eyebrow text-ink-muted">{title}</h2>
            <div className="mt-3 text-[14px]">{children}</div>
        </section>
    );
}

/** A label and its value, one line each. */
export function Fact({ label, children }: { label: string; children: ReactNode }) {
    return (
        <div className="flex justify-between gap-4 border-b border-line-soft py-2 last:border-0">
            <dt className="text-ink-muted">{label}</dt>
            <dd className="text-right">{children}</dd>
        </div>
    );
}
