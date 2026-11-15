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

import { RiCouponLine } from "react-icons/ri";
import { ToastContainer } from "react-toastify";
import "react-toastify/dist/ReactToastify.css";
import { Link } from "react-router-dom";
import { Outlet } from "react-router-dom";
import { ImBlog } from "react-icons/im";
import { RiAdvertisementLine } from "react-icons/ri";
import { SiCoinmarketcap } from "react-icons/si";
import { FaClipboardList, FaBloggerB } from "react-icons/fa";
import { SiBrandfolder } from "react-icons/si";
import { BiCategoryAlt } from "react-icons/bi";
import { TbCategoryPlus } from "react-icons/tb";
import { IoPricetagSharp } from "react-icons/io5";
import { ImPriceTags } from "react-icons/im";
import { FaPlusSquare } from "react-icons/fa";
import { FaBoxOpen } from "react-icons/fa";
import { FaCommentDots } from "react-icons/fa";
import { FaStarHalfAlt } from "react-icons/fa";
import { AiOutlinePhone } from "react-icons/ai";
import { BsChatDots } from "react-icons/bs";
import { FaUserShield, FaExclamationTriangle, FaHandsHelping, FaMoneyCheckAlt, FaChartLine, FaDollarSign, FaBook } from "react-icons/fa";
import { FaUserTie } from "react-icons/fa";
import { FaBell } from "react-icons/fa";

