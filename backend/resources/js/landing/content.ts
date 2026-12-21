// Copy and art for the landing page (Figma "Landing Page" 111:203).
// Images come from mobile/tool/landing_assets.py.
import buildEnd from '../../images/landing/screen_build_end.webp';
import buildMiddle from '../../images/landing/screen_build_middle.webp';
import buildStart from '../../images/landing/screen_build_start.webp';
import cover from '../../images/landing/screen_cover.webp';
import edit from '../../images/landing/screen_edit.webp';
import gift from '../../images/landing/screen_gift.webp';
import home from '../../images/landing/screen_home.webp';
import preview from '../../images/landing/screen_preview.webp';
import track from '../../images/landing/screen_track.webp';

export const screens = { buildStart, buildMiddle, buildEnd, preview, edit, cover, track, gift, home };
export type ScreenName = keyof typeof screens;

export const hero = {
    title: 'Too many photos. None on your shelf.',
    lead: 'Keepsake turns the best of your camera roll into a printed photo book, delivered to your door.',
};

export const kicker = 'The whole book happens in the app.';

export interface Feature {
    screen: ScreenName;
    title: string[]; // desktop lines
    body: string;
}

export const features: Feature[] = [
    {
        screen: 'edit',
        title: ['Change', 'anything.', 'Or nothing.'],
        body: 'Swap a layout, move a photo, write a caption. Every page is yours to edit, and it’s fine to leave it as it is.',
    },
    {
        screen: 'cover',
        title: ['A cover you’d', 'leave out.'],
        body: 'Five cover styles. Softcover with your photo on the front, or linen hardcover with your title.',
    },
    {
        screen: 'track',
        title: ['Follow it to', 'your door.'],
        body: 'See your book move from our Lagos bindery to your door, with a peek at it on the press.',
    },
    {
        screen: 'gift',
        title: ['Make one', 'for someone.'],
        body: 'Mark it as a gift and add a note. It arrives wrapped, with your note on top.',
    },
];

export const shelf = {
    title: 'Every year gets a spine.',
    lead: 'December, a road trip, a wedding, her 21st. Each book is numbered, so your shelf keeps count.',
};

export const getApp = {
    title: 'Get the app.',
    lead: 'Your first book takes about five minutes. Your camera roll has been waiting longer.',
    footer: ['Keepsake, Lagos 2026', 'Printed photo books from your phone'],
};

export const almostReady = 'The app is almost ready. Store links go live at launch.';

const art = import.meta.glob<string>('../../images/landing/{cover,spine}_*.webp', { eager: true, import: 'default' });
const image = (kind: 'cover' | 'spine', slug: string) => art[`../../images/landing/${kind}_${slug}.webp`];

export interface Book {
    title: string;
    cover: string;
    spine: string;
    height: number; // relative to the tallest
}

// Placeholder covers except Detty December (design note). Heights follow the spine art.
export const books: Book[] = [
    ['detty_december', 'Detty December', 1],
    ['uni_final_year', 'Uni Final Year', 0.89],
    ['besties_21st', 'Bestie’s 21st', 0.95],
    ['abuja_roadtrip', 'Abuja Roadtrip', 0.84],
    ['eko_bridge_nights', 'Eko Bridge Nights', 0.93],
    ['flytime_fest', 'Flytime Fest', 0.86],
    ['owambe_season', 'Owambe Season', 0.8],
].map(([slug, title, height]) => ({
    title: title as string,
    cover: image('cover', slug as string),
    spine: image('spine', slug as string),
    height: height as number,
}));

const photos = import.meta.glob<string>('../../images/landing/photo_*.webp', { eager: true, import: 'default' });
export const demoPhotos = Object.keys(photos)
    .sort()
    .map((k) => photos[k]);
