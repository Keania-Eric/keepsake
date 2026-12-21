// Formatting shared by admin pages.

const naira = new Intl.NumberFormat('en-NG', { maximumFractionDigits: 0 });

/** ₦48,500 */
export function formatNaira(amount: number): string {
    return `₦${naira.format(amount)}`;
}

/** 21 Dec 2026 */
export function formatDate(value: string | null | undefined): string {
    if (!value) return '—';
    const d = new Date(value.length === 10 ? `${value}T00:00:00` : value);
    return d.toLocaleDateString('en-GB', { day: 'numeric', month: 'short', year: 'numeric' });
}

/** Job 0042: the bindery's number, counting every paid order. */
export function formatJob(job: number | null | undefined): string {
    return job == null ? '—' : `Job ${String(job).padStart(4, '0')}`;
}

/** No. 005: the customer's own count of their books. */
export function formatEdition(edition: number | null): string {
    return edition == null ? '—' : `No. ${String(edition).padStart(3, '0')}`;
}

export const stageLabels: Record<string, string> = {
    printing: 'Printing',
    binding: 'Binding',
    shipping: 'Shipping',
    delivered: 'Delivered',
};

export const formatLabels: Record<string, string> = {
    hardcover: 'Linen Hardcover',
    softcover: 'Everyday Softcover',
};
