import React, { useState, useEffect, Suspense } from "react";
import { MenuFoldOutlined, MenuUnfoldOutlined } from "@ant-design/icons";
import {
  AiOutlineDashboard,
  AiOutlineShoppingCart,
  AiOutlineUser,
  AiOutlineBgColors,
  AiOutlineLogout,
  AiOutlineHome,
} from "react-icons/ai";
import { BsChatDots } from "react-icons/bs";
import { FaBell } from "react-icons/fa";

import { RiCouponLine } from "react-icons/ri";
import { ToastContainer } from "react-toastify";
import "react-toastify/dist/ReactToastify.css";
import { Link, Outlet, useNavigate, useLocation } from "react-router-dom";
import { ImBlog } from "react-icons/im";
import { RiAdvertisementLine } from "react-icons/ri";
import { SiCoinmarketcap } from "react-icons/si";
import { FaClipboardList, FaBloggerB } from "react-icons/fa";
import { SiBrandfolder } from "react-icons/si";
import { BiCategoryAlt } from "react-icons/bi";
import { TbCategoryPlus } from "react-icons/tb";
import { IoPricetagSharp } from "react-icons/io5";
import { ImPriceTags } from "react-icons/im";
import { Layout, Menu, Drawer, theme } from "antd";
import agriShopIcon from "../assets/agri-shop-icon.svg";
import agriShopLogo from "../assets/agri-shop-logo-horizontal.svg";
import { getMarketplaceUrl } from "../utils/baseUrl";
import "../styles/adminLayout.css";
const { Header, Sider, Content } = Layout;
const MainLayout = () => {
  const [collapsed, setCollapsed] = useState(false);
  const [mobileDrawerOpen, setMobileDrawerOpen] = useState(false);
  const [name, setName] = useState("");
  const [photoUrl, setPhotoUrl] = useState("");
  const [userRole, setUserRole] = useState("admin");
  const {
    token: { colorBgContainer },
  } = theme.useToken();
  const navigate = useNavigate();
  const location = useLocation();

  const syncUserData = () => {
    try {
      const user = JSON.parse(localStorage.getItem("user") || "null");
      setName(user?.firstname || user?.name || "Eliyas");
      setUserRole(String(user?.role || "admin").trim());
      const pic = user?.ProfilePicture || user?.profile_picture || user?.profilePicture;
      let url = "";
      if (Array.isArray(pic) && pic.length > 0) {
        url = pic[0]?.secure_url || pic[0]?.url || (typeof pic[0] === "string" ? pic[0] : "");
      } else if (pic && typeof pic === "object") {
        url = pic.secure_url || pic.url || "";
      } else if (typeof pic === "string") {
        url = pic;
      }
      setPhotoUrl(url);
    } catch (_) {}
  };

  useEffect(() => {
    syncUserData();
    window.addEventListener("userProfileUpdated", syncUserData);
    window.addEventListener("storage", syncUserData);
    return () => {
      window.removeEventListener("userProfileUpdated", syncUserData);
      window.removeEventListener("storage", syncUserData);
    };
  }, []);

  // SuperAdmins must never be hosted in the standard Admin Panel; redirect immediately
  useEffect(() => {
    try {
      const user = JSON.parse(localStorage.getItem("user") || "null");
      const role = String(user?.role || "").trim().toLowerCase();
      if (role === "superadmin") {
        navigate("/superAdmin", { replace: true });
      }
    } catch (_) {}
  }, [navigate]);

  const selectedKey = (() => {
    const raw = location.pathname.replace(/^\/admin\/?/, "");
    return raw ? raw.split("/")[0] : "";
  })();

  const menuItems = [
    {
      key: "/",
      icon: <AiOutlineHome className="fs-4" />,
      label: "Back to Home",
    },
    {
      key: "",
      icon: <AiOutlineDashboard className="fs-4" />,
      label: "Dashboard",
    },
    {
      key: "chat",
      icon: <BsChatDots className="fs-4" />,
      label: "Messages",
    },
    {
      key: "customers",
      icon: <AiOutlineUser className="fs-4" />,
      label: "Customers",
    },
    {
      key: "Catalog",
      icon: <AiOutlineShoppingCart className="fs-4" />,
      label: "Catalog",
      children: [
        {
          key: "product",
          icon: <AiOutlineShoppingCart className="fs-4" />,
          label: "Add Product",
        },
        {
          key: "list-product",
          icon: <AiOutlineShoppingCart className="fs-4" />,
          label: "Product List",
        },
        {
          key: "category",
          icon: <BiCategoryAlt className="fs-4" />,
          label: "Category",
        },
        {
          key: "list-category",
          icon: <BiCategoryAlt className="fs-4" />,
          label: "Category List",
        },
        {
          key: "subcategory",
          icon: <TbCategoryPlus className="fs-4" />,
          label: "Subcategory",
        },
        {
          key: "list-subcategory",
          icon: <TbCategoryPlus className="fs-4" />,
          label: "subcategory List",
        },
      ],
    },
    {
      key: "marketing",
      icon: <SiCoinmarketcap className="fs-4" />,
      label: "Marketing",
      children: [
        {
          key: "coupon",
          icon: <ImBlog className="fs-4" />,
          label: "Add Coupon",
        },
        {
          key: "coupon-list",
          icon: <RiCouponLine className="fs-4" />,
          label: "Coupon List",
        },
      ],
    },
    {
      key: "blogs",
      icon: <RiAdvertisementLine className="fs-4" />,
      label: "Ads",
      children: [
        {
          key: "blog",
          icon: <RiAdvertisementLine className="fs-4" />,
          label: "Post Ads",
        },
        {
          key: "blog-list",
          icon: <FaBloggerB className="fs-4" />,
          label: "Ad Lists",
        },
        {
          key: "blog-category",
          icon: <RiAdvertisementLine className="fs-4" />,
          label: "Add Ads Category",
        },
        {
          key: "blog-category-list",
          icon: <FaBloggerB className="fs-4" />,
          label: "Ads Category List",
        },
        {
          key: "blogSubcategory",
          icon: <TbCategoryPlus className="fs-4" />,
          label: "Add Ads Subcategory",
        },
        {
          key: "blog-subcategory-list",
          icon: <TbCategoryPlus className="fs-4" />,
          label: "Ads subcategory List",
        },
      ],
    },
    {
      key: "enquiries",
      icon: <FaClipboardList className="fs-4" />,
      label: "FAQ",
    },
    {
      key: "signout",
      icon: <AiOutlineLogout className="fs-4" />,
      label: "Sign Out",
    },
  ];

  /* ── Light sidebar brand header ── */
  const SidebarBrand = ({ showClose, onClose }) => (
    <div className="py-4 px-3 flex items-center justify-between border-b" style={{ background: '#FAFCFA', borderColor: '#E2E8E5' }}>
      <div className="flex items-center gap-3 min-w-0">
        <img 
          src={agriShopIcon} 
          alt="Green Africa Farm Logo" 
          className="w-10 h-10 object-contain rounded-xl flex-shrink-0" 
          style={{ boxShadow: '0 2px 8px rgba(11, 74, 45, 0.12)' }}
        />
        {!collapsed && (
          <div className="flex flex-col min-w-0">
            <div className="flex items-center gap-1.5">
              <span className="font-bold text-base tracking-tight truncate" style={{ color: '#0B4A2D' }}>Green Africa Farm</span>
            </div>
            <span className="text-[10px] font-semibold tracking-widest uppercase truncate" style={{ color: '#7A8F82' }}>
              Admin Panel
            </span>
          </div>
        )}
      </div>
      {showClose && (
        <button
          onClick={onClose}
          className="p-1.5 rounded-lg bg-transparent border-0 cursor-pointer flex items-center justify-center focus:outline-none hover:bg-[#EDF5EF] transition-colors"
          style={{ color: '#7A8F82' }}
          aria-label="Close menu"
        >
          <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M6 18L18 6M6 6l12 12" />
          </svg>
        </button>
      )}
    </div>
  );

  return (
    <Layout className="admin-shell min-h-screen" /* onContextMenu={(e) => e.preventDefault()} */>
      {/* Desktop Sider */}
      <Sider 
        trigger={null} 
        collapsible 
        collapsed={collapsed}
        className="hidden lg:block"
        style={{
          background: '#FAFCFA',
          borderRight: '1px solid #E2E8E5',
        }}
      >
        <SidebarBrand />
        <Menu
          theme="dark"
          mode="inline"
          selectedKeys={[selectedKey]}
          style={{
            background: '#FAFCFA',
            border: 'none',
          }}
          className="admin-sidebar-menu"
          onClick={({ key }) => {
            if (key === "signout") {
              localStorage.clear();
              window.location.reload();
            } else if (key === "/") {
              const homeUrl = getMarketplaceUrl();
              if (homeUrl && !homeUrl.includes(window.location.hostname) && !homeUrl.startsWith("/")) {
                window.open(homeUrl, "_blank", "noopener,noreferrer");
              } else {
                navigate("/");
              }
            } else {
              navigate(key);
            }
          }}
          items={menuItems}
        />
      </Sider>

      {/* Mobile Off-Canvas Drawer */}
      <Drawer
        placement="left"
        onClose={() => setMobileDrawerOpen(false)}
        open={mobileDrawerOpen}
        closable={false}
        styles={{ body: { padding: 0, background: '#FAFCFA', height: '100%' } }}
        width={280}
        className="mobile-admin-drawer lg:hidden"
      >
        <SidebarBrand showClose onClose={() => setMobileDrawerOpen(false)} />
        <Menu
          theme="dark"
          mode="inline"
          selectedKeys={[selectedKey]}
          style={{
            background: '#FAFCFA',
            border: 'none',
          }}
          className="admin-sidebar-menu flex-1 overflow-y-auto"
          onClick={({ key }) => {
            setMobileDrawerOpen(false);
            if (key === "signout") {
              localStorage.clear();
              window.location.reload();
            } else if (key === "/") {
              const homeUrl = getMarketplaceUrl();
              if (homeUrl && !homeUrl.includes(window.location.hostname) && !homeUrl.startsWith("/")) {
                window.open(homeUrl, "_blank", "noopener,noreferrer");
              } else {
                navigate("/");
              }
            } else {
              navigate(key);
            }
          }}
          items={menuItems}
        />
      </Drawer>
      <Layout className="site-layout" style={{ background: '#F5F7F6', minHeight: '100vh' }}>
        <Header
          className="flex justify-between items-center px-3 sm:px-6"
          style={{
            background: '#ffffff',
            borderBottom: '1px solid #E8ECE9',
            height: '64px',
            boxShadow: '0 1px 3px rgba(0,0,0,0.03)',
          }}
        >
          <div className="flex items-center gap-2 sm:gap-4 min-w-0">
            <button
              type="button"
              onClick={() => {
                if (typeof window !== 'undefined' && window.innerWidth < 1024) {
                  setMobileDrawerOpen(true);
                } else {
                  setCollapsed(!collapsed);
                }
              }}
              className="p-2 rounded-lg hover:bg-[#EDF5EF] transition-colors bg-transparent border-0 cursor-pointer flex items-center justify-center flex-shrink-0"
              style={{ color: '#0B4A2D' }}
              aria-label="Toggle navigation menu"
            >
              {React.createElement(
                collapsed ? MenuUnfoldOutlined : MenuFoldOutlined,
                {
                  className: "text-xl",
                  style: { color: '#0B4A2D' }
                }
              )}
            </button>
            <div className="flex items-center gap-1.5 sm:gap-2 text-xs sm:text-sm truncate">
              <span className="font-medium hidden xs:inline" style={{ color: '#7A8F82' }}>Admin</span>
              <span className="hidden xs:inline" style={{ color: '#c8d6cc' }}>/</span>
              <span className="font-bold truncate" style={{ color: '#0B4A2D' }}>Operations</span>
            </div>
          </div>
          <div className="flex gap-2 sm:gap-4 items-center flex-shrink-0">
            <a 
              href={getMarketplaceUrl()}
              target="_blank"
              rel="noopener noreferrer"
              className="flex items-center gap-1.5 hover:text-[#0B4A2D] transition-all text-xs sm:text-sm font-medium no-underline border rounded-full px-2.5 py-1 sm:px-4 sm:py-1.5 bg-white shadow-xs"
              style={{ color: '#3D5A4C', borderColor: '#E2E8E5' }}
              title="Open Customer Marketplace in new tab"
            >
              <span className="hidden sm:inline">Marketplace</span>
              <span className="sm:hidden font-semibold">Store</span>
              <svg className="w-3 h-3 sm:w-3.5 sm:h-3.5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M10 6H6a2 2 0 00-2 2v10a2 2 0 002 2h10a2 2 0 002-2v-4M14 4h6m0 0v6m0-6L10 14" />
              </svg>
            </a>
            <div className="relative">
              <button
                className="relative p-2 hover:bg-[#EDF5EF] rounded-lg transition-colors bg-transparent border-0 cursor-pointer flex items-center justify-center"
                style={{ color: '#5A7D66' }}
              >
                <FaBell size={18} />
                <span className="absolute top-1 right-1 w-2 h-2 rounded-full" style={{ background: '#1B7A4A' }}></span>
              </button>
            </div>
            <Link
              to="profile"
              className="cursor-pointer flex items-center gap-2 sm:gap-2.5 no-underline group"
              style={{ lineHeight: 'normal' }}
            >
              <div className="w-9 h-9 min-w-[36px] border-2 border-white rounded-full overflow-hidden flex items-center justify-center text-white font-bold text-sm shadow-sm flex-shrink-0" style={{ background: '#0B4A2D' }}>
                {photoUrl ? (
                  <img
                    src={photoUrl}
                    alt={name || "Admin"}
                    className="w-full h-full object-cover"
                    onError={() => setPhotoUrl("")}
                  />
                ) : (
                  name ? name.charAt(0).toUpperCase() : "A"
                )}
              </div>
              <div className="flex flex-col text-left" style={{ lineHeight: 1.2 }}>
                <div className="flex items-center gap-1">
                  <span className="text-xs sm:text-sm font-bold leading-tight group-hover:text-[#0B4A2D] transition-colors max-w-[80px] sm:max-w-none truncate" style={{ color: '#1a2e23' }}>
                    {name || "Eliyas"}
                  </span>
                  <svg className="w-3 h-3 hidden sm:block" style={{ color: '#7A8F82' }} fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M19 9l-7 7-7-7" />
                  </svg>
                </div>
                <span 
                  className="inline-block text-white rounded font-black uppercase text-center mt-0.5"
                  style={{
                    fontSize: '10px',
                    lineHeight: '1',
                    padding: '2px 6px',
                    letterSpacing: '0.06em',
                    width: 'fit-content',
                    background: String(userRole || '').trim().toLowerCase() === 'superadmin' ? '#0B4A2D' : '#1B7A4A',
                  }}
                >
                  {String(userRole || '').trim().toLowerCase() === 'superadmin' ? 'SUPER ADMIN' : 'ADMIN'}
                </span>
              </div>
            </Link>
          </div>
        </Header>
        <Content
          className="site-layout-content"
          style={{
            margin: "20px",
            padding: "24px",
            minHeight: 280,
            background: '#FFFFFF',
            borderRadius: '16px',
            border: '1px solid #E8ECE9',
            boxShadow: '0 1px 3px rgba(0,0,0,0.04), 0 4px 12px rgba(0,0,0,0.02)',
            overflowX: 'auto',
          }}
        >
          <ToastContainer
            position="top-right"
            autoClose={250}
            hideProgressBar={false}
            newestOnTop={true}
            closeOnClick
            rtl={false}
            pauseOnFocusLoss
            draggable
            theme="light"
          />
          <Suspense fallback={<div className="p-8 flex justify-center items-center min-h-[300px]"><div className="loader"></div></div>}>
            <Outlet />
          </Suspense>
        </Content>
      </Layout>
    </Layout>
  );
};
export default MainLayout;
