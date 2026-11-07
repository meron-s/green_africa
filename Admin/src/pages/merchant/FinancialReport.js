import React, { useState } from "react";
import { Line, Bar } from "react-chartjs-2";
import { useSelector } from "react-redux";
import { jsPDF } from "jspdf";
import autoTable from "jspdf-autotable";
import { getEachMechantProduct } from "../../features/product/productSlice";
import "chart.js/auto";
import "tailwindcss/tailwind.css";
import { base_url } from "../../utils/baseUrl"
import { getOrders } from "../../features/auth/authSlice";
import { config } from "../../utils/axiosconfig";
import { PageSkeleton } from "../../components/Skeletons";
import useCachedFetch from "../../hooks/useCachedFetch";

const FinancialReport = () => {
    //const [orders, setOrders] = useState([]);
    const [selectedYear, setSelectedYear] = useState("all");
    const [selectedMonth, setSelectedMonth] = useState("all");
    //const reportRef = useRef();

    const productState = useSelector((state) => state?.product?.productsMerchant);


  const orderState = useSelector((state) => state?.auth?.orders);
  console.log("🚀 ~ FinancialReport ~ orderState:", orderState)
 
     const user = useSelector((state) => state?.auth?.user);
    const productData = productState?.data || [];
    const orderData = orderState?.orders || [];
    const productsCache = useCachedFetch(
      `merchant-products:${user?._id}`,
      getEachMechantProduct,
      user?._id,
      { enabled: Boolean(user?._id), hasData: productData.length > 0 }
    );
    const ordersCache = useCachedFetch("orders", getOrders, config, {
      hasData: orderData.length > 0,
    });
      const IfilteredOrders = orderData.filter(
        (order) =>
          order?.cart?.some((item) => item.postedByUserId === user?._id)
    );
      console.log("🚀 ~ FinancialReport ~ IfilteredOrders:", IfilteredOrders)
    const orders = IfilteredOrders;
    const ordersNumber = IfilteredOrders.length
    
    const totSales = ordersNumber;
    if (productsCache.isInitialLoading || ordersCache.isInitialLoading) {
      return <PageSkeleton variant="dashboard" />;
    }
    // Filter orders by month and year
    // Filtering logic
    // Filtering logic
    const filteredOrders = orders.filter((order) => {
        const orderDate = new Date(order.createdAt);
        const matchesYear = selectedYear === "all" || orderDate.getFullYear() === parseInt(selectedYear);
        const matchesMonth = selectedMonth === "all" || orderDate.getMonth() + 1 === parseInt(selectedMonth);
        return matchesYear && matchesMonth;
    });

    // Get product details by ID
    const getProductDetails = (productId) => {
        return productState?.data?.find((product) => product._id === productId) || {};
    };

    // Total revenue calculation
    const totalRevenueTable = filteredOrders.reduce((sum, order) => sum + order.totalPriceAfterDiscount, 0);

    // Process data for charts
    const monthlySales = {};
    let totalRevenue = 0;

    filteredOrders.forEach((order) => {
        const month = new Date(order.createdAt).toLocaleString("default", { month: "short" });
        monthlySales[month] = (monthlySales[month] || 0) + order.totalPriceAfterDiscount;
        totalRevenue += order.totalPriceAfterDiscount;
    });

    const lineChartData = {
        labels: Object.keys(monthlySales),
        datasets: [
            {
                label: "Monthly Revenue ($)",
                data: Object.values(monthlySales),
                fill: true,
                backgroundColor: "rgba(59, 130, 246, 0.2)", // Soft blue gradient
                borderColor: "#1B4332", // Vivid blue line
                pointBackgroundColor: "#ffffff", // White points
                pointBorderColor: "#1B4332",
                pointHoverRadius: 6,
                pointRadius: 4,
                borderWidth: 2,
                tension: 0.3, // Smoother line curve
            },
        ],
    };


    const barChartData = {
        labels: Object.keys(monthlySales),
        datasets: [
            {
                label: "Sales",
                data: Object.values(monthlySales),
                backgroundColor: "#1B4332",
            },
        ],
    };

    // Generate PDF with logo
    const generatePDF = (type) => {
        const doc = new jsPDF();

        // Add Logo
        const imgData = "/assets/img/icon.png";
        doc.addImage(imgData, "PNG", 10, 10, 20, 20);

        doc.setFont("helvetica", "bold");
        doc.setFontSize(16);
        doc.text("Sales & Revenue Report", 75, 15);

        doc.setFontSize(10);
        doc.text(`Generated on: ${new Date().toLocaleDateString()}`, 75, 25);

        // Define columns
        const columns = ["Date", "Customer", "Amount", "Status"];
        const rows = filteredOrders.map((order) => [
            new Date(order.createdAt).toLocaleDateString(),
            `${order.first_name} ${order.last_name}`,
            `$${order.totalPriceAfterDiscount}`,
            order.orderStatus,
        ]);

        autoTable(doc, {
            head: [columns],
            body: rows,
            startY: 35,
            theme: "grid",
            headStyles: { fillColor: [0, 0, 0] },
        });

        doc.save(`sales_report_${type}.pdf`);
    };

    return (
        <div className="bg-black text-white min-h-screen p-10">
            <h1 className="text-3xl font-semibold text-center mb-8">📊 Sales & Revenue Reports</h1>

            {/* Revenue Summary & Export Buttons */}
            <div className="flex flex-wrap justify-between mb-8">
                <div className="bg-gray-900 p-6 rounded-lg shadow-lg w-64 text-center">
                    <h2 className="text-xl font-semibold">Total Revenue</h2>
                    <p className="text-2xl font-bold text-teal-500"><span className="text-sm">ETB</span> {totalRevenue}</p>
                </div>
                <div className="bg-gray-900 p-6 rounded-lg shadow-lg w-64 text-center">
                    <h2 className="text-xl font-semibold">Total sales</h2>
                    <p className="text-2xl font-bold text-teal-500"> {totSales}</p>
                </div>

                <div className="space-x-4 flex">
                    <button
                        onClick={() => generatePDF("monthly")}
                        className="bg-gray-800 hover:bg-gray-700 transition px-6 py-2 rounded-lg shadow-lg flex items-center gap-2"
                    >
                        📄 Export Monthly PDF
                    </button>
                    <button
                        onClick={() => generatePDF("yearly")}
                        className="bg-gray-800 hover:bg-gray-700 transition px-6 py-2 rounded-lg shadow-lg flex items-center gap-2"
                    >
                        📄 Export Yearly PDF
                    </button>
                </div>
            </div>

            {/* Month & Year Filter */}
            <div className="flex gap-4 mb-6">
                <select
                    value={selectedYear}
                    onChange={(e) => setSelectedYear(Number(e.target.value))}
                    className="bg-gray-800 p-2 rounded text-white"
                >
                    {[2025, 2024, 2023].map((year) => (
                        <option key={year} value={year}>
                            {year}
                        </option>
                    ))}
                </select>
                <select
                    value={selectedMonth}
                    onChange={(e) => setSelectedMonth(e.target.value === "all" ? "all" : Number(e.target.value))}
                    className="bg-gray-800 p-2 rounded text-white"
                >
                    <option value="all">All Months</option>
                    {Array.from({ length: 12 }, (_, i) => (
                        <option key={i + 1} value={i + 1}>
                            {new Date(0, i).toLocaleString("default", { month: "long" })}
                        </option>
                    ))}
                </select>
            </div>

            {/* Charts */}
            <div className="bg-gray-900 p-6 rounded-lg shadow-lg border border-gray-700">
                <div className="flex justify-between items-center mb-4">
                    <h2 className="text-xl font-semibold text-white">📈 Revenue Trends</h2>
                    <span className="text-gray-400 text-sm">Monthly Performance</span>
                </div>
                <div className="relative w-full h-72">
                    <Line
                        data={lineChartData}
                        options={{
                            maintainAspectRatio: false,
                            responsive: true,
                            plugins: {
                                legend: { display: false },
                                tooltip: {
                                    callbacks: {
                                        label: (tooltipItem) =>
                                            `Revenue: $${tooltipItem.raw.toLocaleString()}`,
                                    },
                                },
                            },
                            scales: {
                                x: {
                                    grid: { display: false },
                                    ticks: { color: "#ffffff" },
                                },
                                y: {
                                    grid: { color: "rgba(255,255,255,0.2)" },
                                    ticks: { color: "#ffffff", callback: (value) => `$${value}` },
                                },
                            },
                        }}
                    />
                </div>
            </div>


            {/* Bar Chart */}
            <div className="mt-10 bg-gray-900 p-6 rounded-lg shadow-lg">
                <h2 className="text-lg font-semibold mb-3">📊 Monthly Sales Comparison</h2>
                <Bar data={barChartData} />
            </div>

            {/* Sales Table */}
            <div className="p-6 text-white bg-black min-h-screen">
                {/* Filters */}
                <div className="flex gap-4 mb-4">
                    <select
                        className="p-2 bg-gray-800 rounded"
                        value={selectedYear}
                        onChange={(e) => setSelectedYear(e.target.value)}
                    >
                        <option value="all">All Years</option>
                        {[...new Set(orders.map((order) => new Date(order.createdAt).getFullYear()))].map((year) => (
                            <option key={year} value={year}>
                                {year}
                            </option>
                        ))}
                    </select>

                    <select
                        className="p-2 bg-gray-800 rounded"
                        value={selectedMonth}
                        onChange={(e) => setSelectedMonth(e.target.value)}
                    >
                        <option value="all">All Months</option>
                        {Array.from({ length: 12 }, (_, i) => i + 1).map((month) => (
                            <option key={month} value={month}>
                                {new Date(0, month - 1).toLocaleString("default", { month: "long" })}
                            </option>
                        ))}
                    </select>
                </div>

                {/* Orders Table */}
                <div className="overflow-x-auto">
                    <table className="w-full border border-gray-700">
                        <thead className="bg-gray-800">
                            <tr>
                                <th className="p-4">Date</th>
                                <th className="p-4">CustomerName</th>
                                <th className="p-4">ProductName</th>
                                <th className="p-4">ProductCategory</th>
                                <th className="p-4">Amount</th>
                                <th className="p-4">Status</th>
                            </tr>
                        </thead>
                        <tbody>
                            {filteredOrders.map((order) => (
                                order.cart.map((item, index) => {
                                    const product = getProductDetails(item.product);
                                    return (
                                        <tr key={index} className="border-b border-gray-700">
                                            {index === 0 && (
                                                <>
                                                    <td className="p-4" rowSpan={order.cart.length}>
                                                        {new Date(order.createdAt).toLocaleDateString()}
                                                    </td>
                                                    <td className="p-4" rowSpan={order.cart.length}>
                                                        {order.first_name} {order.last_name}
                                                    </td>
                                                </>
                                            )}
                                            <td className="p-4">{product?.title || "Unknown Product"}</td>
                                            <td className="p-4">
                                                {product?.category}

                                            </td>
                                            <td className="p-4">ETB {order.totalPriceAfterDiscount}</td>
                                            {index === 0 && (
                                                <td
                                                    className={`p-4 font-bold ${order.orderStatus === "pending" ? "text-yellow-400" : "text-green-400"
                                                        }`}
                                                    rowSpan={order.cart.length}
                                                >
                                                    {order.orderStatus}
                                                </td>
                                            )}
                                        </tr>
                                    );
                                })
                            ))}
                        </tbody>
                        <tfoot>
                            <tr className="font-bold border-t border-gray-700">
                                <td colSpan="4" className="p-4 text-right">
                                    Total Revenue:
                                </td>
                                <td className="p-4 flex gap-4">ETB {totalRevenueTable}</td>
                                <td></td>
                            </tr>
                        </tfoot>
                    </table>
                </div>
            </div>


        </div>
    );
};

export default FinancialReport;
