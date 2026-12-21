import { Form, Head } from '@inertiajs/react';

import Field from '@/components/Field';
import AdminLayout from '@/layouts/AdminLayout';

interface Props {
    contact: { whatsapp: string; phone: string; hours: string; replyTime: string };
}

/** How customers reach us from the app's Help sheet (15b). */
export default function Settings({ contact }: Props) {
    return (
        <AdminLayout title="Settings">
            <Head title="Settings · Keepsake Admin" />
            <p className="eyebrow text-ink-muted">The app's Help sheet</p>
            <h1 className="display mt-2">Settings</h1>

            <Form action="/admin/settings" method="patch" options={{ preserveScroll: true }} className="mt-6 max-w-xl">
                {({ processing, errors }) => (
                    <section className="space-y-5 rounded-lg border border-line bg-card/60 p-5">
                        <h2 className="title">How customers reach us</h2>
                        <Field
                            id="whatsapp"
                            label="WhatsApp number"
                            error={errors.whatsapp}
                            hint="With the country code: +2348012345678. Leave empty to hide “Chat on WhatsApp”."
                        >
                            <input
                                id="whatsapp"
                                name="whatsapp"
                                type="tel"
                                defaultValue={contact.whatsapp}
                                className="field"
                            />
                        </Field>
                        <Field id="replyTime" label="Under “Chat on WhatsApp”" error={errors.replyTime}>
                            <input
                                id="replyTime"
                                name="replyTime"
                                defaultValue={contact.replyTime}
                                required
                                maxLength={60}
                                className="field"
                            />
                        </Field>
                        <Field
                            id="phone"
                            label="Phone number"
                            error={errors.phone}
                            hint="Leave empty to hide “Call us”."
                        >
                            <input id="phone" name="phone" type="tel" defaultValue={contact.phone} className="field" />
                        </Field>
                        <Field id="hours" label="Under “Call us”" error={errors.hours}>
                            <input
                                id="hours"
                                name="hours"
                                defaultValue={contact.hours}
                                required
                                maxLength={60}
                                className="field"
                            />
                        </Field>
                        <button
                            type="submit"
                            disabled={processing}
                            className="h-12 w-full rounded-full bg-ink text-[15px] font-medium text-on-ink disabled:opacity-50"
                        >
                            Save
                        </button>
                    </section>
                )}
            </Form>
        </AdminLayout>
    );
}
