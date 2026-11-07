import axios from "axios";
import { base_url } from "../../utils/baseUrl";
import { config } from "../../utils/axiosconfig";

const getSizes = async () => {
    const response = await axios.get(`${base_url}size/`);
    return response.data;
};

const createSize = async (sizes) => {
    const response = await axios.post(`${base_url}size/`, sizes, config);
    return response.data;
};

const getSize = async (id) => {
    const response = await axios.get(`${base_url}size/${id}`, config);
    return response.data;
};

const deleteSize = async (id) => {
    const response = await axios.delete(`${base_url}size/${id}`, config);
    return response.data;
};

const updateSize = async (size) => {
    const payload = size.pCatData || size.sizeData || { title: size.title };
    const response = await axios.put(`${base_url}size/${size.id}`, payload, config);
    return response.data;
};

const sizeService = {
    getSizes,
    createSize,
    getSize,
    deleteSize,
    updateSize,
};

export default sizeService;
