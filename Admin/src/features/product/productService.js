import axios from "axios";
import { config, getConfig } from "../../utils/axiosconfig";
import { base_url } from "../../utils/baseUrl";

const getProducts = async () => {
  const response = await axios.get(`${base_url}product/`, getConfig());
  return response.data;
};
const getNotApprovedProducts = async (status) => {
  let endpoint = `${base_url}product/NotApproved`; // Default to pending
  
  // Adjust endpoint based on the status
  if (status === "approved") {
    endpoint = `${base_url}product/Approved`;
  } else if (status === "rejected") {
    endpoint = `${base_url}product/Rejected`;
  }
  //console.log(endpoint)
 

  try {
    const response = await axios.get(endpoint, getConfig());
    console.log(response);
    return response.data; // return the data to be used in the component
  } catch (error) {
    console.error("Error fetching products:", error);
    return [];
  }
};

const createProduct = async (product) => {
  const response = await axios.post(`${base_url}product/`, product, getConfig());

  return response.data;
};

const getProduct = async (id) => {
  
  const response = await axios.get(`${base_url}product/${id}`, getConfig());
  
  return response.data;
};

const updateProduct = async (product) => {
  const pData = product.productData || {};
  const response = await axios.put(
    `${base_url}product/${product.id}`,
    {
      ...pData,
      title: pData.title,
      description: pData.description,
      price: pData.price,
      old_price: pData.oldPrice ?? pData.old_price,
      oldPrice: pData.oldPrice ?? pData.old_price,
      brand: pData.brand,
      quantity: pData.quantity,
      category: pData.category,
      subcategory: pData.subcategory ?? pData.subCategory,
      subCategory: pData.subcategory ?? pData.subCategory,
      tags: pData.tags,
      color: pData.color,
      store: (pData.store && typeof pData.store === "object") ? (pData.store._id || pData.store.id) : pData.store,
      images: pData.images,
      attributes: pData.attributes,
    },
    getConfig()
  );

  return response.data;
};

const deleteproduct = async (data) => {
  const productId = typeof data === "object" ? (data.id || data.productId || data.product_id) : data;
  const userId = typeof data === "object" ? data.userId : undefined;
 
  const currentConfig = getConfig();
  const requestConfig = {
    ...currentConfig, 
    data: {
      userId, 
    },
  };
  
  const response = await axios.delete(`${base_url}product/${productId}`, requestConfig);
  return response.data;
};




//new


const fetchDashboardData = async (merchantId) => {
  try {
    const response = await axios.get(`${base_url}product/MerchantdashBoard/${merchantId}`, getConfig());
    return response.data;  
  } catch (error) {
    throw new Error(error.response ? error.response.data.message : error.message);
  }
};

const  fetchRecentProducts = async (merchantId) => {
  try {
    const response = await axios.get(`${base_url}product/recent/${merchantId}`, getConfig());
    console.log("fetchRecentProducts ",response.data);
     return response.data
  } catch (error) {
    throw new Error(error.response ? error.response.data.message : error.message);
  }
};


const  getEachMechantProduct = async (merchantId) => {
  try {
    const response = await axios.get(`${base_url}product/AllProduct/${merchantId}`, getConfig());
    
    return response.data;  
  } catch (error) {
    throw new Error(error.response ? error.response.data.message : error.message);
  }
};

const SuperAdminfetchDashboardData = async () => {
  try {
    const response = await axios.get(`${base_url}product/MerchantdashBoard`, getConfig());
    
    return response.data;  
  } catch (error) {
    throw new Error(error.response ? error.response.data.message : error.message);
  }
};

const  SuperAdminfetchRecentProducts = async () => {
  try {
    const response = await axios.get(`${base_url}product/recent`, getConfig());
   
    return response.data;
  } catch (error) {
    throw new Error(error.response ? error.response.data.message : error.message);
  }
};


const getStoreProducts = async (storeId) => {
try{
  const response = await axios.get(`${base_url}product/store/${storeId}`, getConfig());
  
  return response.data;}
  catch (error) {
    throw new Error(error.response ? error.response.data.message : error.message);
  }
};

export const updateProductStatus = async (payload) => {
  try {
    const response = await axios.put(`${base_url}product/${payload.productId}`, {
      ProductApproved: payload.ProductApproved,
      rejectionReason: payload.rejectionReason || null,
    }, getConfig());
    return response.data;
  } catch (error) {
    console.error('Error updating product status:', error);
    throw error.response?.data || error.message;
  }
};


const productService = {
  getProducts,
  createProduct,
  deleteproduct,
  updateProduct,
  getProduct,

  //new
  fetchRecentProducts,
  fetchDashboardData,
  getEachMechantProduct,
  SuperAdminfetchDashboardData,
  SuperAdminfetchRecentProducts,
  getStoreProducts,
  updateProductStatus,
  getNotApprovedProducts,
};

export default productService;
