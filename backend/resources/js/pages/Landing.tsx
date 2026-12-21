import '../landing/objects.css';
import '../landing/landing.css';
import '../landing/chrome.css';

import { useEffect, useRef, useState } from 'react';

import home from '../../images/landing/screen_home.webp';
import { getApp } from '../landing/content';
import { Nav, StoreBadges } from '../landing/parts';
import type { Stores } from '../landing/parts';
import { Phone } from '../landing/phone';
import { Story } from '../landing/story';

/** The public home page (Figma "Landing Page" 111:203). */
export default function Landing({ stores }: { stores: Stores }) {
    const dark = useRef<HTMLDivElement>(null);
    const [navOnDark, setNavOnDark] = useState(false);

    useEffect(() => {
        const el = dark.current;
        if (!el) {
            return;
        }
        // The nav turns light while it sits over the black "Get the app" block.
        const observer = new IntersectionObserver(([entry]) => setNavOnDark(entry.isIntersecting), {
            rootMargin: '0px 0px -92% 0px',
        });
        observer.observe(el);
        return () => observer.disconnect();
    }, []);

    return (
        <div id="top" className="lp">
            <Nav stores={stores} dark={navOnDark} />
            <main>
                <Story stores={stores} />

                <section id="get-app" className="pt-[76px] min-[1100px]:pt-[140px]" aria-labelledby="get-app-title">
                    <div ref={dark} className="lp-get">
                        <div className="wrap grid gap-10 min-[1100px]:grid-cols-[1fr_auto] min-[1100px]:gap-16">
                            <div className="pt-16 min-[1100px]:pt-[196px]">
                                <h2
                                    id="get-app-title"
                                    className="serif text-[66px] leading-[1.3] min-[1100px]:text-[144px] min-[1100px]:leading-[1]"
                                >
                                    {getApp.title}
                                </h2>
                                <p className="lead mt-4 max-w-[440px] text-[16px] leading-[1.3] min-[1100px]:mt-8 min-[1100px]:text-[19px]">
                                    {getApp.lead}
                                </p>
                                <StoreBadges stores={stores} light className="mt-8" />
                            </div>
                            <div className="h-[380px] overflow-hidden min-[1100px]:mr-[74px] min-[1100px]:h-[620px] min-[1100px]:pt-[120px]">
                                <Phone className="static">
                                    <img className="shot on" src={home} alt="" loading="lazy" decoding="async" />
                                </Phone>
                            </div>
                        </div>
                        <footer className="wrap flex flex-col gap-2 border-t border-white/10 py-6 sm:flex-row sm:justify-between">
                            {getApp.footer.map((line) => (
                                <span key={line}>{line}</span>
                            ))}
                        </footer>
                    </div>
                </section>
            </main>
        </div>
    );
}
