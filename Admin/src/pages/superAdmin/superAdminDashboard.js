import React, { useState, useEffect } from "react";
import { useSelector } from "react-redux";
import {
  SuperAdminfetchDashboardData,
  SuperAdminfetchRecentProducts,
  getProducts,
} from "../../features/product/productSlice";
import { getUserCount } from "../../features/UserList/UserListSlice";
import {
  FaBoxes,
  FaComments,
  FaStore,
  FaBoxOpen,
  FaArrowRight,
  FaCommentDots,
} from "react-icons/fa";
import { BiMessageDetail } from "react-icons/bi";
import { Bar } from "react-chartjs-2";
import { Link, useNavigate } from "react-router-dom";
import Loading from "../../utils/Loading";
import useCachedFetch from "../../hooks/useCachedFetch";
import axios from "axios";
import { base_url } from "../../utils/baseUrl";
import { getAuthToken } from "../../utils/chatSocket";
import { Avatar, Tag, Table } from "antd";
import {
  Chart as ChartJS,
  CategoryScale,
  LinearScale,
  BarElement,
  Title,
  Tooltip,
  Legend,
} from "chart.js";

// Register necessary Chart.js components
ChartJS.register(CategoryScale, LinearScale, BarElement, Title, Tooltip, Legend);

const SuperAdminDashboard = () => {
  const navigate = useNavigate();
  const [showAllProducts, setShowAllProducts] = useState(false);

  const { products, categories: dashboardCategories, isError, message } = useSelector(
    (state) => state.product
  );
  const { recentProducts } = useSelector((state) => state.product);
  const productState = useSelector((state) => state.product?.products || []);
  const userCountState = useSelector((state) => state.userList?.userCounts);

  const [chatStats, setChatStats] = useState(null);
  const [recentChats, setRecentChats] = useState([]);
  const [loadingChats, setLoadingChats] = useState(true);

  // Cached fetches for products, users, categories, and recent products
  const dashboardCache = useCachedFetch(
    "dashboard:superadmin:categories",
    SuperAdminfetchDashboardData,
    undefined,
    { hasData: Boolean(dashboardCategories?.length) }
  );
  const recentCache = useCachedFetch(
    "dashboard:superadmin:recent",
    SuperAdminfetchRecentProducts,
    undefined,
    { hasData: Boolean(recentProducts?.data?.length || recentProducts?.length) }
  );
  const usersCache = useCachedFetch("user-counts", getUserCount, undefined, {
    hasData: Boolean(userCountState),
  });
  const productsCache = useCachedFetch("products", getProducts, undefined, {
    hasData: productState.length > 0,
  });

  const isDashboardLoading = [dashboardCache, recentCache, usersCache, productsCache].some(
    (entry) => entry.isInitialLoading
  );

  // Fetch chat stats and recent conversations from API
  useEffect(() => {
    let isMounted = true;

    const fetchChatData = async () => {
      try {
        const token = getAuthToken();
        const headers = token ? { Authorization: `Bearer ${token}` } : {};

        const [statsRes, chatsRes] = await Promise.allSettled([
          axios.get(`${base_url}chat/admin/stats`, { headers }),
          axios.get(`${base_url}chat/admin/chats`, { headers }),
        ]);

        if (!isMounted) return;

        if (statsRes.status === "fulfilled" && statsRes.value.data?.success) {
          setChatStats(statsRes.value.data.stats);
        }

        if (chatsRes.status === "fulfilled" && chatsRes.value.data?.success) {
          setRecentChats(chatsRes.value.data.chats || []);
        }
      } catch (err) {
        console.error("Error fetching superAdmin chat data:", err);
      } finally {
        if (isMounted) setLoadingChats(false);
      }
    };

    fetchChatData();

    return () => {
      isMounted = false;
    };
  }, []);

  const totalProducts = Array.isArray(productState) ? productState.length : 0;
  const totalInquiries = chatStats?.total_threads ?? recentChats.length ?? 0;
  const totalMessages = chatStats?.total_messages ?? 0;
  const totalMerchants = userCountState?.data?.merchant || 0;
  const totalCustomers = userCountState?.data?.customer || 0;

  // Organizing products by category and subcategory for Stacked Bar Chart
  const categoryMap = {};

  if (Array.isArray(productState)) {
    productState.forEach((product) => {
      const category = product.category || "Uncategorized";
      const subcategory = product.subcategory || "Other";

      if (!categoryMap[category]) {
        categoryMap[category] = {};
      }

      if (!categoryMap[category][subcategory]) {
        categoryMap[category][subcategory] = 0;
      }

      categoryMap[category][subcategory] += 1;
    });
  }

  const categories = Object.keys(categoryMap);
  const subcategories = Array.isArray(productState)
    ? [...new Set(productState.map((p) => p.subcategory || "Other"))]
    : [];

  const datasetData = subcategories.map((sub, idx) => ({
    label: sub,
    data: categories.map((cat) => categoryMap[cat][sub] || 0),
    backgroundColor: `hsl(${(idx * 65 + 180) % 360}, 70%, 55%)`,
  }));

  const sortedRecentProducts = recentProducts?.data || recentProducts || [];
  const displayedRecentProducts = showAllProducts
    ? sortedRecentProducts
    : sortedRecentProducts.slice(0, 8);

  if (isDashboardLoading && !productState.length) {
    return <Loading variant="dashboard" />;
  }

  if (isError && !productState.length) {
    const errorText =
      typeof message === "object"
        ? message?.message || "Something went wrong!"
        : String(message || "Something went wrong!");
    return <p className="p-4 text-red-500">Error: {errorText}</p>;
  }

  // User Count Bar Chart Data
  const userCountData = {
    labels: ["Customers", "Merchants", "Admins"],
    datasets: [
      {
        label: "Number of Accounts",
        data: [
          userCountState?.data?.customer || 0,
          userCountState?.data?.merchant || 0,
          userCountState?.data?.admin || 0,
        ],
        backgroundColor: [
          "rgba(75, 192, 192, 0.6)",
          "rgba(153, 102, 255, 0.6)",
          "rgba(255, 159, 64, 0.6)",
        ],
        borderColor: [
          "rgba(75, 192, 192, 1)",
          "rgba(153, 102, 255, 1)",
          "rgba(255, 159, 64, 1)",
        ],
        borderWidth: 1,
      },
    ],
  };

  const userCountOptions = {
    responsive: true,
    maintainAspectRatio: false,
    plugins: {
      legend: {
        position: "top",
        labels: { color: "#e5e7eb" },
      },
      title: {
        display: true,
        text: "User Segmentation Across Platform",
        color: "#f3f4f6",
        font: { size: 16 },
      },
    },
    scales: {
      y: {
        beginAtZero: true,
        title: {
          display: true,
          text: "Number of Users",
          color: "#9ca3af",
        },
        ticks: {
          stepSize: 1,
          color: "#9ca3af",
        },
        grid: { color: "rgba(255, 255, 255, 0.1)" },
      },
      x: {
        ticks: { color: "#9ca3af" },
        grid: { color: "rgba(255, 255, 255, 0.05)" },
      },
    },
  };

  // Recent Chats Table Columns
  const chatColumns = [
    {
      title: "Customer",
      dataIndex: "customer",
      key: "customer",
      render: (_, record) => {
        const name = `${record.otherUserFirstname || "Customer"} ${record.otherUserLastname || ""}`.trim();
        return (
          <div className="flex items-center gap-2">
            <Avatar
              src={record.otherUserPicture}
              style={{ backgroundColor: "#14b8a6" }}
              size="small"
            >
              {(record.otherUserFirstname?.[0] || "C").toUpperCase()}
            </Avatar>
            <div>
              <p className="font-semibold text-gray-100 text-xs mb-0">{name}</p>
              <span className="text-[10px] text-gray-400">ID: {record.otherUserId?.slice(0, 8)}...</span>
            </div>
          </div>
        );
      },
    },
    {
      title: "Merchant",
      dataIndex: "merchant",
      key: "merchant",
      render: (_, record) => {
        const merchantName = `${record.merchantFirstname || "Merchant"} ${record.merchantLastname || ""}`.trim();
        return (
          <span className="font-medium text-gray-200 text-xs flex items-center gap-1.5">
            <FaStore className="text-gray-400 text-xs" />
            {merchantName}
          </span>
        );
      },
    },
    {
      title: "Last Inquiry",
      dataIndex: "lastMessageText",
      key: "lastMessageText",
      render: (text) => (
        <span className="text-gray-300 text-xs max-w-xs truncate inline-block">
          {text || <span className="italic text-gray-500">No message text</span>}
        </span>
      ),
    },
    {
      title: "Threads",
      dataIndex: "threadCount",
      key: "threadCount",
      render: (count) => (
        <Tag color="blue" className="px-2 py-0.5 rounded-full text-xs">
          {count || 1}
        </Tag>
      ),
    },
    {
      title: "Status",
      dataIndex: "unreadCount",
      key: "unreadCount",
      render: (unread) =>
        unread > 0 ? (
          <Tag color="volcano" className="px-2 py-0.5 rounded-full text-xs animate-pulse">
            {unread} unread
          </Tag>
        ) : (
          <Tag color="green" className="px-2 py-0.5 rounded-full text-xs">
            Read
          </Tag>
        ),
    },
    {
      title: "Last Active",
      dataIndex: "lastMessageAt",
      key: "lastMessageAt",
      render: (date) => {
        if (!date) return <span className="text-gray-500 text-xs">-</span>;
        const d = new Date(date);
        return (
          <span className="text-xs text-gray-400">
            {d.toLocaleDateString()} {d.toLocaleTimeString([], { hour: "2-digit", minute: "2-digit" })}
          </span>
        );
      },
    },
    {
      title: "Action",
      key: "action",
      render: (_, record) => (
        <button
          onClick={() => navigate(`/superAdmin/chat/customer/${record.otherUserId}`)}
          className="inline-flex items-center gap-1 px-2.5 py-1 bg-teal-600 hover:bg-teal-500 text-white text-xs font-semibold rounded-md shadow transition"
        >
          <FaCommentDots size={12} />
          <span>Chat</span>
        </button>
      ),
    },
  ];

  return (
    <div className="font-sans min-h-screen p-6 space-y-8">
      {/* Header */}
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
        <div>
          <h1 className="text-3xl font-bold text-white">Super Admin Dashboard</h1>
          <p className="text-sm text-gray-400 mt-1">
            Platform governance, merchant inquiries, product distribution, and user analytics.
          </p>
        </div>
        <div className="flex items-center gap-3">
          <button
            onClick={() => navigate("list-product")}
            className="inline-flex items-center gap-2 px-4 py-2 bg-gray-800 hover:bg-gray-700 text-white rounded-lg text-sm font-medium border border-gray-700 transition"
          >
            <FaBoxes className="text-teal-400" />
            <span>All Products</span>
          </button>
          <button
            onClick={() => navigate("chat")}
            className="inline-flex items-center gap-2 px-4 py-2 bg-teal-600 hover:bg-teal-500 text-white rounded-lg text-sm font-medium shadow transition"
          >
            <FaComments />
            <span>Inquiries Hub</span>
          </button>
        </div>
      </div>

      {/* 4 Stats Cards Grid */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-6">
        {/* Card 1: Total Products */}
        <div
          onClick={() => navigate("list-product")}
          className="bg-gray-800 p-6 rounded-xl shadow-lg border border-gray-700/50 hover:border-teal-500/50 cursor-pointer transition-all transform hover:-translate-y-1"
        >
          <div className="flex items-center justify-between">
            <div className="p-3 bg-teal-500/10 rounded-xl">
              <FaBoxes className="text-teal-400 text-3xl" />
            </div>
            <span className="text-xs font-semibold px-2 py-1 bg-teal-500/20 text-teal-300 rounded-full">
              Listings
            </span>
          </div>
          <div className="mt-4">
            <h3 className="text-sm font-medium text-gray-400">Total Products Listed</h3>
            <p className="text-3xl font-bold text-teal-400 mt-1">{totalProducts}</p>
            <div className="flex items-center justify-between mt-3 pt-3 border-t border-gray-700/50 text-xs">
              <span className="text-gray-400">Active marketplace listings</span>
              <span className="text-teal-400 font-semibold flex items-center gap-1">
                View <FaArrowRight size={10} />
              </span>
            </div>
          </div>
        </div>

        {/* Card 2: Merchant Inquiries & Chats */}
        <div
          onClick={() => navigate("chat")}
          className="bg-gray-800 p-6 rounded-xl shadow-lg border border-gray-700/50 hover:border-[#1B4332]/50 cursor-pointer transition-all transform hover:-translate-y-1"
        >
          <div className="flex items-center justify-between">
            <div className="p-3 bg-emerald-500/10 rounded-xl">
              <FaComments className="text-blue-400 text-3xl" />
            </div>
            <span className="text-xs font-semibold px-2 py-1 bg-emerald-500/20 text-blue-300 rounded-full">
              Chats
            </span>
          </div>
          <div className="mt-4">
            <h3 className="text-sm font-medium text-gray-400">Merchant Inquiries</h3>
            <p className="text-3xl font-bold text-blue-400 mt-1">{totalInquiries}</p>
            <div className="flex items-center justify-between mt-3 pt-3 border-t border-gray-700/50 text-xs">
              <span className="text-gray-400">Customer-merchant chats</span>
              <span className="text-blue-400 font-semibold flex items-center gap-1">
                Open <FaArrowRight size={10} />
              </span>
            </div>
          </div>
        </div>

        {/* Card 3: Total Messages Exchanged */}
        <div className="bg-gray-800 p-6 rounded-xl shadow-lg border border-gray-700/50">
          <div className="flex items-center justify-between">
            <div className="p-3 bg-emerald-500/10 rounded-xl">
              <BiMessageDetail className="text-[#1B4332]400 text-3xl" />
            </div>
            <span className="text-xs font-semibold px-2 py-1 bg-emerald-500/20 text-[#1B4332]300 rounded-full">
              Messages
            </span>
          </div>
          <div className="mt-4">
            <h3 className="text-sm font-medium text-gray-400">Messages Exchanged</h3>
            <p className="text-3xl font-bold text-[#1B4332]400 mt-1">{totalMessages}</p>
            <div className="flex items-center justify-between mt-3 pt-3 border-t border-gray-700/50 text-xs">
              <span className="text-gray-400">
                {chatStats?.active_customers || 0} customers • {chatStats?.active_merchants || 0} merchants
              </span>
            </div>
          </div>
        </div>

        {/* Card 4: Registered Merchants & Stores */}
        <div
          onClick={() => navigate("merchantList")}
          className="bg-gray-800 p-6 rounded-xl shadow-lg border border-gray-700/50 hover:border-purple-500/50 cursor-pointer transition-all transform hover:-translate-y-1"
        >
          <div className="flex items-center justify-between">
            <div className="p-3 bg-purple-500/10 rounded-xl">
              <FaStore className="text-purple-400 text-3xl" />
            </div>
            <span className="text-xs font-semibold px-2 py-1 bg-purple-500/20 text-purple-300 rounded-full">
              Merchants
            </span>
          </div>
          <div className="mt-4">
            <h3 className="text-sm font-medium text-gray-400">Registered Merchants</h3>
            <p className="text-3xl font-bold text-purple-400 mt-1">{totalMerchants}</p>
            <div className="flex items-center justify-between mt-3 pt-3 border-t border-gray-700/50 text-xs">
              <span className="text-gray-400">{totalCustomers} registered customers</span>
              <span className="text-purple-400 font-semibold flex items-center gap-1">
                View <FaArrowRight size={10} />
              </span>
            </div>
          </div>
        </div>
      </div>

      {/* User Segmentation Bar Chart */}
      <div className="bg-gray-800 p-6 rounded-xl shadow-lg border border-gray-700/50">
        <h3 className="text-xl font-bold text-white mb-4">User Segmentation</h3>
        <div className="h-80 w-full">
          <Bar data={userCountData} options={userCountOptions} />
        </div>
      </div>

      {/* Product Distribution Chart */}
      <div className="bg-gray-800 p-6 rounded-xl shadow-lg border border-gray-700/50">
        <h2 className="text-xl font-bold text-white mb-4">
          Product Distribution by Category & Subcategory
        </h2>

        {categories.length > 0 ? (
          <div className="h-96 w-full">
            <Bar
              data={{
                labels: categories,
                datasets: datasetData,
              }}
              options={{
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                  legend: {
                    position: "top",
                    labels: { color: "#e5e7eb" },
                  },
                  title: {
                    display: true,
                    text: "Products Count by Category & Subcategory",
                    color: "#f3f4f6",
                  },
                },
                scales: {
                  y: {
                    beginAtZero: true,
                    stacked: true,
                    ticks: { color: "#9ca3af" },
                    grid: { color: "rgba(255, 255, 255, 0.1)" },
                  },
                  x: {
                    stacked: true,
                    ticks: { color: "#9ca3af" },
                    grid: { color: "rgba(255, 255, 255, 0.05)" },
                  },
                },
              }}
            />
          </div>
        ) : (
          <div className="flex flex-col items-center justify-center h-64 bg-gray-700/50 rounded-lg p-6">
            <FaBoxOpen className="text-gray-400 text-6xl mb-4" />
            <h2 className="text-xl font-semibold text-gray-300 mb-2">No Products Available</h2>
            <p className="text-xs text-gray-400">Products posted by merchants will appear here.</p>
          </div>
        )}
      </div>

      {/* Recent Merchant Inquiries Table */}
      <div className="bg-gray-800 p-6 rounded-xl shadow-lg border border-gray-700/50">
        <div className="flex items-center justify-between mb-4">
          <div>
            <h2 className="text-xl font-bold text-white">Live Merchant Inquiries & Chats</h2>
            <p className="text-xs text-gray-400 mt-0.5">
              Super Admin monitoring of active conversations between customers and merchants
            </p>
          </div>
          <button
            onClick={() => navigate("chat")}
            className="text-xs font-semibold text-teal-400 hover:text-teal-300 flex items-center gap-1"
          >
            <span>Open Chat Center</span>
            <FaArrowRight size={10} />
          </button>
        </div>

        <div className="overflow-x-auto">
          <Table
            columns={chatColumns}
            dataSource={recentChats.map((item, idx) => ({ ...item, key: item.otherUserId || idx }))}
            loading={loadingChats}
            pagination={{ pageSize: 5 }}
            locale={{
              emptyText: (
                <div className="py-8 text-center text-gray-400">
                  <FaComments className="mx-auto text-4xl mb-2 text-gray-600" />
                  <p className="font-medium">No merchant inquiries found yet</p>
                  <p className="text-xs text-gray-500">Inquiries initiated will appear here.</p>
                </div>
              ),
            }}
          />
        </div>
      </div>

      {/* Recently Added Products Table */}
      <div className="bg-gray-800 p-6 rounded-xl shadow-lg border border-gray-700/50">
        <div className="flex items-center justify-between mb-4">
          <div>
            <h2 className="text-xl font-bold text-white">Recently Added Products</h2>
            <p className="text-xs text-gray-400 mt-0.5">Latest marketplace additions by merchants</p>
          </div>
          <button
            onClick={() => navigate("list-product")}
            className="text-xs font-semibold text-teal-400 hover:text-teal-300 flex items-center gap-1"
          >
            <span>View All Products</span>
            <FaArrowRight size={10} />
          </button>
        </div>

        {sortedRecentProducts.length > 0 ? (
          <div className="overflow-x-auto">
            <table className="w-full text-left text-sm text-gray-300">
              <thead className="text-xs uppercase bg-gray-700/50 text-gray-400 border-b border-gray-700">
                <tr>
                  <th className="p-3">Image</th>
                  <th className="p-3">Product Name</th>
                  <th className="p-3">Brand</th>
                  <th className="p-3">Store</th>
                  <th className="p-3">Category</th>
                  <th className="p-3">Subcategory</th>
                  <th className="p-3">Stock Quantity</th>
                  <th className="p-3">Listing Price</th>
                  <th className="p-3">Date Added</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-gray-700/50">
                {displayedRecentProducts.map((product) => (
                  <tr key={product._id || product.id} className="hover:bg-gray-700/30 transition">
                    <td className="p-3">
                      <img
                        src={product.colors?.[0]?.images?.[0]?.secure_url || product.images?.[0]?.url || "data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='40' height='40' viewBox='0 0 40 40'%3E%3Crect width='40' height='40' fill='%23374151'/%3E%3Ctext x='50%25' y='50%25' dominant-baseline='middle' text-anchor='middle' fill='%239CA3AF' font-family='sans-serif' font-size='10'%3ENo Img%3C/text%3E%3C/svg%3E"}
                        alt={product.title}
                        className="w-10 h-10 object-cover rounded-lg border border-gray-700"
                        onError={(e) => {
                          e.target.onerror = null;
                          e.target.src = "data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='40' height='40' viewBox='0 0 40 40'%3E%3Crect width='40' height='40' fill='%23374151'/%3E%3Ctext x='50%25' y='50%25' dominant-baseline='middle' text-anchor='middle' fill='%239CA3AF' font-family='sans-serif' font-size='10'%3ENo Img%3C/text%3E%3C/svg%3E";
                        }}
                      />
                    </td>
                    <td className="p-3 font-semibold text-white">
                      <Link
                        to={`${product._id || product.id}`}
                        className="hover:text-teal-400 transition"
                      >
                        {product.title}
                      </Link>
                    </td>
                    <td className="p-3 text-gray-400">{product.brand || "-"}</td>
                    <td className="p-3">
                      <div className="flex items-center gap-1.5 text-gray-300">
                        <FaStore className="text-gray-500 text-xs" />
                        <span>{product.store?.storeName || "Store"}</span>
                      </div>
                    </td>
                    <td className="p-3 text-gray-300">{product.category}</td>
                    <td className="p-3 text-gray-400">{product.subcategory || "-"}</td>
                    <td className="p-3">
                      <span className="px-2 py-0.5 rounded-full text-xs font-medium bg-teal-500/10 text-teal-400 border border-teal-500/20">
                        {product.quantity || 0} in stock
                      </span>
                    </td>
                    <td className="p-3 font-semibold text-teal-400">
                      ETB {Number(product.price || 0).toFixed(2)}
                    </td>
                    <td className="p-3 text-xs text-gray-500">
                      {product.createdAt ? new Date(product.createdAt).toLocaleDateString() : "-"}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>

            {sortedRecentProducts.length > 8 && (
              <button
                onClick={() => setShowAllProducts(!showAllProducts)}
                className="mt-4 px-4 py-2 bg-gray-700 hover:bg-gray-600 text-white rounded-lg transition text-xs font-medium"
              >
                {showAllProducts ? "Show Less" : `Show All (${sortedRecentProducts.length})`}
              </button>
            )}
          </div>
        ) : (
          <p className="text-gray-500 py-6 text-center">No recently added products found.</p>
        )}
      </div>
    </div>
  );
};

export default SuperAdminDashboard;
