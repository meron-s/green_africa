import { Navigate } from "react-router-dom";

export const PrivateRoutes = ({ children, allowedRoles }) => {
  const user = JSON.parse(localStorage.getItem("user") || "null");

  if (!user || !user?.token) {
    return <Navigate to="/login" replace={true} />;
  }

  const role = String(user.role || "").trim().toLowerCase();

  if (allowedRoles && allowedRoles.length > 0) {
    const normalizedAllowed = allowedRoles.map((r) => String(r).trim().toLowerCase());
    if (!normalizedAllowed.includes(role)) {
      if (role === "superadmin") {
        return <Navigate to="/superAdmin" replace={true} />;
      }
      if (role === "admin") {
        return <Navigate to="/admin" replace={true} />;
      }
      localStorage.removeItem("user");
      return <Navigate to="/login" replace={true} />;
    }
  }

  return children;
};
