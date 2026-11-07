import React from "react";

/**
 * Modern Status Pill Badge matching reference table UI
 */
const StatusPill = ({ status, className = "" }) => {
  if (!status) return null;

  const normalized = String(status).trim().toLowerCase().replace(/[\s_-]+/g, "");

  let statusClass = "status-intransit";

  if (
    normalized.includes("delivered") ||
    normalized.includes("approved") ||
    normalized.includes("active") ||
    normalized.includes("paid") ||
    normalized.includes("completed") ||
    normalized.includes("open") ||
    normalized.includes("success")
  ) {
    statusClass = "status-delivered";
  } else if (
    normalized.includes("pickedup") ||
    normalized.includes("shipped") ||
    normalized.includes("processing") ||
    normalized.includes("inprogress") ||
    normalized.includes("verified")
  ) {
    statusClass = "status-pickedup";
  } else if (
    normalized.includes("intransit") ||
    normalized.includes("pending") ||
    normalized.includes("ordered") ||
    normalized.includes("outfordelivery") ||
    normalized.includes("waiting")
  ) {
    statusClass = "status-intransit";
  } else if (
    normalized.includes("reject") ||
    normalized.includes("cancel") ||
    normalized.includes("closed") ||
    normalized.includes("inactive") ||
    normalized.includes("block") ||
    normalized.includes("failed")
  ) {
    statusClass = "status-rejected";
  }

  return (
    <span className={`status-pill ${statusClass} ${className}`}>
      {status}
    </span>
  );
};

export default StatusPill;
