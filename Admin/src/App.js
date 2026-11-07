import { BrowserRouter as Router, Routes, Route } from "react-router-dom";
import React, { Suspense, lazy, useState, useEffect } from "react";
import MainLayout from "./components/MainLayout";
import SuperAdminMainLayout from "./components/SuperAdminMainLayout";
import { OpenRoutes } from "./routing/OpenRoutes";
import { PrivateRoutes } from "./routing/PrivateRoutes";
import { PageSkeleton } from "./components/Skeletons";
const Dashboard = lazy(() => import("./pages/Dashboard"));
const Login = lazy(() => import("./pages/Login"));
const LandingPage = lazy(() => import("./pages/LandingPage"));
const PrivacyPolicy = lazy(() => import("./pages/PrivacyPolicy"));
const Enquiries = lazy(() => import("./pages/Enquiries"));
const Bloglist = lazy(() => import("./pages/Bloglist"));
//const Blogcatlist = lazy(() => import("./pages/Blogcatlist"));
const Orders = lazy(() => import("./pages/Orders"));
const Customers = lazy(() => import("./pages/Customers"));
const Categorylist = lazy(() => import("./pages/Categorylist"));
const Productlist = lazy(() => import("./pages/Productlist"));
const EditProduct = lazy(() => import("./pages/EditProducts.js"));
const Addblog = lazy(() => import("./pages/Addblog"));
const Addblogcat = lazy(() => import("./pages/Addblogcat"));
const Blogcatlist = lazy(() => import("./pages/Blogcatlist"));
const BlogSubcategorylist = lazy(() => import("./pages/bSubcategoryList"));

const Addcat = lazy(() => import("./pages/Addcat"));
const AddSubCat = lazy(() => import("./pages/AddSubCat"));
const AddBlogSubCat = lazy(() => import("./pages/AddblogSubcat"));
const Addproduct = lazy(() => import("./pages/Addproduct"));
const Couponlist = lazy(() => import("./pages/Couponlist"));
const AddCoupon = lazy(() => import("./pages/AddCoupon"));
const ViewEnq = lazy(() => import("./pages/ViewEnq"));
const ViewOrder = lazy(() => import("./pages/ViewOrder"));
const Subcategorylist = lazy(() => import("./pages/subCategorylist"));

const Register = lazy(() => import("./pages/superAdmin/Register"));
const VerfyMessage = lazy(() => import("./pages/superAdmin/verifyMessage"));
const ResetPassword = lazy(() => import("./pages/superAdmin/ResetPassword"));
const ForgotPassword = lazy(() => import("./pages/superAdmin/ForgotPassword"));
const PasswordChangeSuccessPage = lazy(() => import("./pages/superAdmin/chnagePassword"));
const MerchantList = lazy(() => import("./pages/superAdmin/MerchantList"));
const AdminList = lazy(() => import("./pages/superAdmin/AdminList"))
const Activity = lazy(() => import("./pages/superAdmin/adminActivityTrack"));
const AllAdminActivity = lazy(() => import("./pages/superAdmin/AllAdminActivity"));
const MerchantActivity = lazy(() => import("./pages/superAdmin/MerchantActivity"));
const EachMerchantActivity = lazy(() => import("./pages/superAdmin/eachMerchantTracker"));
const DocumentVerify = lazy(() => import("./pages/superAdmin/verify_doc"));
const EachMerchantStore = lazy(() => import("./pages/superAdmin/eachMerchantStore"));
const EachActivityDetail = lazy(() => import("./pages/superAdmin/ActivtyDetail.js"));
const Profile = lazy(() => import("./pages/superAdmin/profile.js"));
const UserProfile = lazy(() => import("./pages/superAdmin/UserProfile.js"));
const SuperAdminOrders = lazy(() => import("./pages/superAdmin/Order.js"));
const SuperAdminOrderDetail = lazy(() => import("./pages/superAdmin/OrderDetail.js"));
const SuperAdminProductDetails = lazy(() => import("./pages/superAdmin/productDetail.js"))
//const Chat=lazy(()=>import("./pages/Chat/chat.js"));
const NotApprovedProductlist = lazy(() => import("./pages/superAdmin/NotApprovedProducts.js"))

