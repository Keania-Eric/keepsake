import { Head, Link } from '@inertiajs/react';
import type { ReactNode } from 'react';

import PackingSlip, { type Slip } from '@/components/jobs/PackingSlip';
import { formatDate, formatEdition, formatJob, formatLabels } from '@/lib/format';
import { describeCrop, type JobFile, type JobPage, layoutLabels } from '@/lib/job';

interface Props {
    order: {
        id: string;
        reference: string;
        edition: number | null;
        job: number | null;
        paidAt: string | null;
        arrival: string | null;
    };
    book: {
        title: string;
        subtitle: string | null;
        spineText: string | null;
        format: string;
        pages: number;
        cover: { template: string; wrap_mode: string; shade: string; type: string };
    };
    cover: JobFile[];
    pages: JobPage[];
    warnings: string[];
    slip: Slip;
}

const words = (s: string) => s.replaceAll('_', ' ');

/** What the bindery prints for an order: the job sheet, then the packing slip. */
export default function Job({ order, book, cover, pages, warnings, slip }: Props) {
    const title = book.title || 'Untitled';
    const edition = formatEdition(order.edition);

    return (
        <main className="paper min-h-screen px-4 py-6 print:p-0">
            <Head title={`${formatJob(order.job)} · ${title} · Keepsake Admin`} />
            <nav className="mx-auto mb-4 flex max-w-[52rem] flex-wrap items-center gap-3 print:hidden">
                <Link
                    href={`/admin/orders/${order.id}`}
                    className="text-[13px] text-ink-soft underline-offset-4 hover:underline"
                >
                    ← Order
                </Link>
                <span className="flex-1" />
                <a
                    href={`/admin/orders/${order.id}/print/pages`}
                    className="rounded-full border border-ink px-5 py-2.5 text-[14px]"
                    download
                >
                    Pages PDF
                </a>
                <a
                    href={`/admin/orders/${order.id}/print/cover`}
                    className="rounded-full border border-ink px-5 py-2.5 text-[14px]"
                    download
                >
                    Cover PDF
                </a>
                <a
                    href={`/admin/orders/${order.id}/photos`}
                    className="rounded-full border border-line px-5 py-2.5 text-[14px] text-ink-soft"
                    download
                >
                    Photos (zip)
                </a>
                <button
                    type="button"
                    className="rounded-full bg-ink px-5 py-2.5 text-[14px] text-on-ink"
                    onClick={() => window.print()}
                >
                    Print
                </button>
            </nav>

            <article className="sheet" aria-label="Job sheet">
                <p className="eyebrow text-ink-muted">
                    Job sheet · {edition} · {order.reference}
                </p>
                <h1 className="display mt-1">
                    {formatJob(order.job)} {title}
                </h1>
                {book.subtitle && <p className="mt-1 text-ink-soft">{book.subtitle}</p>}
                <dl className="mt-5 grid grid-cols-2 gap-x-6 gap-y-2 text-[14px] sm:grid-cols-3">
                    <Item label="Format">{formatLabels[book.format] ?? book.format}</Item>
                    <Item label="Pages">{book.pages}</Item>
                    <Item label="Paid">{order.paidAt ? formatDate(order.paidAt) : '—'}</Item>
                    <Item label="Spine">{book.spineText || 'Blank'}</Item>
                    <Item label="Cover">
                        {words(book.cover.template)}, {words(book.cover.shade)}, {words(book.cover.type)} type
                    </Item>
                    <Item label="Wrap">{words(book.cover.wrap_mode)}</Item>
                    <Item label="Arrives by">{order.arrival ? formatDate(order.arrival) : '—'}</Item>
                    <Item label="Cover files (cover/)">
                        {cover.length ? (
                            <span className="font-mono text-[12px]">{cover.map((f) => f.name).join(', ')}</span>
                        ) : (
                            'None'
                        )}
                    </Item>
                </dl>

                <section className="mt-6 rounded-lg border border-line p-4" aria-label="Check first">
                    <h2 className="eyebrow text-ink-muted">Check first</h2>
                    {warnings.length ? (
                        <ul className="mt-2 list-disc space-y-1 pl-5 text-[14px]">
                            {warnings.map((w) => (
                                <li key={w}>{w}</li>
                            ))}
                        </ul>
                    ) : (
                        <p className="mt-2 text-[14px] text-ink-soft">Nothing to check: every photo is in and sharp.</p>
                    )}
                </section>

                <table className="mt-6 w-full border-collapse text-left text-[13px]">
                    <thead>
                        <tr className="border-b border-ink text-ink-muted">
                            <th className="py-2 pr-3 font-normal">Page</th>
                            <th className="py-2 pr-3 font-normal">Layout</th>
                            <th className="py-2 pr-3 font-normal">Photos (pages/ in the zip)</th>
                            <th className="py-2 font-normal">Words</th>
                        </tr>
                    </thead>
                    <tbody>
                        {pages.map((p) => (
                            <PageRow key={p.number} page={p} title={title} />
                        ))}
                    </tbody>
                </table>
            </article>

            <div className="h-6 print:hidden" />
            <PackingSlip slip={slip} title={title} edition={edition} arrival={order.arrival} />
        </main>
    );
}

function Item({ label, children }: { label: string; children: ReactNode }) {
    return (
        <div>
            <dt className="text-ink-muted">{label}</dt>
            <dd className="first-letter:uppercase">{children}</dd>
        </div>
    );
}

function PageRow({ page, title }: { page: JobPage; title: string }) {
    const words = [page.layout === 'title' ? title : '', page.heading, page.caption].filter(Boolean);

    return (
        <tr className="break-inside-avoid border-b border-line-soft align-top">
            <td className="py-2 pr-3 tabular-nums">{page.number}</td>
            <td className="py-2 pr-3">{layoutLabels[page.layout] ?? page.layout}</td>
            <td className="py-2 pr-3">
                {page.photos.map((f) => (
                    <div key={f.name}>
                        <span className="font-mono text-[12px]">{f.name}</span>
                        {f.missing && <span className="text-accent"> missing</span>}
                        {f.byHand && <span className="text-accent"> crop by hand: {describeCrop(f.adjust)}</span>}
                        {f.soft && <span className="text-accent"> may print soft{f.keptAnyway ? ' (kept)' : ''}</span>}
                    </div>
                ))}
                {page.empty > 0 && (
                    <div className="text-accent">
                        {page.empty} empty slot{page.empty > 1 ? 's' : ''}
                    </div>
                )}
            </td>
            <td className="py-2">
                {words.map((w) => (
                    <div key={w}>{w}</div>
                ))}
                {page.caption && (
                    <div className="text-ink-muted">
                        Caption {page.place.replaceAll('_', ' ')}, {page.style.replaceAll('_', ' ')}
                    </div>
                )}
            </td>
        </tr>
    );
}
