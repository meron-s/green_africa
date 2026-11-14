export const getDashboardBasePath = (user) => {
  const role =
    user?.role ||
    (() => {
      try {
        return JSON.parse(localStorage.getItem("user") || "null")?.role;
      } catch {
        return null;
      }
    })();

  if (role === "superAdmin") return "/superAdmin";
  return "/admin";
};

export const getRecordId = (item) => item?._id || item?.id || "";

export const isStaffRole = (user) => {
  const role = user?.role;
  return role === "admin" || role === "superAdmin";
};

export const isSuperAdminRole = (user) => {
  const role =
    user?.role ||
    (() => {
      try {
        return JSON.parse(localStorage.getItem("user") || "null")?.role;
      } catch {
        return null;
      }
    })();
  return String(role || "").toLowerCase() === "superadmin";
};
