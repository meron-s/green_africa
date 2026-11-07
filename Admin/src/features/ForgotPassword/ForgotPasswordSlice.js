import { createSlice, createAsyncThunk } from "@reduxjs/toolkit";
import forgotPasswordService from "./forgotPasswordService";

// Initial state
const initialState = {
  isLoading: false,
  isError: false,
  isSuccess: false,
  message: "",
};

// Thunk for initiating the password reset process
export const forgotPassword = createAsyncThunk(
  "auth/forgotPassword",
  async (email, thunkAPI) => {
    try {
      return await forgotPasswordService.forgotPassword(email);
    } catch (error) {
      return thunkAPI.rejectWithValue(error.response.data);
    }
  }
);

// Slice
const forgotPasswordSlice = createSlice({
  name: "forgotPassword",
  initialState,
  reducers: {
    reset: (state) => {
      state.isLoading = false;
      state.isError = false;
      state.isSuccess = false;
      state.message = "";
    },
  },
  extraReducers: (builder) => {
    builder
      .addCase(forgotPassword.pending, (state) => {
        state.isLoading = true;
      })
      .addCase(forgotPassword.fulfilled, (state, action) => {
        state.isLoading = false;
        state.isSuccess = true;
        state.message = action.payload.message;
      })
      .addCase(forgotPassword.rejected, (state, action) => {
        state.isLoading = false;
        state.isError = true;
        state.message = action.payload.message || "Something went wrong!";
      });
  },
});

export const { reset } = forgotPasswordSlice.actions;
export default forgotPasswordSlice.reducer;