const ProductDetails = lazy(() => import("./pages/merchant/ProductDetail.js"));
const AddStore = lazy(() => import("./pages/merchant/AddStore"));
const ListStore = lazy(() => import("./pages/merchant/ListStore"));
const StoreProduct = lazy(() => import("./pages/merchant/storeProduct"));
const UserCount = lazy(() => import("./pages/superAdmin/superAdminDashboard"));
const PackageList = lazy(() => import("./pages/superAdmin/packageList.js"));
const Package = lazy(() => import("./pages/superAdmin/AddNewPackage.js"));
const SalesRevenueReports = lazy(() => import("./pages/superAdmin/Sales_Revenue_Reports.js"));

// Chat System (New)
const ChatList = lazy(() => import("./pages/Chat/NewChatList"));
const ChatRoom = lazy(() => import("./pages/Chat/NewChatRoom"));
const CustomerProducts = lazy(() => import("./pages/Chat/CustomerProducts"));

function App() {
  return (
    <Router>
      <Suspense fallback={<PageSkeleton />}>
        <Routes>
          {/* Landing Page - Public - No Skeleton */}
          <Route path="/" element={<LandingPage />} />
          <Route path="/privacy-policy" element={<PrivacyPolicy />} />
          <Route path="/privacy" element={<PrivacyPolicy />} />
          
          {/* Login - Public */}
          <Route
            path="/login"
            element={
              <OpenRoutes>
                <Login />
              </OpenRoutes>
            }
          />

          <Route path="/reset-password" element={<ResetPassword />} />
          <Route path="/ForgotPassword" element={<ForgotPassword />} />
          <Route path="/PasswordChangeSuccessPage" element={<PasswordChangeSuccessPage />} />

          <Route
            path="/admin"
            element={
              <PrivateRoutes allowedRoles={["admin"]}>
                <MainLayout />
              </PrivateRoutes>
            }
          >
            <Route index element={<Dashboard />} />
            <Route path="enquiries" element={<Enquiries />} />
            <Route path="enquiries/:id" element={<ViewEnq />} />
            <Route path="blog-list" element={<Bloglist />} />
            <Route path="blog" element={<Addblog />} />
            <Route path="blog/:id" element={<Addblog />} />
            <Route path="coupon-list" element={<Couponlist />} />
            <Route path="coupon" element={<AddCoupon />} />
            <Route path="coupon/:id" element={<AddCoupon />} />
            <Route path="customers" element={<Customers />} />
            <Route path="list-category" element={<Categorylist />} />
            <Route path="list-subcategory" element={<Subcategorylist />} />
            <Route path="blog-subcategory-list" element={<BlogSubcategorylist />} />
            <Route path="category" element={<Addcat />} />
            <Route path="category/:id" element={<Addcat />} />
            <Route path="subcategory" element={<AddSubCat />} />
            <Route path="blogSubcategory" element={<AddBlogSubCat />} />
            <Route path="subcategory/:id" element={<AddSubCat />} />
            <Route path="blogSubcategory/:id" element={<AddBlogSubCat />} />
            <Route path="blog-category" element={<Addblogcat />} />
            <Route path="blog-category/:id" element={<Addblogcat />} />
            <Route path="blog-category-list" element={<Blogcatlist />} />
            <Route path="blog-category-list/:id" element={<Blogcatlist />} />
            <Route path="Add-Store" element={<AddStore />} />
            <Route path="list-Store" element={<ListStore />} />
            <Route path="list-Store/:id" element={<AddStore />} />
            <Route path="list-store/store/:id" element={<StoreProduct />} />
            <Route path="list-product" element={<Productlist />} />
            <Route path="list-product/:id" element={<EditProduct />} />
            <Route path="list-product/view/:id" element={<ProductDetails />} />
            <Route path="product" element={<Addproduct />} />
            <Route path="product/:id" element={<Addproduct />} />
            <Route path="profile" element={<Profile />} />
            
            {/* Chat Routes */}
            <Route path="chat" element={<ChatList />} />
            <Route path="chat/customer/:customerId" element={<CustomerProducts />} />
            <Route path="chat/thread/:threadId" element={<ChatRoom />} />
          </Route>

          <Route
            path="/superAdmin"
            element={
              <PrivateRoutes allowedRoles={["superAdmin"]}>
                <SuperAdminMainLayout />
              </PrivateRoutes>
            }
          >
            <Route index element={<UserCount />} />
            <Route path="register" element={<Register />} />
            <Route path="message" element={<VerfyMessage />} />
            <Route path="merchantList" element={<MerchantList />} />
            <Route path="merchantList/:id" element={<EachMerchantActivity />} />
            <Route path="merchantList/list-Store/:id" element={<EachMerchantStore />} />
            <Route path="merchantList/list-store/:id/store/:id" element={<StoreProduct />} />
            <Route path="merchantActivity" element={<MerchantActivity />} />
            <Route path="Admin_Activity" element={<AllAdminActivity />} />
            <Route path="adminList" element={<AdminList />} />
            <Route path="adminList/:id" element={<Activity />} />
            <Route path="Verify_doc" element={<DocumentVerify />} />
            <Route path="activitylog/:id" element={<EachActivityDetail />} />
            <Route path="profile" element={<Profile />} />
            <Route path="Profile/:id" element={<UserProfile />} />
            <Route path=":id" element={<SuperAdminProductDetails />} />
            <Route path="blog-list" element={<Bloglist />} />
            <Route path="blog" element={<Addblog />} />
            <Route path="blog/:id" element={<Addblog />} />
            <Route path="Add-Store" element={<AddStore />} />
            <Route path="list-Store" element={<ListStore />} />
            <Route path="list-Store/:id" element={<AddStore />} />
            <Route path="list-store/store/:id" element={<StoreProduct />} />
            <Route path="list-product" element={<Productlist />} />
            <Route path="list-product/:id" element={<EditProduct />} />
            <Route path="list-product/view/:id" element={<ProductDetails />} />
            <Route path="product" element={<Addproduct />} />
            <Route path="product/:id" element={<Addproduct />} />
            <Route path="list-category" element={<Categorylist />} />
            <Route path="list-subcategory" element={<Subcategorylist />} />
            <Route path="blog-subcategory-list" element={<BlogSubcategorylist />} />
            <Route path="category" element={<Addcat />} />
            <Route path="category/:id" element={<Addcat />} />
            <Route path="subcategory" element={<AddSubCat />} />
            <Route path="subcategory/:id" element={<AddSubCat />} />
            <Route path="customers" element={<Customers />} />
            <Route path="coupon-list" element={<Couponlist />} />
            <Route path="coupon" element={<AddCoupon />} />
            <Route path="coupon/:id" element={<AddCoupon />} />
            <Route path="blog-category" element={<Addblogcat />} />
            <Route path="blog-category/:id" element={<Addblogcat />} />
            <Route path="blog-category-list" element={<Blogcatlist />} />
            <Route path="blog-category-list/:id" element={<Blogcatlist />} />
            <Route path="blogSubcategory" element={<AddBlogSubCat />} />
            <Route path="blogSubcategory/:id" element={<AddBlogSubCat />} />
            <Route path="enquiries" element={<Enquiries />} />
            <Route path="enquiries/:id" element={<ViewEnq />} />
            <Route path="List-package" element={<PackageList />} />
            <Route path="Package/:id" element={<Package />} />
            <Route path="Package" element={<Package />} />
            <Route path="approve_product" element={<NotApprovedProductlist />} />
            
            {/* Chat Routes */}
            <Route path="chat" element={<ChatList />} />
            <Route path="chat/customer/:customerId" element={<CustomerProducts />} />
            <Route path="chat/thread/:threadId" element={<ChatRoom />} />
          </Route>
        </Routes>
      </Suspense>
    </Router>
  );
}

export default App;
