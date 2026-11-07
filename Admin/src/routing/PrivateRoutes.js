import { Navigate } from "react-router-dom";

export const PrivateRoutes = ({ children, allowedRoles }) => {
  const user = JSON.parse(localStorage.getItem("user") || "null");

  if (!user || !user?.token) {
    return <Navigate to="/login" replace={true} />;
  }

  if (allowedRoles && allowedRoles.length > 0 && !allowedRoles.includes(user.role)) {
    const roleRedirectMap = {
      admin: "/admin",
      superAdmin: "/superAdmin",
    };
    const destination = roleRedirectMap[user.role];
    if (destination) {
      return <Navigate to={destination} replace={true} />;
    }
    localStorage.removeItem("user");
    return <Navigate to="/login" replace={true} />;
  }

  return children;
};
