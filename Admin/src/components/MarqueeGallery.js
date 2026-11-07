import React from 'react';

/**
 * MarqueeGallery — Smooth infinite horizontal scrolling gallery
 * Pure CSS animation, no JavaScript timers. Pauses on hover.
 */
export default function MarqueeGallery({ items = [], speed = 35, className = '' }) {
  if (!items || items.length === 0) return null;

  // Duplicate items for seamless infinite loop
  const allItems = [...items, ...items];

  return (
    <div className={`relative w-full overflow-hidden ${className}`}>
      {/* Gradient fade edges */}
      <div className="absolute left-0 top-0 bottom-0 w-20 sm:w-32 z-10 pointer-events-none"
        style={{ background: 'linear-gradient(to right, var(--marquee-bg, #ffffff), transparent)' }}
      />
      <div className="absolute right-0 top-0 bottom-0 w-20 sm:w-32 z-10 pointer-events-none"
        style={{ background: 'linear-gradient(to left, var(--marquee-bg, #ffffff), transparent)' }}
      />

      <div
        className="flex gap-6 py-4 marquee-track"
        style={{
          animation: `marquee-scroll ${speed}s linear infinite`,
          width: 'max-content',
        }}
      >
        {allItems.map((item, idx) => (
          <div
            key={idx}
            className="group relative flex-shrink-0 w-[300px] sm:w-[360px] md:w-[420px] h-[220px] sm:h-[260px] md:h-[300px] rounded-2xl overflow-hidden cursor-pointer"
            style={{
              boxShadow: '0 8px 30px -5px rgba(0,0,0,0.12)',
            }}
          >
            <img
              src={item.image}
              alt={item.title || `Gallery item ${idx + 1}`}
              className="w-full h-full object-cover transition-transform duration-700 ease-out group-hover:scale-110"
            />

            {/* Overlay */}
            <div className="absolute inset-0 bg-gradient-to-t from-black/80 via-black/20 to-transparent opacity-70 group-hover:opacity-90 transition-opacity duration-500" />

            {/* Content */}
            <div className="absolute inset-0 flex flex-col justify-end p-5 sm:p-6">
              {item.tag && (
                <span className="inline-block w-fit px-3 py-1 mb-2 text-[10px] font-bold uppercase tracking-widest bg-white/15 backdrop-blur-sm text-white rounded-full border border-white/20">
                  {item.tag}
                </span>
              )}
              {item.title && (
                <h4 className="text-base sm:text-lg font-bold text-white tracking-tight leading-snug" style={{ fontFamily: "'Playfair Display', serif" }}>
                  {item.title}
                </h4>
              )}
              {item.caption && (
                <p className="text-xs sm:text-sm text-white/70 line-clamp-2 mt-1 font-normal">
                  {item.caption}
                </p>
              )}
            </div>
          </div>
        ))}
      </div>

      <style>{`
        @keyframes marquee-scroll {
          0% { transform: translateX(0); }
          100% { transform: translateX(-50%); }
        }
        .marquee-track:hover {
          animation-play-state: paused;
        }
      `}</style>
    </div>
  );
}
