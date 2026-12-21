import { Form, Head, router, usePage } from '@inertiajs/react';
import { useState } from 'react';

import Field from '@/components/Field';
import AdminLayout from '@/layouts/AdminLayout';
import { formatDate } from '@/lib/format';
import type { Role } from '@/types';

interface Member {
    id: string;
    name: string;
    email: string;
    role: Role;
    since: string;
    isYou: boolean;
}

interface Invitation {
    id: string;
    email: string;
    role: Role;
    expiresAt: string;
    expired: boolean;
}

interface Props {
    members: Member[];
    invitations: Invitation[];
    roles: Role[];
}

const roleLabels: Record<Role, string> = { admin: 'Admin', staff: 'Staff' };
const roleHelp: Record<Role, string> = {
    admin: 'Everything, including the team, prices and settings.',
    staff: 'Orders, the bindery and support.',
};

/** The team: who can sign in to the admin, their roles, open invitations. */
export default function StaffIndex({ members, invitations, roles }: Props) {
    const { flash, props } = usePage();
    const sent = (flash as Record<string, unknown> | undefined)?.invitation as
        | { email: string; url: string }
        | undefined;
    const errors = (props.errors ?? {}) as Record<string, string>;
    const problem = errors.role ?? errors.member;

    function changeRole(m: Member, role: Role) {
        if (!window.confirm(`Make ${m.name} ${roleLabels[role].toLowerCase()}?`)) return;
        router.patch(`/admin/staff/${m.id}`, { role }, { preserveScroll: true });
    }

    function remove(m: Member) {
        if (!window.confirm(`Remove ${m.name}'s access? They're signed out straight away.`)) return;
        router.delete(`/admin/staff/${m.id}`, { preserveScroll: true });
    }

    return (
        <AdminLayout title="Team">
            <Head title="Team · Keepsake Admin" />
            <p className="eyebrow text-ink-muted">Who can sign in</p>
            <h1 className="display mt-2">Team</h1>

            <section aria-labelledby="invite" className="mt-8 rounded-lg border border-line bg-card/60 p-5">
                <h2 id="invite" className="title">
                    Invite someone
                </h2>
                <Form
                    action="/admin/staff/invitations"
                    method="post"
                    resetOnSuccess
                    options={{ preserveScroll: true }}
                    className="mt-4 grid gap-4 sm:grid-cols-[1fr_auto_auto] sm:items-start"
                >
                    {({ errors: e, processing }) => (
                        <>
                            <Field id="invite-email" label="Their email" error={e.email}>
                                <input id="invite-email" type="email" name="email" required className="field" />
                            </Field>
                            <Field id="invite-role" label="Role" error={e.role}>
                                <select
                                    id="invite-role"
                                    name="role"
                                    defaultValue="staff"
                                    className="field min-w-32 bg-transparent"
                                >
                                    {roles.map((r) => (
                                        <option key={r} value={r}>
                                            {roleLabels[r]}
                                        </option>
                                    ))}
                                </select>
                            </Field>
                            <button
                                type="submit"
                                disabled={processing}
                                className="h-11 rounded-full bg-ink px-5 text-[14px] text-on-ink disabled:opacity-60 sm:mt-5"
                            >
                                Send invitation
                            </button>
                        </>
                    )}
                </Form>
                <ul className="mt-4 space-y-1 text-[13px] text-ink-muted">
                    {roles.map((r) => (
                        <li key={r}>
                            <span className="text-ink-soft">{roleLabels[r]}:</span> {roleHelp[r]}
                        </li>
                    ))}
                </ul>
                {sent && <SentLink email={sent.email} url={sent.url} />}
            </section>

            {problem && (
                <p role="alert" className="mt-6 rounded-md bg-accent-tint px-4 py-3 text-accent">
                    {problem}
                </p>
            )}

            <section aria-labelledby="members" className="mt-8">
                <h2 id="members" className="title">
                    Members
                </h2>
                <ul className="mt-4 divide-y divide-line-soft rounded-lg border border-line bg-card/60">
                    {members.map((m) => (
                        <li key={m.id} className="flex flex-wrap items-center gap-x-6 gap-y-2 px-4 py-3 text-[14px]">
                            <div className="min-w-48 flex-1">
                                <div className="font-medium">
                                    {m.name}
                                    {m.isYou && <span className="ml-2 text-[12px] text-ink-muted">(you)</span>}
                                </div>
                                <div className="text-ink-muted">{m.email}</div>
                            </div>
                            <span className="text-[13px] text-ink-muted">Since {formatDate(m.since)}</span>
                            {m.isYou ? (
                                <span className="w-28 text-ink-soft">{roleLabels[m.role]}</span>
                            ) : (
                                <>
                                    <select
                                        aria-label={`Role for ${m.name}`}
                                        value={m.role}
                                        onChange={(e) => changeRole(m, e.target.value as Role)}
                                        className="w-28 rounded-full border border-line bg-card px-3 py-1.5"
                                    >
                                        {roles.map((r) => (
                                            <option key={r} value={r}>
                                                {roleLabels[r]}
                                            </option>
                                        ))}
                                    </select>
                                    <button
                                        type="button"
                                        onClick={() => remove(m)}
                                        className="rounded-full px-3 py-1.5 text-accent hover:bg-accent-tint"
                                    >
                                        Remove
                                    </button>
                                </>
                            )}
                        </li>
                    ))}
                </ul>
            </section>

            {invitations.length > 0 && (
                <section aria-labelledby="pending" className="mt-8">
                    <h2 id="pending" className="title">
                        Invitations
                    </h2>
                    <ul className="mt-4 divide-y divide-line-soft rounded-lg border border-line bg-card/60">
                        {invitations.map((i) => (
                            <li
                                key={i.id}
                                className="flex flex-wrap items-center gap-x-6 gap-y-2 px-4 py-3 text-[14px]"
                            >
                                <div className="min-w-48 flex-1">{i.email}</div>
                                <span className="text-ink-soft">{roleLabels[i.role]}</span>
                                <span className={`text-[13px] ${i.expired ? 'text-accent' : 'text-ink-muted'}`}>
                                    {i.expired ? 'Expired' : `Until ${formatDate(i.expiresAt)}`}
                                </span>
                                <button
                                    type="button"
                                    onClick={() =>
                                        router.delete(`/admin/staff/invitations/${i.id}`, { preserveScroll: true })
                                    }
                                    className="rounded-full px-3 py-1.5 text-ink-soft hover:bg-sunken"
                                >
                                    Cancel
                                </button>
                            </li>
                        ))}
                    </ul>
                </section>
            )}
        </AdminLayout>
    );
}

/** Shown once after inviting: the link, to send by WhatsApp if email is slow. */
function SentLink({ email, url }: { email: string; url: string }) {
    const [copied, setCopied] = useState(false);
    return (
        <div role="status" className="mt-5 rounded-md bg-sunken px-4 py-3 text-[13.5px]">
            <p>
                Invitation emailed to <span className="font-medium">{email}</span>. You can also send them this link.
                It's shown only now.
            </p>
            <div className="mt-2 flex flex-wrap items-center gap-2">
                <code className="min-w-0 flex-1 rounded bg-card px-2 py-1 font-mono text-[12px] break-all">{url}</code>
                <button
                    type="button"
                    onClick={() => void navigator.clipboard?.writeText(url).then(() => setCopied(true))}
                    className="rounded-full border border-line px-3 py-1 hover:bg-card"
                >
                    {copied ? 'Copied' : 'Copy link'}
                </button>
            </div>
        </div>
    );
}
