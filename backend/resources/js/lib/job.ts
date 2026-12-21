/** Shapes and wording for the job sheet (handlers/adminorderjobs). */

export interface Adjust {
    zoom: number;
    offset_x: number;
    offset_y: number;
    quarter_turns: number;
    flipped: boolean;
    fit: boolean;
}

export interface JobFile {
    name: string;
    soft: boolean;
    keptAnyway: boolean;
    byHand: boolean;
    missing: boolean;
    adjust: Adjust;
}

export interface JobPage {
    number: number;
    chapter: string;
    layout: string;
    heading: string;
    caption: string;
    place: string;
    style: string;
    photos: JobFile[];
    empty: number;
}

export const layoutLabels: Record<string, string> = {
    title: 'Title page',
    full_bleed: 'Full bleed',
    gallery: 'Gallery',
    pair: 'Pair',
    grid: 'Grid of 4',
    text: 'Text page',
};

/** The crop the customer chose, for a photo cropped by hand. */
export function describeCrop(a: Adjust): string {
    const parts: string[] = [];
    if (a.fit) parts.push('whole photo, not filled');
    if (a.zoom > 1.001) parts.push(`zoom ${a.zoom.toFixed(2)}×`);
    if (Math.abs(a.offset_x) > 0.001 || Math.abs(a.offset_y) > 0.001) {
        const pct = (v: number) => `${Math.round(Math.abs(v) * 100)}%`;
        const moves = [
            a.offset_x !== 0 && `${pct(a.offset_x)} ${a.offset_x > 0 ? 'right' : 'left'}`,
            a.offset_y !== 0 && `${pct(a.offset_y)} ${a.offset_y > 0 ? 'down' : 'up'}`,
        ].filter(Boolean);
        parts.push(`moved ${moves.join(', ')}`);
    }
    const turns = ((a.quarter_turns % 4) + 4) % 4;
    if (turns) parts.push(`turned ${turns * 90}° clockwise`);
    if (a.flipped) parts.push('mirrored');

    return parts.length ? parts.join(', ') : 'as shot, filling the slot';
}
