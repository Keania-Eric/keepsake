import { forwardRef, useEffect, useRef, useState } from 'react';
import type { CSSProperties } from 'react';

import type { Book } from './content';

const COVER_RATIO = 0.796; // cover art width / height
const SPINE_RATIO = 0.175; // spine width / height

/** A book as a 3D box centred on its middle: cover in front, spine on the
 *  left, page block on the right. rotateY(90deg) turns the spine to face out. */
export function BookBox({ book, height, style }: { book: Book; height: number; style?: CSSProperties }) {
    const w = height * COVER_RATIO;
    const d = height * SPINE_RATIO;
    const face = (width: number, extra: CSSProperties): CSSProperties => ({
        width,
        height,
        left: (w - width) / 2,
        top: 0,
        ...extra,
    });
    return (
        <div className="lp-book" style={{ width: w, height, ...style }}>
            <div
                className="cover"
                style={{ ...face(w, {}), backgroundImage: `url(${book.cover})`, transform: `translateZ(${d / 2}px)` }}
            />
            <div
                className="spine"
                style={{
                    ...face(d, {}),
                    backgroundImage: `url(${book.spine})`,
                    transform: `rotateY(-90deg) translateZ(${w / 2}px)`,
                }}
            />
            <div className="pages" style={{ ...face(d, {}), transform: `rotateY(90deg) translateZ(${w / 2}px)` }} />
            <div
                className="top"
                style={{
                    width: w,
                    height: d,
                    left: 0,
                    top: (height - d) / 2,
                    transform: `rotateX(90deg) translateZ(${height / 2}px)`,
                }}
            />
        </div>
    );
}

export const bookWidth = (height: number) => height * COVER_RATIO;

interface ShelfProps {
    books: Book[];
    size: number; // height of the tallest book, px
    live: boolean; // auto-advance once the story has landed
    hideFirst?: boolean; // the story's flying book stands in for book 1
}

/** Seven books, one face out. Tap a spine to turn it out (0.5 s); when idle
 *  for 7 s the shelf advances every 3.2 s. */
export const Shelf = forwardRef<HTMLButtonElement, ShelfProps>(function Shelf(
    { books, size, live, hideFirst = false },
    firstSlot,
) {
    const [active, setActive] = useState(0);
    const lastTap = useRef(0);

    useEffect(() => {
        if (!live) {
            setActive(0); // the story's book lands in slot 1
        }
    }, [live]);

    useEffect(() => {
        if (!live || matchMedia('(prefers-reduced-motion: reduce)').matches) {
            return;
        }
        const timer = setInterval(() => {
            if (Date.now() - lastTap.current >= 7000) {
                setActive((i) => (i + 1) % books.length);
            }
        }, 3200);
        return () => clearInterval(timer);
    }, [live, books.length]);

    const book = books[active];
    const plank = books.reduce(
        (sum, b, i) => sum + (i === active ? bookWidth(size * b.height) : size * b.height * SPINE_RATIO),
        24,
    );
    return (
        <div>
            <div className="lp-shelf" style={{ height: size }}>
                {books.map((b, i) => {
                    const h = size * b.height;
                    const out = i === active;
                    return (
                        <button
                            type="button"
                            key={b.title}
                            ref={i === 0 ? firstSlot : undefined}
                            className="lp-slot"
                            aria-label={out ? `${b.title}, facing out` : `Turn out ${b.title}`}
                            aria-pressed={out}
                            style={{ width: out ? bookWidth(h) : h * SPINE_RATIO, height: h }}
                            onClick={() => {
                                lastTap.current = Date.now();
                                setActive(i);
                            }}
                        >
                            <BookBox
                                book={b}
                                height={h}
                                style={{
                                    left: `calc(50% - ${bookWidth(h) / 2}px)`,
                                    // Keep the facing side flush with the shelf front.
                                    transform: out
                                        ? `translateZ(${(-h * SPINE_RATIO) / 2}px) rotateY(0deg)`
                                        : `translateZ(${-bookWidth(h) / 2}px) rotateY(90deg)`,
                                    visibility: hideFirst && i === 0 ? 'hidden' : 'visible',
                                }}
                            />
                        </button>
                    );
                })}
            </div>
            <div className="lp-plank mx-auto" style={{ width: plank, maxWidth: '100%' }} />
            <div className="mt-8 text-center" aria-live="polite">
                <p className="serif text-[30px] leading-[39px]">{book.title}</p>
                <p className="lp-note mt-1">No. {String(active + 1).padStart(3, '0')} on the shelf. Tap a spine.</p>
            </div>
        </div>
    );
});
