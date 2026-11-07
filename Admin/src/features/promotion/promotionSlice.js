
import { createSlice, createAsyncThunk } from '@reduxjs/toolkit';
import axios from 'axios';


export const getPromotions = createAsyncThunk('promotion/getPromotions', async () => {
  const response = await axios.get('/api/promotions'); 
  return response.data;
});


export const deletePromotion = createAsyncThunk('promotion/deletePromotion', async (promotionId) => {
  await axios.delete(`/api/promotions/${promotionId}`);
  return promotionId;
});


export const updatePromotionStatus = createAsyncThunk('promotion/updatePromotionStatus', async ({ id, status }) => {
  const response = await axios.put(`/api/promotions/${id}`, { status });
  return response.data;
});


const promotionSlice = createSlice({
  name: 'promotion',
  initialState: {
    promotions: [],
    loading: false,
    error: null,
  },
  reducers: {},
  extraReducers: (builder) => {
    builder
      .addCase(getPromotions.pending, (state) => {
        state.loading = true;
        state.error = null;
      })
      .addCase(getPromotions.fulfilled, (state, action) => {
        state.loading = false;
        state.promotions = action.payload;
      })
      .addCase(getPromotions.rejected, (state, action) => {
        state.loading = false;
        state.error = action.error.message;
      })
      .addCase(deletePromotion.fulfilled, (state, action) => {
        state.promotions = state.promotions.filter((promotion) => promotion._id !== action.payload);
      })
      .addCase(updatePromotionStatus.fulfilled, (state, action) => {
        const index = state.promotions.findIndex((promo) => promo._id === action.payload._id);
        if (index !== -1) {
          state.promotions[index] = action.payload;
        }
      });
  },
});

export default promotionSlice.reducer;
