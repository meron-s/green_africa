/**
 * Date and timezone utilities for Green Africa Farm Admin
 * Ensures all UTC timestamps are correctly parsed and converted to the user's local browser timezone.
 */

export const parseUtcDate = (date) => {
  if (!date) return null;
  if (date instanceof Date) return isNaN(date.getTime()) ? null : date;
  let str = String(date).trim();
  if (!str) return null;

  // Replace space with T if applicable
  if (str.includes(" ") && !str.includes("T")) {
    str = str.replace(" ", "T");
  }

  // If no timezone offset or Z is provided, treat string as UTC
  if (!str.endsWith("Z") && !str.includes("+") && !/-\d\d:?\d\d$/.test(str)) {
    str += "Z";
  }

  const parsed = new Date(str);
  return isNaN(parsed.getTime()) ? new Date(date) : parsed;
};

/**
 * Formats a timestamp into a 12-hour local time string (e.g. "03:40 PM")
 */
export const formatLocalTime = (date) => {
  const d = parseUtcDate(date);
  if (!d || isNaN(d.getTime())) return "";
  return d.toLocaleTimeString("en-US", {
    hour: "2-digit",
    minute: "2-digit",
  });
};

/**
 * Formats a timestamp for chat lists (e.g. "03:40 PM", "Yesterday", "Wed", "Nov 19")
 */
export const formatSmartDate = (date) => {
  const messageDate = parseUtcDate(date);
  if (!messageDate || isNaN(messageDate.getTime())) return "";

  const now = new Date();
  const isSameDay =
    now.getFullYear() === messageDate.getFullYear() &&
    now.getMonth() === messageDate.getMonth() &&
    now.getDate() === messageDate.getDate();

  if (isSameDay) {
    return messageDate.toLocaleTimeString("en-US", {
      hour: "2-digit",
      minute: "2-digit",
    });
  }

  const yesterday = new Date(now);
  yesterday.setDate(now.getDate() - 1);
  const isYesterday =
    yesterday.getFullYear() === messageDate.getFullYear() &&
    yesterday.getMonth() === messageDate.getMonth() &&
    yesterday.getDate() === messageDate.getDate();

  if (isYesterday) {
    return "Yesterday";
  }

  const diffTime = Math.abs(now - messageDate);
  const diffDays = Math.floor(diffTime / (1000 * 60 * 60 * 24));
  if (diffDays < 7) {
    return messageDate.toLocaleDateString("en-US", { weekday: "short" });
  }

  return messageDate.toLocaleDateString("en-US", {
    month: "short",
    day: "numeric",
  });
};
