import { createSlice, createAsyncThunk, createAction } from "@reduxjs/toolkit";
import productService from "./productService";

export const getProducts = createAsyncThunk(
  "product/get-products",
  async (_, thunkAPI) => {
    try {
      return await productService.getProducts();
    } catch (error) {
      return thunkAPI.rejectWithValue(error?.response?.data || error?.message || "Failed to fetch products");
    }
  }
);


export const getNotApprovedProducts = createAsyncThunk(
  "product/get-Not-approved-products",
  async (status, thunkAPI) => {
    try {
      return await productService.getNotApprovedProducts(status);
    } catch (error) {
      return thunkAPI.rejectWithValue(error?.response?.data || error?.message || "Failed to fetch pending products");
    }
  }
);


export const getAProduct = createAsyncThunk(
  "blog/get-product",
  async (id, thunkAPI) => {
    try {
      return await productService.getProduct(id);
    } catch (error) {
      return thunkAPI.rejectWithValue(error?.response?.data || error?.message || "Failed to fetch product");
    }
  }
);

export const createProducts = createAsyncThunk(
  "product/create-products",
  async (productData, thunkAPI) => {
    try {
      return await productService.createProduct(productData);
    } catch (error) {
      return thunkAPI.rejectWithValue(error?.response?.data || error?.message || "Failed to create product");
    }
  }
);
export const deleteAProduct = createAsyncThunk(
  "product/delete-product",
  async (arg, thunkAPI) => {
    try {
      const id = typeof arg === "object" ? (arg.id || arg.productId || arg.product_id) : arg;
      const userId = typeof arg === "object" ? arg.userId : undefined;
      const response = await productService.deleteproduct({ id, userId });
      return { ...response, id, _id: id, deletedId: id };
    } catch (error) {
      return thunkAPI.rejectWithValue(error?.response?.data || error?.message || "Failed to delete product");
    }
  }
);

export const updateAProduct = createAsyncThunk(
  "product/update-product",
  async (productData, thunkAPI) => {
    try {
      return await productService.updateProduct(productData);
    } catch (error) {
      const errorMsg =
        error.response?.data?.message ||
        error.response?.data?.error ||
        error.message ||
        "Failed to update product";
      return thunkAPI.rejectWithValue(errorMsg);
    }
  }
);


// new 
export const fetchDashboardData = createAsyncThunk(
  "dashboard/fetchDashboardData",
  async (merchantId, thunkAPI) => {
    try {
      const data = await productService.fetchDashboardData(merchantId);
      return data; 
    } catch (error) {
      return thunkAPI.rejectWithValue(error.message);
    }
  }
);

export const fetchRecentProducts = createAsyncThunk(
  "product/fetchRecentProducts",
  async (merchantId, thunkAPI) => {
    try {
      const data = await productService.fetchRecentProducts(merchantId); 
     
      return data;
    } catch (error) {
      return thunkAPI.rejectWithValue(error.message); 
    }
  }
);


export const SuperAdminfetchDashboardData = createAsyncThunk(
  "dashboard/fetchDashboardData",
  async (__, thunkAPI) => {
    try {
    
      const data = await productService.SuperAdminfetchDashboardData();
      return data; 
    } catch (error) {
      return thunkAPI.rejectWithValue(error.message); 
    }
  }
);

export const SuperAdminfetchRecentProducts = createAsyncThunk(
  "product/fetchRecentProducts",
  async (__, thunkAPI) => {
    try {
      const data = await productService.SuperAdminfetchRecentProducts();
      return data;
    } catch (error) {
      return thunkAPI.rejectWithValue(error.message); 
    }
  }
);

export const getStoreProducts = createAsyncThunk(
  "product/getStoreProducts",
  async (storeId,thunkAPI) => {
    try {
      return await productService.getStoreProducts(storeId);
    } catch (error) {
      return thunkAPI.rejectWithValue(error);
    }
  }
);


export const getEachMechantProduct = createAsyncThunk(
  "product/get-eachMerchantproduct",
  async (MerchantId, thunkAPI) => {
    try {
      
      return await productService.getEachMechantProduct(MerchantId);
    } catch (error) {
      return thunkAPI.rejectWithValue(error);
    }
  }
);

export const updateProductStatus = createAsyncThunk(
  "product/update-product-status", // Use a unique action type here
  async (productData, thunkAPI) => {
    try {
      return await productService.updateProductStatus(productData);
    } catch (error) {
      return thunkAPI.rejectWithValue(error);
    }
  }
);export const getProduct = createAsyncThunk(
  "product/get-product",
  async (id, thunkAPI) => {
    try {
      return await productService.getProduct(id);
    } catch (error) {
      return thunkAPI.rejectWithValue(error);
    }
  }
);




export const resetState = createAction("product/resetState");

