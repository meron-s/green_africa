import React, { useEffect } from "react";
import CustomInput from "../../components/CustomInput";
import { toast } from "react-toastify";
import * as yup from "yup";
import { useFormik } from "formik";
import { useDispatch, useSelector } from "react-redux";
import { AiOutlineUpload, AiOutlineClose, AiOutlineIdcard } from "react-icons/ai";
import { HiOutlineDocumentText } from "react-icons/hi";
import Dropzone from "react-dropzone";
import { createDocuments, resetState } from "../../features/Document/DocumentSlice";
import { delImg, uploadImg } from "../../features/upload/uploadSlice";

const schema = yup.object().shape({
  TinNumber: yup.string().trim().required("TIN Number is required"),
});

const AddDocument = () => {
  const dispatch = useDispatch();
  const newDocument = useSelector((state) => state.document);
  const { isSuccess, isError, isLoading, createdDocument } = newDocument;

  useEffect(() => {
    dispatch(resetState());
  }, [dispatch]);

  useEffect(() => {
    if (isSuccess && createdDocument) {
      toast.success("Document added successfully!");
      window.location.reload();
    }
    if (isError) {
      toast.error("Something went wrong!");
    }
  }, [isSuccess, isError, createdDocument]);

  const formik = useFormik({
    initialValues: {
      TinNumber: "",
      images: [],
      idCardImages: [],
      PostedByuserId: "",
    },
    validationSchema: schema,
    onSubmit: (values) => {
      dispatch(createDocuments(values));
      formik.resetForm();
      setTimeout(() => {
        dispatch(resetState());
      }, 3000);
    },
  });

  const handleImageUpload = (files, field) => {
    dispatch(uploadImg(files)).then((uploadedImages) => {
      if (uploadedImages.payload) {
        formik.setFieldValue(field, [
          ...(formik.values[field] || []),
          ...uploadedImages.payload,
        ]);
        toast.success("Files uploaded!");
      }
    });
  };

  const handleImageDelete = async (id, field) => {
    try {
      const response = await dispatch(delImg(id));
      if (response.payload && response.payload.success) {
        formik.setFieldValue(
          field,
          formik.values[field].filter((img) => img.public_id !== id)
        );
        toast.success("Image removed successfully!");
      } else {
        throw new Error("Failed to delete image");
      }
    } catch (err) {
      toast.error("Error deleting image");
    }
  };

  useEffect(() => {
    const user = JSON.parse(localStorage.getItem("user") || "null");
    if (user) {
      formik.setFieldValue("PostedByuserId", user._id || "");
    }
  }, []);

  return (
    <div className="max-w-4xl mx-auto px-4 py-6 sm:py-10">
      <div className="mb-6 pb-4 border-b border-gray-200">
        <h1 className="text-2xl sm:text-3xl font-bold text-gray-900 tracking-tight">
          Merchant KYC & Verification
        </h1>
        <p className="text-sm sm:text-base text-gray-500 mt-1">
          Upload business license, tax registration, and authorized representative ID documents
        </p>
      </div>

      <div className="bg-white rounded-2xl p-6 sm:p-8 shadow-sm border border-gray-100">
        <div className="flex items-center gap-3 pb-4 mb-6 border-b border-gray-100">
          <div className="w-11 h-11 rounded-xl bg-emerald-50 text-emerald-700 flex items-center justify-center text-2xl font-bold">
            <HiOutlineDocumentText />
          </div>
          <div>
            <h2 className="text-lg sm:text-xl font-bold text-gray-900">Legal Documentation</h2>
            <p className="text-sm text-gray-500">Provide official taxpayer identification and clear photo scans</p>
          </div>
        </div>

        <form onSubmit={formik.handleSubmit} className="space-y-6">
          <CustomInput
            type="text"
            label="Taxpayer Identification Number (TIN)"
            name="TinNumber"
            onChng={formik.handleChange("TinNumber")}
            onBlr={formik.handleBlur("TinNumber")}
            val={formik.values.TinNumber}
            error={formik.errors.TinNumber}
            touched={formik.touched.TinNumber}
            placeholder="e.g. 0012938472"
            i_id="TinNumber"
          />

          {/* Trade / Business License Upload */}
          <div>
            <label className="block text-base sm:text-lg font-semibold text-gray-800 mb-2 flex items-center gap-1.5">
              <HiOutlineDocumentText className="text-emerald-600 text-xl" /> Business / Trade License Scans
            </label>
            <div className="rounded-2xl border-2 border-dashed border-gray-200 hover:border-emerald-500 transition-colors p-6 bg-gray-50/50 text-center cursor-pointer">
              <Dropzone onDrop={(acceptedFiles) => handleImageUpload(acceptedFiles, "images")}>
                {({ getRootProps, getInputProps }) => (
                  <div {...getRootProps()} className="flex flex-col items-center justify-center gap-2">
                    <input {...getInputProps()} />
                    <div className="w-12 h-12 rounded-xl bg-emerald-50 text-emerald-600 flex items-center justify-center text-2xl">
                      <AiOutlineUpload />
                    </div>
                    <p className="text-base font-medium text-gray-700">
                      Click or drag business license documents here
                    </p>
                    <p className="text-sm text-gray-400">PDF, PNG, or JPG (clear legible photos)</p>
                  </div>
                )}
              </Dropzone>
            </div>

            <div className="flex flex-wrap gap-4 mt-4">
              {formik.values.images &&
                formik.values.images.map((img, imgIndex) => (
                  <div className="relative group rounded-xl overflow-hidden border border-gray-200 shadow-xs" key={imgIndex}>
                    <button
                      type="button"
                      onClick={() => handleImageDelete(img.public_id, "images")}
                      className="absolute top-2 right-2 w-7 h-7 bg-red-600 hover:bg-red-700 text-white rounded-full flex items-center justify-center text-xs shadow-md transition"
                    >
                      <AiOutlineClose />
                    </button>
                    <img
                      src={img.secure_url}
                      alt={`License ${imgIndex + 1}`}
                      className="w-28 h-28 object-cover rounded-xl"
                    />
                  </div>
                ))}
            </div>
          </div>

          {/* ID Card Image Upload */}
          <div>
            <label className="block text-base sm:text-lg font-semibold text-gray-800 mb-2 flex items-center gap-1.5">
              <AiOutlineIdcard className="text-emerald-600 text-xl" /> Identification Card / Passport Scans
            </label>
            <div className="rounded-2xl border-2 border-dashed border-gray-200 hover:border-emerald-500 transition-colors p-6 bg-gray-50/50 text-center cursor-pointer">
              <Dropzone onDrop={(acceptedFiles) => handleImageUpload(acceptedFiles, "idCardImages")}>
                {({ getRootProps, getInputProps }) => (
                  <div {...getRootProps()} className="flex flex-col items-center justify-center gap-2">
                    <input {...getInputProps()} />
                    <div className="w-10 h-10 rounded-xl bg-emerald-50 text-emerald-600 flex items-center justify-center text-2xl">
                      <AiOutlineUpload />
                    </div>
                    <p className="text-base font-medium text-gray-700">
                      Click or drag National ID / Passport copies here
                    </p>
                    <p className="text-sm text-gray-400">Front and back scans (PNG, JPG)</p>
                  </div>
                )}
              </Dropzone>
            </div>

            <div className="flex flex-wrap gap-4 mt-4">
              {formik.values.idCardImages &&
                formik.values.idCardImages.map((img, imgIndex) => (
                  <div className="relative group rounded-xl overflow-hidden border border-gray-200 shadow-xs" key={imgIndex}>
                    <button
                      type="button"
                      onClick={() => handleImageDelete(img.public_id, "idCardImages")}
                      className="absolute top-2 right-2 w-7 h-7 bg-red-600 hover:bg-red-700 text-white rounded-full flex items-center justify-center text-xs shadow-md transition"
                    >
                      <AiOutlineClose />
                    </button>
                    <img
                      src={img.secure_url}
                      alt={`ID Card ${imgIndex + 1}`}
                      className="w-28 h-28 object-cover rounded-xl"
                    />
                  </div>
                ))}
            </div>
          </div>

          <div className="pt-2">
            <button
              className="w-full sm:w-auto inline-flex items-center justify-center px-8 py-3.5 rounded-xl text-base font-semibold text-white bg-emerald-600 hover:bg-emerald-700 shadow-sm transition disabled:opacity-50"
              type="submit"
              disabled={isLoading}
            >
              {isLoading ? "Submitting Documents..." : "Submit Documents for Verification"}
            </button>
          </div>
        </form>
      </div>
    </div>
  );
};

export default AddDocument;
