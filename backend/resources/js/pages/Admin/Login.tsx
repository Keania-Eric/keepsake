import { Form } from '@inertiajs/react';

import Field from '@/components/Field';
import AuthCard from '@/layouts/AuthCard';

/** Staff sign-in. Admins invite the team; `laravel staff:add` makes the first admin. */
export default function Login() {
    return (
        <AuthCard title="Sign in" heading="Sign in">
            <Form action="/admin/login" method="post" resetOnError={['password']} className="mt-8 space-y-6">
                {({ errors, processing }) => (
                    <>
                        <Field id="contact" label="Email" error={errors.contact}>
                            <input
                                id="contact"
                                type="email"
                                name="contact"
                                autoComplete="username"
                                required
                                autoFocus
                                className="field"
                            />
                        </Field>
                        <Field id="password" label="Password" error={errors.password}>
                            <input
                                id="password"
                                type="password"
                                name="password"
                                autoComplete="current-password"
                                required
                                className="field"
                            />
                        </Field>
                        <label className="flex items-center gap-2 text-sm text-ink-soft">
                            <input type="checkbox" name="remember" value="1" className="accent-ink" />
                            Keep me signed in on this computer
                        </label>
                        <button
                            type="submit"
                            disabled={processing}
                            className="h-12 w-full rounded-full bg-ink text-[15px] font-medium text-on-ink disabled:opacity-50"
                        >
                            {processing ? 'Signing in…' : 'Sign in'}
                        </button>
                    </>
                )}
            </Form>
        </AuthCard>
    );
}
