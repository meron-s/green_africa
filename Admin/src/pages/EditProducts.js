import React, { useEffect, useState } from "react";
import { useNavigate, useParams } from "react-router-dom";
import { useDispatch, useSelector } from "react-redux";

// Product actions
import {
    getProduct,
    updateAProduct,
    resetState,
    getProducts,
    getEachMechantProduct,
} from "../features/product/productSlice";
import { invalidateCache } from "../features/cache/cacheSlice";

// Other feature actions
import { getCategories } from "../features/pcategory/pcategorySlice";
import { getSubCategories } from "../features/pSubCategory/pSubCategorySlice";
import ProductImagePicker from "../components/ProductImagePicker";
import { toProductImageRecord } from "../utils/imageUrl";
import {
    getCategoryFieldDefs,
    getDefaultUnit,
    getPriceUnitOptions,
    getCategoryHeading,
} from "../utils/categoryFields";

// Ant Design components
import {
    Button,
    Form,
    Input,
    InputNumber,
    Select,
    Typography,
    message,
} from "antd";
import ReactQuill from "react-quill-new";
import "react-quill-new/dist/quill.snow.css";
import { PageSkeleton } from "../components/Skeletons";
import useCachedFetch from "../hooks/useCachedFetch";

const { Title } = Typography;
const { Option } = Select;

