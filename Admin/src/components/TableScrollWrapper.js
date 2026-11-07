import React, { useRef, useState, useEffect, useCallback } from 'react';
import { FaChevronLeft, FaChevronRight, FaArrowsAltH } from 'react-icons/fa';
import '../styles/customTable.css';

/**
 * TableScrollWrapper - Adds visible, intuitive horizontal scrolling controls
 * above and below wide tables across Super Admin, Admin, and Merchant portals.
 */
const TableScrollWrapper = ({ children, title = "" }) => {
  const containerRef = useRef(null);
  const topTrackRef = useRef(null);
  const [canScrollLeft, setCanScrollLeft] = useState(false);
  const [canScrollRight, setCanScrollRight] = useState(false);
  const [scrollProgress, setScrollProgress] = useState(0);
  const [isScrollable, setIsScrollable] = useState(false);

  const getScrollElement = useCallback(() => {
    if (!containerRef.current) return null;
    const antdContent =
      containerRef.current.querySelector('.ant-table-content') ||
      containerRef.current.querySelector('.ant-table-body') ||
      containerRef.current.querySelector('.ant-table-container');
    return antdContent || containerRef.current;
  }, []);

  const updateScrollState = useCallback(() => {
    const el = getScrollElement();
    if (!el) return;
    const { scrollLeft, scrollWidth, clientWidth } = el;
    const maxScroll = scrollWidth - clientWidth;
    const scrollable = maxScroll > 5;
    
    setIsScrollable(scrollable);
    setCanScrollLeft(scrollLeft > 5);
    setCanScrollRight(scrollLeft < maxScroll - 5);

    if (maxScroll > 0) {
      setScrollProgress(Math.min(1, Math.max(0, scrollLeft / maxScroll)));
    } else {
      setScrollProgress(0);
    }
  }, [getScrollElement]);

  useEffect(() => {
    const el = getScrollElement();
    if (!el) return;

    updateScrollState();
    el.addEventListener('scroll', updateScrollState, { passive: true });
    window.addEventListener('resize', updateScrollState);

    let observer = null;
    if (typeof ResizeObserver !== 'undefined') {
      observer = new ResizeObserver(() => {
        updateScrollState();
      });
      observer.observe(el);
    }

    // Check periodically for asynchronous table loads
    const interval = setInterval(updateScrollState, 800);

    return () => {
      el.removeEventListener('scroll', updateScrollState);
      window.removeEventListener('resize', updateScrollState);
      if (observer) observer.disconnect();
      clearInterval(interval);
    };
  }, [getScrollElement, updateScrollState]);

  const handleScroll = (direction) => {
    const el = getScrollElement();
    if (!el) return;
    const scrollAmount = Math.max(el.clientWidth * 0.45, 260);
    const targetScroll = direction === 'left' ? el.scrollLeft - scrollAmount : el.scrollLeft + scrollAmount;
    el.scrollTo({ left: targetScroll, behavior: 'smooth' });
  };

  const handleTrackClick = (e) => {
    const track = e.currentTarget;
    const rect = track.getBoundingClientRect();
    const clickX = e.clientX - rect.left;
    const percentage = clickX / rect.width;
    const el = getScrollElement();
    if (!el) return;
    const maxScroll = el.scrollWidth - el.clientWidth;
    el.scrollTo({ left: percentage * maxScroll, behavior: 'smooth' });
  };

  const ScrollerBar = ({ position = 'top' }) => (
    <div 
      className={`table-scroller-bar table-scroller-bar-${position} flex items-center justify-between gap-2 px-3 py-2 bg-gradient-to-r from-emerald-950/5 via-slate-50 to-emerald-950/5 border border-emerald-900/15 rounded-lg select-none ${
        position === 'top' ? 'mb-2.5' : 'mt-2.5'
      }`}
    >
      <div className="flex items-center gap-1.5 min-w-0">
        <FaArrowsAltH className="text-[#1B4332] text-sm flex-shrink-0" />
        <span className="text-xs font-bold text-[#1B4332] tracking-wide truncate">
          {title ? `${title} Scroller` : "Table Scroller"}
        </span>
        {isScrollable && (
          <span className="hidden sm:inline-block text-[10px] text-gray-500 font-medium ml-1">
            ({Math.round(scrollProgress * 100)}%)
          </span>
        )}
      </div>

      {/* Progress Track (Clickable to jump) */}
      <div 
        onClick={handleTrackClick}
        className="flex-1 max-w-xs h-2 bg-slate-200 rounded-full overflow-hidden cursor-pointer relative mx-2 hidden xs:block hover:bg-slate-300 transition-colors"
        title="Click to jump scroll position"
      >
        <div 
          className="h-full bg-gradient-to-r from-[#1B4332] to-[#1B4332] rounded-full transition-all duration-150"
          style={{ width: `${Math.max(12, scrollProgress * 100)}%` }}
        />
      </div>

      {/* Action Buttons */}
      <div className="flex items-center gap-1.5 flex-shrink-0">
        <button
          type="button"
          onClick={() => handleScroll('left')}
          disabled={!canScrollLeft}
          className={`flex items-center gap-1 px-3 py-1 rounded-md text-xs font-bold border transition-all cursor-pointer ${
            canScrollLeft
              ? 'bg-[#1B4332] text-white border-[#1B4332] hover:bg-[#2D6A4F] shadow-xs active:scale-95'
              : 'bg-slate-100 text-slate-400 border-slate-200 cursor-not-allowed opacity-60'
          }`}
          title="Scroll Left"
          aria-label="Scroll table left"
        >
          <FaChevronLeft className="text-[10px]" />
          <span>Left</span>
        </button>

        <button
          type="button"
          onClick={() => handleScroll('right')}
          disabled={!canScrollRight}
          className={`flex items-center gap-1 px-3 py-1 rounded-md text-xs font-bold border transition-all cursor-pointer ${
            canScrollRight
              ? 'bg-[#1B4332] text-white border-[#1B4332] hover:bg-[#2D6A4F] shadow-xs active:scale-95'
              : 'bg-slate-100 text-slate-400 border-slate-200 cursor-not-allowed opacity-60'
          }`}
          title="Scroll Right"
          aria-label="Scroll table right"
        >
          <span>Right</span>
          <FaChevronRight className="text-[10px]" />
        </button>
      </div>
    </div>
  );

  return (
    <div className="table-scroll-wrapper relative w-full overflow-hidden">
      <ScrollerBar position="top" />
      <div ref={containerRef} className="table-scroll-inner w-full overflow-x-auto">
        {children}
      </div>
      <ScrollerBar position="bottom" />
    </div>
  );
};

export default TableScrollWrapper;
