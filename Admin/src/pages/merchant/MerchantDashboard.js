import React, { useState } from "react";
import { useSelector } from "react-redux";
import {
  fetchDashboardData,
  fetchRecentProducts,
} from "../../features/product/productSlice";
import { getOrders } from "../../features/auth/authSlice";
import { config } from "../../utils/axiosconfig";
import { Bar } from "react-chartjs-2";
import Loading from "../../utils/Loading.js"
import { getEachMechantProduct } from "../../features/product/productSlice";
import { getEachUserStores } from "../../features/Store/StoreSlice";
import {
  Chart as ChartJS,
  CategoryScale,
  LinearScale,
  BarElement,
  Title,
  Tooltip,
  Legend,
} from "chart.js";
import { useNavigate } from "react-router-dom"; // Import useNavigate
import useCachedFetch from "../../hooks/useCachedFetch";

// Register necessary Chart.js components
ChartJS.register(
  CategoryScale,
  LinearScale,
  BarElement,
  Title,
  Tooltip,
  Legend
);

const MerchantDashboard = () => {
  const navigate = useNavigate(); // Initialize the navigate function
  const [showAllProducts, setShowAllProducts] = useState(false); // State for showing all products
  const user = useSelector((state) => state?.auth?.user);
  const storeState = useSelector(
    (state) => state?.store?.storesByOwner?.[user?._id]
  ) || [];
  const { productsMerchant, categories, isError, message } = useSelector(
    (state) => state.product
  );
  const { recentProducts } = useSelector((state) => state.product);

  const sortedRecentProducts = recentProducts?.data || [];

  const orderState = useSelector((state) => state?.auth?.orders?.orders) || [];
  const productData = productsMerchant?.data || [];
  const dashboardCache = useCachedFetch(
    `dashboard:merchant:${user?._id}:categories`,
    fetchDashboardData,
    user?._id,
    { enabled: Boolean(user?._id), hasData: Boolean(categories?.length) }
  );
  const recentCache = useCachedFetch(
    `dashboard:merchant:${user?._id}:recent`,
    fetchRecentProducts,
    user?._id,
    { enabled: Boolean(user?._id), hasData: Boolean(sortedRecentProducts.length) }
  );
  const productsCache = useCachedFetch(
    `merchant-products:${user?._id}`,
    getEachMechantProduct,
    user?._id,
    { enabled: Boolean(user?._id), hasData: productData.length > 0 }
  );
  const storesCache = useCachedFetch(
    `stores:${user?._id}`,
    getEachUserStores,
    user?._id,
    { enabled: Boolean(user?._id), hasData: storeState.length > 0 }
  );
  const ordersCache = useCachedFetch("orders", getOrders, config, {
    hasData: orderState.length > 0,
  });
  const isDashboardLoading = [
    dashboardCache,
    recentCache,
    productsCache,
    storesCache,
    ordersCache,
  ].some((entry) => entry.isInitialLoading);

  const filteredOrders = orderState?.filter((order) =>
    order?.cart?.some((item) => item.postedByUserId === user?._id)
  );
  const totalSales = filteredOrders?.reduce(
    (acc, order) => acc + (order.totalPriceAfterDiscount || 0),
    0
  ) || 0;

  const categoriess = [];
  const subcategories = [];
  const categoryDatad = {};
  const subcategoryData = {};


  productData?.forEach(product => {
    const { category, subcategory, quantity } = product;
    // Track categories and subcategories
    if (!categoriess.includes(category)) categoriess?.push(category);
    if (!subcategories.includes(subcategory)) subcategories?.push(subcategory);

    // Aggregate quantity by category and subcategory
    categoryDatad[category] = (categoryDatad[category] || 0) + quantity;
    subcategoryData[subcategory] = (subcategoryData[subcategory] || 0) + quantity;
  });

  // Prepare data for the bar chart
  const chartData = {
    labels: categoriess,
    datasets: [
      {
        label: 'Products per Category',
        data: categoriess.map(category => categoryDatad[category] || 0),
        backgroundColor: 'rgba(55, 99, 132, 0.6)', // Updated color scheme
        borderColor: 'rgba(55, 99, 132, 1)',
        borderWidth: 1,
        borderRadius: 5, // Rounded bars
        hoverBackgroundColor: 'rgba(55, 99, 132, 0.8)',
        hoverBorderColor: 'rgba(55, 99, 132, 1)',
      },
      {
        label: 'Products per Subcategory',
        data: subcategories.map(subcategory => subcategoryData[subcategory] || 0),
        backgroundColor: 'rgba(255, 159, 64, 0.6)', // New vibrant color
        borderColor: 'rgba(255, 159, 64, 1)',
        borderWidth: 1,
        borderRadius: 5, // Rounded bars
        hoverBackgroundColor: 'rgba(255, 159, 64, 0.8)',
        hoverBorderColor: 'rgba(255, 159, 64, 1)',
      }
    ]
  };

  // Chart options
  const options = {
    responsive: true,
    plugins: {
      legend: {
        position: 'top',
        labels: {
          font: {
            size: 14,
            family: 'Arial, sans-serif',
            weight: 'bold',
          },
          color: '#333', // Dark legend labels
        }
      },
      tooltip: {
        backgroundColor: '#333', // Dark tooltip background
        titleFont: {
          family: 'Arial, sans-serif',
          weight: 'bold',
          size: 16,
        },
        bodyFont: {
          family: 'Arial, sans-serif',
          size: 14,
        },
        titleColor: '#fff', // White title in tooltip
        bodyColor: '#fff',  // White body text in tooltip
        padding: 10,
        cornerRadius: 10,
      }
    },
    scales: {
      x: {
        stacked: true,
        grid: {
          color: '#ddd', // Light grid lines for better visual contrast
        },
        ticks: {
          font: {
            size: 12,
            family: 'Arial, sans-serif',
            weight: 'bold',
          },
          color: '#333', // Dark color for X-axis ticks
        }
      },
      y: {
        stacked: true,
        beginAtZero: true,
        grid: {
          color: '#ddd', // Light grid lines
        },
        ticks: {
          font: {
            size: 12,
            family: 'Arial, sans-serif',
            weight: 'bold',
          },
          color: '#333', // Dark color for Y-axis ticks
        }
      }
    },
    animation: {
      duration: 1000, // Slow down animation for better impact
      easing: 'easeOutBounce', // Easing effect for a smooth animation
    }
  };

  // Prepare data for the bar chart
  const storeNames = storeState?.map((store) => store.storeName) || [];
  const storeCount = storeState?.map((store) => store._id) || []; // We use the store's _id as a count indicator

  const data = {
    labels: storeNames,
    datasets: [
      {
        label: "Number of Stores",
        data: storeCount.map(() => 1), // All stores are counted as 1 per entry
        backgroundColor: "rgba(75, 192, 192, 0.6)",
        borderColor: "rgba(75, 192, 192, 1)",
        borderWidth: 1,
      },
    ],
  };

  // Bar chart options
  const options1 = {
    responsive: true,
    plugins: {
      tooltip: {
        callbacks: {
          label: function (tooltipItem) {
            return `Store: ${storeState[tooltipItem.dataIndex]?.storeName}`;
          },
        },
      },
    },
    scales: {
      x: {
        title: {
          display: true,
          text: "Store Names",
        },
      },
      y: {
        title: {
          display: true,
          text: "Store Count",
        },
        beginAtZero: true,
      },
    },
  };

  //console.log("🚀 ~ MerchantDashboard ~ filteredProduct:", filteredProduct)


  if (isDashboardLoading && !productData.length) {
    return <Loading variant="dashboard" />;
  }
  if (isError && (!productsMerchant || !productsMerchant.length)) {
    const errorText = typeof message === "object" ? message?.message || "Something went wrong!" : String(message || "Something went wrong!");
    return <p className="p-4 text-red-500">Error: {errorText}</p>;
  }
  const handleSeeMore = () => {
    navigate("list-product");
  };

  return (
    <div className="dashboard p-6 font-sans">
      <div className="merchant-dashboard p-6 space-y-8 mb-4">
        <h2 className="text-3xl font-semibold text-gray-900 flex items-center space-x-2">
          <span>👨‍💼</span>
          <span>Merchant Dashboard</span>
        </h2>

        <h2 className="text-2xl font-semibold text-gray-800 flex items-center space-x-2">
          <span>Hello {user.firstname} 👋</span>
        </h2>

        {/* Total Revenue Section */}
        <div className="total-sales mt-6 p-6 bg-green-100 border-l-4 border-green-400 rounded-lg shadow-lg flex items-center space-x-4">
          <div className="icon bg-green-600 text-white p-3 rounded-full">
            <i className="fas fa-dollar-sign text-xl"></i>
          </div>
          <div>
            <h3 className="text-xl font-semibold text-green-800">Total Revenue</h3>
            <p className="text-2xl font-bold text-green-700">{totalSales.toFixed(2)}</p>
          </div>
          <div className="icon text-green-600 text-4xl mr-4">
            <span role="img" aria-label="dollar-sign">💰</span>
          </div>
        </div>

        {/* Total Orders Section */}
        <div className="total-orders mt-6 p-6 bg-emerald-100 border-l-4 border-blue-400 rounded-lg shadow-lg flex items-center space-x-4">
          <div className="icon bg-[#1B4332] text-white p-3 rounded-full">
            <i className="fas fa-box-open text-xl"></i>
          </div>
          <div>
            <h3 className="text-xl font-semibold text-blue-800">Total Orders</h3>
            <p className="text-2xl font-bold text-[#1B4332]">{filteredOrders?.length}</p>
          </div>
          <div className="icon text-[#1B4332] text-4xl mr-4">
            <span role="img" aria-label="shopping-bag">🛒</span>
          </div>
        </div>

        {/* Total Products Section */}
        <div className="total-products mt-6 p-6 bg-yellow-100 border-l-4 border-yellow-400 rounded-lg shadow-lg flex items-center space-x-4">
          <div className="icon bg-yellow-600 text-white p-3 rounded-full">
            <i className="fas fa-cogs text-xl"></i>
          </div>
          <div>
            <h3 className="text-xl font-semibold text-yellow-800">Total Products</h3>
            <p className="text-2xl font-bold text-yellow-700">{productData?.length}</p>
          </div>
          <div className="icon text-yellow-600 text-4xl mr-4">
            <span role="img" aria-label="box">📦</span>
          </div>
        </div>
        
      </div>

      <div className="p-4">
        <Bar data={chartData} options={options} />
      </div>
      {/* Render the Bar Chart */}
      <div className="chart-container mt-8">
        <Bar data={data} options={options1} />
      </div>


      {/* Section for recently added 10 products */}
      <div className="recent-products mt-8 p-6 bg-white rounded-lg shadow-lg">
        <h3 className="text-2xl font-semibold text-gray-900 mb-6">Recently Added Products</h3>

        {sortedRecentProducts.length > 0 ? (
          <>
            {/* Table headers */}
            <div className="grid grid-cols-5 gap-6 font-semibold text-gray-700 mb-6">
              <span className="col-span-1 text-left">Product Name</span>
              <span className="text-left">Brand</span>
              <span className="text-left">Store</span>
              <span className="text-left">Price</span>
              <span className="text-left">Date</span>
            </div>

            {/* Product List */}
            <ul className="recent-products-list space-y-6">
              {sortedRecentProducts
                .slice(0, showAllProducts ? sortedRecentProducts.length : 10)
                .map((product) => (
                  <li
                    key={product._id}
                    className="product-item bg-gray-50 p-5 rounded-lg shadow-md transition-all transform hover:scale-105 hover:bg-teal-50"
                  >
                    <div className="product-info grid grid-cols-5 gap-6 items-center">
                      <span className="product-name font-medium text-teal-600 hover:text-teal-800">
                        {product.title}
                      </span>
                      <span className="product-brand text-gray-600">{product.brand}</span>
                      <span className="product-store italic text-gray-600">
                        {product.store?.storeName || "Unknown Store"}
                      </span>
                      <span className="product-price font-semibold text-pink-600">
                        ${product.price.toFixed(2) || "N/A"}
                      </span>
                      <span className="product-date text-sm text-gray-500">
                        {new Date(product.updatedAt).toLocaleDateString()}
                      </span>
                    </div>
                  </li>
                ))}
            </ul>

            {/* "See More" button */}
            {!showAllProducts && (
              <button
                className="mt-6 text-teal-600 font-semibold hover:text-teal-800 transition-all"
                onClick={handleSeeMore}
              >
                See More Products
              </button>
            )}
          </>
        ) : (
          <p className="text-gray-600">No recent products available.</p>
        )}
      </div>



    </div>
  );
};

export default MerchantDashboard;
