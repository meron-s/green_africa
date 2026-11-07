export const getConfig = () => {
  try {
    const raw = localStorage.getItem("user");
    const user = raw ? JSON.parse(raw) : null;
    const token = user?.token || "";
    return {
      headers: {
        Authorization: token ? `Bearer ${token}` : "",
        Accept: "application/json",
      },
    };
  } catch (e) {
    return {
      headers: {
        Accept: "application/json",
      },
    };
  }
};

export const config = {
  get headers() {
    try {
      const raw = localStorage.getItem("user");
      const user = raw ? JSON.parse(raw) : null;
      const token = user?.token || "";
      return {
        Authorization: token ? `Bearer ${token}` : "",
        Accept: "application/json",
      };
    } catch (e) {
      return { Accept: "application/json" };
    }
  },
};
