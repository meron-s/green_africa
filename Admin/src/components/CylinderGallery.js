import React, { useState, useEffect } from 'react';

/**
 * 3D Cylinder Carousel Gallery
 * Automatically rotates items in a continuous 3D circular cylinder every 1.5 seconds.
 */
export default function CylinderGallery({
  items = [],
  interval = 1500,
  className = '',
}) {
  const [activeIndex, setActiveIndex] = useState(0);
  const [isPaused, setIsPaused] = useState(false);

  useEffect(() => {
    if (items.length === 0 || isPaused) return;

    const timer = setInterval(() => {
      setActiveIndex((prev) => (prev + 1) % items.length);
    }, interval);

    return () => clearInterval(timer);
  }, [items.length, interval, isPaused]);

  if (!items || items.length === 0) return null;

  return (
    <div
      className={`relative w-full max-w-5xl mx-auto py-8 select-none ${className}`}
      onMouseEnter={() => setIsPaused(true)}
      onMouseLeave={() => setIsPaused(false)}
    >
      {/* 3D Stage Container */}
      <div
        className="relative h-[320px] sm:h-[380px] md:h-[430px] w-full flex items-center justify-center"
        style={{ perspective: '1200px' }}
      >
        {items.map((item, index) => {
          // Calculate relative position: 0 (center), 1 (right), 2 (left)
          const offset = (index - activeIndex + items.length) % items.length;

          let transformStyle = '';
          let opacity = 0.5;
          let zIndex = 10;
          let filter = 'brightness(0.65) blur(1px)';

          if (offset === 0) {
            // Front & Center
            transformStyle = 'translateX(0%) translateZ(80px) scale(1) rotateY(0deg)';
            opacity = 1;
            zIndex = 30;
            filter = 'brightness(1) blur(0px)';
          } else if (offset === 1) {
            // Right Side on Cylinder
            transformStyle = 'translateX(58%) translateZ(-60px) scale(0.82) rotateY(-28deg)';
            opacity = 0.7;
            zIndex = 20;
            filter = 'brightness(0.75) blur(0.5px)';
          } else if (offset === items.length - 1 || offset === 2) {
            // Left Side on Cylinder
            transformStyle = 'translateX(-58%) translateZ(-60px) scale(0.82) rotateY(28deg)';
            opacity = 0.7;
            zIndex = 20;
            filter = 'brightness(0.75) blur(0.5px)';
          } else {
            // Back/hidden
            transformStyle = 'translateX(0%) translateZ(-150px) scale(0.6) rotateY(180deg)';
            opacity = 0;
            zIndex = 0;
          }

          return (
            <div
              key={index}
              onClick={() => setActiveIndex(index)}
              className="absolute w-[280px] sm:w-[360px] md:w-[440px] h-[260px] sm:h-[320px] md:h-[370px] rounded-3xl overflow-hidden cursor-pointer shadow-2xl border-2 border-[#1B4332]/15 bg-[#1B4332]"
              style={{
                transform: transformStyle,
                opacity,
                zIndex,
                filter,
                transition: 'all 0.65s cubic-bezier(0.25, 1, 0.5, 1)',
                transformStyle: 'preserve-3d',
              }}
            >
              <img
                src={item.image}
                alt={item.title || `Gallery Item ${index + 1}`}
                className="w-full h-full object-cover"
              />

              {/* Overlay info */}
              <div className="absolute inset-0 bg-gradient-to-t from-[#1B4332]/90 via-[#1B4332]/30 to-transparent p-5 sm:p-6 flex flex-col justify-end text-left">
                {item.tag && (
                  <span className="inline-block px-3 py-1 mb-2 text-[11px] font-bold uppercase tracking-wider bg-[#1B4332] text-white rounded-full w-fit shadow-xs">
                    {item.tag}
                  </span>
                )}
                {item.title && (
                  <h4 className="text-lg sm:text-xl font-bold font-serif text-white tracking-tight leading-snug">
                    {item.title}
                  </h4>
                )}
                {item.caption && (
                  <p className="text-xs sm:text-sm text-white/80 line-clamp-2 mt-1 font-normal">
                    {item.caption}
                  </p>
                )}
              </div>
            </div>
          );
        })}
      </div>

      {/* Navigation Indicators & Speed Badge */}
      <div className="flex items-center justify-center gap-3 mt-4">
        {items.map((_, idx) => (
          <button
            key={idx}
            onClick={() => setActiveIndex(idx)}
            className={`h-2.5 rounded-full transition-all duration-500 cursor-pointer border-0 ${
              idx === activeIndex
                ? 'w-8 bg-[#1B4332]'
                : 'w-2.5 bg-[#1B4332]/25 hover:bg-[#1B4332]/50'
            }`}
            aria-label={`Go to slide ${idx + 1}`}
          />
        ))}
      </div>
    </div>
  );
}
