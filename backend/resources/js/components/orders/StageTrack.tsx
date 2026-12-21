import { Form } from '@inertiajs/react';

import { formatDate, stageLabels } from '@/lib/format';

export interface HistoryEvent {
    kind: 'stage' | 'arrival' | 'address' | 'email';
    value: string;
    at: string;
    by: string;
}

interface Props {
    orderId: string;
    stages: string[];
    stage: string;
    paidAt: string | null;
    history: HistoryEvent[];
}

/**
 * The bindery stages with the day each was reached, and the buttons that
 * move the order on, or back one step to undo a mistake.
 */
export default function StageTrack({ orderId, stages, stage, paidAt, history }: Props) {
    const current = stages.indexOf(stage);
    const next = stages[current + 1];
    const previous = stages[current - 1];

    // The latest move into each stage; printing starts when the order is paid.
    const reached: Record<string, string | null> = { [stages[0]]: paidAt };
    for (const e of history) if (e.kind === 'stage') reached[e.value] = e.at;

    return (
        <section aria-labelledby="stage-heading" className="rounded-lg border border-line bg-card/60 p-5">
            <h2 id="stage-heading" className="sr-only">
                Stage
            </h2>
            <ol className="grid grid-cols-2 gap-3 sm:grid-cols-4">
                {stages.map((s, i) => {
                    const done = i < current;
                    const now = i === current;
                    return (
                        <li
                            key={s}
                            aria-current={now ? 'step' : undefined}
                            className={`rounded-md border px-3 py-2.5 ${
                                now
                                    ? 'border-ink bg-ink text-on-ink'
                                    : done
                                      ? 'border-line bg-sheet text-ink'
                                      : 'border-dashed border-line text-ink-faint'
                            }`}
                        >
                            <div className="text-[13px]">
                                {done ? '✓ ' : ''}
                                {stageLabels[s]}
                            </div>
                            <div className={`mt-0.5 text-[12px] ${now ? 'text-on-ink/70' : 'text-ink-muted'}`}>
                                {i <= current ? formatDate(reached[s]) : 'Not yet'}
                            </div>
                        </li>
                    );
                })}
            </ol>
            <div className="mt-4 flex flex-wrap items-center gap-3">
                {next && (
                    <Form action={`/admin/orders/${orderId}/stages`} method="post" options={{ preserveScroll: true }}>
                        {({ processing, errors }) => (
                            <>
                                <input type="hidden" name="stage" value={next} />
                                <button
                                    type="submit"
                                    disabled={processing}
                                    className="rounded-full bg-ink px-5 py-2.5 text-[14px] text-on-ink disabled:opacity-60"
                                >
                                    Move to {stageLabels[next]}
                                </button>
                                {errors.stage && <p className="mt-2 text-[13px] text-accent">{errors.stage}</p>}
                            </>
                        )}
                    </Form>
                )}
                {previous && (
                    <Form action={`/admin/orders/${orderId}/stages`} method="post" options={{ preserveScroll: true }}>
                        <input type="hidden" name="stage" value={previous} />
                        <button
                            type="submit"
                            className="rounded-full border border-line px-4 py-2.5 text-[14px] text-ink-soft hover:bg-sunken"
                        >
                            Undo: back to {stageLabels[previous]}
                        </button>
                    </Form>
                )}
                {!next && <p className="text-[14px] text-ink-soft">Delivered. Nothing left to do.</p>}
            </div>
        </section>
    );
}
