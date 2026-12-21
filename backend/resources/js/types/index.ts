export type Role = 'admin' | 'staff';

/** Props every page gets from bootstrap/app.go's share. */
export interface SharedProps {
    name: string;
    status: string | null;
    auth?: { staff?: { name: string; email: string; role: Role } };
    [key: string]: unknown;
}
