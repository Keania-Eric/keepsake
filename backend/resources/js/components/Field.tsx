import type { ReactNode } from 'react';

/** A labelled form field with its error underneath. */
export default function Field({
    id,
    label,
    error,
    hint,
    children,
}: {
    id: string;
    label: string;
    error?: string;
    hint?: string;
    children: ReactNode;
}) {
    return (
        <div>
            <label htmlFor={id} className="text-[13px] text-ink-soft">
                {label}
            </label>
            {children}
            {hint && !error && <p className="mt-1 text-[12.5px] text-ink-muted">{hint}</p>}
            {error && (
                <p role="alert" className="mt-1 text-[13px] text-accent">
                    {error}
                </p>
            )}
        </div>
    );
}
