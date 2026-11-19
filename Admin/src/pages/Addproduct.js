import React, { useEffect, useState, useMemo } from "react";
import ReactQuill from "react-quill-new";
import { useLocation, useNavigate } from "react-router-dom";
import "react-quill-new/dist/quill.snow.css";
import { toast } from "react-toastify";
import * as yup from "yup";
import { useFormik } from "formik";
import { useDispatch, useSelector } from "react-redux";
import { getCategories } from "../features/pcategory/pcategorySlice";
import { getSubCategories } from "../features/pSubCategory/pSubCategorySlice";
import { getStore, getStores, getEachUserStores } from "../features/Store/StoreSlice";
import {
  createProducts,
  getAProduct,
  resetState,
  updateAProduct,
  getEachMechantProduct,
  getProducts,
} from "../features/product/productSlice";
import { invalidateCache } from "../features/cache/cacheSlice";
import useCachedFetch from "../hooks/useCachedFetch";
import ProductImagePicker from "../components/ProductImagePicker";
import { toProductImageRecord } from "../utils/imageUrl";
import { 
  AiOutlineCheckCircle,
  AiOutlineInfoCircle 
} from "react-icons/ai";
import { FaBoxes, FaTags, FaDollarSign, FaImage, FaLock, FaSlidersH, FaCar, FaBuilding, FaMobileAlt, FaLaptop, FaCouch, FaAppleAlt } from "react-icons/fa";
import {
  getCategoryFieldDefs,
  getDefaultUnit,
  getPriceUnitOptions,
  getCategoryHeading,
  normalizeCategoryKey,
  CATEGORY_KEYS,
} from "../utils/categoryFields";

const schema = yup.object().shape({
  title: yup.string().trim().required("Product title is required"),
  description: yup
    .string()
    .test("not-empty", "Product description is required", (val) => {
      if (!val) return false;
      return val.replace(/<[^>]*>/g, "").trim().length > 0;
    })
    .required("Product description is required"),
  price: yup
    .number()
    .typeError("Price must be a valid number")
    .positive("Price must be positive")
    .required("Price is required"),
  oldPrice: yup
    .number()
    .typeError("Old price must be a valid number")
    .transform((value, originalValue) =>
      originalValue === "" || originalValue === null || originalValue === undefined || isNaN(originalValue)
        ? null
        : value
    )
    .nullable()
    .min(0, "Old price must be 0 or more"),
  category: yup.string().required("Category is required"),
  subcategory: yup.string().nullable(),
  quantity: yup
    .number()
    .typeError("Quantity must be a valid integer")
    .integer("Quantity must be a whole number")
    .min(0, "Quantity cannot be negative")
    .required("Quantity is required"),
  unit: yup.string().nullable(),
  attributes: yup.object().nullable(),
  store: yup.string().nullable(),
});

