import { React, useEffect } from "react";
import CustomInput from "../components/CustomInput";
import { useDispatch, useSelector } from "react-redux";
import { useLocation, useNavigate } from "react-router-dom";
import { toast } from "react-toastify";
import * as yup from "yup";
import { useFormik } from "formik";
import {
    createSize,
    getSize,
    resetState,
    updateSize,
} from "../features/sizes/sizeSlice";
let schema = yup.object().shape({
    title: yup.string().required("Size Name is Required"),
});
const Addsize = () => {
    const dispatch = useDispatch();
    const location = useLocation();
    const getPCatId = location.pathname.split("/")[3];
    const navigate = useNavigate();
    const newCategory = useSelector((state) => state.size);
    const {
        isSuccess,
        isError,
        isLoading,
        createdSize,
        sizeName,
        updatedSize,
    } = newCategory;
    useEffect(() => {
        if (getPCatId !== undefined) {
            dispatch(getSize(getPCatId));
        } else {
            dispatch(resetState());
        }
    }, [getPCatId]);
    useEffect(() => {
        if (isSuccess && createdSize) {
            toast.success("Size Added Successfullly!");
        }
        if (isSuccess && updatedSize) {
            toast.success("Size Updated Successfullly!");
            navigate("/admin/list-size");
        }
        if (isError) {
            toast.error("Something Went Wrong!");
        }
    }, [isSuccess, isError, isLoading]);
    const formik = useFormik({
        enableReinitialize: true,
        initialValues: {
            title: sizeName || "",
        },
        validationSchema: schema,
        onSubmit: (values) => {
            if (getPCatId !== undefined) {
                const data = { id: getPCatId, pCatData: values };
                dispatch(updateSize(data));
                dispatch(resetState());
            } else {
                dispatch(createSize(values));
                toast.success("Size has been added!");
                formik.resetForm();
                setTimeout(() => {
                    dispatch(resetState());
                }, 2000);
            }
        },
    });
    return (
        <div>
            <h3 className="mb-4  title">
                {getPCatId !== undefined ? "Update" : "Add"} Size
            </h3>
            <div>
                <form action="" onSubmit={formik.handleSubmit}>
                    <CustomInput
                        type="text"
                        label="Enter Product Size"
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
                        {getPCatId !== undefined ? "Update" : "Add"} Size
                    </button>
                </form>
            </div>
        </div>
    );
};

export default Addsize;
