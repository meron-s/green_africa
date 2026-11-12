// src/features/register/registerService.js
import axios from 'axios';
import { config } from "../../utils/axiosconfig";
import { base_url } from "../../utils/baseUrl";

const register = async (userData) => {
  const response = await axios.post(`${base_url}user/admin`, userData, config);
  return response.data;
};

const registerService = {
  register,
};

export default registerService;
