import { useEffect, useRef } from 'react';

import { formatNaira } from '@/lib/format';
import { describe, examples, total, type PriceList, type fields } from '@/lib/prices';

interface Props {
    current: PriceList;
    next: PriceList;
    changed: (typeof fields)[number][];
    processing: boolean;
    onCancel: () => void;
    onConfirm: () => void;
}

export function show(p: PriceList, f: (typeof fields)[number]): string {
    const v = p[f.key];
    if (f.kind === 'text') return String(v);
    if (f.kind === 'rate') return `₦${Number(v).toLocaleString('en-NG', { maximumFractionDigits: 2 })}`;
    return formatNaira(Number(v));
}

/** Saving prices asks first, with what changes and what two orders cost. */
export default function ConfirmPrices({ current, next, changed, processing, onCancel, onConfirm }: Props) {
    const dialog = useRef<HTMLDialogElement>(null);
    useEffect(() => {
        dialog.current?.showModal();
    }, []);

    return (
        <dialog
            ref={dialog}
            onCancel={onCancel}
            aria-labelledby="confirm-prices"
            className="m-auto w-[min(92vw,520px)] rounded-sheet bg-sheet p-6 text-ink shadow-xl backdrop:bg-ink/30"
        >
            <h2 id="confirm-prices" className="display text-[30px]">
                Save new prices?
            </h2>
            <ul className="mt-4 space-y-1.5 text-[14px]">
                {changed.map((f) => (
                    <li key={f.key} className="flex justify-between gap-4">
                        <span className="text-ink-soft">{f.label}</span>
                        <span className="text-right tabular-nums">
                            {show(current, f)} → <span className="font-medium">{show(next, f)}</span>
                        </span>
                    </li>
                ))}
            </ul>
            <div className="mt-5 rounded-md bg-sunken px-4 py-3 text-[13.5px]">
                <p className="text-ink-soft">For example</p>
                {examples.map((e) => (
                    <p key={describe(e)} className="mt-1">
                        {describe(e)}:{' '}
                        {total(next, e) === total(current, e) ? (
                            `${formatNaira(total(current, e))}, unchanged`
                        ) : (
                            <>
                                {formatNaira(total(current, e))} →{' '}
                                <span className="font-medium">{formatNaira(total(next, e))}</span>
                            </>
                        )}
                    </p>
                ))}
            </div>
            <p className="mt-4 text-[13px] text-ink-muted">
                Orders placed from now on use these prices. Anyone already at checkout sees the new total before they
                pay. Paid orders keep their price.
            </p>
            <div className="mt-6 flex justify-end gap-3">
                <button type="button" onClick={onCancel} className="rounded-full px-4 py-2.5 hover:bg-sunken">
                    Cancel
                </button>
                <button
                    type="button"
                    onClick={onConfirm}
                    disabled={processing}
                    className="rounded-full bg-ink px-5 py-2.5 text-on-ink disabled:opacity-60"
                >
                    {processing ? 'Saving…' : 'Save prices'}
                </button>
            </div>
        </dialog>
    );
}
