import React, { useId, useMemo } from 'react';

// Pseudo-random generator using a seed so the blob shape stays deterministic across renders
function pseudoRandom(seed) {
  let s = seed % 2147483647;
  if (s <= 0) s += 2147483646;
  return () => {
    s = (s * 16807) % 2147483647;
    return (s - 1) / 2147483646;
  };
}

/**
 * Reusable BlobImage component that applies an organic metaball/goo SVG mask
 * to crop any image into a connected irregular silhouette with smooth, crisp curves.
 */
export default function BlobImage({
  src,
  alt = 'Hero Image',
  className = '',
  seed = 42,
  numCircles = 8,
  irregularity = 0.35,
  blur = 26,
  shadow = '0 25px 50px -12px rgba(27, 67, 50, 0.22)',
  style = {},
}) {
  const uniqueId = useId().replace(/:/g, '');
  const filterId = `goo-filter-${uniqueId}`;
  const maskId = `blob-mask-${uniqueId}`;

  // Generate deterministic circle layout based on seed
  const circles = useMemo(() => {
    const rng = pseudoRandom(seed);
    const generated = [];

    // Core center base circle (larger coverage)
    generated.push({
      cx: 300 + (rng() - 0.5) * 30 * irregularity,
      cy: 300 + (rng() - 0.5) * 30 * irregularity,
      r: 210 + (rng() - 0.5) * 35,
    });

    // Outer ring of overlapping circles
    const ringCount = Math.max(5, numCircles - 2);
    for (let i = 0; i < ringCount; i++) {
      const angle = (i / ringCount) * 2 * Math.PI + (rng() - 0.5) * 0.4;
      const dist = 135 + (rng() - 0.5) * 70 * irregularity;
      const radius = 115 + (rng() - 0.5) * 45 * irregularity;

      generated.push({
        cx: 300 + Math.cos(angle) * dist,
        cy: 300 + Math.sin(angle) * dist,
        r: radius,
      });
    }

    // Additional organic bump circles
    const bumps = Math.max(2, Math.floor(numCircles / 3));
    for (let i = 0; i < bumps; i++) {
      const angle = rng() * 2 * Math.PI;
      const dist = 180 + (rng() - 0.5) * 50 * irregularity;
      const radius = 75 + (rng() - 0.5) * 30;

      generated.push({
        cx: 300 + Math.cos(angle) * dist,
        cy: 300 + Math.sin(angle) * dist,
        r: radius,
      });
    }

    return generated;
  }, [seed, numCircles, irregularity]);

  return (
    <div
      className={`relative w-full max-w-full flex items-center justify-center ${className}`}
      style={{
        filter: shadow ? `drop-shadow(${shadow})` : undefined,
        ...style,
      }}
    >
      <svg
        viewBox="0 0 600 600"
        className="w-full h-auto block select-none"
        xmlns="http://www.w3.org/2000/svg"
        xmlnsXlink="http://www.w3.org/1999/xlink"
      >
        <defs>
          {/* SVG Goo / Metaball Filter */}
          <filter id={filterId} x="-20%" y="-20%" width="140%" height="140%">
            <feGaussianBlur in="SourceGraphic" stdDeviation={blur} result="blur" />
            <feColorMatrix
              in="blur"
              mode="matrix"
              values="1 0 0 0 0  
                      0 1 0 0 0  
                      0 0 1 0 0  
                      0 0 0 24 -9"
              result="goo"
            />
            <feComposite in="SourceGraphic" in2="goo" operator="atop" />
          </filter>

          {/* SVG Mask applying the Goo Filter onto connected white circles */}
          <mask id={maskId} maskUnits="userSpaceOnUse" x="0" y="0" width="600" height="600">
            <g filter={`url(#${filterId})`}>
              {circles.map((c, idx) => (
                <circle
                  key={idx}
                  cx={c.cx}
                  cy={c.cy}
                  r={c.r}
                  fill="#ffffff"
                />
              ))}
            </g>
          </mask>
        </defs>

        {/* Cropped Image using the Mask */}
        <image
          href={src}
          xlinkHref={src}
          x="0"
          y="0"
          width="600"
          height="600"
          preserveAspectRatio="xMidYMid slice"
          mask={`url(#${maskId})`}
          className="transition-transform duration-700 ease-out hover:scale-105"
          style={{ transformOrigin: 'center center' }}
        >
          <title>{alt}</title>
        </image>
      </svg>
    </div>
  );
}
