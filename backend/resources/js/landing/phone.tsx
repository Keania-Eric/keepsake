import { forwardRef, useEffect, useState } from 'react';
import type { CSSProperties, ReactNode } from 'react';

import { demoPhotos, screens } from './content';
import type { ScreenName } from './content';

/** An iPhone-like frame: titanium band, black bezel, Dynamic Island, glass,
 *  and a titanium side with keys that shows when it turns. */
export const Phone = forwardRef<HTMLDivElement, { children: ReactNode; className?: string; style?: CSSProperties }>(
    function Phone({ children, className = '', style }, ref) {
        return (
            <div ref={ref} className={`lp-phone ${className}`} style={style} aria-hidden="true">
                <div className="side" />
                <div className="face">
                    <div className="bezel">
                        <div className="screen">
                            {children}
                            <div className="island" />
                            <div className="glass" />
                        </div>
                    </div>
                </div>
            </div>
        );
    },
);

export function useReducedMotion() {
    const [reduced, setReduced] = useState(false);
    useEffect(() => {
        const query = matchMedia('(prefers-reduced-motion: reduce)');
        const update = () => setReduced(query.matches);
        update();
        query.addEventListener('change', update);
        return () => query.removeEventListener('change', update);
    }, []);
    return reduced;
}

interface DemoStep {
    screen: ScreenName | 'pick';
    ticked: number;
    pressed?: boolean;
    ms: number;
}

// Hero loop: 4 photos picked (first at 900 ms, then every 520 ms) → Make my
// book → the build → the finished book → again.
const STEPS: DemoStep[] = [
    { screen: 'pick', ticked: 0, ms: 900 },
    { screen: 'pick', ticked: 1, ms: 520 },
    { screen: 'pick', ticked: 2, ms: 520 },
    { screen: 'pick', ticked: 3, ms: 520 },
    { screen: 'pick', ticked: 4, ms: 700 },
    { screen: 'pick', ticked: 4, pressed: true, ms: 250 },
    { screen: 'buildStart', ticked: 4, ms: 1100 },
    { screen: 'buildMiddle', ticked: 4, ms: 1100 },
    { screen: 'buildEnd', ticked: 4, ms: 1100 },
    { screen: 'preview', ticked: 4, ms: 3000 },
];
const STILL = STEPS.findIndex((s) => s.screen === 'buildEnd');

export function useDemo(running: boolean, reduced: boolean): DemoStep {
    const [step, setStep] = useState(0);
    useEffect(() => {
        if (!running || reduced) {
            setStep(0);
            return;
        }
        const timer = setTimeout(() => setStep((s) => (s + 1) % STEPS.length), STEPS[step].ms);
        return () => clearTimeout(timer);
    }, [running, reduced, step]);
    return STEPS[reduced ? STILL : step];
}

const PICK_ORDER = [0, 1, 4, 6];

function PickScreen({ on, ticked, pressed }: { on: boolean; ticked: number; pressed: boolean }) {
    return (
        <div className={`lp-pick${on ? ' on' : ''}`}>
            <header>
                Your photos <span>{ticked} selected</span>
            </header>
            <div className="grid">
                {demoPhotos.map((src, i) => {
                    const n = PICK_ORDER.indexOf(i);
                    const picked = n >= 0 && n < ticked;
                    return (
                        <div key={src} className="tile" style={{ backgroundImage: `url(${src})` }}>
                            <i className={`tick${picked ? ' on' : ''}`}>{picked ? n + 1 : ''}</i>
                        </div>
                    );
                })}
            </div>
            <div className={`make${pressed ? ' pressed' : ''}`}>Make my book</div>
        </div>
    );
}

/** Every screen the story's phone shows, stacked; only `show` is visible. */
export function Screens({ show, demo }: { show: ScreenName | 'pick'; demo: DemoStep }) {
    return (
        <>
            {(Object.keys(screens) as ScreenName[]).map((name) => (
                <img
                    key={name}
                    className={`shot${show === name ? ' on' : ''}`}
                    src={screens[name]}
                    alt=""
                    decoding="async"
                />
            ))}
            <PickScreen on={show === 'pick'} ticked={demo.ticked} pressed={!!demo.pressed} />
        </>
    );
}
