import { React, useEffect } from "react";
import CustomInput from "../components/CustomInput";
import { useDispatch, useSelector } from "react-redux";
import { useLocation, useNavigate } from "react-router-dom";
import { toast } from "react-toastify";
import * as yup from "yup";
import { useFormik } from "formik";
import {
    createTag,
    getTag,
    resetState,
    updateTag,
} from "../features/tags/tagsSlice";
let schema = yup.object().shape({
    title: yup.string().required("Tag Name is Required"),
});
const Addcat = () => {
    const dispatch = useDispatch();
    const location = useLocation();
    const getPCatId = location.pathname.split("/")[3];
    const navigate = useNavigate();
    const newCategory = useSelector((state) => state.tag);
    const {
        isSuccess,
        isError,
        isLoading,
        createdTag,
        tagName,
        updatedTag,
    } = newCategory;
    useEffect(() => {
        if (getPCatId !== undefined) {
            dispatch(getTag(getPCatId));
        } else {
            dispatch(resetState());
        }
    }, [getPCatId]);
    useEffect(() => {
        if (isSuccess && createdTag) {
            toast.success("Category Added Successfullly!");
        }
        if (isSuccess && updatedTag) {
            toast.success("Category Updated Successfullly!");
            navigate("/admin/list-category");
        }
        if (isError) {
            toast.error("Something Went Wrong!");
        }
    }, [isSuccess, isError, isLoading]);




    const formik = useFormik({
        enableReinitialize: true,
        initialValues: {
            title: tagName || "",
            PostedByuserId: "",
        },
        validationSchema: schema,
        onSubmit: (values) => {
            if (getPCatId !== undefined) {
                const data = { id: getPCatId, pCatData: values };
                dispatch(updateTag(data));
                dispatch(resetState());
            } else {
                dispatch(createTag(values));
                toast.success("Tag has been added!");
                formik.resetForm();
                setTimeout(() => {
                    dispatch(resetState());
                }, 1000);
            }
        },
    });

    // Set initial user info from localStorage
useEffect(() => {
    const user = JSON.parse(localStorage.getItem("user"));
    if (user) {
      formik.setFieldValue("PostedByuserId", user._id || "");
    }
  }, []);
  
    return (
        <div>
            <h3 className="mb-4  title">
                {getPCatId !== undefined ? "Update" : "Add"} Tag
            </h3>
            <div>
                <form action="" onSubmit={formik.handleSubmit}>
                    <CustomInput
                        type="text"
                        label="Enter Product Tag"
                        onChng={formik.handleChange("title")}
                        onBlr={formik.handleBlur("title")}
                        val={formik.values.title}
                        id="brand"
                    />
                    <div className="error">
                        {formik.touched.title && formik.errors.title}
                    </div>
                    <button
                        className="btn btn-success border-0 rounded-3 my-5"
                        type="submit"
                    >
                        {getPCatId !== undefined ? "Update" : "Add"} Tag
                    </button>
                </form>
            </div>
        </div>
    );
};

export default Addcat;
