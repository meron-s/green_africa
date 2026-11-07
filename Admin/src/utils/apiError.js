/** Readable message from axios / RTK unwrap rejections. */
export const getApiErrorMessage = (error, fallback = "Something went wrong!") => {
  if (!error) return fallback;
  if (typeof error === "string") return error;
  if (typeof error === "object") {
    const data = error.response?.data ?? error.data;
    if (typeof data === "string" && data.trim()) return data;
    if (data?.message) return data.message;
    if (error.message) return error.message;
  }
  return fallback;
};

export const getAuthToken = (getState) => {
  const fromState = getState?.()?.auth?.user?.token;
  if (fromState) return fromState;
  try {
    return JSON.parse(localStorage.getItem("user") || "null")?.token || null;
  } catch {
    return null;
  }
};
