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
  console.warn("⚠️ Chat authentication failed or token expired. Redirecting to login...");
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

export const getSocketTargetUrl = () => {
  if (typeof import.meta !== "undefined" && import.meta.env && import.meta.env.VITE_SOCKET_URL) {
    return import.meta.env.VITE_SOCKET_URL.replace(/\/+$/, "");
  }
  if (base_url.startsWith("http")) {
    return base_url.replace(/\/api\/?$/, "");
  }
  if (typeof import.meta !== "undefined" && import.meta.env && import.meta.env.VITE_REACT_APP_API_URL) {
    return import.meta.env.VITE_REACT_APP_API_URL.replace(/\/api\/?$/, "");
  }
  return "https://api-green-africa-farmi.diredawarashotel.com";
};

export const getChatSocket = () => {
  const token = getAuthToken();
  if (!token) return null;

  if (socket && activeToken === token) {
    if (!socket.connected) {
      socket.connect();
    }
    return socket;
  }

  if (socket) {
    socket.disconnect();
  }

  activeToken = token;
  const socketTarget = getSocketTargetUrl();

  console.log("🔌 Initializing Socket.IO client pointing to:", socketTarget);

  socket = io(socketTarget, {
    auth: { token },
    extraHeaders: {
      Authorization: `Bearer ${token}`,
    },
    // Direct websocket transport avoids CORS preflight blockage on cross-origin Vercel deployments
    transports: ["websocket"],
    upgrade: false,
    reconnection: true,
    reconnectionAttempts: 25,
    reconnectionDelay: 1000,
    reconnectionDelayMax: 5000,
    timeout: 10000,
  });

  socket.on("connect", () => {
    console.log("✅ Socket.IO connected successfully! ID:", socket.id);
  });

  socket.on("disconnect", (reason) => {
    console.warn("⚠️ Socket.IO disconnected. Reason:", reason);
    if (reason === "io server disconnect") {
      // Reconnect manually if server dropped
      socket.connect();
    }
  });

  socket.on("connect_error", (error) => {
    console.error("❌ Socket.IO connect error:", error.message);
    if (error.message?.toLowerCase().includes("auth")) {
      handleChatAuthFailure();
    }
  });

  socket.on("reconnect", (attempt) => {
    console.log(`🔄 Socket.IO reconnected successfully after attempt ${attempt}`);
  });

  socket.on("reconnect_error", (error) => {
    console.warn("⚠️ Socket.IO reconnect error:", error.message);
  });

  return socket;
};

export const isSocketConnected = () => {
  return !!(socket && socket.connected);
};

export const disconnectChatSocket = () => {
  if (socket) {
    socket.disconnect();
  }
  socket = undefined;
  activeToken = undefined;
};
