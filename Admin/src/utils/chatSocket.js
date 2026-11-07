import { io } from "socket.io-client";
import { base_url } from "./baseUrl";

let socket;
let activeToken;
let authFailureHandled = false;

export const getStoredUser = () => {
  try {
    const raw = localStorage.getItem("user");
    return raw ? JSON.parse(raw) : null;
  } catch {
    return null;
  }
};

const decodeJwtPayload = (token) => {
  try {
    const payload = token.split(".")[1];
    if (!payload) return null;
    const base64 = payload.replace(/-/g, "+").replace(/_/g, "/");
    return JSON.parse(window.atob(base64));
  } catch {
    return null;
  }
};

export const isTokenExpired = (token) => {
  const payload = decodeJwtPayload(token);
  if (!payload?.exp) return false;
  return payload.exp * 1000 <= Date.now();
};

export const handleChatAuthFailure = () => {
  if (authFailureHandled) return;
  authFailureHandled = true;
  localStorage.removeItem("user");
  disconnectChatSocket();
  if (window.location.pathname !== "/login") {
    window.location.assign("/login");
  }
};

export const getAuthToken = () => {
  const token = getStoredUser()?.token || "";
  if (token && isTokenExpired(token)) {
    handleChatAuthFailure();
    return "";
  }
  return token;
};

export const getCurrentUserId = () => {
  const user = getStoredUser();
  return String(user?._id || user?.id || user?.userId || "");
};

export const getChatSocket = () => {
  const token = getAuthToken();
  if (!token) return null;

  if (socket && activeToken === token) return socket;

  if (socket) socket.disconnect();

  activeToken = token;
  socket = io(base_url.replace(/\/api\/?$/, ""), {
    auth: { token },
    transports: ["polling", "websocket"],
    reconnection: true,
    reconnectionAttempts: 5,
    reconnectionDelay: 1000,
  });

  socket.on("connect_error", (error) => {
    if (error.message?.toLowerCase().includes("auth")) {
      handleChatAuthFailure();
    }
  });

  return socket;
};

export const disconnectChatSocket = () => {
  if (socket) socket.disconnect();
  socket = undefined;
  activeToken = undefined;
};
