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
  if (typeof window !== "undefined" && window.location) {
    if (window.location.hostname === "localhost" || window.location.hostname === "127.0.0.1") {
      return `http://${window.location.hostname}:3000`;
    }
    if (window.location.origin && !window.location.origin.includes("green-africa-farm.vercel.app")) {
      return window.location.origin;
    }
  }

  const rawEnvUrl =
    (typeof import.meta !== "undefined" && import.meta.env && import.meta.env.VITE_MARKETPLACE_URL) ||
    (typeof process !== "undefined" && process.env && process.env.REACT_APP_MARKETPLACE_URL) ||
    "";

  if (rawEnvUrl && !rawEnvUrl.includes("green-africa-farm.vercel.app")) {
    return rawEnvUrl;
  }

  return "https://green-africa-one.vercel.app";
};
