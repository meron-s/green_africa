import { createSlice } from "@reduxjs/toolkit";

const initialState = {
  entries: {},
};

const mutationDomains = {
  product: ["products", "merchant-products:", "store-products:", "approval-products:", "dashboard:"],
  productCategory: ["categories"],
  productSubCategory: ["subcategories"],
  productTag: ["tags"],
  productSize: ["sizes"],
  brand: ["brands"],
  category: ["categories"],
  subcategory: ["subcategories"],
  tag: ["tags"],
  size: ["sizes"],
  color: ["colors"],
  blog: ["blogs"],
  blogcategory: ["blog-categories"],
  blogSubcategory: ["blog-subcategories"],
  blogSubCategory: ["blog-subcategories"],
  blogCategory: ["blog-categories"],
  coupon: ["coupons"],
  enquiry: ["enquiries"],
  store: ["stores:", "all-stores"],
  productStore: ["stores:", "all-stores", "store-products:"],
  package: ["packages"],
  document: ["documents"],
  user: ["users:", "all-users", "user-counts"],
  register: ["users:", "all-users", "user-counts"],
  order: ["orders", "dashboard:"],
  delivery: ["orders", "delivery-boys"],
  issue: ["reports:"],
  report: ["reports:"],
  activity: ["activities:"],
};

const mutationPattern = /\/(create|add|update|delete|remove|register|status|approve|reject)/i;

const invalidateMatchingEntries = (state, prefixes) => {
  Object.keys(state.entries).forEach((key) => {
    if (prefixes.some((prefix) => key === prefix || key.startsWith(prefix))) {
      state.entries[key] = {
        ...state.entries[key],
        status: "idle",
        fetchedAt: 0,
      };
    }
  });
};

const cacheSlice = createSlice({
  name: "cache",
  initialState,
  reducers: {
    fetchStarted: (state, action) => {
      const current = state.entries[action.payload] || {};
      state.entries[action.payload] = {
        ...current,
        status: "loading",
        error: null,
      };
    },
    fetchSucceeded: (state, action) => {
      state.entries[action.payload] = {
        status: "success",
        fetchedAt: Date.now(),
        error: null,
      };
    },
    fetchFailed: (state, action) => {
      const { key, error } = action.payload;
      state.entries[key] = {
        ...state.entries[key],
        status: "error",
        fetchedAt: Date.now(),
        error,
      };
    },
    invalidateCache: (state, action) => {
      const prefixes = Array.isArray(action.payload) ? action.payload : [action.payload];
      invalidateMatchingEntries(state, prefixes);
    },
    clearCache: () => initialState,
  },
  extraReducers: (builder) => {
    builder.addMatcher(
      (action) => action.type.endsWith("/fulfilled") && mutationPattern.test(action.type),
      (state, action) => {
        const domain = action.type.split("/")[0];
        const actionName = action.type.toLowerCase();
        const prefixes =
          actionName.includes("order")
            ? ["orders", "dashboard:"]
            : actionName.includes("coupon")
              ? ["coupons"]
            : mutationDomains[domain];
        if (prefixes) invalidateMatchingEntries(state, prefixes);
      }
    );
  },
});

export const {
  clearCache,
  fetchFailed,
  fetchStarted,
  fetchSucceeded,
  invalidateCache,
} = cacheSlice.actions;

export default cacheSlice.reducer;