const EditProduct = () => {
    const { id } = useParams();
    const navigate = useNavigate();
    const dispatch = useDispatch();
    const [form] = Form.useForm();
    const selectedCategory = Form.useWatch("category", form);

    // --- Local state for managing images in the UI ---
    const [productImages, setProductImages] = useState([]);

    // --- Selectors for Redux State ---
    const productState = useSelector((state) => state.product);
    const selectedProduct = productState.detailsById?.[id] || productState.selectedProduct;
    const { isLoading, isSuccess, isError, message: productMessage, updatedProduct } = productState;
    const categoryState = useSelector((state) => state.pCategory?.pCategories) || [];
    const subCategoryState = useSelector((state) => state.pSubcategory?.pSubCategories) || [];

    const { isInitialLoading } = useCachedFetch(
        `product-detail:${id}`,
        getProduct,
        id,
        { enabled: Boolean(id), hasData: Boolean(selectedProduct && (selectedProduct._id === id || selectedProduct.id === id)) }
    );
    useCachedFetch("categories", getCategories, undefined, {
        hasData: categoryState.length > 0,
    });
    useCachedFetch("subcategories", getSubCategories, undefined, {
        hasData: subCategoryState.length > 0,
    });

    // --- Effect to populate form AND local image state when product loads ---
    useEffect(() => {
        if (selectedProduct && (selectedProduct._id === id || selectedProduct.id === id)) {
            const catVal = typeof selectedProduct.category === "object"
                ? (selectedProduct.category?.title || selectedProduct.category?.name || "")
                : (selectedProduct.category || "");
            const subCatVal = typeof selectedProduct.subcategory === "object"
                ? (selectedProduct.subcategory?.title || selectedProduct.subcategory?.name || "")
                : (selectedProduct.subcategory || selectedProduct.subCategory || "");
            
            let attrs = selectedProduct.attributes;
            if (typeof attrs === "string") {
                try {
                    attrs = JSON.parse(attrs);
                } catch (_) {
                    attrs = {};
                }
            }
            if (!attrs || typeof attrs !== "object" || Array.isArray(attrs)) {
                attrs = {};
            }

            // Cross-normalize aliases so all category fields get populated reliably
            const effectiveAttrs = { ...attrs };
            if (!effectiveAttrs.techSpecs && (effectiveAttrs.specs || effectiveAttrs.specifications)) {
                effectiveAttrs.techSpecs = effectiveAttrs.specs || effectiveAttrs.specifications;
            }
            if (!effectiveAttrs.legalDetails && effectiveAttrs.ownership) {
                effectiveAttrs.legalDetails = effectiveAttrs.ownership;
            }
            if (!effectiveAttrs.brand && selectedProduct.brand) {
                effectiveAttrs.brand = selectedProduct.brand;
            }
            if (!effectiveAttrs.model && selectedProduct.model) {
                effectiveAttrs.model = selectedProduct.model;
            }
            if (!effectiveAttrs.condition && selectedProduct.condition) {
                effectiveAttrs.condition = selectedProduct.condition;
            }
            if (!effectiveAttrs.location && selectedProduct.location) {
                effectiveAttrs.location = selectedProduct.location;
            }
            if (!effectiveAttrs.warranty && selectedProduct.warranty) {
                effectiveAttrs.warranty = selectedProduct.warranty;
            }

            form.setFieldsValue({
                title: selectedProduct.title || "",
                description: selectedProduct.description || "",
                price: selectedProduct.price !== undefined ? Number(selectedProduct.price) : undefined,
                oldPrice: (selectedProduct.old_price !== undefined || selectedProduct.oldPrice !== undefined)
                    ? Number(selectedProduct.old_price ?? selectedProduct.oldPrice)
                    : undefined,
                quantity: selectedProduct.quantity !== undefined ? Number(selectedProduct.quantity) : undefined,
                unit: selectedProduct.unit || (catVal ? getDefaultUnit(catVal) : "item"),
                category: catVal,
                subcategory: subCatVal,
                brand: selectedProduct.brand || effectiveAttrs.brand || "",
                tags: selectedProduct.tags || "",
                ...effectiveAttrs,
            });

            // Flatten images from the product data structure into a simple array
            const existingImages = selectedProduct.images || selectedProduct.colors?.flatMap(c => c.images) || [];
            setProductImages(
                existingImages
                    .map((img) => toProductImageRecord(img))
                    .filter(Boolean)
            );
        }
    }, [selectedProduct, id, form]);

    // Ensure subcategory value is preserved even after subcategories finish loading asynchronously
    useEffect(() => {
        if (selectedProduct && (selectedProduct._id === id || selectedProduct.id === id)) {
            const subCatVal = typeof selectedProduct.subcategory === "object"
                ? (selectedProduct.subcategory?.title || selectedProduct.subcategory?.name || "")
                : (selectedProduct.subcategory || selectedProduct.subCategory || "");
            const currentInForm = form.getFieldValue("subcategory");
            if (subCatVal && (!currentInForm || currentInForm === "")) {
                form.setFieldsValue({ subcategory: subCatVal });
            }
        }
    }, [subCategoryState, selectedProduct, id, form]);

    const [isSubmitting, setIsSubmitting] = useState(false);

    // Clear any previous mutation state when entering Edit page so it doesn't auto-redirect
    useEffect(() => {
        dispatch(resetState());
    }, [dispatch, id]);

    // --- Main Form Submission Handler: ONLY runs when user clicks Update Product button ---
    const onFinish = async (values) => {
        setIsSubmitting(true);
        try {
            const origSubCat = typeof selectedProduct?.subcategory === "object"
                ? (selectedProduct.subcategory?.title || selectedProduct.subcategory?.name)
                : (selectedProduct?.subcategory || selectedProduct?.subCategory);
            const origCat = typeof selectedProduct?.category === "object"
                ? (selectedProduct.category?.title || selectedProduct.category?.name)
                : selectedProduct?.category;

            const normalizedImages = (productImages || [])
                .map((img) => toProductImageRecord(img))
                .filter(Boolean)
                .map((img) => ({
                    public_id: img.public_id || "",
                    secure_url: img.secure_url || img.url || "",
                }));

            const targetCategory = values.category || origCat;
            const fieldDefs = getCategoryFieldDefs(targetCategory);
            
            let existingAttrs = selectedProduct?.attributes;
            if (typeof existingAttrs === "string") {
                try {
                    existingAttrs = JSON.parse(existingAttrs);
                } catch (_) {
                    existingAttrs = {};
                }
            }
            if (!existingAttrs || typeof existingAttrs !== "object" || Array.isArray(existingAttrs)) {
                existingAttrs = {};
            }

            // If category changed, start with clean attributes for the new category
            const isCategoryChanged = origCat && targetCategory &&
                origCat.trim().toLowerCase() !== targetCategory.trim().toLowerCase();
            const attributes = isCategoryChanged ? {} : { ...existingAttrs };

            fieldDefs.forEach((f) => {
                if (values[f.key] !== undefined && values[f.key] !== null) {
                    const val = typeof values[f.key] === "string" ? values[f.key].trim() : values[f.key];
                    if (val === "") {
                        delete attributes[f.key];
                    } else {
                        attributes[f.key] = val;
                    }
                }
            });

            // Cross-compatibility sync for technical specifications & legal details
            if (attributes.techSpecs) {
                attributes.specs = attributes.techSpecs;
                attributes.specifications = attributes.techSpecs;
            } else if (attributes.specs) {
                attributes.techSpecs = attributes.specs;
                attributes.specifications = attributes.specs;
            } else if (attributes.specifications) {
                attributes.techSpecs = attributes.specifications;
                attributes.specs = attributes.specifications;
            }

            if (attributes.legalDetails) {
                attributes.ownership = attributes.legalDetails;
            } else if (attributes.ownership) {
                attributes.legalDetails = attributes.ownership;
            }

            const effectiveUnit = values.unit || selectedProduct?.unit || getDefaultUnit(targetCategory) || "item";
            attributes.unit = effectiveUnit;
            const brand = attributes.brand || values.brand || selectedProduct?.brand || "";
            if (brand) {
                attributes.brand = brand;
            }

            const finalProductData = {
                ...selectedProduct,
                ...values,
                ...attributes,
                category: targetCategory,
                subcategory: values.subcategory || origSubCat || targetCategory,
                unit: effectiveUnit,
                attributes,
                brand,
                images: normalizedImages.length > 0 ? normalizedImages : (selectedProduct?.images || []),
            };
            const productData = { id, productData: finalProductData };
            await dispatch(updateAProduct(productData)).unwrap();

            message.success("Product Updated Successfully!");

            // Invalidate ALL related cache keys so fresh data is immediately visible
            dispatch(invalidateCache(`product-detail:${id}`));
            dispatch(invalidateCache(`product:${id}`));
            dispatch(invalidateCache("products"));
            const user = JSON.parse(localStorage.getItem("user") || "null");
            if (user?._id) {
                dispatch(invalidateCache(`merchant-products:${user._id}`));
            }

            // Immediately refetch product details
            dispatch(getProduct(id));

            const currentPath = window.location.pathname;
            let targetPath = "/admin/list-product";
            if (currentPath.includes("/merchant/")) {
                targetPath = "/merchant/list-product";
            } else if (currentPath.includes("/superAdmin/")) {
                targetPath = "/superAdmin/list-product";
            }

            if (currentPath.includes("/merchant/") && user?._id) {
                dispatch(getEachMechantProduct(user._id));
            } else {
                dispatch(getProducts());
            }

            setTimeout(() => {
                navigate(targetPath);
            }, 300);
        } catch (err) {
            console.error("Failed to update product:", err);
            const errMsg =
                typeof err === "string"
                    ? err
                    : err?.message || err?.error || err?.response?.data?.message || "Failed to update product.";
            message.error(errMsg);
        } finally {
            setIsSubmitting(false);
        }
    };

    const currentSubcategoryVal = form.getFieldValue("subcategory") ||
        (typeof selectedProduct?.subcategory === "object"
            ? (selectedProduct.subcategory?.title || selectedProduct.subcategory?.name)
            : (selectedProduct?.subcategory || selectedProduct?.subCategory));

    const filteredSubCategories = subCategoryState.filter(
        (sub) => !selectedCategory || !sub.category || sub.category === selectedCategory
    );

    return (
        <div>
            <Title level={3}>Edit Product</Title>
            {isInitialLoading ? <PageSkeleton /> : (
                <Form form={form} layout="vertical" onFinish={onFinish}>
                    <Form.Item
                        name="title"
                        label="Product Title"
                        rules={[{ required: true, message: "Please enter product title!" }]}
                    >
                        <Input placeholder="Product title" />
                    </Form.Item>

                    <Form.Item
                        name="description"
                        label="Description"
                        rules={[{ required: true, message: "Please enter a description!" }]}
                    >
                        <ReactQuill theme="snow" />
                    </Form.Item>

                    <Form.Item
                        name="price"
                        label="Price (ETB)"
                        rules={[{ required: true, message: "Please enter a price!" }]}
                    >
                        <InputNumber style={{ width: "100%" }} prefix="ETB" placeholder="0.00" />
                    </Form.Item>

                    <Form.Item
                        name="unit"
                        label="Pricing Unit"
                    >
                        <Select placeholder="Select Pricing Unit">
                            {getPriceUnitOptions(selectedCategory).map((u) => (
                                <Option key={u} value={u}>
                                    per {u}
                                </Option>
                            ))}
                        </Select>
                    </Form.Item>

                    <Form.Item
                        name="oldPrice"
                        label="Original / Old Price (ETB - Optional)"
                    >
                        <InputNumber style={{ width: "100%" }} prefix="ETB" placeholder="0.00" />
                    </Form.Item>

                    <Form.Item
                        name="quantity"
                        label="Stock Quantity"
                        rules={[{ required: true, message: "Please enter the quantity!" }]}
                    >
                        <InputNumber style={{ width: "100%" }} min={0} placeholder="0" />
                    </Form.Item>

                    <Form.Item
                        name="category"
                        label="Category"
                        rules={[{ required: true, message: "Please select a category!" }]}
                    >
                        <Select 
                            placeholder="Select a Category"
                            onChange={(newCat) => {
                                const curSub = form.getFieldValue("subcategory");
                                const isValid = subCategoryState.some(
                                    (s) => (s.category === newCat || !s.category) && s.title === curSub
                                );
                                if (!isValid && subCategoryState.length > 0) {
                                    form.setFieldsValue({ subcategory: undefined });
                                }
                            }}
                        >
                            {categoryState.map((cat) => (
                                <Option key={cat._id || cat.title} value={cat.title}>
                                    {cat.title}
                                </Option>
                            ))}
                        </Select>
                    </Form.Item>

                    <Form.Item
                        name="subcategory"
                        label="Subcategory"
                    >
                        <Select 
                            placeholder={selectedCategory ? "Select a Subcategory" : "Please select a category first"}
                            disabled={!selectedCategory}
                            allowClear
                        >
                            {/* Always render current subcategory option so it is not dropped or asked to re-select */}
                            {currentSubcategoryVal && !filteredSubCategories.some((s) => s.title === currentSubcategoryVal) && (
                                <Option key="current-selected-sub" value={currentSubcategoryVal}>
                                    {currentSubcategoryVal}
                                </Option>
                            )}
                            {filteredSubCategories.map((sub) => (
                                <Option key={sub._id || sub.title} value={sub.title}>
                                    {sub.title}
                                </Option>
                            ))}
                        </Select>
                    </Form.Item>

                    {selectedCategory && getCategoryFieldDefs(selectedCategory).length > 0 && (
                        <div style={{ background: "#f8fafc", padding: "18px 22px", borderRadius: "14px", marginBottom: "24px", border: "1px solid #e2e8f0" }}>
                            <div style={{ marginBottom: "16px", borderBottom: "1px solid #e2e8f0", paddingBottom: "8px" }}>
                                <h3 style={{ margin: 0, color: "#0f172a", fontSize: "16px", fontWeight: 700 }}>
                                    {getCategoryHeading(selectedCategory)}
                                </h3>
                                <p style={{ margin: "4px 0 0 0", color: "#64748b", fontSize: "12px" }}>
                                    Category-specific specifications for {selectedCategory}
                                </p>
                            </div>
                            <div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fit, minmax(280px, 1fr))", gap: "16px" }}>
                                {getCategoryFieldDefs(selectedCategory).map((field) => (
                                    <Form.Item
                                        key={field.key}
                                        name={field.key}
                                        label={field.label}
                                        rules={field.required ? [{ required: true, message: `Please enter ${field.label}!` }] : []}
                                        style={field.fullWidth ? { gridColumn: "1 / -1", marginBottom: "12px" } : { marginBottom: "12px" }}
                                    >
                                        {field.type === "select" ? (
                                            <Select placeholder={`Select ${field.label}`} allowClear showSearch>
                                                {(() => {
                                                    const rawVal = form.getFieldValue(field.key) ?? (selectedProduct?.attributes && selectedProduct.attributes[field.key]);
                                                    const curVal = rawVal !== undefined && rawVal !== null ? String(rawVal) : undefined;
                                                    const optionsList = [...(field.options || [])];
                                                    if (curVal && !optionsList.map(String).includes(curVal)) {
                                                        optionsList.unshift(curVal);
                                                    }
                                                    return optionsList.map((opt) => (
                                                        <Option key={opt} value={opt}>
                                                            {opt}
                                                        </Option>
                                                    ));
                                                })()}
                                            </Select>
                                        ) : (
                                            <Input placeholder={field.placeholder || ""} />
                                        )}
                                    </Form.Item>
                                ))}
                            </div>
                        </div>
                    )}

                    <ProductImagePicker
                        images={productImages}
                        onChange={setProductImages}
                        maxImages={5}
                        title="Product images"
                        subtitle="Upload to Cloudinary or paste direct image URLs"
                    />

                    <Form.Item>
                        <Button type="primary" htmlType="submit" loading={isSubmitting || isLoading} size="large">
                            Update Product
                        </Button>
                    </Form.Item>
                </Form>
            )}
        </div>
    );
};

export default EditProduct;