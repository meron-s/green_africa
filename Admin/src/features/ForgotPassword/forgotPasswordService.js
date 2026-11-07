import axios from "axios";
import { base_url } from "../../utils/baseUrl";


const forgotPassword = async (email) => {
  const response = await axios.put(`${base_url}user/ForgotPassword`, { email });
  return response.data; 
};

const forgotPasswordService = {
  forgotPassword,
};

export default forgotPasswordService;
