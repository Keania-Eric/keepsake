import { Form } from '@inertiajs/react';
import { useState } from 'react';

import Field from '@/components/Field';
import Card from '@/components/orders/Card';

export interface Delivery {
    isGift: boolean;
    name: string;
    phone: string;
    address: string;
    city: string;
    note: string;
    hidePrice: boolean;
}

/** Where the order goes; staff may change it, as the customer can, until it ships. */
export default function DeliveryCard({
    orderId,
    delivery,
    editable,
}: {
    orderId: string;
    delivery: Delivery;
    editable: boolean;
}) {
    const [editing, setEditing] = useState(false);

    return (
        <Card title={delivery.isGift ? 'Deliver to (a gift)' : 'Deliver to'}>
            {editing ? (
                <Form
                    action={`/admin/orders/${orderId}/delivery`}
                    method="patch"
                    options={{ preserveScroll: true }}
                    onSuccess={() => setEditing(false)}
                    className="space-y-3"
                >
                    {({ processing, errors }) => (
                        <>
                            {(
                                [
                                    ['name', delivery.isGift ? 'Recipient' : 'Name', delivery.name],
                                    ['phone', 'Phone', delivery.phone],
                                    ['address', 'Address', delivery.address],
                                    ['city', 'City, State', delivery.city],
                                ] as const
                            ).map(([key, label, value]) => (
                                <Field key={key} id={`delivery-${key}`} label={label} error={errors[key]}>
                                    <input
                                        id={`delivery-${key}`}
                                        name={key}
                                        defaultValue={value}
                                        required
                                        className="field"
                                    />
                                </Field>
                            ))}
                            <p className="text-[12.5px] text-ink-muted">
                                Free for the customer; the price and arrival day stay. It shows in the history.
                            </p>
                            <div className="flex gap-2">
                                <button
                                    type="submit"
                                    disabled={processing}
                                    className="rounded-full bg-ink px-5 py-2.5 text-[14px] text-on-ink disabled:opacity-60"
                                >
                                    Save address
                                </button>
                                <button
                                    type="button"
                                    onClick={() => setEditing(false)}
                                    className="rounded-full px-4 py-2.5"
                                >
                                    Cancel
                                </button>
                            </div>
                        </>
                    )}
                </Form>
            ) : (
                <>
                    <p className="font-medium">{delivery.name}</p>
                    <p className="mt-1 whitespace-pre-line text-ink-soft">
                        {delivery.address}
                        {'\n'}
                        {delivery.city}
                    </p>
                    <a href={`tel:${delivery.phone}`} className="mt-2 inline-block underline-offset-4 hover:underline">
                        {delivery.phone}
                    </a>
                    {delivery.note && (
                        <p className="mt-3 rounded-md bg-sunken px-3 py-2 text-ink-soft">“{delivery.note}”</p>
                    )}
                    {delivery.isGift && delivery.hidePrice && (
                        <p className="mt-3 text-[13px] text-accent">Gift: leave the price off the packing slip.</p>
                    )}
                    {editable && (
                        <button
                            type="button"
                            onClick={() => setEditing(true)}
                            className="mt-3 block text-[13px] text-ink-soft underline underline-offset-4"
                        >
                            Change address
                        </button>
                    )}
                </>
            )}
        </Card>
    );
}
