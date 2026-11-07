import React, { useEffect, useState } from "react";
import { useSelector } from "react-redux";
import { useNavigate } from "react-router-dom";
import { FaBoxes, FaBoxOpen, FaComments, FaStore, FaUsers, FaArrowRight, FaCommentDots } from "react-icons/fa";
import { BiMessageDetail, BiConversation } from "react-icons/bi";
import { Column } from "@ant-design/plots";
import { Table, Avatar, Tag } from "antd";
import axios from "axios";
import { base_url } from "../utils/baseUrl";
import { getAuthToken } from "../utils/chatSocket";
import { getProducts } from "../features/product/productSlice";
import { getUserCount } from "../features/UserList/UserListSlice";
import { PageSkeleton } from "../components/Skeletons";
import useCachedFetch from "../hooks/useCachedFetch";

const MONTH_NAMES = [
  "Jan", "Feb", "Mar", "Apr", "May", "Jun",
  "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
];

const Dashboard = () => {
  const navigate = useNavigate();

  const productState = useSelector((state) => state.product?.products || []);
  const userCountState = useSelector((state) => state.userList?.userCounts);

  const [chatStats, setChatStats] = useState(null);
  const [productStats, setProductStats] = useState(null);
  const [recentChats, setRecentChats] = useState([]);
  const [loadingChats, setLoadingChats] = useState(true);

  // Cached Redux fetches for products and user counts
  const productsCache = useCachedFetch("products", getProducts, undefined, {
    hasData: productState.length > 0,
  });
  const usersCache = useCachedFetch("user-counts", getUserCount, undefined, {
    hasData: Boolean(userCountState),
  });

  const isInitialLoading =
    (productsCache.isInitialLoading || usersCache.isInitialLoading) &&
    !productState.length &&
    !userCountState;

  // Fetch chat and product stats from dedicated endpoints
  useEffect(() => {
    let isMounted = true;

    const fetchStats = async () => {
      try {
        const token = getAuthToken();
        const headers = token ? { Authorization: `Bearer ${token}` } : {};

        const [productStatsRes, chatStatsRes, chatsRes] = await Promise.allSettled([
          axios.get(`${base_url}product/admin/stats`),
          axios.get(`${base_url}chat/admin/stats`, { headers }),
          axios.get(`${base_url}chat/admin/chats`, { headers }),
        ]);

        if (!isMounted) return;

        if (productStatsRes.status === "fulfilled" && productStatsRes.value.data?.success) {
          setProductStats(productStatsRes.value.data.stats);
        }

        if (chatStatsRes.status === "fulfilled" && chatStatsRes.value.data?.success) {
          setChatStats(chatStatsRes.value.data.stats);
        }

        if (chatsRes.status === "fulfilled" && chatsRes.value.data?.success) {
          setRecentChats(chatsRes.value.data.chats || []);
        }
      } catch (err) {
        console.error("Error fetching dashboard chat/product stats:", err);
      } finally {
        if (isMounted) setLoadingChats(false);
      }
    };

    fetchStats();

    return () => {
      isMounted = false;
    };
  }, []);

  // Compute total metrics
  const totalProducts = productStats?.totalProducts ?? productState.length ?? 0;
  const totalInquiries = chatStats?.total_threads ?? recentChats.length ?? 0;
  const totalMessages = chatStats?.total_messages ?? 0;
  const totalMerchants = userCountState?.data?.merchant ?? 0;
  const totalCustomers = userCountState?.data?.customer ?? 0;

  // Prepare Category Distribution Chart Data
  const categoryChartData = React.useMemo(() => {
    if (productStats?.categoryCounts?.length) {
      return productStats.categoryCounts.map((item) => ({
        category: item.category || "Uncategorized",
        count: Number(item.count) || 0,
      }));
    }

    if (Array.isArray(productState) && productState.length > 0) {
      const counts = {};
      productState.forEach((prod) => {
        const cat = prod.category || "Uncategorized";
        counts[cat] = (counts[cat] || 0) + 1;
      });
      return Object.entries(counts).map(([category, count]) => ({
        category,
        count,
      }));
    }

    return [];
  }, [productStats, productState]);

  // Prepare Monthly Activity Chart Data (Products posted & Messages sent)
  const monthlyActivityData = React.useMemo(() => {
    const data = [];
    const currentMonth = new Date().getMonth(); // 0-indexed

    // Last 6 months
    for (let i = 5; i >= 0; i--) {
      const monthIdx = (currentMonth - i + 12) % 12;
      const monthNum = monthIdx + 1; // 1-12
      const monthLabel = MONTH_NAMES[monthIdx];

      const prodEntry = (productStats?.productsByMonth || []).find(
        (m) => Number(m.month_num) === monthNum
      );
      const msgEntry = (chatStats?.monthlyMessages || []).find(
        (m) => Number(m.month_num) === monthNum
      );

      data.push({
        month: monthLabel,
        count: prodEntry ? Number(prodEntry.count) : 0,
        type: "Products Listed",
      });
      data.push({
        month: monthLabel,
        count: msgEntry ? Number(msgEntry.count) : 0,
        type: "Messages & Inquiries",
      });
    }

    return data;
  }, [productStats, chatStats]);

  // Ant Design Plots configs
  const categoryConfig = {
    data: categoryChartData,
    xField: "category",
    yField: "count",
    color: "#14b8a6", // teal-500
    columnWidthRatio: 0.5,
    label: {
      position: "middle",
      style: {
        fill: "#FFFFFF",
        opacity: 0.9,
      },
    },
    xAxis: {
      label: {
        autoHide: true,
        autoRotate: true,
      },
    },
    meta: {
      category: { alias: "Category" },
      count: { alias: "Products" },
    },
  };

  const activityConfig = {
    data: monthlyActivityData,
    isGroup: true,
    xField: "month",
    yField: "count",
    seriesField: "type",
    color: ["#14b8a6", "#1B4332"], // teal for Products, blue for Inquiries
    columnWidthRatio: 0.6,
    label: {
      position: "middle",
      style: {
        fill: "#FFFFFF",
        opacity: 0.8,
      },
    },
    meta: {
      month: { alias: "Month" },
      count: { alias: "Total Count" },
      type: { alias: "Activity Type" },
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
          <div className="flex items-center gap-3">
            <Avatar
              src={record.otherUserPicture}
              style={{ backgroundColor: "#14b8a6" }}
            >
              {(record.otherUserFirstname?.[0] || "C").toUpperCase()}
            </Avatar>
            <div>
              <p className="font-semibold text-gray-900 dark:text-gray-100 mb-0 leading-tight">
                {name}
              </p>
              <span className="text-xs text-gray-400">ID: {record.otherUserId?.slice(0, 8)}...</span>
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
          <div className="flex items-center gap-2">
            <FaStore className="text-gray-400 text-sm" />
            <span className="font-medium text-gray-800 dark:text-gray-200">
              {merchantName}
            </span>
          </div>
        );
      },
    },
    {
      title: "Last Inquiry / Message",
      dataIndex: "lastMessageText",
      key: "lastMessageText",
      render: (text) => (
        <span className="text-gray-600 dark:text-gray-300 text-sm max-w-xs truncate inline-block">
          {text || <span className="italic text-gray-400">No message text</span>}
        </span>
      ),
    },
    {
      title: "Product Threads",
      dataIndex: "threadCount",
      key: "threadCount",
      render: (count) => (
        <Tag color="blue" className="px-2 py-0.5 rounded-full font-medium">
          {count || 1} {count === 1 ? "thread" : "threads"}
        </Tag>
      ),
    },
    {
      title: "Status",
      dataIndex: "unreadCount",
      key: "unreadCount",
      render: (unread) =>
        unread > 0 ? (
          <Tag color="volcano" className="px-2 py-0.5 rounded-full font-medium animate-pulse">
            {unread} unread
          </Tag>
        ) : (
          <Tag color="green" className="px-2 py-0.5 rounded-full font-medium">
            Read
          </Tag>
        ),
    },
    {
      title: "Last Activity",
      dataIndex: "lastMessageAt",
      key: "lastMessageAt",
      render: (date) => {
        if (!date) return <span className="text-gray-400">-</span>;
        const d = new Date(date);
        return (
          <span className="text-xs text-gray-500">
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
          onClick={() => navigate(`/admin/chat/customer/${record.otherUserId}`)}
          className="inline-flex items-center gap-1 px-3 py-1 bg-teal-600 hover:bg-teal-500 text-white text-xs font-semibold rounded-lg shadow transition-colors"
        >
          <FaCommentDots />
          <span>Open Chat</span>
        </button>
      ),
    },
  ];

  if (isInitialLoading) return <PageSkeleton variant="dashboard" />;

  return (
    <div className="space-y-6 pb-8">
      {/* Top Header */}
      <div className="flex flex-col md:flex-row md:items-center md:justify-between gap-4">
        <div>
          <h2 className="text-2xl font-bold text-gray-900 dark:text-white">Admin Dashboard</h2>
          <p className="text-sm text-gray-500 dark:text-gray-400 mt-1">
            Monitor active product listings, merchant communications, and customer inquiries.
          </p>
        </div>
        <div className="flex items-center gap-3">
          <button
            onClick={() => navigate("/admin/list-product")}
            className="inline-flex items-center gap-2 px-4 py-2 bg-gray-800 hover:bg-gray-700 text-white rounded-lg text-sm font-medium transition"
          >
            <FaBoxes className="text-teal-400" />
            <span>Manage Products</span>
          </button>
          <button
            onClick={() => navigate("/admin/chat")}
            className="inline-flex items-center gap-2 px-4 py-2 bg-teal-600 hover:bg-teal-500 text-white rounded-lg text-sm font-medium shadow-sm transition"
          >
            <FaComments />
            <span>Merchant Chat Center</span>
          </button>
        </div>
      </div>

      {/* 4 Stats Cards Grid */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-6">
        {/* Card 1: Total Products */}
        <div
          onClick={() => navigate("/admin/list-product")}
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
            <p className="text-sm font-medium text-gray-400">Total Products Listed</p>
            <h3 className="text-3xl font-bold text-white mt-1">{totalProducts}</h3>
            <div className="flex items-center justify-between mt-3 pt-3 border-t border-gray-700/50 text-xs">
              <span className="text-gray-400">Active catalog items</span>
              <span className="text-teal-400 font-semibold flex items-center gap-1">
                View All <FaArrowRight size={10} />
              </span>
            </div>
          </div>
        </div>

        {/* Card 2: Merchant Inquiries & Chats */}
        <div
          onClick={() => navigate("/admin/chat")}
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
            <p className="text-sm font-medium text-gray-400">Merchant Inquiries & Chats</p>
            <h3 className="text-3xl font-bold text-white mt-1">{totalInquiries}</h3>
            <div className="flex items-center justify-between mt-3 pt-3 border-t border-gray-700/50 text-xs">
              <span className="text-gray-400">Active conversations</span>
              <span className="text-blue-400 font-semibold flex items-center gap-1">
                Open Chats <FaArrowRight size={10} />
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
              Engagement
            </span>
          </div>
          <div className="mt-4">
            <p className="text-sm font-medium text-gray-400">Messages Exchanged</p>
            <h3 className="text-3xl font-bold text-white mt-1">{totalMessages}</h3>
            <div className="flex items-center justify-between mt-3 pt-3 border-t border-gray-700/50 text-xs">
              <span className="text-gray-400">
                {chatStats?.active_customers || 0} customers • {chatStats?.active_merchants || 0} merchants
              </span>
            </div>
          </div>
        </div>

        {/* Card 4: Registered Users & Merchants */}
        <div
          onClick={() => navigate("/admin/customers")}
          className="bg-gray-800 p-6 rounded-xl shadow-lg border border-gray-700/50 hover:border-purple-500/50 cursor-pointer transition-all transform hover:-translate-y-1"
        >
          <div className="flex items-center justify-between">
            <div className="p-3 bg-purple-500/10 rounded-xl">
              <FaUsers className="text-purple-400 text-3xl" />
            </div>
            <span className="text-xs font-semibold px-2 py-1 bg-purple-500/20 text-purple-300 rounded-full">
              Accounts
            </span>
          </div>
          <div className="mt-4">
            <p className="text-sm font-medium text-gray-400">Platform Users</p>
            <h3 className="text-3xl font-bold text-white mt-1">{totalMerchants + totalCustomers}</h3>
            <div className="flex items-center justify-between mt-3 pt-3 border-t border-gray-700/50 text-xs">
              <span className="text-gray-400">{totalMerchants} Merchants • {totalCustomers} Customers</span>
              <span className="text-purple-400 font-semibold flex items-center gap-1">
                View <FaArrowRight size={10} />
              </span>
            </div>
          </div>
        </div>
      </div>

      {/* Visual Charts Grid */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        {/* Graph 1: Product Distribution by Category */}
        <div className="bg-gray-800 p-6 rounded-xl shadow-lg border border-gray-700/50">
          <div className="flex items-center justify-between mb-4">
            <div>
              <h3 className="text-lg font-bold text-white">Product Listings by Category</h3>
              <p className="text-xs text-gray-400 mt-0.5">Inventory distribution across marketplace categories</p>
            </div>
            <FaBoxes className="text-teal-400 text-xl" />
          </div>
          <div className="h-72">
            {categoryChartData.length > 0 ? (
              <Column {...categoryConfig} />
            ) : (
              <div className="flex flex-col items-center justify-center h-full text-gray-400">
                <FaBoxOpen className="text-4xl mb-2 text-gray-500" />
                <p className="text-sm">No category distribution data available</p>
              </div>
            )}
          </div>
        </div>

        {/* Graph 2: Monthly Activity Trends */}
        <div className="bg-gray-800 p-6 rounded-xl shadow-lg border border-gray-700/50">
          <div className="flex items-center justify-between mb-4">
            <div>
              <h3 className="text-lg font-bold text-white">Platform Activity Trends</h3>
              <p className="text-xs text-gray-400 mt-0.5">Monthly products posted vs. merchant messaging activity</p>
            </div>
            <BiConversation className="text-blue-400 text-2xl" />
          </div>
          <div className="h-72">
            {monthlyActivityData.length > 0 ? (
              <Column {...activityConfig} />
            ) : (
              <div className="flex flex-col items-center justify-center h-full text-gray-400">
                <BiMessageDetail className="text-4xl mb-2 text-gray-500" />
                <p className="text-sm">No activity history recorded yet</p>
              </div>
            )}
          </div>
        </div>
      </div>

      {/* Table: Recent Merchant Inquiries & Chats */}
      <div className="bg-gray-800 p-6 rounded-xl shadow-lg border border-gray-700/50">
        <div className="flex items-center justify-between mb-4">
          <div>
            <h3 className="text-lg font-bold text-white">Recent Merchant Inquiries & Conversations</h3>
            <p className="text-xs text-gray-400 mt-0.5">
              Live communications between customers and merchants about products
            </p>
          </div>
          <button
            onClick={() => navigate("/admin/chat")}
            className="text-xs font-semibold text-teal-400 hover:text-teal-300 flex items-center gap-1"
          >
            <span>View All Conversations</span>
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
                  <p className="text-xs text-gray-500">Inquiries initiated from the Flutter app or web will appear here.</p>
                </div>
              ),
            }}
          />
        </div>
      </div>

      {/* Footer */}
      <footer className="pt-4 border-t border-gray-800 text-center text-gray-500 text-xs">
        <div className="flex justify-center items-center gap-2 mb-2">
          <img src="/logo1.png" alt="Rise Tech" className="h-6 w-6 object-contain" />
          <span className="font-semibold text-gray-400">Powered by Rise Tech</span>
        </div>
        <p>
          <a
            href="https://www.risetechet.com"
            target="_blank"
            rel="noopener noreferrer"
            className="text-[#2D6A4F] hover:underline font-medium"
          >
            www.risetechet.com
          </a>
          {" • "}
          <a href="tel:0953226886" className="text-[#2D6A4F] hover:underline">
            09-53-22-68-86
          </a>
        </p>
      </footer>
    </div>
  );
};

export default Dashboard;