const Addproduct = () => {
  const dispatch = useDispatch();
  const location = useLocation();
  const getProductId = location.pathname.split("/")[3];
  const navigate = useNavigate();
  const [images, setImages] = useState([]);

  const user = JSON.parse(localStorage.getItem("user") || "null");
  const isMerchant = user?.role === "merchant";
  const catState = useSelector((state) => state.pCategory?.pCategories) || [];
  const subCatState = useSelector((state) => state.pSubcategory?.pSubCategories) || [];
  const StoreState = useSelector((state) => state.store?.storeName);
  const userStores = useSelector((state) => state.store?.storesByOwner?.[user?._id]) || [];
  const allStores = useSelector((state) => state.store?.stores) || [];
  const newProduct = useSelector((state) => state.product);

  useEffect(() => {
    dispatch(getCategories());
    dispatch(getSubCategories());
    dispatch(getStores());
    if (user?._id) {
      dispatch(getEachUserStores(user._id));
      dispatch(getStore(user._id));
    }
  }, [dispatch, user?._id]);

  const defaultMerchantStore = useMemo(() => {
    if (Array.isArray(userStores) && userStores.length > 0) {
      return {
        id: userStores[0]._id || userStores[0].id,
        name: userStores[0].store_name || userStores[0].storeName || userStores[0].name || "Main Store / Farm",
      };
    }
    if (Array.isArray(allStores) && allStores.length > 0) {
      const owned = allStores.find((st) => st.owner_id === user?._id || st.owner === user?._id);
      if (owned) {
        return {
          id: owned._id || owned.id,
          name: owned.store_name || owned.storeName || owned.name || "Main Store / Farm",
        };
      }
      return {
        id: allStores[0]._id || allStores[0].id,
        name: allStores[0].store_name || allStores[0].storeName || allStores[0].name || "Main Store / Farm",
      };
    }
    if (StoreState && typeof StoreState === "object" && (StoreState._id || StoreState.id)) {
      return {
        id: StoreState._id || StoreState.id,
        name: StoreState.store_name || StoreState.storeName || StoreState.name || "Main Store / Farm",
      };
    }
    if (Array.isArray(StoreState) && StoreState.length > 0) {
      return {
        id: StoreState[0]._id || StoreState[0].id,
        name: StoreState[0].store_name || StoreState[0].storeName || StoreState[0].name || "Main Store / Farm",
      };
    }
    return {
      id: "",
      name: "Main Store / Farm",
    };
  }, [userStores, allStores, StoreState, user]);

  const availableStores = useMemo(() => {
    const list = [];
    const seen = new Set();
    const add = (st) => {
      if (!st) return;
      const id = st._id || st.id || st.store_id;
      if (id && !seen.has(id)) {
        seen.add(id);
        list.push({ id, name: st.store_name || st.storeName || st.name || "Default Store" });
      }
    };
    if (Array.isArray(userStores)) userStores.forEach(add);
    if (Array.isArray(StoreState)) StoreState.forEach(add);
    else if (StoreState && typeof StoreState === "object") add(StoreState);
    if (Array.isArray(allStores)) allStores.forEach(add);
    return list;
  }, [userStores, StoreState, allStores]);

  const {
    isSuccess,
    isError,
    isLoading,
    createdProduct,
    updatedProduct,
    productName,
    productDesc,
    productPrice,
    productOldPrice,
    productCategory,
    productSubcategory,
    productQuantity,
    productImages,
    productStore,
    productUnit,
    productAttributes,
  } = newProduct;

  useCachedFetch(
    `product-detail:${getProductId || "new"}`,
    getAProduct,
    getProductId,
    { enabled: Boolean(getProductId), hasData: Boolean(productName) }
  );

  useEffect(() => {
    dispatch(resetState());
  }, [dispatch, getProductId]);

  const basePath = user?.role === "merchant" ? "/merchant" : user?.role === "superAdmin" ? "/superAdmin" : "/admin";

  useEffect(() => {
    if (productImages && Array.isArray(productImages)) {
      setImages(
        productImages.map((img) => toProductImageRecord(img)).filter(Boolean)
      );
    }
  }, [productImages]);

  let parsedProductAttributes = productAttributes;
  if (typeof parsedProductAttributes === "string") {
    try {
      parsedProductAttributes = JSON.parse(parsedProductAttributes);
    } catch (_) {
      parsedProductAttributes = {};
    }
  }
  if (!parsedProductAttributes || typeof parsedProductAttributes !== "object" || Array.isArray(parsedProductAttributes)) {
    parsedProductAttributes = {};
  }

  const formik = useFormik({
    enableReinitialize: true,
    initialValues: {
      title: productName || "",
      description: productDesc || "",
      price: productPrice || "",
      oldPrice: productOldPrice || "",
      category: productCategory || "",
      subcategory: productSubcategory || "",
      brand: productBrand || parsedProductAttributes.brand || "",
      unit: productUnit || (productCategory ? getDefaultUnit(productCategory) : "item"),
      quantity: productQuantity || "",
      images: productImages || [],
      store: productStore || (isMerchant ? defaultMerchantStore.id : (availableStores[0]?.id || "")),
      PostedByuserId: user?._id || user?.id || "",
      attributes: parsedProductAttributes,
    },
    validationSchema: schema,
    onSubmit: async (values) => {
      try {
        const resolvedStore = isMerchant
          ? (defaultMerchantStore.id || values.store || availableStores[0]?.id || "")
          : (values.store || availableStores[0]?.id || defaultMerchantStore.id || "");

        const normalizedOldPrice =
          values.oldPrice !== "" && values.oldPrice !== null && !isNaN(values.oldPrice)
            ? Number(values.oldPrice)
            : 0;

        const effectiveUnit = values.unit || getDefaultUnit(values.category) || "item";
        const effectiveAttributes = { ...(values.attributes || {}) };
        if (!effectiveAttributes.unit && effectiveUnit) {
          effectiveAttributes.unit = effectiveUnit;
        }

        // Cross-compatibility sync for technical specifications & legal details
        if (effectiveAttributes.techSpecs) {
          effectiveAttributes.specs = effectiveAttributes.techSpecs;
          effectiveAttributes.specifications = effectiveAttributes.techSpecs;
        } else if (effectiveAttributes.specs) {
          effectiveAttributes.techSpecs = effectiveAttributes.specs;
          effectiveAttributes.specifications = effectiveAttributes.specs;
        } else if (effectiveAttributes.specifications) {
          effectiveAttributes.techSpecs = effectiveAttributes.specifications;
          effectiveAttributes.specs = effectiveAttributes.specifications;
        }

        if (effectiveAttributes.legalDetails) {
          effectiveAttributes.ownership = effectiveAttributes.legalDetails;
        } else if (effectiveAttributes.ownership) {
          effectiveAttributes.legalDetails = effectiveAttributes.ownership;
        }

        const effectiveBrand = effectiveAttributes.brand || values.brand || "";
        if (effectiveBrand) {
          effectiveAttributes.brand = effectiveBrand;
        }

        const payload = {
          ...values,
          ...effectiveAttributes,
          price: Number(values.price),
          oldPrice: normalizedOldPrice,
          old_price: normalizedOldPrice,
          quantity: Number(values.quantity),
          unit: effectiveUnit,
          attributes: effectiveAttributes,
          brand: effectiveBrand,
          subcategory: values.subcategory || productSubcategory || values.category || "General",
          ProductApproved: "approved",
          store: resolvedStore || undefined,
          images: images
            .map((img) => toProductImageRecord(img))
            .filter(Boolean)
            .map((img) => ({
              public_id: img.public_id || "",
              secure_url: img.secure_url || img.url || "",
            })),
          PostedByuserId:
            getProductId !== undefined
              ? (newProduct.selectedProduct?.postedbyuserid || newProduct.selectedProduct?.PostedByuserId || user?._id || user?.id || "")
              : (user?._id || user?.id || ""),
        };

        if (getProductId !== undefined) {
          await dispatch(updateAProduct({ id: getProductId, productData: payload })).unwrap();
          toast.success("Product updated successfully!");
          dispatch(invalidateCache(`product-detail:${getProductId}`));
          dispatch(invalidateCache(`product:${getProductId}`));
          dispatch(getAProduct(getProductId));
        } else {
          await dispatch(createProducts(payload)).unwrap();
          toast.success("Product published successfully!");
        }

        dispatch(resetState());
        if (user?.role === "merchant" && (user?._id || user?.id)) {
          const uid = user._id || user.id;
          dispatch(invalidateCache(`merchant-products:${uid}`));
          dispatch(getEachMechantProduct(uid));
        } else {
          dispatch(getProducts());
        }
        dispatch(invalidateCache("products"));

        navigate(`${basePath}/list-product`);
      } catch (err) {
        console.error("Product submission error:", err);
        const errMsg =
          typeof err === "string"
            ? err
            : err?.message || err?.error || "An error occurred while saving the product.";
        toast.error(errMsg);
      }
    },
  });

  const handleFormSubmit = async (e) => {
    if (e && e.preventDefault) e.preventDefault();
    const errors = await formik.validateForm();
    if (Object.keys(errors).length > 0) {
      formik.setTouched(
        Object.keys(errors).reduce((acc, key) => ({ ...acc, [key]: true }), {})
      );
      const firstError = Object.values(errors)[0];
      toast.error(firstError || "Please fill in all required fields.");
      return;
    }
    formik.handleSubmit();
  };

  useEffect(() => {
    if (isMerchant && defaultMerchantStore?.id) {
      if (formik.values.store !== defaultMerchantStore.id) {
        formik.setFieldValue("store", defaultMerchantStore.id);
      }
    } else if (availableStores.length > 0) {
      const isValid = availableStores.some((s) => s.id === formik.values.store);
      if (!formik.values.store || !isValid) {
        formik.setFieldValue("store", availableStores[0].id);
      }
    }
  }, [isMerchant, defaultMerchantStore.id, availableStores, formik.values.store]);

  useEffect(() => {
    if (getProductId && newProduct.productSubcategory && !formik.values.subcategory) {
      formik.setFieldValue("subcategory", newProduct.productSubcategory);
    }
  }, [getProductId, newProduct.productSubcategory, formik.values.subcategory]);

  return (
    <div className="max-w-6xl mx-auto px-4 py-8 sm:py-12">
      {/* Header */}
      <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center mb-8 pb-5 border-b border-gray-200">
        <div>
          <h1 className="text-3xl sm:text-4xl font-extrabold text-gray-900 tracking-tight">
            {getProductId ? "Edit Harvest / Product" : "List New Harvest / Product"}
          </h1>
          <p className="text-base text-gray-600 mt-1.5">
            Fill in the details below to {getProductId ? "update your listing" : "make your harvest available to buyers"}.
          </p>
        </div>
        <button
          type="button"
          onClick={() => navigate(`${basePath}/list-product`)}
          className="mt-3 sm:mt-0 text-base font-medium text-emerald-700 hover:text-emerald-800 bg-emerald-50 hover:bg-emerald-100 px-5 py-2.5 rounded-xl transition"
        >
          &larr; Back to Products
        </button>
      </div>

      <form onSubmit={handleFormSubmit} className="space-y-8">
        {/* Section 1: Basic Information */}
        <div className="bg-white rounded-2xl p-6 sm:p-8 shadow-sm border border-gray-100">
          <div className="flex items-center gap-3 pb-4 mb-6 border-b border-gray-100">
            <div className="w-11 h-11 rounded-xl bg-emerald-50 text-emerald-700 flex items-center justify-center text-xl font-bold">
              <FaBoxes />
            </div>
            <div>
              <h2 className="text-xl font-bold text-gray-900">Basic Information</h2>
              <p className="text-sm text-gray-500">Provide an attractive title and descriptive overview</p>
            </div>
          </div>

          <div className="space-y-6">
            <div>
              <label className="block text-base sm:text-lg font-semibold text-gray-800 mb-2">
                Product / Harvest Title <span className="text-red-500">*</span>
              </label>
              <input
                type="text"
                name="title"
                placeholder="e.g., Organic Fresh Red Teff (Grade 1)"
                value={formik.values.title}
                onChange={formik.handleChange("title")}
                onBlur={formik.handleBlur("title")}
                className={`w-full px-4.5 py-3.5 rounded-xl border min-h-[52px] ${
                  formik.touched.title && formik.errors.title
                    ? "border-red-400 focus:ring-red-400"
                    : "border-gray-300 focus:border-emerald-600 focus:ring-emerald-600"
                } focus:outline-none focus:ring-2 focus:ring-opacity-20 text-gray-900 text-base sm:text-lg transition`}
              />
              {formik.touched.title && formik.errors.title && (
                <p className="text-sm text-red-600 mt-1.5 flex items-center gap-1.5 font-medium">
                  <AiOutlineInfoCircle /> {formik.errors.title}
                </p>
              )}
            </div>

            <div>
              <label className="block text-base sm:text-lg font-semibold text-gray-800 mb-2">
                Detailed Description <span className="text-red-500">*</span>
              </label>
              <div className="rounded-xl overflow-hidden border border-gray-300 focus-within:border-emerald-600 focus-within:ring-2 focus-within:ring-emerald-600/20">
                <ReactQuill
                  theme="snow"
                  value={formik.values.description}
                  onChange={(val) => formik.setFieldValue("description", val)}
                  placeholder="Describe origin, quality, moisture content, packaging, and farming methods..."
                  className="bg-white min-h-[170px] text-base"
                />
              </div>
              {formik.touched.description && formik.errors.description && (
                <p className="text-sm text-red-600 mt-1.5 flex items-center gap-1.5 font-medium">
                  <AiOutlineInfoCircle /> {formik.errors.description}
                </p>
              )}
            </div>
          </div>
        </div>

        {/* Section 2: Category & Store Assignment */}
        <div className="bg-white rounded-2xl p-6 sm:p-8 shadow-sm border border-gray-100">
          <div className="flex items-center gap-3 pb-4 mb-6 border-b border-gray-100">
            <div className="w-11 h-11 rounded-xl bg-emerald-50 text-[#1B4332]600 flex items-center justify-center text-xl font-bold">
              <FaTags />
            </div>
            <div>
              <h2 className="text-xl font-bold text-gray-900">Category & Store</h2>
              <p className="text-sm text-gray-500">Organize where and under which store this harvest appears</p>
            </div>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
            <div>
              <label className="block text-base sm:text-lg font-semibold text-gray-800 mb-2">
                Category <span className="text-red-500">*</span>
              </label>
              <select
                name="category"
                value={formik.values.category}
                onChange={(e) => {
                  const newCategory = e.target.value;
                  formik.setFieldValue("category", newCategory);
                  const defUnit = getDefaultUnit(newCategory);
                  formik.setFieldValue("unit", defUnit);
                  if (newCategory && subCatState.length > 0) {
                    const validSub = subCatState.some(
                      (sub) => sub.category === newCategory && sub.title === formik.values.subcategory
                    );
                    if (!validSub) {
                      formik.setFieldValue("subcategory", "");
                    }
                  }
                }}
                onBlur={formik.handleBlur("category")}
                className={`w-full px-4.5 py-3.5 rounded-xl border min-h-[52px] ${
                  formik.touched.category && formik.errors.category
                    ? "border-red-400"
                    : "border-gray-300 focus:border-emerald-600"
                } focus:outline-none focus:ring-2 focus:ring-emerald-600 focus:ring-opacity-20 bg-white text-gray-900 text-base sm:text-lg`}
              >
                <option value="">Select Category</option>
                {catState.map((cat, idx) => (
                  <option key={cat._id || idx} value={cat.title}>
                    {cat.title}
                  </option>
                ))}
              </select>
              {formik.touched.category && formik.errors.category && (
                <p className="text-sm text-red-600 mt-1.5 flex items-center gap-1.5 font-medium">
                  <AiOutlineInfoCircle /> {formik.errors.category}
                </p>
              )}
            </div>

            <div>
              <label className="block text-base sm:text-lg font-semibold text-gray-800 mb-2">
                Subcategory <span className="text-red-500">*</span>
              </label>
              <select
                name="subcategory"
                value={formik.values.subcategory}
                onChange={formik.handleChange("subcategory")}
                onBlur={formik.handleBlur("subcategory")}
                disabled={!formik.values.category}
                className={`w-full px-4.5 py-3.5 rounded-xl border min-h-[52px] ${
                  !formik.values.category
                    ? "bg-gray-50 text-gray-400 cursor-not-allowed border-gray-200"
                    : formik.touched.subcategory && formik.errors.subcategory
                    ? "border-red-400"
                    : "border-gray-300 focus:border-emerald-600"
                } focus:outline-none focus:ring-2 focus:ring-emerald-600 focus:ring-opacity-20 bg-white text-gray-900 text-base sm:text-lg`}
              >
                <option value="">
                  {formik.values.category ? "Select Subcategory" : "Please select a category first"}
                </option>
                {formik.values.subcategory && !subCatState.some((sub) => (!formik.values.category || sub.category === formik.values.category) && sub.title === formik.values.subcategory) && (
                  <option value={formik.values.subcategory}>
                    {formik.values.subcategory}
                  </option>
                )}
                {subCatState
                  .filter((sub) => !formik.values.category || !sub.category || sub.category === formik.values.category)
                  .map((sub, idx) => (
                    <option key={sub._id || idx} value={sub.title}>
                      {sub.title}
                    </option>
                  ))}
              </select>
              {formik.touched.subcategory && formik.errors.subcategory && (
                <p className="text-sm text-red-600 mt-1.5 flex items-center gap-1.5 font-medium">
                  <AiOutlineInfoCircle /> {formik.errors.subcategory}
                </p>
              )}
            </div>

            <div>
              <label className="block text-base sm:text-lg font-semibold text-gray-800 mb-2">
                Store / Farm {isMerchant ? "" : <span className="text-red-500">*</span>}
              </label>
              {isMerchant ? (
                <div className="flex items-center gap-3 px-4.5 py-3.5 rounded-xl border border-gray-200 bg-gray-50 text-gray-800 text-base sm:text-lg font-medium min-h-[52px]">
                  <FaLock className="text-gray-400 text-sm flex-shrink-0" />
                  <span className="truncate">{defaultMerchantStore.name}</span>
                  <span className="ml-auto text-xs px-2.5 py-1 rounded-md bg-emerald-100 text-emerald-800 font-bold uppercase tracking-wider flex-shrink-0">
                    Your Store
                  </span>
                </div>
              ) : (
                <select
                  name="store"
                  value={formik.values.store}
                  onChange={formik.handleChange("store")}
                  onBlur={formik.handleBlur("store")}
                  className={`w-full px-4.5 py-3.5 rounded-xl border min-h-[52px] ${
                    formik.touched.store && formik.errors.store
                      ? "border-red-400"
                      : "border-gray-300 focus:border-emerald-600"
                  } focus:outline-none focus:ring-2 focus:ring-emerald-600 focus:ring-opacity-20 bg-white text-gray-900 text-base sm:text-lg`}
                >
                  {availableStores.length > 0 ? (
                    availableStores.map((st) => (
                      <option key={st.id} value={st.id}>
                        {st.name}
                      </option>
                    ))
                  ) : (
                    <option value="">Loading stores...</option>
                  )}
                </select>
              )}
              {formik.touched.store && formik.errors.store && !isMerchant && (
                <p className="text-sm text-red-600 mt-1.5 flex items-center gap-1.5 font-medium">
                  <AiOutlineInfoCircle /> {formik.errors.store}
                </p>
              )}
            </div>
          </div>
        </div>

        {/* Dynamic Category Specifications Section */}
        {formik.values.category && getCategoryFieldDefs(formik.values.category).length > 0 && (
          <div className="bg-white rounded-2xl p-6 sm:p-8 shadow-sm border border-gray-100">
            <div className="flex items-center gap-3 pb-4 mb-6 border-b border-gray-100">
              <div className="w-11 h-11 rounded-xl bg-blue-50 text-blue-600 flex items-center justify-center text-xl font-bold">
                {(() => {
                  const catKey = normalizeCategoryKey(formik.values.category);
                  if (catKey === CATEGORY_KEYS.VEHICLE) return <FaCar />;
                  if (catKey === CATEGORY_KEYS.PROPERTY) return <FaBuilding />;
                  if (catKey === CATEGORY_KEYS.PHONE) return <FaMobileAlt />;
                  if (catKey === CATEGORY_KEYS.ELECTRONICS) return <FaLaptop />;
                  if (catKey === CATEGORY_KEYS.FURNITURE) return <FaCouch />;
                  if (catKey === CATEGORY_KEYS.FRUIT) return <FaAppleAlt />;
                  return <FaSlidersH />;
                })()}
              </div>
              <div>
                <h2 className="text-xl font-bold text-gray-900">{getCategoryHeading(formik.values.category)}</h2>
                <p className="text-sm text-gray-500">Tailored fields and specifications for {formik.values.category}</p>
              </div>
            </div>

            <div className="grid grid-cols-1 md:grid-cols-2 gap-5">
              {getCategoryFieldDefs(formik.values.category).map((field) => {
                const currentVal = formik.values.attributes?.[field.key] || "";
                return (
                  <div key={field.key} className={field.fullWidth ? "md:col-span-2" : ""}>
                    <label className="block text-sm sm:text-base font-semibold text-gray-800 mb-2">
                      {field.label} {field.required && <span className="text-red-500">*</span>}
                    </label>
                    {field.type === "select" ? (
                      <select
                        value={currentVal}
                        onChange={(e) => {
                          formik.setFieldValue("attributes", {
                            ...formik.values.attributes,
                            [field.key]: e.target.value,
                          });
                        }}
                        className="w-full px-4.5 py-3.5 rounded-xl border border-gray-300 focus:border-emerald-600 focus:outline-none focus:ring-2 focus:ring-emerald-600 focus:ring-opacity-20 bg-white text-gray-900 text-base min-h-[52px]"
                      >
                        <option value="">Select {field.label}</option>
                        {currentVal && !field.options?.includes(currentVal) && (
                          <option key={currentVal} value={currentVal}>
                            {currentVal}
                          </option>
                        )}
                        {field.options?.map((opt) => (
                          <option key={opt} value={opt}>
                            {opt}
                          </option>
                        ))}
                      </select>
                    ) : (
                      <input
                        type="text"
                        value={currentVal}
                        placeholder={field.placeholder || ""}
                        onChange={(e) => {
                          formik.setFieldValue("attributes", {
                            ...formik.values.attributes,
                            [field.key]: e.target.value,
                          });
                        }}
                        className="w-full px-4.5 py-3.5 rounded-xl border border-gray-300 focus:border-emerald-600 focus:outline-none focus:ring-2 focus:ring-emerald-600 focus:ring-opacity-20 text-gray-900 text-base min-h-[52px]"
                      />
                    )}
                  </div>
                );
              })}
            </div>
          </div>
        )}

        {/* Section 3: Pricing & Inventory */}
        <div className="bg-white rounded-2xl p-6 sm:p-8 shadow-sm border border-gray-100">
          <div className="flex items-center gap-3 pb-4 mb-6 border-b border-gray-100">
            <div className="w-11 h-11 rounded-xl bg-emerald-50 text-[#1B4332] flex items-center justify-center text-xl font-bold">
              <FaDollarSign />
            </div>
            <div>
              <h2 className="text-xl font-bold text-gray-900">Pricing & Inventory</h2>
              <p className="text-sm text-gray-500">Set competitive pricing in ETB and specify stock quantities</p>
            </div>
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-4 gap-6">
            <div>
              <label className="block text-base font-semibold text-gray-800 mb-2">
                Current Price (ETB) <span className="text-red-500">*</span>
              </label>
              <input
                type="number"
                name="price"
                placeholder="0.00"
                value={formik.values.price}
                onChange={formik.handleChange("price")}
                onBlur={formik.handleBlur("price")}
                className={`w-full px-4.5 py-3.5 rounded-xl border min-h-[52px] ${
                  formik.touched.price && formik.errors.price
                    ? "border-red-400"
                    : "border-gray-300 focus:border-emerald-600"
                } focus:outline-none focus:ring-2 focus:ring-emerald-600 focus:ring-opacity-20 text-gray-900 text-base`}
              />
              {formik.touched.price && formik.errors.price && (
                <p className="text-sm text-red-600 mt-1.5 flex items-center gap-1.5 font-medium">
                  <AiOutlineInfoCircle /> {formik.errors.price}
                </p>
              )}
            </div>

            <div>
              <label className="block text-base font-semibold text-gray-800 mb-2">
                Pricing Unit <span className="text-xs text-gray-400 font-normal">({formik.values.unit || "item"})</span>
              </label>
              <select
                name="unit"
                value={formik.values.unit || getDefaultUnit(formik.values.category)}
                onChange={(e) => formik.setFieldValue("unit", e.target.value)}
                className="w-full px-4.5 py-3.5 rounded-xl border border-gray-300 focus:border-emerald-600 focus:outline-none focus:ring-2 focus:ring-emerald-600 focus:ring-opacity-20 bg-white text-gray-900 text-base min-h-[52px]"
              >
                {getPriceUnitOptions(formik.values.category).map((u) => (
                  <option key={u} value={u}>
                    per {u}
                  </option>
                ))}
              </select>
              <p className="text-xs text-gray-400 mt-1.5">E.g., / {formik.values.unit || "item"}</p>
            </div>

            <div>
              <label className="block text-base font-semibold text-gray-800 mb-2">
                Old Price (ETB) <span className="text-xs text-gray-400 font-normal">(Optional)</span>
              </label>
              <input
                type="number"
                name="oldPrice"
                placeholder="0.00"
                value={formik.values.oldPrice}
                onChange={formik.handleChange("oldPrice")}
                onBlur={formik.handleBlur("oldPrice")}
                className={`w-full px-4.5 py-3.5 rounded-xl border min-h-[52px] ${
                  formik.touched.oldPrice && formik.errors.oldPrice
                    ? "border-red-400"
                    : "border-gray-300 focus:border-emerald-600"
                } focus:outline-none focus:ring-2 focus:ring-emerald-600 focus:ring-opacity-20 text-gray-900 text-base`}
              />
              {formik.touched.oldPrice && formik.errors.oldPrice && (
                <p className="text-sm text-red-600 mt-1.5 flex items-center gap-1.5 font-medium">
                  <AiOutlineInfoCircle /> {formik.errors.oldPrice}
                </p>
              )}
              <p className="text-xs text-gray-400 mt-1.5">Shows discount badge on listing</p>
            </div>

            <div>
              <label className="block text-base font-semibold text-gray-800 mb-2">
                Stock / Quantity <span className="text-red-500">*</span>
              </label>
              <input
                type="number"
                name="quantity"
                placeholder="e.g., 50"
                value={formik.values.quantity}
                onChange={formik.handleChange("quantity")}
                onBlur={formik.handleBlur("quantity")}
                className={`w-full px-4.5 py-3.5 rounded-xl border min-h-[52px] ${
                  formik.touched.quantity && formik.errors.quantity
                    ? "border-red-400"
                    : "border-gray-300 focus:border-emerald-600"
                } focus:outline-none focus:ring-2 focus:ring-emerald-600 focus:ring-opacity-20 text-gray-900 text-base`}
              />
              {formik.touched.quantity && formik.errors.quantity && (
                <p className="text-sm text-red-600 mt-1.5 flex items-center gap-1.5 font-medium">
                  <AiOutlineInfoCircle /> {formik.errors.quantity}
                </p>
              )}
            </div>
          </div>
        </div>

        {/* Section 4: Product Media (Direct Image Upload) */}
        <div className="bg-white rounded-2xl p-6 sm:p-8 shadow-sm border border-gray-100">
          <div className="flex items-center gap-3 pb-4 mb-6 border-b border-gray-100">
            <div className="w-11 h-11 rounded-xl bg-purple-50 text-purple-600 flex items-center justify-center text-xl font-bold">
              <FaImage />
            </div>
            <div>
              <h2 className="text-xl font-bold text-gray-900">Product Media & Photos</h2>
              <p className="text-sm text-gray-500">Upload or paste image links for the listing</p>
            </div>
          </div>

          <ProductImagePicker
            images={images}
            onChange={setImages}
            maxImages={5}
          />
        </div>

        {/* Section 5: Submit Actions */}
        <div className="flex flex-col sm:flex-row items-stretch sm:items-center justify-end gap-4 pt-4">
          <button
            type="button"
            onClick={() => navigate(`${basePath}/list-product`)}
            className="px-7 py-3.5 rounded-xl border border-gray-200 text-gray-700 hover:bg-gray-100 font-semibold text-base transition text-center"
          >
            Cancel
          </button>
          <button
            type="submit"
            onClick={handleFormSubmit}
            disabled={isLoading}
            className="px-9 py-3.5 rounded-xl bg-emerald-700 hover:bg-emerald-800 text-white font-bold text-base shadow-md hover:shadow-lg transition flex items-center justify-center gap-2 disabled:opacity-50 disabled:cursor-not-allowed cursor-pointer"
          >
            {isLoading ? (
              <>
                <div className="w-5 h-5 rounded-full border-2 border-white border-t-transparent animate-spin" />
                Saving Product...
              </>
            ) : (
              <>
                <AiOutlineCheckCircle size={20} />
                {getProductId ? "Update Product" : "Publish Harvest"}
              </>
            )}
          </button>
        </div>
      </form>
    </div>
  );
};

export default Addproduct;
