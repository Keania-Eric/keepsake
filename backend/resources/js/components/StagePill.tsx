import { stageLabels } from '@/lib/format';

/** An order's stage, or "Awaiting payment" before it's paid. */
export default function StagePill({ status, stage }: { status: string; stage: string | null }) {
    if (status !== 'paid') {
        return (
            <span className="rounded-full bg-sunken px-2.5 py-1 whitespace-nowrap text-ink-muted">
                Awaiting payment
            </span>
        );
    }
    const tone =
        stage === 'delivered'
            ? 'bg-sage/20 text-ink'
            : stage === 'shipping'
              ? 'bg-sand/60 text-ink'
              : 'bg-accent-tint text-accent';
    return (
        <span className={`rounded-full px-2.5 py-1 whitespace-nowrap ${tone}`}>
            {stageLabels[stage ?? ''] ?? stage}
        </span>
    );
}
