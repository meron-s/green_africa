import React from "react";
import { Skeleton } from "antd";

const widths = ["72%", "88%", "62%", "80%", "54%", "76%"];

export const TableSkeleton = ({ columns = 5, rows = 8 }) => (
  <div className="data-skeleton" role="status" aria-label="Loading table data">
    <div
      className="data-skeleton__row data-skeleton__row--header"
      style={{ gridTemplateColumns: `repeat(${columns}, minmax(0, 1fr))` }}
    >
      {Array.from({ length: columns }).map((_, index) => (
        <Skeleton.Input key={index} active size="small" block />
      ))}
    </div>
    {Array.from({ length: rows }).map((_, rowIndex) => (
      <div
        className="data-skeleton__row"
        style={{ gridTemplateColumns: `repeat(${columns}, minmax(0, 1fr))` }}
        key={rowIndex}
      >
        {Array.from({ length: columns }).map((_, columnIndex) => (
          <Skeleton.Input
            key={columnIndex}
            active
            size="small"
            style={{ width: widths[(rowIndex + columnIndex) % widths.length] }}
          />
        ))}
      </div>
    ))}
    <span className="sr-only">Loading data</span>
  </div>
);

export const CardGridSkeleton = ({ cards = 8 }) => (
  <div
    className="skeleton-card-grid"
    role="status"
    aria-label="Loading cards"
  >
    {Array.from({ length: cards }).map((_, index) => (
      <div className="skeleton-card" key={index}>
        <Skeleton active title={{ width: "55%" }} paragraph={{ rows: 2 }} />
      </div>
    ))}
  </div>
);

export const PageSkeleton = ({ variant = "detail" }) => {
  if (variant === "dashboard") {
    return (
      <div className="page-skeleton" role="status" aria-label="Loading dashboard">
        <div className="skeleton-metrics">
          {Array.from({ length: 4 }).map((_, index) => (
            <div className="skeleton-card" key={index}>
              <Skeleton active title={{ width: "42%" }} paragraph={{ rows: 1 }} />
            </div>
          ))}
        </div>
        <div className="skeleton-chart">
          <Skeleton active title={{ width: "24%" }} paragraph={{ rows: 6 }} />
        </div>
      </div>
    );
  }

  return (
    <div className="page-skeleton" role="status" aria-label="Loading page">
      <Skeleton active title={{ width: "32%" }} paragraph={{ rows: 8 }} />
    </div>
  );
};

export default PageSkeleton;
