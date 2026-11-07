import { createSlice, createAsyncThunk, createAction } from "@reduxjs/toolkit";
import blogService from "./blogService";
import { handleCreateFulfilled, handleDeleteFulfilled, handleUpdateFulfilled } from "../../utils/reduxHelpers";

export const getBlogs = createAsyncThunk("blog/get-blogs", async (thunkAPI) => {
  try {
    return await blogService.getBlogs();
  } catch (error) {
    const message = error.response?.data?.message || error.message || "Failed to get blogs";
    return thunkAPI.rejectWithValue(message);
  }
});
export const createBlogs = createAsyncThunk(
  "blog/create-blogs",
  async (blogData, thunkAPI) => {
    try {
      const response = await blogService.createBlog(blogData);
      return { ...blogData, ...response };
    } catch (error) {
      const message = error.response?.data?.message || error.message || "Failed to create blog";
      return thunkAPI.rejectWithValue(message);
    }
  }
);

export const getABlog = createAsyncThunk(
  "blog/get-blog",
  async (id, thunkAPI) => {
    try {
      return await blogService.getBlog(id);
    } catch (error) {
      const message = error.response?.data?.message || error.message || "Failed to get blog";
      return thunkAPI.rejectWithValue(message);
    }
  }
);
export const updateABlog = createAsyncThunk(
  "blog/update-blog",
  async (blog, thunkAPI) => {
    try {
      const response = await blogService.updateBlog(blog);
      return { ...response, id: blog.id, _id: blog.id, ...(blog.blogData || {}) };
    } catch (error) {
      const message = error.response?.data?.message || error.message || "Failed to update blog";
      return thunkAPI.rejectWithValue(message);
    }
  }
);

export const deleteABlog = createAsyncThunk(
  "blog/delete-blog",
  async (id, thunkAPI) => {
    try {
      const response = await blogService.deleteBlog(id);
      return { ...response, id, _id: id };
    } catch (error) {
      const status = error.response?.status;
      const message = error.response?.data?.message || error.message || "Failed to delete blog";
      if (status === 404 || (message && String(message).toLowerCase().includes("not found"))) {
        return { success: true, message: "Ad already removed", id, _id: id };
      }
      return thunkAPI.rejectWithValue(message);
    }
  }
);
export const resetState = createAction("blogs/resetState");

const initialState = {
  blogs: [],
  isError: false,
  isLoading: false,
  isSuccess: false,
  message: "",
};
export const blogSlice = createSlice({
  name: "blogs",
  initialState,
  reducers: {},
  extraReducers: (builder) => {
    builder
      .addCase(getBlogs.pending, (state) => {
        state.isLoading = true;
      })
      .addCase(getBlogs.fulfilled, (state, action) => {
        state.isLoading = false;
        state.isError = false;
        state.isSuccess = true;
        state.blogs = action.payload;
      })
      .addCase(getBlogs.rejected, (state, action) => {
        state.isLoading = false;
        state.isError = true;
        state.isSuccess = false;
        state.message = action.payload;
      })
      .addCase(createBlogs.pending, (state) => {
        state.isLoading = true;
      })
      .addCase(createBlogs.fulfilled, (state, action) => {
        handleCreateFulfilled(state, action, 'blogs', 'createdBlog', 'Blog');
      })
      .addCase(createBlogs.rejected, (state, action) => {
        state.isLoading = false;
        state.isError = true;
        state.isSuccess = false;
        state.message = action.payload;
      })
      .addCase(getABlog.pending, (state) => {
        state.isLoading = true;
      })
      .addCase(getABlog.fulfilled, (state, action) => {
        state.isLoading = false;
        state.isError = false;
        state.isSuccess = true;
        state.blogName = action.payload.title;
        state.blogDesc = action.payload.description;
        state.blogCategory = action.payload.category;
        state.blogSubcategory = action.payload.subcategory;
        state.blogImages = action.payload.images;
      })
      .addCase(getABlog.rejected, (state, action) => {
        state.isLoading = false;
        state.isError = true;
        state.isSuccess = false;
        state.message = action.payload;
      })
      .addCase(updateABlog.pending, (state) => {
        state.isLoading = true;
      })
      .addCase(updateABlog.fulfilled, (state, action) => {
        handleUpdateFulfilled(state, action, 'blogs', 'updatedBlog', 'Blog');
      })
      .addCase(updateABlog.rejected, (state, action) => {
        state.isLoading = false;
        state.isError = true;
        state.isSuccess = false;
        state.message = action.payload;
      })
      .addCase(deleteABlog.pending, (state) => {
        state.isLoading = true;
      })
      .addCase(deleteABlog.fulfilled, (state, action) => {
        handleDeleteFulfilled(state, action, 'blogs', 'deletedBlog', 'Blog');
      })
      .addCase(deleteABlog.rejected, (state, action) => {
        state.isLoading = false;
        state.isError = true;
        state.isSuccess = false;
        state.message = action.error;
      })
      .addCase(resetState, (state) => {
        const { blogs } = state;
        return { ...initialState, blogs };
      });
  },
});
export default blogSlice.reducer;
