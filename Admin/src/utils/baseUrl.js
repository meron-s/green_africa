export const base_url =
  (typeof import.meta !== "undefined" && import.meta.env && import.meta.env.VITE_REACT_APP_API_URL) ||
  (typeof process !== "undefined" && process.env && process.env.REACT_APP_API_URL) ||
  "http://localhost:4000/api/";
