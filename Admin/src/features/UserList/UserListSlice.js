// userSlice.js
import { createSlice, createAsyncThunk } from '@reduxjs/toolkit';
import userService from './UserListService'; // Rename service to a generic name (like `UserService`)
//import { toast } from "react-toastify";

// Async thunk to fetch all users by role
export const getUsers = createAsyncThunk(
  'user/getAll',
  async (role, thunkAPI) => { 
    try {
      return await userService.getUsers(role); 
    } catch (error) {
      return thunkAPI.rejectWithValue(error.response.data);
    }
  }
);
export const getAllUsers = createAsyncThunk(
  'user/getAllUsers',
  async (_, thunkAPI) => { 
    try {
      return await userService.getAllUsers(); 
    } catch (error) {
      return thunkAPI.rejectWithValue(error?.response?.data || error?.message || "Failed to fetch users");
    }
  }
);

// Async thunk to fetch a single user by ID
export const getUserById = createAsyncThunk(
  'user/getById',
  async ( userId , thunkAPI) => {
    try {
      
      return await userService.getUserById(userId); 
    } catch (error) {
      return thunkAPI.rejectWithValue(error.response.data);
    }
  }
);

// Async thunk to update user status
export const updateUserStatus = createAsyncThunk(
  'user/updateStatus',
  async ({ id, status, role }, thunkAPI) => { // Add `role` as a parameter
    try {
      return await userService.updateUserStatus(id, status, role); // Pass the role to the service
    } catch (error) {
      return thunkAPI.rejectWithValue(error.response.data);
    }
  }
);


export const  updateUserProfile=createAsyncThunk(
  'user/updateuserprofile',
  async ({ id, profileInfo }, thunkAPI) => { 
    try {
      
  
      return await userService.updateUserProfile(id, profileInfo); 
    } catch (error) {
      return thunkAPI.rejectWithValue(error.response.data);
    }
  }
)

export const  updateUserProfilePicture=createAsyncThunk(
  'user/updateUserProfilePicture',
  async ({ id, profilepic }, thunkAPI) => { 
    try {
      
  
      return await userService.updateUserProfilePictur(id, profilepic); 
    } catch (error) {
      return thunkAPI.rejectWithValue(error.response.data);
    }
  }
)

// Async thunk to delete a user
export const deleteUser = createAsyncThunk(
  'user/delete',
  async ({ userId, role }, thunkAPI) => { // Add `role` as a parameter
    try {
      await userService.deleteUser(userId, role); // Pass the role to the service
      return userId; // Return ID to update local state on successful deletion
    } catch (error) {
      return thunkAPI.rejectWithValue(error.response.data);
    }
  }
);

export const changePassword = createAsyncThunk(
  "user/changePassword",
  async (passwordData, thunkAPI) => {
    try {
      return await userService.changePassword(passwordData);
    } catch (error) {
      const message =
        error.response?.data?.message ||
        error.response?.data?.error ||
        error.message ||
        "Failed to change password";
      return thunkAPI.rejectWithValue(message);
    }
  }
);

export const getUserCount = createAsyncThunk(
  "user/getUserCount",
  async (_, thunkAPI) => {
    try {
      // Fetch user count data from authService
      const response = await userService.getUserCount();
      if (!response || typeof response !== "object") {
        throw new Error("Invalid response from the server");
      }
      return response; // Assuming response is the user count data object
    } catch (error) {
      // Enhanced error handling
      const errorMessage =
        error.response && error.response.data && error.response.data.message
          ? error.response.data.message
          : error.message || "Failed to fetch user count";
      return thunkAPI.rejectWithValue(errorMessage);
    }
  }
);

const userSlice = createSlice({
  name: 'userList',
  initialState: {
    users: [],
    listsByRole: {},
    isLoading: false,
    isSuccess: false,
    isError: false,
    errorMessage: '',
  },
  reducers: {},
  extraReducers: (builder) => {
    builder
      // Handle getUsers
      .addCase(getUsers.pending, (state) => {
        state.isLoading = true;
      })
      .addCase(getUsers.fulfilled, (state, action) => {
        state.isLoading = false;
        state.isSuccess=true;
        state.userLists = action.payload;
        state.listsByRole[action.meta.arg] = action.payload;
      })
      .addCase(getUsers.rejected, (state, action) => {
        state.isLoading = false;
        state.isError = true;
        state.isSuccess=false;
        state.errorMessage = action.payload || "Failed to fetch users";
      })
      
      
      // Handle getUserById if you want to display single user details
      .addCase(getUserById.pending, (state) => {
        state.isLoading = true;
      })
      .addCase(getUserById.fulfilled, (state, action) => {
        state.isLoading = false;
        state.isSuccess=true;
        state.Eachusers = action.payload
      }
        )
      .addCase(getUserById.rejected, (state, action) => {
        state.isLoading = false;
        state.isError = true;
        state.errorMessage = action.payload || "Failed to fetch users";
      })
      // Handle updateUserStatus
      .addCase(updateUserStatus.fulfilled, (state, action) => {
        const id = action.meta.arg?.id;
        const isActive = action.meta.arg?.status === "active";
        Object.values(state.listsByRole).forEach((list) => {
          if (!Array.isArray(list?.users)) return;
          const user = list.users.find((item) => (item._id || item.id) === id);
          if (user) user.isActive = isActive;
        });
      })
      // update user profile 
      .addCase(updateUserProfile.pending, (state) => {
        state.isLoading = true;
      })
      .addCase(updateUserProfile.fulfilled, (state, action) => {
        state.isLoading = false;
        state.isSuccess=true;
        state.isError=false;
        state.Eachusers = { ...state.Eachusers, ...action.payload };
      })
      .addCase(updateUserProfile.rejected, (state, action) => {
        state.isLoading = false;
        state.isError = true;
        state.errorMessage = action.payload || "Failed to update profile";
      })      
      // Handle deleteUser
      .addCase(deleteUser.fulfilled, (state, action) => {
        state.users = state.users.filter(
          (user) => user.userId !== action.payload
        );
        Object.values(state.listsByRole).forEach((list) => {
          if (Array.isArray(list?.users)) {
            list.users = list.users.filter(
              (user) => (user._id || user.id) !== action.payload
            );
          }
        });
      })
      .addCase(getUserCount.pending, (state) => {
        state.isLoading = true;
      })
      .addCase(getUserCount.fulfilled, (state, action) => {
        state.isError = false;
        state.isLoading = false;
        state.isSuccess = true;
        state.userCounts = action.payload;
       // toast.success("User count retrieved successfully!");
        state.message = "User count retrieved successfully!";
      })
      .addCase(getUserCount.rejected, (state, action) => {
        state.isError = true;
        state.isSuccess = false;
        state.isLoading = false;
       // toast.error(action.payload || "Error fetching user count");
        state.message = action.payload || "Error fetching user count";
      });
  },
});

export default userSlice.reducer;
