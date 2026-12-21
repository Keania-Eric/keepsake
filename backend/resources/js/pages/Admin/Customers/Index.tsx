import { Head, Link, router } from '@inertiajs/react';
import { type ReactNode, useEffect, useRef, useState } from 'react';

import AdminLayout from '@/layouts/AdminLayout';
import { formatDate, formatNaira } from '@/lib/format';

interface Row {
    id: string;
    name: string;
    contact: string;
    contactType: string;
    paidOrders: number;
    spent: number;
    lastOrder: string | null;
    joinedAt: string;
}

interface Props {
    customers: {
        data: Row[];
        last_page: number;
        total: number;
        from: number | null;
        to: number | null;
        prev_page_url: string | null;
        next_page_url: string | null;
    };
    q: string;
}

/** Everyone who signed in to the app, newest first: read-only. */
export default function CustomersIndex({ customers, q }: Props) {
    const [search, setSearch] = useState(q);
    const first = useRef(true);

    useEffect(() => {
        if (first.current) {
            first.current = false;
            return;
        }
        const id = setTimeout(() => {
            router.get('/admin/customers', { q: search || undefined }, { preserveState: true, replace: true });
        }, 300);
        return () => clearTimeout(id);
    }, [search]);

    return (
        <AdminLayout title="Customers">
            <Head title="Customers · Keepsake Admin" />
            <div className="flex flex-wrap items-end justify-between gap-4">
                <div>
                    <p className="eyebrow text-ink-muted">Everyone who signed in to the app</p>
                    <h1 className="display mt-2">Customers</h1>
                </div>
                <input
                    type="search"
                    value={search}
                    onChange={(e) => setSearch(e.target.value)}
                    placeholder="Search name, email or phone"
                    aria-label="Search customers"
                    className="h-11 w-full rounded-full border border-line bg-card/70 px-4 text-[14.5px] placeholder:text-ink-faint focus:border-ink focus:outline-none sm:w-80"
                />
            </div>

            {customers.data.length === 0 ? (
                <div className="mt-10 rounded-lg border border-dashed border-line px-6 py-16 text-center text-ink-soft">
                    {q ? `No customers match “${q}”.` : 'No customers yet.'}
                </div>
            ) : (
                <div className="mt-6 overflow-x-auto rounded-lg border border-line bg-card/60">
                    <table className="w-full min-w-[640px] text-left text-[13.5px]">
                        <thead className="border-b border-line text-ink-muted">
                            <tr>
                                <Th>Customer</Th>
                                <Th className="text-right">Paid orders</Th>
                                <Th className="text-right">Spent</Th>
                                <Th>Last order</Th>
                                <Th>Joined</Th>
                            </tr>
                        </thead>
                        <tbody>
                            {customers.data.map((c) => (
                                <tr key={c.id} className="border-b border-line-soft last:border-0 hover:bg-card/70">
                                    <Td>
                                        <Link
                                            href={`/admin/customers/${c.id}`}
                                            className="font-medium underline-offset-4 hover:underline"
                                        >
                                            {c.name}
                                        </Link>
                                        {c.name !== c.contact && <div className="text-ink-muted">{c.contact}</div>}
                                    </Td>
                                    <Td className="text-right tabular-nums">{c.paidOrders}</Td>
                                    <Td className="text-right whitespace-nowrap tabular-nums">
                                        {c.spent > 0 ? formatNaira(c.spent) : '—'}
                                    </Td>
                                    <Td className="whitespace-nowrap">{formatDate(c.lastOrder)}</Td>
                                    <Td className="whitespace-nowrap">{formatDate(c.joinedAt)}</Td>
                                </tr>
                            ))}
                        </tbody>
                    </table>
                </div>
            )}

            {customers.last_page > 1 && (
                <nav className="mt-6 flex items-center justify-between text-sm text-ink-soft" aria-label="Pages">
                    <span>
                        {customers.from}–{customers.to} of {customers.total}
                    </span>
                    <span className="flex gap-2">
                        <PageLink href={customers.prev_page_url}>Previous</PageLink>
                        <PageLink href={customers.next_page_url}>Next</PageLink>
                    </span>
                </nav>
            )}
        </AdminLayout>
    );
}

function Th({ children, className = '' }: { children: ReactNode; className?: string }) {
    return <th className={`px-4 py-3 font-normal ${className}`}>{children}</th>;
}

function Td({ children, className = '' }: { children: ReactNode; className?: string }) {
    return <td className={`px-4 py-3 align-top ${className}`}>{children}</td>;
}

function PageLink({ href, children }: { href: string | null; children: ReactNode }) {
    return href ? (
        <Link
            href={href}
            preserveState
            className="rounded-full border border-line px-3 py-1.5 text-ink hover:bg-sunken"
        >
            {children}
        </Link>
    ) : (
        <span className="rounded-full border border-line-soft px-3 py-1.5 text-ink-faint">{children}</span>
    );
}
