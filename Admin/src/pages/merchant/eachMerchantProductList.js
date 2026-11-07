import React, { useState } from "react";
import { Table, Select } from "antd";
import { BiEdit } from "react-icons/bi";
import { AiFillDelete } from "react-icons/ai";
import { useDispatch, useSelector } from "react-redux";
import { Link, useLocation } from "react-router-dom";
import {
  deleteAProduct,
  getEachMechantProduct,
  updateProductStatus,
} from "../../features/product/productSlice";
import { delImg } from "../../features/upload/uploadSlice";
import CustomModal from "../../components/CustomModal";
import { TableSkeleton } from "../../components/Skeletons";
import useCachedFetch from "../../hooks/useCachedFetch";
import TableScrollWrapper from "../../components/TableScrollWrapper";
import { invalidateCache } from "../../features/cache/cacheSlice";
import { toast } from "react-toastify";

const { Option } = Select;

const EachMerchantProductlist = () => {
  const [open, setOpen] = useState(false);
  const [productId, setProductId] = useState("");

  const location = useLocation();
  const role = location.pathname.split("/")[1];

  const dispatch = useDispatch();

  const user = JSON.parse(localStorage.getItem("user"));
  
  // Use a more specific selector to ensure re-renders
  const productsMerchant = useSelector((state) => state.product.productsMerchant);
  const data = React.useMemo(() => {
    const products = productsMerchant?.data || [];
    console.log('[Component] Products data updated:', products.length, 'items');
    return products;
  }, [productsMerchant]);
  
  const cacheKey = `merchant-products:${user?._id || "unknown"}`;
  
  const { isInitialLoading } = useCachedFetch(
    cacheKey,
    getEachMechantProduct,
    user?._id,
    { enabled: Boolean(user?._id), hasData: false } // Always allow fetch
  );
  
  // Fetch on mount
  React.useEffect(() => {
    if (user?._id) {
      console.log("Fetching merchant products on mount...");
      dispatch(getEachMechantProduct(user._id));
    }
  }, [dispatch, user?._id]);
  const showModal = (id) => {
    setOpen(true);
    setProductId(id);
  };

  const hideModal = () => {
    setOpen(false);
  };

  const data1 = data.map((product, index) => {
    const photoUrl =
      product.images?.[0]?.secure_url ||
      product.images?.[0]?.url ||
      product.colors?.[0]?.images?.[0]?.secure_url ||
      "";
    return {
      key: index + 1,
      _id: product._id,
      title: product.title,
      photo: photoUrl,
      category: product.category,
      quantity: product.quantity,
      price: `${product.price}`,
      availability: product.status,
      action: (
        <>
          {(role === "merchant" || role === "admin" || role === "superAdmin") && (
            <>
              <Link
                to={`/${role}/product/${product._id}`}
                className="fs-3 text-success"
              >
                <BiEdit />
              </Link>
              <button
                className="ms-3 fs-3 text-danger bg-transparent border-0"
                onClick={() => showModal(product._id)}
              >
                <AiFillDelete />
              </button>
            </>
          )}
        </>
      ),
    };
  });

  const columns = [
    {
      title: "SNo",
      dataIndex: "key",
    },
    {
      title: "Title",
      dataIndex: "title",
      sorter: (a, b) => a.title.length - b.title.length,
      render: (text, record) => (
        <Link to={`${record._id}`} className="text-[#2D6A4F] hover:underline">
          {text}
        </Link>
      ),
    },
    {
      title: "Photo",
      dataIndex: "photo",
      render: (text, record) => (
        <Link to={`${record._id}`} className="text-[#2D6A4F] hover:underline">
          <img src={record.photo} alt={record.title} style={{ width: "50px", height: "50px" }} />
        </Link>
      ),
    },
    {
      title: "Category",
      dataIndex: "category",
      sorter: (a, b) => a.category.length - b.category.length,
      render: (text, record) => (
        <Link to={`${record._id}`} className="text-[#2D6A4F] hover:underline">
          {text}
        </Link>
      ),
    },
    {
      title: "StockQuantity",
      dataIndex: "quantity",
      render: (text, record) => (
        <Link to={`${record._id}`} className="text-[#2D6A4F] hover:underline">
          {text}
        </Link>
      ),
    },
    {
      title: "Price",
      dataIndex: "price",
      sorter: (a, b) => a.price - b.price,
      render: (text, record) => (
        <Link to={`${record._id}`} className="text-[#2D6A4F] hover:underline">
          {text}
        </Link>
      ),
    },
    
    {
      title: "Action",
      dataIndex: "action",
    },
  ];

  

  const deleteProduct = async (id) => {
    console.log('[Delete] Starting delete for product:', id);
    
    try {
      // Delete the product
      console.log('[Delete] Dispatching deleteAProduct...');
      await dispatch(deleteAProduct({ id, userId: user?._id })).unwrap();
      console.log('[Delete] Product deleted from database');

      const product = data.find((item) => item?._id === id);
      const images = Array.isArray(product?.images) ? product.images : [];
      images.forEach((img) => {
        if (img?.public_id) dispatch(delImg(img.public_id));
      });
      setOpen(false);
      
      // Invalidate cache and force refetch
      console.log('[Delete] Invalidating cache and refetching...');
      dispatch(invalidateCache(cacheKey));
      const result = await dispatch(getEachMechantProduct(user?._id)).unwrap();
      console.log('[Delete] Refetch complete, got:', result?.data?.length || 0, 'products');
      
      // Show success message after update
      toast.success("Product deleted successfully!");
    } catch (error) {
      console.error("[Delete] Failed:", error);
      
      setOpen(false);
      
      // Show error message
      if (error?.message === "Product not found") {
        toast.warning("Product not found. Refreshing list...");
        dispatch(invalidateCache(cacheKey));
        await dispatch(getEachMechantProduct(user?._id)).unwrap();
      } else {
        toast.error("Failed to delete product: " + (error?.message || "Unknown error"));
      }
    }
  };

  return (
    <div>
      <h3 className="mb-4 title">Products</h3>
      <div>
        {isInitialLoading ? (
          <TableSkeleton columns={columns.length} />
        ) : (
          <TableScrollWrapper title="Merchant Products">
            <Table columns={columns} dataSource={data1} />
          </TableScrollWrapper>
        )}
      </div>
      <CustomModal
        hideModal={hideModal}
        open={open}
        performAction={() => {
          deleteProduct(productId);
        }}
        title="Are you sure you want to delete this Product?"
      />
    </div>
  );
};

export default EachMerchantProductlist;
