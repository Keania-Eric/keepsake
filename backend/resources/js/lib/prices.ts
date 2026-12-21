// The price list as the admin edits it, and the sums the app and server do
// (models.PriceList): base price + each started pair of extra pages + delivery.

export interface PriceList {
    softcover: number;
    hardcover: number;
    included_pages: number;
    extra_pair: number;
    lagos_delivery: number;
    lagos_time: string;
    elsewhere_delivery: number;
    elsewhere_time: string;
    naira_per_usd: number;
}

export type Editable = Exclude<keyof PriceList, 'included_pages'>;

export const fields: { key: Editable; label: string; kind: 'naira' | 'text' | 'rate' }[] = [
    { key: 'softcover', label: 'Everyday Softcover', kind: 'naira' },
    { key: 'hardcover', label: 'Linen Hardcover', kind: 'naira' },
    { key: 'extra_pair', label: 'Each extra 2 pages', kind: 'naira' },
    { key: 'lagos_delivery', label: 'Lagos delivery', kind: 'naira' },
    { key: 'lagos_time', label: 'Lagos delivery time', kind: 'text' },
    { key: 'elsewhere_delivery', label: 'Delivery elsewhere', kind: 'naira' },
    { key: 'elsewhere_time', label: 'Delivery time elsewhere', kind: 'text' },
    { key: 'naira_per_usd', label: 'Naira per US dollar', kind: 'rate' },
];

export interface Example {
    format: 'softcover' | 'hardcover';
    pages: number;
    lagos: boolean;
}

/** Two orders to check a change against. */
export const examples: Example[] = [
    { format: 'hardcover', pages: 40, lagos: true },
    { format: 'softcover', pages: 32, lagos: false },
];

export function total(p: PriceList, e: Example): number {
    const base = e.format === 'softcover' ? p.softcover : p.hardcover;
    const pairs = Math.max(0, Math.ceil((e.pages - p.included_pages) / 2));
    return base + pairs * p.extra_pair + (e.lagos ? p.lagos_delivery : p.elsewhere_delivery);
}

export function describe(e: Example): string {
    return `${e.format === 'softcover' ? 'Everyday Softcover' : 'Linen Hardcover'}, ${e.pages} pages, to ${
        e.lagos ? 'Lagos' : 'Abuja'
    }`;
}
