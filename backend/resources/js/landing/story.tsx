import { useEffect, useRef, useState } from 'react';

import { books, features, hero, kicker, shelf } from './content';
import type { ScreenName } from './content';
import { StoreBadges } from './parts';
import type { Stores } from './parts';
import { Phone, Screens, useDemo, useReducedMotion } from './phone';
import { BookBox, Shelf, bookWidth } from './shelf';

// The scroll story in viewport heights (Figma developer notes, 111:2450).
const HERO_END = 0.8;
const FEATURE_LEN = 0.85;
const FEATURES_END = HERO_END + FEATURE_LEN * features.length;
const SHRINK = [4.35, 4.7] as const;
const TURN = [4.7, 5.1] as const;
const BOOK = [5.1, 5.55] as const;
const LAND = [5.55, 5.95] as const;
const SHELF_IN = [5.45, 5.9] as const;
const END = LAND[1] + 0.9;

type Range = readonly [number, number];
const seg = (p: number, [a, b]: Range) => Math.min(1, Math.max(0, (p - a) / (b - a)));
const lerp = (a: number, b: number, t: number) => a + (b - a) * t;

interface Geometry {
    W: number;
    V: number;
    w: number; // phone width
    H: number; // phone height
    heroTop: number;
    featureTop: number;
    F: number; // book height while it turns
    shelf: number; // tallest book on the shelf
}

function geometry(W: number, V: number, heroBottom: number): Geometry {
    const desktop = W >= 1100;
    const pad = desktop ? 56 : W >= 640 ? 40 : 20;
    let w = desktop ? Math.min(380, W * 0.26) : W < 640 ? Math.min(W * 0.72, 300) : 340;
    if (!desktop) {
        w = Math.min(w, ((V - 230) * 390) / 844);
    }
    const H = (w * 844) / 390;
    return {
        W,
        V,
        w,
        H,
        heroTop: Math.max(heroBottom + 28, V * 0.4),
        featureTop: desktop ? Math.max(84, (V - H) / 2) : 76,
        F: Math.min(V * 0.46, 400),
        shelf: Math.round(Math.min((W - 2 * pad) / 1.85, V * 0.34, 320)),
    };
}

interface View {
    demo: boolean;
    feature: number; // -1 when no caption shows
    shelf: boolean;
    landed: boolean;
}

/** One sticky 100vh stage: the phone travels down, shows the app, turns
 *  into a book and lands on the shelf. */
