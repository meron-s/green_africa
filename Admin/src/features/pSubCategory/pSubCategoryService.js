import axios from "axios";
import { base_url } from "../../utils/baseUrl";
import { config } from "../../utils/axiosconfig";

const getProductSubCategories = async () => {
    const response = await axios.get(`${base_url}subcategory/`);
    return response.data;
};

const createSubCategory = async (subcategory, token) => {
    const config = {
    headers: {
      Authorization: `Bearer ${token}`,
      Accept: "application/json",
    },
  };
    const response = await axios.post(`${base_url}subcategory/`, subcategory, config);
    return response.data;
};

const getProductSubCategory = async (id) => {
    const response = await axios.get(`${base_url}subcategory/${id}`, config);
    return response.data;
};

const deleteProductSubCategory = async (id) => {
    const response = await axios.delete(`${base_url}subcategory/${id}`, config);
    return response.data;
};

const updateProductSubCategory = async (subcategory) => {
    const data = subcategory?.pSubCatData || subcategory?.pCatData || subcategory || {};
    const response = await axios.put(
        `${base_url}subcategory/${subcategory.id}`,
        {
            title: data.title,
            category: data.category,
            PostedByuserId: data.PostedByuserId,
        },
        config
    );
    return response.data;
};

const pSubCategoryService = {
    getProductSubCategories,
    createSubCategory,
    getProductSubCategory,
    deleteProductSubCategory,
    updateProductSubCategory,
};

export default pSubCategoryService;
