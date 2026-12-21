import { Head } from '@inertiajs/react';
import type { ReactNode } from 'react';

/** The card on linen paper used by sign-in and joining the team. */
export default function AuthCard({
    title,
    heading,
    children,
}: {
    title: string;
    heading: string;
    children: ReactNode;
}) {
    return (
        <div className="paper flex min-h-screen items-center justify-center px-4 py-12 font-sans">
            <Head title={`${title} · Keepsake Admin`} />
            <div className="w-full max-w-sm rounded-sheet bg-sheet/90 px-6 py-8 shadow-[0_12px_32px_-12px_rgba(74,46,34,0.25)] sm:px-8">
                <p className="eyebrow text-ink-muted">Keepsake Admin</p>
                <h1 className="display mt-3">{heading}</h1>
                {children}
            </div>
        </div>
    );
}