import axios from "axios";
import { Layout, Menu, Drawer, theme } from "antd";
import { useNavigate } from "react-router-dom";
import agriShopIcon from "../assets/agri-shop-icon.svg";
import agriShopLogo from "../assets/agri-shop-logo-horizontal.svg";
import { base_url, getMarketplaceUrl } from "../utils/baseUrl";
import { getAuthToken, getChatSocket, getCurrentUserId, handleChatAuthFailure } from "../utils/chatSocket";
import "../styles/adminLayout.css";
const { Header, Sider, Content } = Layout;
const MerchantMainLayout = () => {
  const [collapsed, setCollapsed] = useState(false);
  const [mobileDrawerOpen, setMobileDrawerOpen] = useState(false);
  const [name, setName] = useState("");
  const [photoUrl, setPhotoUrl] = useState("");
  const [unreadMessages, setUnreadMessages] = useState(0);
  const {
    token: { colorBgContainer },
  } = theme.useToken();
  const navigate = useNavigate();

  const syncUserData = () => {
    try {
      const user = JSON.parse(localStorage.getItem("user") || "null");
      setName(user?.firstname || user?.name || "Merchant");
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

  useEffect(() => {
    let cancelled = false;
    const userId = getCurrentUserId();

    const fetchUnreadMessages = async () => {
      try {
        const token = getAuthToken();
        if (!token) {
          if (!cancelled) setUnreadMessages(0);
          return;
        }

        const response = await axios.get(`${base_url}chat/unread-count`, {
          headers: { Authorization: `Bearer ${token}` },
        });

        if (!cancelled) {
          setUnreadMessages(Number(response.data?.unreadCount || 0));
        }
      } catch (error) {
        if (error.response?.status === 401) {
          handleChatAuthFailure();
          return;
        }
        if (!cancelled) setUnreadMessages(0);
      }
    };

    fetchUnreadMessages();
    const socket = getChatSocket();
    const handleUnreadUpdate = (payload = {}) => {
      if (cancelled) return;
      if (typeof payload.unreadCount === "number") {
        setUnreadMessages(payload.unreadCount);
      } else if (String(payload.merchantId || "") === userId) {
        setUnreadMessages(Number(payload.merchantUnread || 0));
      } else if (String(payload.customerId || "") === userId) {
        setUnreadMessages(Number(payload.customerUnread || 0));
      }
    };
    const handleFocus = () => fetchUnreadMessages();
    const handleVisibilityChange = () => {
      if (!document.hidden) fetchUnreadMessages();
    };

    socket?.on("unread_count_updated", handleUnreadUpdate);
    window.addEventListener("focus", handleFocus);
    window.addEventListener("chat:changed", handleFocus);
    document.addEventListener("visibilitychange", handleVisibilityChange);

    return () => {
      cancelled = true;
      socket?.off("unread_count_updated", handleUnreadUpdate);
      window.removeEventListener("focus", handleFocus);
      window.removeEventListener("chat:changed", handleFocus);
      document.removeEventListener("visibilitychange", handleVisibilityChange);
    };
  }, []);

  const messageLabel = (
    <span className="flex items-center justify-between gap-2">
      <span>Messages</span>
      {unreadMessages > 0 && (
        <span className="min-w-[18px] rounded-full bg-emerald-500 px-1.5 py-0.5 text-center text-[10px] font-bold leading-none text-white">
          {unreadMessages > 99 ? "99+" : unreadMessages}
        </span>
      )}
    </span>
  );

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
      label: messageLabel,
    },
    {
      key: "Catalog",
      icon: <AiOutlineShoppingCart className="fs-4" />,
      label: "Catalog",
      children: [
        {
          key: "product",
          icon: <FaPlusSquare className="fs-4" />,
          label: "Add Product",
        },
        {
          key: "list-product",
          icon: <FaBoxOpen className="fs-4" />,
          label: "Product List",
        },
      ],
    },
    {
      key: "orders",
      icon: <FaClipboardList className="fs-4" />,
      label: "Orders",
    },
    {
      key: "enquiries",
      icon: <FaCommentDots className="fs-4" />,
      label: "Enquiries",
    },
    {
      key: "signout",
      icon: <AiOutlineLogout className="fs-4" />,
      label: "Sign Out",
    },
  ];

  return (
    <Layout className="admin-shell min-h-screen" /* onContextMenu={(e) => e.preventDefault()} */>
      {/* Desktop Sider */}
      <Sider 
        trigger={null} 
        collapsible 
        collapsed={collapsed}
        className="hidden lg:block"
        style={{
          background: '#09130e',
        }}
      >
        <div className="py-4 px-3 flex items-center justify-center border-b border-emerald-950/60" style={{ background: '#09130e' }}>
          {collapsed ? (
            <img 
              src={agriShopIcon} 
              alt="Green Africa Farm Logo" 
              className="w-10 h-10 object-contain rounded-xl shadow-md mx-auto hover:scale-105 transition-transform" 
            />
          ) : (
            <div className="flex items-center gap-3 w-full">
              <img 
                src={agriShopIcon} 
                alt="Green Africa Farm Logo" 
                className="w-10 h-10 object-contain rounded-xl shadow-md flex-shrink-0" 
              />
              <div className="flex flex-col min-w-0">
                <div className="flex items-center gap-1.5">
                  <span className="text-white font-bold text-base tracking-wide font-sans truncate">Green Africa Farm</span>
                  <span className="px-1.5 py-0.5 text-[9px] font-bold text-[#1B4332]500 border border-emerald-500/60 rounded bg-emerald-500/10 tracking-wider">
                    PORTAL
                  </span>
                </div>
                <span className="text-[#1B4332]200/60 text-[9px] font-semibold tracking-widest uppercase truncate">
                  EQUIPMENT & INPUTS
                </span>
              </div>
            </div>
          )}
        </div>
        <Menu
          theme="dark"
          mode="inline"
          defaultSelectedKeys={[""]}
          style={{
            background: '#09130e',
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
        styles={{ body: { padding: 0, background: '#09130e', height: '100%' } }}
        width={280}
        className="mobile-admin-drawer lg:hidden"
      >
        <div className="py-4 px-4 flex items-center justify-between border-b border-emerald-950/60" style={{ background: '#09130e' }}>
          <div className="flex items-center gap-3">
            <img 
              src={agriShopIcon} 
              alt="Green Africa Farm Logo" 
              className="w-10 h-10 object-contain rounded-xl shadow-md flex-shrink-0" 
            />
            <div className="flex flex-col min-w-0">
              <div className="flex items-center gap-1.5">
                <span className="text-white font-bold text-base tracking-wide font-sans truncate">Green Africa Farm</span>
                <span className="px-1.5 py-0.5 text-[9px] font-bold text-[#1B4332]500 border border-emerald-500/60 rounded bg-emerald-500/10 tracking-wider">
                  PORTAL
                </span>
              </div>
              <span className="text-[#1B4332]200/60 text-[9px] font-semibold tracking-widest uppercase truncate">
                EQUIPMENT & INPUTS
              </span>
            </div>
          </div>
          <button
            onClick={() => setMobileDrawerOpen(false)}
            className="text-gray-400 hover:text-white p-1.5 rounded-lg bg-transparent border-0 cursor-pointer flex items-center justify-center focus:outline-none"
            aria-label="Close menu"
          >
            <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M6 18L18 6M6 6l12 12" />
            </svg>
          </button>
        </div>
        <Menu
          theme="dark"
          mode="inline"
          defaultSelectedKeys={[""]}
          style={{
            background: '#09130e',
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
      <Layout className="site-layout" style={{ background: '#F7F8F5', minHeight: '100vh' }}>
        <Header
          className="flex justify-between items-center px-3 sm:px-6"
          style={{
            background: '#ffffff',
            borderBottom: '1px solid #e5e7eb',
            height: '64px',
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
              className="p-2 rounded-lg text-[#1B4332] hover:bg-emerald-50 transition-colors bg-transparent border-0 cursor-pointer flex items-center justify-center flex-shrink-0"
              aria-label="Toggle navigation menu"
            >
              {React.createElement(
                collapsed ? MenuUnfoldOutlined : MenuFoldOutlined,
                {
                  className: "text-xl",
                  style: { color: '#1B4332' }
                }
              )}
            </button>
            <div className="flex items-center gap-1.5 sm:gap-2 text-xs sm:text-sm truncate">
              <span className="text-gray-400 font-medium hidden xs:inline">Merchant</span>
              <span className="text-gray-400 hidden xs:inline">/</span>
              <span className="text-emerald-900 font-bold truncate">Dashboard</span>
            </div>
          </div>
          <div className="flex gap-2 sm:gap-4 items-center flex-shrink-0">
            <a 
              href={getMarketplaceUrl()}
              target="_blank"
              rel="noopener noreferrer"
              className="flex items-center gap-1.5 text-gray-700 hover:text-emerald-800 transition-all text-xs sm:text-sm font-medium no-underline border border-gray-200 rounded-full px-2.5 py-1 sm:px-4 sm:py-1.5 hover:border-emerald-700 bg-white shadow-xs"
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
                className="relative p-2 text-gray-600 hover:text-emerald-800 transition-colors bg-transparent border-0 cursor-pointer flex items-center justify-center"
              >
                <FaBell size={20} className="text-gray-600 hover:text-emerald-800" />
                <span className="absolute top-1 right-1 w-2 h-2 bg-emerald-500 rounded-full"></span>
              </button>
            </div>
            <Link
              to="profile"
              className="cursor-pointer flex items-center gap-2 sm:gap-2.5 no-underline group"
              style={{ lineHeight: 'normal' }}
            >
              <div className="w-9 h-9 min-w-[36px] bg-emerald-900 border-2 border-white rounded-full overflow-hidden flex items-center justify-center text-white font-bold text-sm shadow-sm flex-shrink-0">
                {photoUrl ? (
                  <img
                    src={photoUrl}
                    alt={name || "Merchant"}
                    className="w-full h-full object-cover"
                    onError={() => setPhotoUrl("")}
                  />
                ) : (
                  name ? name.charAt(0).toUpperCase() : "M"
                )}
              </div>
              <div className="flex flex-col text-left" style={{ lineHeight: 1.2 }}>
                <div className="flex items-center gap-1">
                  <span className="text-xs sm:text-sm font-bold text-gray-800 leading-tight group-hover:text-emerald-800 transition-colors max-w-[80px] sm:max-w-none truncate">
                    {name || "Merchant"}
                  </span>
                  <svg className="w-3 h-3 text-gray-400 group-hover:text-gray-600 hidden sm:block" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M19 9l-7 7-7-7" />
                  </svg>
                </div>
                <span 
                  className="inline-block text-white bg-emerald-500 rounded font-black uppercase text-center mt-0.5"
                  style={{
                    fontSize: '10px',
                    lineHeight: '1',
                    padding: '2px 5px',
                    letterSpacing: '0.05em',
                    width: 'fit-content'
                  }}
                >
                  MERCHANT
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
            border: '1px solid rgba(27, 67, 50, 0.10)',
            boxShadow: '0 8px 24px rgba(9, 19, 14, 0.08)',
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
export default MerchantMainLayout;

