import React, { useState } from "react";
import { useParams, Link, useNavigate } from "react-router-dom";
import { Card, Row, Col, Button, Image, Tag, Carousel, Modal } from "antd";
import { toast } from "react-toastify";
import { useDispatch, useSelector } from "react-redux";
import { getStoreProducts, deleteAProduct } from "../../features/product/productSlice";
import { invalidateCache } from "../../features/cache/cacheSlice";
import { BiEdit } from "react-icons/bi";
import { AiFillDelete } from "react-icons/ai";
import CustomModal from "../../components/CustomModal";
import { TableSkeleton } from "../../components/Skeletons";
import useCachedFetch from "../../hooks/useCachedFetch";
import TableScrollWrapper from "../../components/TableScrollWrapper";

const StoreProducts = () => {
  const [openDeleteModal, setOpenDeleteModal] = useState(false);
  const [openDetailModal, setOpenDetailModal] = useState(false);
  const [productId, setProductId] = useState("");
  const [expandedProducts, setExpandedProducts] = useState([]);
  const { id: storeId } = useParams();
  const dispatch = useDispatch();
  const navigate = useNavigate();

  const productsPayload = useSelector(
    (state) => state.product.storeProductsById?.[storeId]
  );
  const products = Array.isArray(productsPayload)
    ? productsPayload
    : productsPayload?.products || productsPayload?.data || [];
  const { isInitialLoading } = useCachedFetch(
    `store-products:${storeId}`,
    getStoreProducts,
    storeId,
    { enabled: Boolean(storeId), hasData: products.length > 0 }
  );
  
  // Only fetch on initial mount
  React.useEffect(() => {
    if (storeId && products.length === 0) {
      dispatch(getStoreProducts(storeId));
    }
  }, []); // Empty deps - only run once on mount

  const toggleDetails = (productId) => {
    setExpandedProducts((prevState) =>
      prevState.includes(productId)
        ? prevState.filter((id) => id !== productId)
        : [...prevState, productId]
    );
  };

  const showDeleteModal = (prodId) => {
    setOpenDeleteModal(true);
    setProductId(prodId);
  };

  const hideDeleteModal = () => {
    setOpenDeleteModal(false);
    setProductId("");
  };
  
  const [selectedProduct, setSelectedProduct] = useState(null);

  // Open Modal & Set Product Data
  const handleRowClick = (product) => {
    setSelectedProduct(product);
    setOpenDetailModal(true);
  };

  // Close Modal
  const closeDetailModal = () => {
    setOpenDetailModal(false);
    setSelectedProduct(null);
  };

  const deleteProductHandler = async () => {
    try {
      const user = JSON.parse(localStorage.getItem("user"));
      await dispatch(deleteAProduct({ id: productId, userId: user?._id })).unwrap();
      toast.success("Product has been deleted!");
      
      // Invalidate cache and refetch store products
      dispatch(invalidateCache(`store-products:${storeId}`));
      await dispatch(getStoreProducts(storeId)).unwrap();
    } catch (error) {
      console.error("Error deleting product:", error);
      toast.error("Failed to delete the product.");
    } finally {
      hideDeleteModal();
    }
  };
  
  const handleEdit = (productId) => {
    const currentPath = window.location.pathname;
    if (currentPath.includes('/merchant/')) {
      navigate(`/merchant/list-product/${productId}`);
    } else if (currentPath.includes('/admin/')) {
      navigate(`/admin/list-product/${productId}`);
    } else {
      navigate(`/superAdmin/list-product/${productId}`);
    }
  };

  return (
    <div className="container mx-auto px-6 py-8">
      <h3 className="text-3xl font-semibold text-gray-900 mb-6">🛒 Store Products</h3>

      {/* Table */}
      <TableScrollWrapper title="Store Products">
        {isInitialLoading ? (
          <TableSkeleton columns={6} />
        ) : (
        <table className="w-full">
          <thead>
            <tr>
              <th>Image</th>
              <th>Name</th>
              <th>Store</th>
              <th>Price</th>
              <th>Category</th>
              <th>Stock Status</th>
              <th>Actions</th>
            </tr>
          </thead>

          <tbody>
            {products && products.length > 0 ? (
              products.map((product) => (
                <tr key={product._id}>
                  <td onClick={() => handleRowClick(product)} className="cursor-pointer">
                    {product.colors?.[0]?.images?.length > 0 ? (
                      <img
                        src={product.colors[0].images[0].secure_url}
                        alt="Product"
                        className="w-12 h-12 object-cover rounded-xl border border-gray-100 shadow-sm"
                      />
                    ) : product.images?.[0]?.secure_url ? (
                      <img
                        src={product.images[0].secure_url}
                        alt="Product"
                        className="w-12 h-12 object-cover rounded-xl border border-gray-100 shadow-sm"
                      />
                    ) : (
                      <span className="text-gray-400 text-xs">No Image</span>
                    )}
                  </td>
                  <td className="font-semibold text-gray-800 cursor-pointer" onClick={() => handleRowClick(product)}>{product.title}</td>
                  <td>{product.store?.name || product.store?.storeName || product.store?.store_name || "N/A"}</td>
                  <td className="font-bold text-green-700">${product.price}</td>
                  <td>{product.category?.title || product.category || "N/A"}</td>
                  <td>
                    <span
                      className={`inline-block px-3 py-1 text-xs font-semibold rounded-full ${
                        product.quantity > 0
                          ? "bg-green-100 text-green-700"
                          : "bg-red-100 text-red-700"
                      }`}
                    >
                      {product.quantity > 0 ? "In Stock" : "Out of Stock"}
                    </span>
                  </td>
                  <td>
                    <div className="flex items-center gap-2">
                      <button
                        onClick={() => handleEdit(product._id)}
                        className="text-[#1B4332] hover:text-blue-800 p-2 rounded transition-colors"
                        title="Edit Product"
                      >
                        <BiEdit size={20} />
                      </button>
                      <button
                        onClick={() => showDeleteModal(product._id)}
                        className="text-red-600 hover:text-red-800 p-2 rounded transition-colors"
                        title="Delete Product"
                      >
                        <AiFillDelete size={20} />
                      </button>
                    </div>
                  </td>
                </tr>
              ))
            ) : (
              <tr>
                <td colSpan="7" className="text-center text-gray-500 py-6">No products found.</td>
              </tr>
            )}
          </tbody>
        </table>
        )}
      </TableScrollWrapper>

      {/* Delete Confirmation Modal */}
      <CustomModal
        hideModal={hideDeleteModal}
        open={openDeleteModal}
        performAction={deleteProductHandler}
        title="Are you sure you want to delete this Product?"
      />

      {/* Product Details Modal */}
      <Modal
        title="📦 Product Details"
        visible={openDetailModal}
        onCancel={closeDetailModal}
        footer={[
          <Button key="close" onClick={closeDetailModal} className="bg-gray-700 text-white">
            Close
          </Button>,
        ]}
      >
        {selectedProduct && (
          <div className="p-4">
            {/* Image Preview */}
            <div className="mb-4">
              {selectedProduct.colors?.[0]?.images?.length > 0 ? (
                <img
                  src={selectedProduct.colors[0].images[0].secure_url}
                  alt="Product Preview"
                  className="w-full h-60 object-cover rounded-md"
                />
              ) : selectedProduct.images?.[0]?.secure_url ? (
                <img
                  src={selectedProduct.images[0].secure_url}
                  alt="Product Preview"
                  className="w-full h-60 object-cover rounded-md"
                />
              ) : (
                <div className="text-center bg-gray-200 rounded-lg p-4">No Image Available</div>
              )}
            </div>

            {/* Product Info */}
            <h2 className="text-2xl font-semibold">{selectedProduct.title}</h2>
            <p className="text-gray-600 mb-2">🏪 <strong>Store:</strong> {selectedProduct.store?.storeName || selectedProduct.store?.name || "N/A"}</p>
            <p className="text-green-600 font-semibold text-lg">💲 <strong>Price:</strong> ${selectedProduct.price}</p>
            <p className="mb-2">🏷️ <strong>Category:</strong> {selectedProduct.category?.title || selectedProduct.category || "N/A"}</p>
            <p className="mb-2">📦 <strong>Stock:</strong> {selectedProduct.quantity > 0 ? selectedProduct.quantity + " in stock" : "Out of stock"}</p>
            <p className="mb-4">🔖 <strong>Brand:</strong> {selectedProduct.brand}</p>

            {/* Tags */}
            {selectedProduct.tags?.length > 0 && (
              <div className="mb-4">
                <strong>🏷️ Tags:</strong>
                <div className="mt-1 flex flex-wrap gap-2">
                  {selectedProduct.tags.map((tag, index) => (
                    <span key={index} className="bg-gray-200 px-2 py-1 rounded-md text-sm">{tag}</span>
                  ))}
                </div>
              </div>
            )}

            {/* Description */}
            {selectedProduct.description && (
              <div>
                <strong>📄 Description:</strong>
                <p className="mt-2 text-gray-700">{selectedProduct.description}</p>
              </div>
            )}
          </div>
        )}
      </Modal>
    </div>
  );
};

export default StoreProducts;
