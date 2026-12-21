import { formatDate, formatNaira } from '@/lib/format';

export interface Slip {
    isGift: boolean;
    name: string;
    phone: string;
    address: string;
    city: string;
    note: string;
    from: string;
    total: number | null;
}

/** Goes in the box: who it's for, the note, and the price unless a gift hides it. */
export default function PackingSlip({
    slip,
    title,
    edition,
    arrival,
}: {
    slip: Slip;
    title: string;
    edition: string;
    arrival: string | null;
}) {
    return (
        <section className="sheet break-before-page" aria-label="Packing slip">
            <p className="font-serif text-[26px]">Keepsake</p>
            <h2 className="eyebrow mt-6 text-ink-muted">Packing slip</h2>
            <div className="mt-4 grid gap-6 sm:grid-cols-2">
                <div>
                    <p className="eyebrow text-ink-muted">Deliver to</p>
                    <p className="mt-2 font-medium">{slip.name}</p>
                    <p className="whitespace-pre-line">
                        {slip.address}
                        {'\n'}
                        {slip.city}
                    </p>
                    <p>{slip.phone}</p>
                </div>
                <div>
                    <p className="eyebrow text-ink-muted">In the box</p>
                    <p className="mt-2">
                        {edition} {title}
                    </p>
                    {arrival && <p className="text-ink-soft">Arriving by {formatDate(arrival)}</p>}
                    {slip.total !== null && <p className="mt-2">Paid {formatNaira(slip.total)}</p>}
                </div>
            </div>
            {slip.isGift && (
                <div className="mt-8 rounded-lg border border-line p-5">
                    <p className="eyebrow text-ink-muted">A gift from {slip.from}</p>
                    {slip.note && <p className="mt-3 font-serif text-[20px] italic">“{slip.note}”</p>}
                </div>
            )}
            {!slip.isGift && slip.note && <p className="mt-6 text-ink-soft">Delivery note: “{slip.note}”</p>}
        </section>
    );
}
