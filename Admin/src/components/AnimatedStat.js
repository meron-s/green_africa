import React, { useState, useEffect, useRef } from 'react';

const COUNT_DURATION = 1800; // ms for count up
const HOLD_DURATION = 500;   // ms to hold at target value
const PAUSE_DURATION = 500;  // ms to pause at 0
const CYCLE_DURATION = COUNT_DURATION + HOLD_DURATION + PAUSE_DURATION; // 2800ms total loop

const AnimatedStat = ({ target = 0, suffix = '+', delay = 0, className = '' }) => {
  const [displayValue, setDisplayValue] = useState(0);
  const containerRef = useRef(null);
  const isVisibleRef = useRef(false);
  const startTimeRef = useRef(null);
  const rafRef = useRef(null);

  useEffect(() => {
    // Respect prefers-reduced-motion
    const prefersReducedMotion =
      typeof window !== 'undefined' &&
      window.matchMedia &&
      window.matchMedia('(prefers-reduced-motion: reduce)').matches;

    if (prefersReducedMotion) {
      setDisplayValue(target);
      return;
    }

    const updateCounter = (timestamp) => {
      if (!startTimeRef.current) {
        startTimeRef.current = timestamp;
      }

      const elapsed = timestamp - startTimeRef.current;

      if (elapsed < delay) {
        setDisplayValue(0);
      } else {
        const cycleElapsed = (elapsed - delay) % CYCLE_DURATION;

        if (cycleElapsed < COUNT_DURATION) {
          // Phase 1: Ease-out count up over ~1.8s
          const progress = cycleElapsed / COUNT_DURATION;
          const easeOut = 1 - Math.pow(1 - progress, 3); // cubic ease-out
          const current = Math.round(target * easeOut);
          setDisplayValue(current);
        } else if (cycleElapsed < COUNT_DURATION + HOLD_DURATION) {
          // Phase 2: Hold at final target value for ~0.5s
          setDisplayValue(target);
        } else {
          // Phase 3 & 4: Instant jump to 0 and pause at 0 for ~0.5s
          setDisplayValue(0);
        }
      }

      if (isVisibleRef.current) {
        rafRef.current = requestAnimationFrame(updateCounter);
      }
    };

    const startAnimation = () => {
      if (!rafRef.current) {
        startTimeRef.current = null;
        rafRef.current = requestAnimationFrame(updateCounter);
      }
    };

    const stopAnimation = () => {
      if (rafRef.current) {
        cancelAnimationFrame(rafRef.current);
        rafRef.current = null;
      }
    };

    // Use IntersectionObserver to run loop only when in viewport
    const observer = new IntersectionObserver(
      (entries) => {
        entries.forEach((entry) => {
          if (entry.isIntersecting) {
            isVisibleRef.current = true;
            startAnimation();
          } else {
            isVisibleRef.current = false;
            stopAnimation();
          }
        });
      },
      { threshold: 0.1 }
    );

    const currentEl = containerRef.current;
    if (currentEl) {
      observer.observe(currentEl);
    }

    return () => {
      stopAnimation();
      if (currentEl) {
        observer.unobserve(currentEl);
      }
      observer.disconnect();
    };
  }, [target, delay]);

  return (
    <span
      ref={containerRef}
      className={`tabular-nums inline-block ${className}`}
      style={{ fontVariantNumeric: 'tabular-nums' }}
    >
      {displayValue.toLocaleString()}
      {suffix}
    </span>
  );
};

export default AnimatedStat;