const initialState = {
  products: [],
  pendingProducts: [],
  approvalProductsByStatus: {},
  storeProductsById: {},
  detailsById: {},
  selectedProduct: null,
  createdProduct: null,
  updatedProduct: null,
  productName: "",
  productDesc: "",
  productPrice: "",
  productOldPrice: "",
  productBrand: "",
  productCategory: "",
  productSubcategory: "",
  productTag: "",
  productColors: [],
  productQuantity: "",
  productImages: [],
  productStore: "",
  productUnit: "",
  productAttributes: {},
  isError: false,
  isLoading: false,
  isSuccess: false,
  message: "",
};
export const productSlice = createSlice({
  name: "product",
  products:[],

  initialState,
  reducers: {},
  extraReducers: (builder) => {
    builder
      .addCase(getProducts.pending, (state) => {
        state.isLoading = true;
      })
      .addCase(getProducts.fulfilled, (state, action) => {
        state.isLoading = false;
        state.isError = false;
        state.isSuccess = true;
        state.products = action.payload;
      })
      .addCase(getProducts.rejected, (state, action) => {
        state.isLoading = false;
        state.isError = true;
        state.isSuccess = false;
        state.message = action.error?.message || action.payload || "Failed to fetch products";
      })
      .addCase(getNotApprovedProducts.pending, (state) => {
        state.isLoading = true;
      })
      .addCase(getNotApprovedProducts.fulfilled, (state, action) => {
        state.isLoading = false;
        state.isError = false;
        state.isSuccess = true;
        state.pendingProducts = action.payload;
        state.approvalProductsByStatus[action.meta.arg || "pending"] = action.payload;
      })
      .addCase(getNotApprovedProducts.rejected, (state, action) => {
        state.isLoading = false;
        state.isError = true;
        state.isSuccess = false;
        state.message = action.error?.message || action.payload || "Failed to fetch pending products";
      })
      .addCase(createProducts.pending, (state) => {
        state.isLoading = true;
      })
      .addCase(createProducts.fulfilled, (state, action) => {
        state.isLoading = false;
        state.isError = false;
        state.isSuccess = true;
        state.createdProduct = action.payload;
        
        // Add to state.products array
        if (action.payload) {
          state.products = [action.payload, ...(Array.isArray(state.products) ? state.products : [])];
        }
        
        // Add to state.productsMerchant array (for merchant product list)
        if (action.payload) {
          if (!state.productsMerchant || !state.productsMerchant.data) {
            state.productsMerchant = { data: [action.payload] };
          } else if (Array.isArray(state.productsMerchant.data)) {
            state.productsMerchant.data = [action.payload, ...state.productsMerchant.data];
          }
          console.log('[Redux] Added to productsMerchant, now has:', state.productsMerchant.data.length, 'products');
        }
        
        // Add to state.storeProductsById (for store product lists)
        if (action.payload?.store) {
          const storeId = action.payload.store._id || action.payload.store;
          if (storeId && state.storeProductsById) {
            if (Array.isArray(state.storeProductsById[storeId])) {
              state.storeProductsById[storeId] = [action.payload, ...state.storeProductsById[storeId]];
            } else if (state.storeProductsById[storeId]?.data && Array.isArray(state.storeProductsById[storeId].data)) {
              state.storeProductsById[storeId].data = [action.payload, ...state.storeProductsById[storeId].data];
            }
          }
        }
      })
      .addCase(createProducts.rejected, (state, action) => {
        state.isLoading = false;
        state.isError = true;
        state.isSuccess = false;
        state.message = action.error?.message || action.payload || "Failed to create product";
      })
      .addCase(getAProduct.pending, (state) => {
        state.isLoading = true;
      })
      .addCase(getAProduct.fulfilled, (state, action) => {
        state.isLoading = false;
        state.isError = false;
        const p = action.payload || {};
        state.productName = p.title || "";
        state.productDesc = p.description || "";
        state.productPrice = p.price ?? "";
        state.productOldPrice = p.old_price ?? p.oldPrice ?? "";
        state.productBrand = p.brand || "";
        state.productCategory = typeof p.category === "object" ? (p.category?.title || p.category?.name || "") : (p.category || "");
        state.productSubcategory = typeof p.subcategory === "object" ? (p.subcategory?.title || p.subcategory?.name || "") : (p.subcategory || p.subCategory || "");
        state.productTag = p.tags || "";
        state.productColors = p.color || p.colors || [];
        state.productQuantity = p.quantity ?? "";
        state.productUnit = p.unit || "";
        let parsedAttrs = p.attributes;
        if (typeof parsedAttrs === "string") {
          try { parsedAttrs = JSON.parse(parsedAttrs); } catch (_) { parsedAttrs = {}; }
        }
        state.productAttributes = (parsedAttrs && typeof parsedAttrs === "object" && !Array.isArray(parsedAttrs)) ? parsedAttrs : {};
        state.productImages = p.images || (p.colors?.flatMap(c => c.images)) || [];
        state.productStore = (p.store && typeof p.store === "object") ? (p.store._id || p.store.id) : (p.store || "");
        state.selectedProduct = p;
        if (action.meta?.arg) {
          state.detailsById[action.meta.arg] = p;
        }
      })
      .addCase(getAProduct.rejected, (state, action) => {
        state.isLoading = false;
        state.isError = true;
        state.isSuccess = false;
        state.message = action.error?.message || action.payload || "Failed to fetch product";
      })
      .addCase(deleteAProduct.pending, (state) => {
        state.isLoading = true;
      })
      .addCase(deleteAProduct.fulfilled, (state, action) => {
        state.isLoading = false;
        state.isError = false;
        state.isSuccess = true;
        state.deletedProduct = action.payload;
        const deletedId =
          action.payload?._id ||
          action.payload?.id ||
          action.payload?.deletedId ||
          (typeof action.meta?.arg === "object"
            ? action.meta.arg?.id || action.meta.arg?.productId || action.meta.arg?.product_id
            : action.meta?.arg);
        
        // Remove from state.products array
        if (deletedId && Array.isArray(state.products)) {
          state.products = state.products.filter(
            (p) => (p._id || p.id) !== deletedId
          );
        }
        
        // Remove from state.productsMerchant array (for merchant product list)
        if (deletedId && state.productsMerchant?.data && Array.isArray(state.productsMerchant.data)) {
          const beforeCount = state.productsMerchant.data.length;
          state.productsMerchant.data = state.productsMerchant.data.filter(
            (p) => (p._id || p.id) !== deletedId
          );
          const afterCount = state.productsMerchant.data.length;
          console.log('[Redux] Deleted from productsMerchant:', beforeCount, '→', afterCount);
        } else if (deletedId && Array.isArray(state.productsMerchant)) {
          state.productsMerchant = state.productsMerchant.filter(
            (p) => (p._id || p.id) !== deletedId
          );
        }

        // Remove from storeProductsById
        if (deletedId && state.storeProductsById) {
          Object.keys(state.storeProductsById).forEach((storeId) => {
            const storeProducts = state.storeProductsById[storeId];
            if (Array.isArray(storeProducts)) {
              state.storeProductsById[storeId] = storeProducts.filter(
                (p) => (p._id || p.id) !== deletedId
              );
            } else if (storeProducts?.data && Array.isArray(storeProducts.data)) {
              storeProducts.data = storeProducts.data.filter(
                (p) => (p._id || p.id) !== deletedId
              );
            }
          });
        }
      })
      .addCase(deleteAProduct.rejected, (state, action) => {
        state.isLoading = false;
        state.isError = true;
        state.isSuccess = false;
        state.message = action.error?.message || action.payload || "Failed to delete product";
      })
      .addCase(updateAProduct.pending, (state) => {
        state.isLoading = true;
      })
      .addCase(updateAProduct.fulfilled, (state, action) => {
        state.isLoading = false;
        state.isError = false;
        state.isSuccess = true;
        state.message = "Product Updated Successfully!";
        state.updatedProduct = action.payload;
        state.selectedProduct = action.payload;
        const updatedId = action.payload?._id || action.payload?.id;
        
        // Update in state.products array
        if (action.payload && Array.isArray(state.products)) {
          state.products = state.products.map((p) =>
            (p._id || p.id) === updatedId ? action.payload : p
          );
        }
        
        // Update in state.productsMerchant array (for merchant product list)
        if (updatedId && state.productsMerchant?.data && Array.isArray(state.productsMerchant.data)) {
          state.productsMerchant.data = state.productsMerchant.data.map((p) =>
            (p._id || p.id) === updatedId ? action.payload : p
          );
        }
        
        // Update in state.storeProductsById (for store product lists)
        if (updatedId && state.storeProductsById) {
          Object.keys(state.storeProductsById).forEach((storeId) => {
            const storeProducts = state.storeProductsById[storeId];
            if (Array.isArray(storeProducts)) {
              state.storeProductsById[storeId] = storeProducts.map((p) =>
                (p._id || p.id) === updatedId ? action.payload : p
              );
            } else if (storeProducts?.data && Array.isArray(storeProducts.data)) {
              storeProducts.data = storeProducts.data.map((p) =>
                (p._id || p.id) === updatedId ? action.payload : p
              );
            }
          });
        }
        
        // Update in state.detailsById (for product detail view)
        if (updatedId && state.detailsById) {
          state.detailsById[updatedId] = action.payload;
        }
      })
      .addCase(updateAProduct.rejected, (state, action) => {
        state.isLoading = false;
        state.isError = true;
        state.isSuccess = false;
        state.message = action.error?.message || action.payload || "Failed to update product";
      })

      // new

      .addCase(fetchDashboardData.pending, (state) => {
        state.isLoading = true;
        state.isError = null;
      })
      .addCase(fetchDashboardData.fulfilled, (state, action) => {
        state.isLoading = false;
        state.categories = action.payload || [];
        
      })
      .addCase(fetchDashboardData.rejected, (state, action) => {
        state.isLoading = false;
        state.isError = action.payload || "Failed to fetch data";
      })
      .addCase(fetchRecentProducts.pending, (state) => {
        state.isLoading = true;
      })
      .addCase(fetchRecentProducts.fulfilled, (state, action) => {
        state.isLoading = false;
        state.recentProducts = action.payload || []; // Ensure the payload is correctly assigned
      })
      .addCase(fetchRecentProducts.rejected, (state, action) => {
        state.isLoading = false;
        state.isError = true;
        state.message = action.error.message; 
      })
      .addCase(getEachMechantProduct.pending, (state) => {
        state.isLoading = true;
      })
      .addCase(getEachMechantProduct.fulfilled, (state, action) => {
        state.isLoading = false;
        state.isError = false;
        state.isSuccess = true;
        
        // Ensure consistent structure: { data: [] }
        if (action.payload && typeof action.payload === 'object' && 'data' in action.payload) {
          state.productsMerchant = action.payload;
        } else if (Array.isArray(action.payload)) {
          state.productsMerchant = { data: action.payload };
        } else {
          state.productsMerchant = { data: [] };
        }
        
        console.log('[Redux] productsMerchant updated:', state.productsMerchant.data?.length, 'products');
      })
      .addCase(getEachMechantProduct.rejected, (state, action) => {
        state.isLoading = false;
        state.isError = true;
        state.message = action.payload; // Set the error message
      })
      .addCase(getStoreProducts.pending, (state) => {
        state.isLoading = true; // Set loading state to true
        state.error = null; // Clear previous errors
      })
      .addCase(getStoreProducts.fulfilled, (state, action) => {
        state.isLoading = false; // Loading is complete
        state.storeProductsById[action.meta.arg] = action.payload;
      })
      .addCase(getStoreProducts.rejected, (state, action) => {
        state.isLoading = false; // Stop loading
        state.error = action.payload || "Failed to fetch store products"; // Save error message
      })
      .addCase(getProduct.pending, (state) => {
        state.isLoading = true; // Set loading state to true
        state.error = null; // Clear previous errors
      })
      .addCase(getProduct.fulfilled, (state, action) => {
        state.isLoading = false; // Loading is complete
        const p = action.payload || {};
        state.selectedProduct = p; 
        if (action.meta?.arg) {
          state.detailsById[action.meta.arg] = p;
        }
        state.productName = p.title || "";
        state.productDesc = p.description || "";
        state.productPrice = p.price ?? "";
        state.productOldPrice = p.old_price ?? p.oldPrice ?? "";
        state.productBrand = p.brand || "";
        state.productCategory = typeof p.category === "object" ? (p.category?.title || p.category?.name || "") : (p.category || "");
        state.productSubcategory = typeof p.subcategory === "object" ? (p.subcategory?.title || p.subcategory?.name || "") : (p.subcategory || p.subCategory || "");
        state.productTag = p.tags || "";
        state.productColors = p.color || p.colors || [];
        state.productQuantity = p.quantity ?? "";
        state.productUnit = p.unit || "";
        let parsedAttrs = p.attributes;
        if (typeof parsedAttrs === "string") {
          try { parsedAttrs = JSON.parse(parsedAttrs); } catch (_) { parsedAttrs = {}; }
        }
        state.productAttributes = (parsedAttrs && typeof parsedAttrs === "object" && !Array.isArray(parsedAttrs)) ? parsedAttrs : {};
        state.productImages = p.images || (p.colors?.flatMap(c => c.images)) || [];
        state.productStore = (p.store && typeof p.store === "object") ? (p.store._id || p.store.id) : (p.store || "");
      })
      .addCase(getProduct.rejected, (state, action) => {
        state.isLoading = false; // Stop loading
        state.error = action.payload || "Failed to fetch store products"; // Save error message
      })

      
      .addCase(resetState, (state) => {
        state.createdProduct = null;
        state.updatedProduct = null;
        state.productName = "";
        state.productDesc = "";
        state.productPrice = "";
        state.productOldPrice = "";
        state.productCategory = "";
        state.productSubcategory = "";
        state.productQuantity = "";
        state.productImages = [];
        state.productUnit = "";
        state.productAttributes = {};
        state.isSuccess = false;
        state.isError = false;
        state.message = "";
      });
  },
});
export default productSlice.reducer;
