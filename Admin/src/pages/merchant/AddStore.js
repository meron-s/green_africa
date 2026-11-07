import React, { useEffect } from "react";
import CustomInput from "../../components/CustomInput";
import { useDispatch, useSelector } from "react-redux";
import { useLocation, useNavigate } from "react-router-dom";
import { toast } from "react-toastify";
import * as yup from "yup";
import { useFormik } from "formik";
import {
  createStore,
  getStore,
  resetState,
  updateStore,
} from "../../features/Store/StoreSlice";
import { BiStore } from "react-icons/bi";
import { AiOutlineArrowLeft } from "react-icons/ai";

const schema = yup.object().shape({
  storeName: yup.string().trim().required("Store Name is required"),
  address: yup.string().trim().required("Store Address is required"),
});

const AddStore = () => {
  const dispatch = useDispatch();
  const location = useLocation();
  const getStoreId = location.pathname.split("/")[3];
  const navigate = useNavigate();
  const newStore = useSelector((state) => state.store);

  const { isSuccess, isError, isLoading, createdStore, updatedStore, storeName, address } = newStore;

  useEffect(() => {
    if (getStoreId !== undefined) {
      dispatch(getStore(getStoreId));
    } else {
      dispatch(resetState());
    }
  }, [dispatch, getStoreId]);

  const user = JSON.parse(localStorage.getItem("user") || "null");
  const basePath = user?.role === "merchant" ? "/merchant" : user?.role === "superAdmin" ? "/superAdmin" : "/admin";

  useEffect(() => {
    if (isSuccess && createdStore) {
      toast.success("Store added successfully!");
      navigate(`${basePath}/list-Store`);
    }
    if (isSuccess && updatedStore) {
      toast.success("Store updated successfully!");
      navigate(`${basePath}/list-Store`);
    }
    if (isError) {
      toast.error("Something went wrong!");
    }
  }, [isSuccess, isError, createdStore, updatedStore, navigate, basePath]);

  const formik = useFormik({
    enableReinitialize: true,
    initialValues: {
      storeName: storeName || "",
      address: address || "",
      owner_id: "",
    },
    validationSchema: schema,
    onSubmit: (values) => {
      const user = JSON.parse(localStorage.getItem("user") || "null");
      const userId = user ? user._id : "";

      if (getStoreId !== undefined) {
        const data = { id: getStoreId, pStoreData: values, userId: userId };
        dispatch(updateStore(data));
        dispatch(resetState());
      } else {
        dispatch(createStore(values));
        formik.resetForm();
        setTimeout(() => {
          dispatch(resetState());
        }, 300);
      }
    },
  });

  useEffect(() => {
    const user = JSON.parse(localStorage.getItem("user") || "null");
    if (user && !formik.values.owner_id) {
      formik.setFieldValue("owner_id", user._id || "");
    }
  }, [formik.values.owner_id]);

  return (
    <div className="max-w-3xl mx-auto px-4 py-6 sm:py-10">
      <div className="flex items-center justify-between mb-6 pb-4 border-b border-gray-200">
        <div>
          <h1 className="text-2xl sm:text-3xl font-bold text-gray-900 tracking-tight">
            {getStoreId !== undefined ? "Edit" : "Add"} Store
          </h1>
          <p className="text-sm sm:text-base text-gray-500 mt-1">
            Register physical farm branches, seed distribution hubs, or shops
          </p>
        </div>
        <button
          type="button"
          onClick={() => navigate(`${basePath}/list-Store`)}
          className="inline-flex items-center gap-1.5 text-sm sm:text-base font-medium text-emerald-700 hover:text-emerald-800 bg-emerald-50 hover:bg-emerald-100 px-4 py-2.5 rounded-xl transition"
        >
          <AiOutlineArrowLeft /> Back to Stores
        </button>
      </div>

      <div className="bg-white rounded-2xl p-6 sm:p-8 shadow-sm border border-gray-100">
        <div className="flex items-center gap-3 pb-4 mb-6 border-b border-gray-100">
          <div className="w-11 h-11 rounded-xl bg-emerald-50 text-emerald-700 flex items-center justify-center text-2xl font-bold">
            <BiStore />
          </div>
          <div>
            <h2 className="text-lg sm:text-xl font-bold text-gray-900">Store Information</h2>
            <p className="text-sm text-gray-500">Provide official branch name and physical location</p>
          </div>
        </div>

        <form onSubmit={formik.handleSubmit} className="space-y-6">
          <CustomInput
            type="text"
            label="Store / Branch Name"
            name="storeName"
            onChng={formik.handleChange("storeName")}
            onBlr={formik.handleBlur("storeName")}
            val={formik.values.storeName}
            error={formik.errors.storeName}
            touched={formik.touched.storeName}
            placeholder="e.g. Oromia Agri Hub #4"
            i_id="storeName"
          />

          <CustomInput
            type="text"
            label="Physical Address / Location"
            name="address"
            onChng={formik.handleChange("address")}
            onBlr={formik.handleBlur("address")}
            val={formik.values.address}
            error={formik.errors.address}
            touched={formik.touched.address}
            placeholder="e.g. Adama Highway, Commercial Sector 2"
            i_id="address"
          />

          <div className="pt-2 flex flex-col sm:flex-row gap-3">
            <button
              className="w-full sm:w-auto inline-flex items-center justify-center px-7 py-3.5 rounded-xl text-base font-semibold text-white bg-emerald-600 hover:bg-emerald-700 shadow-sm transition disabled:opacity-50"
              type="submit"
              disabled={isLoading}
            >
              {isLoading ? "Saving..." : getStoreId !== undefined ? "Update Store" : "Register Store"}
            </button>
            <button
              type="button"
              onClick={() => navigate(`${basePath}/list-Store`)}
              className="w-full sm:w-auto inline-flex items-center justify-center px-7 py-3.5 rounded-xl text-base font-semibold text-gray-700 bg-gray-100 hover:bg-gray-200 transition"
            >
              Cancel
            </button>
          </div>
        </form>
      </div>
    </div>
  );
};

export default AddStore;
