/** GAF UI V2 Ant Design theme — green / white / black / grey */
export const gafAntdTheme = {
  token: {
    colorPrimary: "#1B4332",
    colorInfo: "#2D6A4F",
    colorSuccess: "#2D6A4F",
    colorWarning: "#6B7280",
    colorError: "#B91C1C",
    colorLink: "#2D6A4F",
    borderRadius: 10,
    fontFamily: 'Inter, "Segoe UI", Roboto, system-ui, sans-serif',
    colorBgLayout: "#F3F7F4",
    colorBgContainer: "#FFFFFF",
    colorBorder: "#E5E7EB",
    colorText: "#111827",
    colorTextSecondary: "#6B7280",
  },
  components: {
    Button: {
      primaryShadow: "0 6px 16px rgba(27, 67, 50, 0.2)",
      controlHeight: 42,
      borderRadius: 10,
    },
    Menu: {
      darkItemBg: "#09130e",
      darkSubMenuItemBg: "#050b07",
      darkItemSelectedBg: "#1B4332",
    },
    Table: {
      headerBg: "#F3F4F6",
      rowHoverBg: "rgba(45, 106, 79, 0.06)",
    },
    Layout: {
      siderBg: "#09130e",
      headerBg: "#FFFFFF",
      bodyBg: "#F3F7F4",
    },
    Tag: {
      defaultBg: "#F3F4F6",
      defaultColor: "#111827",
    },
  },
};
