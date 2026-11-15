import { Navigate, useLocation } from "react-router-dom";

export const OpenRoutes = ({ children }) => {
  const location = useLocation();
  let user = null;
  try {
    user = JSON.parse(localStorage.getItem("user") || "null");
  } catch (e) {
    localStorage.removeItem("user");
  }

  // If visiting /login:
  if (location.pathname === "/login") {
    // If already logged in with a valid staff role, redirect to their dashboard
    if (user?.token) {
      const role = String(user.role || "").trim().toLowerCase();
      if (role === "superadmin") {
        return <Navigate to="/superAdmin" replace={true} />;
      }
      if (role === "admin") {
        return <Navigate to="/admin" replace={true} />;
      }
      // If user has a stale session from non-staff role (e.g. merchant/user), clear it so they can log in as staff
      localStorage.removeItem("user");
    }
    return children;
  }

  return children;
};
