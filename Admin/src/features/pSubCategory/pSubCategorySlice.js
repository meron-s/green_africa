import { createSlice, createAsyncThunk, createAction } from "@reduxjs/toolkit";
import pSubCategoryService from "./pSubCategoryService";
import { handleCreateFulfilled, handleDeleteFulfilled, handleUpdateFulfilled } from "../../utils/reduxHelpers";

export const getSubCategories = createAsyncThunk(
    "productSubCategory/get-subcategories",
    async (_, thunkAPI) => {
        try {
            return await pSubCategoryService.getProductSubCategories();
        } catch (error) {
            return thunkAPI.rejectWithValue(error.message || error);
        }
    }
);

export const createSubCategory = createAsyncThunk(
    "productSubCategory/create-subcategory",
    async (subcategoryData, thunkAPI) => {
        try {
            const token = thunkAPI.getState().auth.user.token;
            return await pSubCategoryService.createSubCategory(subcategoryData, token);
        } catch (error) {
            return thunkAPI.rejectWithValue(error);
        }
    }
);

export const updateAProductSubCategory = createAsyncThunk(
    "productSubCategory/update-subcategory",
    async (subcategory, thunkAPI) => {
        try {
            return await pSubCategoryService.updateProductSubCategory(subcategory);
        } catch (error) {
            return thunkAPI.rejectWithValue(error);
        }
    }
);

export const deleteAProductSubCategory = createAsyncThunk(
    "productSubCategory/delete-subcategory",
    async (id, thunkAPI) => {
        try {
            return await pSubCategoryService.deleteProductSubCategory(id);
        } catch (error) {
            return thunkAPI.rejectWithValue(error);
        }
    }
);

export const getAProductSubCategory = createAsyncThunk(
    "productSubCategory/get-product-subcategory",
    async (id, thunkAPI) => {
        try {
            return await pSubCategoryService.getProductSubCategory(id);
        } catch (error) {
            return thunkAPI.rejectWithValue(error);
        }
    }
);

export const resetState = createAction("productSubcategory/resetState");

const initialState = {
    pSubCategories: [],
    isError: false,
    isLoading: false,
    isSuccess: false,
    message: "",
};

export const pSubCategorySlice = createSlice({
    name: "pSubCategories",
    initialState,
    reducers: {},
    extraReducers: (builder) => {
        builder
            .addCase(getSubCategories.pending, (state) => {
                state.isLoading = true;
            })
            .addCase(getSubCategories.fulfilled, (state, action) => {
                state.isLoading = false;
                state.isError = false;
                state.isSuccess = true;
                state.pSubCategories = action.payload;
            })
            .addCase(getSubCategories.rejected, (state, action) => {
                state.isLoading = false;
                state.isError = true;
                state.isSuccess = false;
                state.message = action.error;
            })
            .addCase(createSubCategory.pending, (state) => {
                state.isLoading = true;
            })
            .addCase(createSubCategory.fulfilled, (state, action) => {
                handleCreateFulfilled(state, action, 'pSubCategories', 'createdSubCategory', 'Subcategory');
            })
            .addCase(createSubCategory.rejected, (state, action) => {
                state.isLoading = false;
                state.isError = true;
                state.isSuccess = false;
                state.message = action.error;
            })
            .addCase(updateAProductSubCategory.pending, (state) => {
                state.isLoading = true;
            })
            .addCase(updateAProductSubCategory.fulfilled, (state, action) => {
                handleUpdateFulfilled(state, action, 'pSubCategories', 'updatedSubCategory', 'Subcategory');
            })
            .addCase(updateAProductSubCategory.rejected, (state, action) => {
                state.isLoading = false;
                state.isError = true;
                state.isSuccess = false;
                state.message = action.error;
            })
            .addCase(deleteAProductSubCategory.pending, (state) => {
                state.isLoading = true;
            })
            .addCase(deleteAProductSubCategory.fulfilled, (state, action) => {
                handleDeleteFulfilled(state, action, 'pSubCategories', 'deletedSubCategory', 'Subcategory');
            })
            .addCase(deleteAProductSubCategory.rejected, (state, action) => {
                state.isLoading = false;
                state.isError = true;
                state.isSuccess = false;
                state.message = action.error;
            })
            .addCase(getAProductSubCategory.pending, (state) => {
                state.isLoading = true;
            })
            .addCase(getAProductSubCategory.fulfilled, (state, action) => {
                state.isLoading = false;
                state.isError = false;
                state.isSuccess = true;
                state.subCategoryName = action.payload.title;
                state.parentCategory = action.payload.category || "";
            })
            .addCase(getAProductSubCategory.rejected, (state, action) => {
                state.isLoading = false;
                state.isError = true;
                state.isSuccess = false;
                state.message = action.error;
            })
            .addCase(resetState, (state) => {
                const { pSubCategories } = state;
                return { ...initialState, pSubCategories };
            });
    },
});

export default pSubCategorySlice.reducer;
