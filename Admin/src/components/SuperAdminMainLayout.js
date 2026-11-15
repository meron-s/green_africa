import React, { useEffect, useState, Suspense } from 'react';
import { useDispatch, useSelector } from 'react-redux';
import { MenuFoldOutlined, MenuUnfoldOutlined } from "@ant-design/icons";
import {
  AiOutlineDashboard,
  AiOutlineShoppingCart,
  AiOutlineUser,
  AiOutlineBgColors,
  AiOutlineLogout,
  AiOutlineHome,
  AiOutlineCheckCircle,
} from "react-icons/ai";
import { BsChatDots } from "react-icons/bs";

import { RiCouponLine } from "react-icons/ri";
import { ToastContainer } from "react-toastify";
import "react-toastify/dist/ReactToastify.css";
import { Link, Outlet, useNavigate, useLocation } from "react-router-dom";
import { ImBlog } from "react-icons/im";
import { RiAdvertisementLine } from "react-icons/ri";
import { SiCoinmarketcap } from "react-icons/si";
import { FaClipboardList, FaBloggerB, FaUserPlus } from "react-icons/fa";
import { SiBrandfolder } from "react-icons/si";
import { BiCategoryAlt } from "react-icons/bi";
import { TbCategoryPlus } from "react-icons/tb";
import { IoPricetagSharp } from "react-icons/io5";
import { ImPriceTags } from "react-icons/im";
import { CiUser } from "react-icons/ci";
import { AiOutlineBarChart, AiOutlineDollarCircle, AiOutlineFileProtect } from "react-icons/ai";
import { PiUserListFill } from "react-icons/pi";
import {
  AiOutlineUsergroupAdd,
  AiOutlineUserAdd,  
  AiOutlineShop,
  AiOutlineFileDone,
} from "react-icons/ai";
import { FaBell } from "react-icons/fa";
import { getAllActivities, UpdateActivitie, getUnreadActivities } from "../features/Activity/ActivitySlice";
import { format } from 'date-fns';

