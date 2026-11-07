import { createSlice, createAsyncThunk, createAction } from "@reduxjs/toolkit";
import pCategoryService from "./pcategoryService";
import { handleCreateFulfilled, handleDeleteFulfilled, handleUpdateFulfilled } from "../../utils/reduxHelpers";
import { extractImageUrl } from "../../utils/imageUrl";
import { getApiErrorMessage, getAuthToken } from "../../utils/apiError";

const normalizeCategoryRow = (cat) => {
  if (!cat || typeof cat !== "object") return cat;
  return {
    ...cat,
    title: cat.title ?? cat.name ?? "",
    image: extractImageUrl(cat.image) || cat.image || "",
  };
};

const normalizeCategoryList = (payload) => {
  if (!Array.isArray(payload)) return [];
  return payload.map(normalizeCategoryRow);
};

export const getCategories = createAsyncThunk(
  "productCategory/get-categories",
  async (_, thunkAPI) => {
    try {
      return await pCategoryService.getProductCategories();
    } catch (error) {
      return thunkAPI.rejectWithValue(error.message || error);
    }
  }
);
export const createCategory = createAsyncThunk(
  "productCategory/create-category",
  async (categoryData, thunkAPI) => {
    try {
      const token = getAuthToken(thunkAPI.getState);
      if (!token) {
        return thunkAPI.rejectWithValue("Session expired. Please log in again.");
      }
      const data = await pCategoryService.createCategory(categoryData, token);
      return normalizeCategoryRow(data);
    } catch (error) {
      return thunkAPI.rejectWithValue(getApiErrorMessage(error, "Failed to create category"));
    }
  }
);
export const updateAProductCategory = createAsyncThunk(
  "productCategory/update-category",
  async (category, thunkAPI) => {
    try {
      const token = getAuthToken(thunkAPI.getState);
      if (!token) {
        return thunkAPI.rejectWithValue("Session expired. Please log in again.");
      }
      const data = await pCategoryService.updateProductCategory(category, token);
      return normalizeCategoryRow(data);
    } catch (error) {
      return thunkAPI.rejectWithValue(getApiErrorMessage(error, "Failed to update category"));
    }
  }
);

export const deleteAProductCategory = createAsyncThunk(
  "productCategory/delete-category",
  async (id, thunkAPI) => {
    try {
      const token = getAuthToken(thunkAPI.getState);
      if (!token) {
        return thunkAPI.rejectWithValue("Session expired. Please log in again.");
      }
      return await pCategoryService.deleteProductCategory(id, token);
    } catch (error) {
      return thunkAPI.rejectWithValue(getApiErrorMessage(error, "Failed to delete category"));
    }
  }
);
export const getAProductCategory = createAsyncThunk(
  "productCategory/get-product-category",
  async (id, thunkAPI) => {
    try {
      const token = getAuthToken(thunkAPI.getState);
      if (!token) {
        return thunkAPI.rejectWithValue("Session expired. Please log in again.");
      }
      const data = await pCategoryService.getProductCategory(id, token);
      return normalizeCategoryRow(data);
    } catch (error) {
      return thunkAPI.rejectWithValue(getApiErrorMessage(error, "Failed to load category"));
    }
  }
);
export const resetState = createAction("productCategory/resetState");

const initialState = {
  pCategories: [],
  isError: false,
  isLoading: false,
  isSuccess: false,
  message: "",
};
export const pCategorySlice = createSlice({
  name: "pCategories",
  initialState,
  reducers: {},
  extraReducers: (builder) => {
    builder
      .addCase(getCategories.pending, (state) => {
        state.isLoading = true;
      })
      .addCase(getCategories.fulfilled, (state, action) => {
        state.isLoading = false;
        state.isError = false;
        state.isSuccess = true;
        state.pCategories = normalizeCategoryList(action.payload);
      })
      .addCase(getCategories.rejected, (state, action) => {
        state.isLoading = false;
        state.isError = true;
        state.isSuccess = false;
        state.message = action.error;
      })
      .addCase(createCategory.pending, (state) => {
        state.isLoading = true;
      })
      .addCase(createCategory.fulfilled, (state, action) => {
        handleCreateFulfilled(
          state,
          { ...action, payload: normalizeCategoryRow(action.payload) },
          "pCategories",
          "createdCategory",
          "Category"
        );
      })
      .addCase(createCategory.rejected, (state, action) => {
        state.isLoading = false;
        state.isError = true;
        state.isSuccess = false;
        state.message = action.error;
      })
      .addCase(updateAProductCategory.pending, (state) => {
        state.isLoading = true;
      })
      .addCase(updateAProductCategory.fulfilled, (state, action) => {
        handleUpdateFulfilled(
          state,
          { ...action, payload: normalizeCategoryRow(action.payload) },
          "pCategories",
          "updatedCategory",
          "Category"
        );
      })
      .addCase(updateAProductCategory.rejected, (state, action) => {
        state.isLoading = false;
        state.isError = true;
        state.isSuccess = false;
        state.message = action.error;
      })
      .addCase(deleteAProductCategory.pending, (state) => {
        state.isLoading = true;
      })
      .addCase(deleteAProductCategory.fulfilled, (state, action) => {
        handleDeleteFulfilled(state, action, 'pCategories', 'deletedCategory', 'Category');
      })
      .addCase(deleteAProductCategory.rejected, (state, action) => {
        state.isLoading = false;
        state.isError = true;
        state.isSuccess = false;
        state.message = action.error;
      })
      .addCase(getAProductCategory.pending, (state) => {
        state.isLoading = true;
      })
      .addCase(getAProductCategory.fulfilled, (state, action) => {
        state.isLoading = false;
        state.isError = false;
        state.isSuccess = true;
        state.categoryName = action.payload.title;
        state.categoryImage = extractImageUrl(action.payload.image) || "";
      })
      .addCase(getAProductCategory.rejected, (state, action) => {
        state.isLoading = false;
        state.isError = true;
        state.isSuccess = false;
        state.message = action.error;
      })
      .addCase(resetState, (state) => {
        const { pCategories } = state;
        return { ...initialState, pCategories };
      });
  },
});
export default pCategorySlice.reducer;
