// Line icons for the admin's navigation (1.5 stroke, 20 px).
const paths: Record<string, string> = {
    menu: 'M3.5 6h13M3.5 10h13M3.5 14h13',
    dashboard: 'M3.5 3.5h5v5h-5zM11.5 3.5h5v3h-5zM11.5 9.5h5v7h-5zM3.5 11.5h5v5h-5z',
    orders: 'M5 3.5h10l1 13H4zM7.5 6.5a2.5 2.5 0 0 0 5 0',
    support: 'M4 4.5h12v8.5H9l-3.5 3v-3H4z',
    customers: 'M10 9.5a3 3 0 1 0 0-6 3 3 0 0 0 0 6zM4 16.5c.8-3 3.2-4.5 6-4.5s5.2 1.5 6 4.5',
    team: 'M7.5 9a2.5 2.5 0 1 0 0-5 2.5 2.5 0 0 0 0 5zM2.5 16c.6-2.6 2.6-4 5-4s4.4 1.4 5 4M13 4.2a2.5 2.5 0 0 1 0 4.6M14.5 12.3c1.5.5 2.6 1.8 3 3.7',
    prices: 'M3.5 10.5l7-7h6v6l-7 7zM13.5 6.5h.01',
    settings:
        'M10 12.5a2.5 2.5 0 1 0 0-5 2.5 2.5 0 0 0 0 5zM10 2.5v2M10 15.5v2M2.5 10h2M15.5 10h2M4.7 4.7l1.4 1.4M13.9 13.9l1.4 1.4M4.7 15.3l1.4-1.4M13.9 6.1l1.4-1.4',
    signOut: 'M8 4H4.5v12H8M12 6.5 15.5 10 12 13.5M15.5 10H7.5',
    close: 'M5 5l10 10M15 5 5 15',
};

export default function AdminIcon({ name, className = '' }: { name: keyof typeof paths; className?: string }) {
    return (
        <svg
            viewBox="0 0 20 20"
            width="20"
            height="20"
            fill="none"
            stroke="currentColor"
            strokeWidth="1.5"
            strokeLinecap="round"
            strokeLinejoin="round"
            aria-hidden="true"
            className={className}
        >
            <path d={paths[name]} />
        </svg>
    );
}