import { Layout, Menu, Drawer, theme } from "antd";
import agriShopIcon from "../assets/agri-shop-icon.svg";
import agriShopLogo from "../assets/agri-shop-logo-horizontal.svg";
import { getMarketplaceUrl } from "../utils/baseUrl";
import "../styles/adminLayout.css";
const { Header, Sider, Content } = Layout;
const SuperAdminMainLayout = () => {
  const [collapsed, setCollapsed] = useState(false);
  const [mobileDrawerOpen, setMobileDrawerOpen] = useState(false);
  const {
    token: { colorBgContainer },
  } = theme.useToken();
  const navigate = useNavigate();
  const location = useLocation();
  const dispatch = useDispatch();
  const [isDropDown, setIsDropDown] = useState(false);
  const [isOpen, setIsOpen] = useState(false);
  const [Name, setName] = useState("");
  const [photoUrl, setPhotoUrl] = useState("");

  const handleActivityClick = (id) => {
    dispatch(UpdateActivitie(id));
    navigate(`activitylog/${id}`);
    setIsDropDown((prev) => !prev);
  };
 
  const { Allactivities = [], loading, error } = useSelector(
    (state) => state.activity || [],
  ); 

  useEffect(() => {
    dispatch(getUnreadActivities());
  }, [dispatch]);

  const syncUserData = () => {
    try {
      const user = JSON.parse(localStorage.getItem("user") || "null");
      setName(user?.firstname || user?.name || "Super Admin");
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

  // Standard admins must never be hosted in the Super Admin Portal; redirect immediately
  useEffect(() => {
    try {
      const user = JSON.parse(localStorage.getItem("user") || "null");
      const role = String(user?.role || "").trim().toLowerCase();
      if (role === "admin") {
        navigate("/admin", { replace: true });
      }
    } catch (_) {}
  }, [navigate]);

  const selectedKey = (() => {
    const raw = location.pathname.replace(/^\/superAdmin\/?/, "");
    return raw ? raw.split("/")[0] : "";
  })();

  const activities = Allactivities.activityLogs;
  const toggleDropdown = () => {
    setIsDropDown((prev) => !prev);
  };
  const toggleDropdownmanu = () => {
    setIsOpen((prev) => !prev);
  };
  const [isToggled, setIsToggled] = useState(false);
  const [isChecked, setIsChecked] = useState(false);

  const handleToggle = () => {
    setIsToggled(!isToggled);
  };
  const handleToggleunread = () => {
    setIsChecked(!isChecked);
    if (!isChecked) {
      dispatch(getAllActivities());
    } else {
      dispatch(getUnreadActivities());
    }
  };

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
      key: "admin_management",
      icon: <AiOutlineUsergroupAdd className="fs-4" />,
      label: "Admin Management",
      children: [
        {
          key: "register",
          icon: <FaUserPlus className="fs-4" />,
          label: "Authorize New Admin",
        },
        {
          key: "adminList",
          icon: <AiOutlineUser className="fs-4" />,
          label: "Admin Accounts",
        },
        {
          key: "Admin_Activity",
          icon: <AiOutlineUserAdd className="fs-4" />,
          label: "Admin Activity Logs",
        },
      ],
    },
    {
      key: "customers",
      icon: <PiUserListFill className="fs-4" />,
      label: "Registered Customers",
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
          key: "approve_product",
          icon: <AiOutlineCheckCircle className="fs-4" />,
          label: "Product Moderation",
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
              Super Admin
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
    <Layout className="admin-shell min-h-screen">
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
              <span className="font-medium hidden xs:inline" style={{ color: '#7A8F82' }}>Super Admin</span>
              <span className="hidden xs:inline" style={{ color: '#c8d6cc' }}>/</span>
              <span className="font-bold truncate" style={{ color: '#0B4A2D' }}>Dashboard</span>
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
            <div className="d-flex gap-3 align-items-center dropdown">
              <div className="flex items-center space-x-6">
                <div className="relative">
                  <button
                    onClick={toggleDropdown}
                    className="relative p-2 hover:bg-[#EDF5EF] rounded-lg transition-colors bg-transparent border-0 cursor-pointer flex items-center justify-center"
                    style={{ color: '#5A7D66' }}
                  >
                    <FaBell size={18} />
                    {activities && activities.length > 0 ? (
                      <span className="absolute -top-1 -right-1 bg-red-500 text-white text-[10px] font-bold rounded-full h-4 w-4 flex items-center justify-center">
                        {activities.length}
                      </span>
                    ) : (
                      <span className="absolute top-1 right-1 w-2 h-2 rounded-full" style={{ background: '#1B7A4A' }}></span>
                    )}
                  </button>

                  {isDropDown && (
                    <div className="fixed right-0 top-16 w-96 max-h-[80vh] bg-white shadow-2xl rounded-l-xl z-50 p-4 overflow-y-auto" style={{ border: '1px solid #E8ECE9' }}>
                      <div className="flex items-center justify-between pb-3" style={{ borderBottom: '1px solid #E8ECE9' }}>
                        <h2 className="text-lg font-bold mb-0" style={{ color: '#0B4A2D' }}>Activity Notifications</h2>
                        <label className="flex items-center gap-2 cursor-pointer text-xs font-medium" style={{ color: '#7A8F82' }}>
                          <span>Show All</span>
                          <input type="checkbox" className="toggle-checkbox" onChange={handleToggleunread} />
                        </label>
                      </div>

                      {Array.isArray(activities) && activities.length > 0 ? (
                        <ul className="py-2 list-none p-0 m-0">
                          {activities.map((note, index) => {
                            const noteDate = new Date(note.timestamp);
                            const now = new Date();

                            let displayTime;
                            const isToday = format(noteDate, "yyyy-MM-dd") === format(now, "yyyy-MM-dd");
                            const isYesterday =
                              format(noteDate, "yyyy-MM-dd") ===
                              format(new Date(now.setDate(now.getDate() - 1)), "yyyy-MM-dd");

                            if (isToday) {
                              displayTime = format(noteDate, "h:mm a");
                            } else if (isYesterday) {
                              displayTime = `Yesterday at ${format(noteDate, "h:mm a")}`;
                            } else {
                              displayTime = format(noteDate, "MMM dd, yyyy 'at' h:mm a");
                            }

                            return (
                              <li
                                key={index}
                                className="px-3 py-2.5 hover:bg-[#EDF5EF] rounded-lg cursor-pointer transition-colors mb-1 last:border-b-0"
                                style={{ color: '#1a2e23', borderBottom: '1px solid #F3F7F4' }}
                                onClick={() => handleActivityClick(note._id)}
                              >
                                <p className="text-xs font-semibold mb-0.5" style={{ color: '#1a2e23' }}>{`Dear ${Name}, ${note?.user?.firstname || "User"} is ${note?.action}`}</p>
                                <span className="block text-[11px]" style={{ color: '#7A8F82' }}>{displayTime}</span>
                              </li>
                            );
                          })}
                        </ul>
                      ) : (
                        <div className="py-6 text-center text-sm" style={{ color: '#7A8F82' }}>No recent activity</div>
                      )}
                    </div>
                  )}
                </div>

                <Link
                  to="profile"
                  className="cursor-pointer flex items-center gap-2.5 no-underline group"
                  style={{ lineHeight: 'normal' }}
                >
                  <div className="w-9 h-9 min-w-[36px] border-2 border-white rounded-full overflow-hidden flex items-center justify-center text-white font-bold text-sm shadow-sm flex-shrink-0" style={{ background: '#0B4A2D' }}>
                    {photoUrl ? (
                      <img
                        src={photoUrl}
                        alt={Name || "Super Admin"}
                        className="w-full h-full object-cover"
                        onError={() => setPhotoUrl("")}
                      />
                    ) : (
                      Name ? Name.charAt(0).toUpperCase() : "S"
                    )}
                  </div>
                  <div className="flex flex-col text-left" style={{ lineHeight: 1.2 }}>
                    <div className="flex items-center gap-1.5">
                      <span className="text-sm font-bold leading-tight group-hover:text-[#0B4A2D] transition-colors" style={{ color: '#1a2e23' }}>
                        {Name || "Super Admin"}
                      </span>
                      <svg className="w-3 h-3" style={{ color: '#7A8F82' }} fill="none" stroke="currentColor" viewBox="0 0 24 24">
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
                        background: '#0B4A2D',
                      }}
                    >
                      SUPER ADMIN
                    </span>
                  </div>
                </Link>
              </div>
            </div>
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
export default SuperAdminMainLayout;