export function Story({ stores }: { stores: Stores }) {
    const reduced = useReducedMotion();
    const story = useRef<HTMLDivElement>(null);
    const stage = useRef<HTMLDivElement>(null);
    const bg = useRef<HTMLDivElement>(null);
    const heroEl = useRef<HTMLDivElement>(null);
    const phone = useRef<HTMLDivElement>(null);
    const flyer = useRef<HTMLDivElement>(null);
    const shadow = useRef<HTMLDivElement>(null);
    const shelfLayer = useRef<HTMLDivElement>(null);
    const slot = useRef<HTMLButtonElement>(null);
    const [geo, setGeo] = useState<Geometry | null>(null);
    const [view, setView] = useState<View>({ demo: true, feature: -1, shelf: false, landed: false });
    const demo = useDemo(view.demo, reduced);

    useEffect(() => {
        const measure = () => {
            const s = stage.current;
            const h = heroEl.current;
            if (!s || !h) {
                return;
            }
            const g = geometry(s.clientWidth, s.clientHeight, h.offsetTop + h.offsetHeight);
            s.style.setProperty('--phone-w', `${g.w}px`);
            setGeo(g);
        };
        measure();
        void document.fonts?.ready.then(measure);
        window.addEventListener('resize', measure);
        return () => window.removeEventListener('resize', measure);
    }, []);

    useEffect(() => {
        if (!geo) {
            return;
        }
        const g = geo;
        // Reduced motion: every move becomes a cut between its two states.
        const ease = reduced ? (t: number) => (t < 0.5 ? 0 : 1) : (t: number) => t * t * (3 - 2 * t);
        let frame = 0;

        const tick = () => {
            frame = 0;
            const el = { story: story.current, stage: stage.current, phone: phone.current, flyer: flyer.current };
            if (!el.story || !el.stage || !el.phone || !el.flyer) {
                return;
            }
            const p = Math.max(0, -el.story.getBoundingClientRect().top / g.V);
            const cx = g.W / 2;
            const flipCy = g.V * 0.52;
            const tShrink = ease(seg(p, SHRINK));
            const tLand = ease(seg(p, LAND));
            const bump = reduced ? 0 : Math.sin(Math.PI * seg(p, [TURN[0], BOOK[1]]));
            const lift = -0.04 * g.V * bump;
            const tilt = 7 * bump;

            const top = lerp(g.heroTop, g.featureTop, ease(seg(p, [0.15, HERO_END])));
            const cy = lerp(top + g.H / 2, flipCy, tShrink);
            const scale = lerp(1, g.F / g.H, tShrink);
            el.phone.style.transform = `translate3d(${cx - g.w / 2}px, ${cy - g.H / 2 + lift}px, 0) scale(${scale}) rotateX(${tilt}deg) rotateY(${-90 * ease(seg(p, TURN))}deg)`;
            el.phone.style.visibility = p < BOOK[0] ? 'visible' : 'hidden';

            const st = el.stage.getBoundingClientRect();
            const r = slot.current?.getBoundingClientRect();
            const tx = r ? r.left - st.left + r.width / 2 : cx;
            const ty = r ? r.bottom - st.top - g.shelf / 2 : flipCy;
            const bw = bookWidth(g.F);
            const fx = lerp(cx, tx, tLand);
            const fy = lerp(flipCy, ty, tLand) + lift;
            el.flyer.style.transform = `translate3d(${fx - bw / 2}px, ${fy - g.F / 2}px, 0) scale(${lerp(1, g.shelf / g.F, tLand)}) rotateX(${tilt}deg) rotateY(${90 * (1 - ease(seg(p, BOOK)))}deg)`;
            el.flyer.style.visibility = p >= BOOK[0] && p < LAND[1] ? 'visible' : 'hidden';

            if (shadow.current) {
                shadow.current.style.width = `${bw * 1.1}px`;
                shadow.current.style.opacity = String(0.6 * bump);
                shadow.current.style.transform = `translate3d(${cx - bw * 0.55}px, ${flipCy + g.F / 2 + 8}px, 0)`;
            }
            if (bg.current) {
                bg.current.style.opacity = String(1 - seg(p, [0.6, 1]));
            }
            if (heroEl.current) {
                const out = seg(p, [0.1, 0.5]);
                heroEl.current.style.opacity = String(1 - out);
                heroEl.current.style.transform = `translateY(${-40 * out}px)`;
                heroEl.current.style.visibility = out >= 1 ? 'hidden' : 'visible';
            }
            if (shelfLayer.current) {
                shelfLayer.current.style.opacity = String(seg(p, SHELF_IN));
            }

            const next: View = {
                demo: p < HERO_END,
                feature:
                    p >= 0.75 && p < FEATURES_END
                        ? Math.min(features.length - 1, Math.max(0, Math.floor((p - HERO_END) / FEATURE_LEN)))
                        : -1,
                shelf: p >= SHELF_IN[0],
                landed: p >= LAND[1],
            };
            setView((v) =>
                v.demo === next.demo && v.feature === next.feature && v.shelf === next.shelf && v.landed === next.landed
                    ? v
                    : next,
            );
        };
        const onScroll = () => {
            if (!frame) {
                frame = requestAnimationFrame(tick);
            }
        };
        tick();
        window.addEventListener('scroll', onScroll, { passive: true });
        return () => {
            window.removeEventListener('scroll', onScroll);
            cancelAnimationFrame(frame);
        };
    }, [geo, reduced]);

    const screen: ScreenName | 'pick' = view.demo
        ? demo.screen
        : view.feature >= 0
          ? features[view.feature].screen
          : 'preview';
    const V = geo?.V ?? 0;

    return (
        <div ref={story} className="lp-story" style={{ height: geo ? (END + 1) * V : '780vh' }}>
            <span id="how" className="lp-anchor" style={{ top: (HERO_END + 0.1) * V }} />
            <span id="shelf" className="lp-anchor" style={{ top: LAND[1] * V }} />
            <div ref={stage} className="lp-stage">
                <div ref={bg} className="lp-bg" />

                <div ref={heroEl} className="lp-hero wrap">
                    <h1 className="serif text-[46px] leading-[1.3] sm:text-[60px] min-[1100px]:text-[72px]">
                        {hero.title}
                    </h1>
                    <p className="mx-auto mt-3 max-w-[600px] text-[16px] leading-[1.3] text-[#6B6862] min-[1100px]:text-[19px]">
                        {hero.lead}
                    </p>
                    <StoreBadges stores={stores} className="mt-6 flex flex-col items-center" />
                </div>

                <div className="lp-feats" style={{ opacity: view.feature >= 0 ? 1 : 0 }}>
                    <p className="lp-kicker">{kicker}</p>
                    {features.map((f, i) => (
                        <article key={f.screen} className={`lp-feat${view.feature === i ? ' on' : ''}`}>
                            <h3 className="serif">
                                {f.title.map((line) => (
                                    <span key={line}>{line} </span>
                                ))}
                            </h3>
                            <p>{f.body}</p>
                        </article>
                    ))}
                </div>

                <div
                    ref={shelfLayer}
                    className="lp-shelf-layer wrap"
                    style={{ pointerEvents: view.shelf ? 'auto' : 'none' }}
                >
                    <h2 className="serif text-[clamp(34px,11vw,44px)] leading-[1.3] min-[1100px]:text-[86px] min-[1100px]:leading-[1.1]">
                        {shelf.title}
                    </h2>
                    <p className="mx-auto mt-3 max-w-[470px] text-[15px] leading-[1.35] text-[#6B6862] min-[1100px]:text-[18px]">
                        {shelf.lead}
                    </p>
                    {geo && (
                        <div className="mt-6 w-full sm:mt-10">
                            <Shelf
                                ref={slot}
                                books={books}
                                size={geo.shelf}
                                live={view.landed}
                                hideFirst={!view.landed}
                            />
                        </div>
                    )}
                </div>

                <div className="lp-3d">
                    <Phone ref={phone}>
                        <Screens show={screen} demo={demo} />
                    </Phone>
                    <div ref={shadow} className="lp-shadow" />
                    <div ref={flyer} className="lp-flyer">
                        {geo && <BookBox book={books[0]} height={geo.F} />}
                    </div>
                </div>
            </div>
        </div>
    );
}
