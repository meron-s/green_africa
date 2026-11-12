export const base_url =
  (typeof import.meta !== "undefined" && import.meta.env && import.meta.env.VITE_REACT_APP_API_URL) ||
  (typeof process !== "undefined" && process.env && process.env.REACT_APP_API_URL) ||
  "http://localhost:4000/api/";

export const getMarketplaceUrl = () => {
  if (typeof import.meta !== "undefined" && import.meta.env && import.meta.env.VITE_MARKETPLACE_URL) {
    return import.meta.env.VITE_MARKETPLACE_URL;
  }
  if (typeof process !== "undefined" && process.env && process.env.REACT_APP_MARKETPLACE_URL) {
    return process.env.REACT_APP_MARKETPLACE_URL;
  }
  if (typeof window !== "undefined" && (window.location.hostname === "localhost" || window.location.hostname === "127.0.0.1")) {
    return `http://${window.location.hostname}:3000`;
  }
  return "https://green-africa-farm.vercel.app";
};
