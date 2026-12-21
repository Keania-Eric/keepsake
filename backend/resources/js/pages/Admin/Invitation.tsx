import { Form, Link } from '@inertiajs/react';

import Field from '@/components/Field';
import AuthCard from '@/layouts/AuthCard';
import type { Role } from '@/types';

type Props = { valid: false } | { valid: true; email: string; role: Role; token: string };

/** Joining the team from an invitation link. */
export default function Invitation(props: Props) {
    if (!props.valid) {
        return (
            <AuthCard title="Invitation" heading="This link has expired">
                <p className="mt-4 text-ink-soft">
                    It was used already, cancelled, or is more than a week old. Ask an admin to invite you again.
                </p>
                <Link href="/admin/login" className="mt-6 inline-block underline underline-offset-4">
                    Sign in instead
                </Link>
            </AuthCard>
        );
    }

    return (
        <AuthCard title="Join the team" heading="Join the team">
            <p className="mt-3 text-[14px] text-ink-soft">
                You're joining as {props.role === 'admin' ? 'an admin' : 'staff'}. You'll sign in with{' '}
                <span className="text-ink">{props.email}</span>.
            </p>
            <Form
                action={`/admin/invitations/${props.token}`}
                method="post"
                resetOnError={['password', 'password_confirmation']}
                className="mt-6 space-y-6"
            >
                {({ errors, processing }) => (
                    <>
                        <input type="hidden" name="username" value={props.email} autoComplete="username" />
                        <Field id="name" label="Your name" error={errors.name}>
                            <input id="name" name="name" autoComplete="name" required autoFocus className="field" />
                        </Field>
                        <Field
                            id="password"
                            label="Choose a password"
                            error={errors.password}
                            hint="At least 12 characters."
                        >
                            <input
                                id="password"
                                type="password"
                                name="password"
                                autoComplete="new-password"
                                required
                                minLength={12}
                                className="field"
                            />
                        </Field>
                        <Field id="password_confirmation" label="Type it again" error={errors.password_confirmation}>
                            <input
                                id="password_confirmation"
                                type="password"
                                name="password_confirmation"
                                autoComplete="new-password"
                                required
                                className="field"
                            />
                        </Field>
                        <button
                            type="submit"
                            disabled={processing}
                            className="h-12 w-full rounded-full bg-ink text-[15px] font-medium text-on-ink disabled:opacity-50"
                        >
                            {processing ? 'Joining…' : 'Join and sign in'}
                        </button>
                    </>
                )}
            </Form>
        </AuthCard>
    );
}
