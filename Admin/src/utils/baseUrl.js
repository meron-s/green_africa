const resolveBaseUrl = () => {
  // If running in browser on Vercel (*.vercel.app), route via same-origin reverse-proxy (/api/)
  // defined in vercel.json. This completely prevents browser CORS blocking.
  if (
    typeof window !== "undefined" &&
    window.location &&
    window.location.hostname.endsWith(".vercel.app")
  ) {
    return "/api/";
  }

  return (
    (typeof import.meta !== "undefined" && import.meta.env && import.meta.env.VITE_REACT_APP_API_URL) ||
    (typeof process !== "undefined" && process.env && process.env.REACT_APP_API_URL) ||
    "http://localhost:4000/api/"
  );
};

export const base_url = resolveBaseUrl();

export const getMarketplaceUrl = () => {
  if (typeof import.meta !== "undefined" && import.meta.env && import.meta.env.VITE_MARKETPLACE_URL) {
    return import.meta.env.VITE_MARKETPLACE_URL;
  }
  if (typeof process !== "undefined" && process.env && process.env.REACT_APP_MARKETPLACE_URL) {
    return process.env.REACT_APP_MARKETPLACE_URL;
  }
  if (typeof window !== "undefined") {
    if (window.location.hostname === "localhost" || window.location.hostname === "127.0.0.1") {
      return `http://${window.location.hostname}:3000`;
    }
    if (window.location.origin) {
      return window.location.origin;
    }
  }
  return "https://green-africa-one.vercel.app";
};
