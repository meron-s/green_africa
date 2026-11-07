import React, { useState } from "react";
import { Table } from "antd";
import { BiEdit } from "react-icons/bi";
import { FaEye } from "react-icons/fa";
import { AiFillDelete } from "react-icons/ai";
import { useDispatch, useSelector } from "react-redux";
import { deleteAProduct, getProducts } from "../features/product/productSlice";
import { invalidateCache } from "../features/cache/cacheSlice";
import { Link } from "react-router-dom";
import { delImg } from "../features/upload/uploadSlice";
import CustomModal from "../components/CustomModal";
import { TableSkeleton } from "../components/Skeletons";
import useCachedFetch from "../hooks/useCachedFetch";
import TableScrollWrapper from "../components/TableScrollWrapper";
import { toast } from "react-toastify";
import "../styles/customTable.css";

const columns = [
  {
    title: "S.NO",
    dataIndex: "key",
    width: 80,
    align: "center",
  },
  {
    title: "PHOTO",
    dataIndex: "photo",
    width: 100,
    align: "center",
    render: (text, record) => (
      <div className="flex justify-center">
        <img 
          src={record.photo} 
          alt={record.title} 
          className="w-14 h-14 object-cover rounded-lg border border-gray-200"
        />
      </div>
    ),
  },
  {
    title: "TITLE",
    dataIndex: "title",
    sorter: (a, b) => a.title.length - b.title.length,
    width: 250,
  },
  {
    title: "CATEGORY",
    dataIndex: "category",
    sorter: (a, b) => a.category.length - b.category.length,
    width: 150,
  },
  {
    title: "STOCK",
    dataIndex: "quantity",
    width: 100,
    align: "center",
  },
  {
    title: "PRICE",
    dataIndex: "price",
    sorter: (a, b) => a.price - b.price,
    width: 120,
    align: "right",
  },
  {
    title: "ACTION",
    dataIndex: "action",
    width: 150,
    align: "center",
  },
];

const Productlist = () => {
  const [open, setOpen] = useState(false);
  const [productId, setproductId] = useState("");
  const showModal = (e) => {
    setOpen(true);
    setproductId(e);
  };

  const hideModal = () => {
    setOpen(false);
  };
  const dispatch = useDispatch();
  const productState = useSelector((state) => state?.product?.products) || [];
  const { isInitialLoading } = useCachedFetch(
    "products",
    getProducts,
    undefined,
    { hasData: productState.length > 0 }
  );
  
  // Only fetch on initial mount (when user signs in)
  React.useEffect(() => {
    if (productState.length === 0) {
      dispatch(getProducts());
    }
  }, []); // Empty deps - only run once on mount
  const data1 = [];
  for (let i = 0; i < productState.length; i++) {
    const item = productState[i];
    const photoUrl =
      item?.images?.[0]?.secure_url ||
      item?.images?.[0]?.url ||
      item?.colors?.[0]?.images?.[0]?.secure_url ||
      "";
    data1.push({
      key: i + 1,
      title: item?.title,
      photo: photoUrl,
      category: item?.category,
      quantity: item?.quantity,
      price: `${item?.price}`,
      action: (
        <div className="flex items-center justify-center gap-2">
          <Link
            to={`view/${productState[i]?._id}`}
            className="p-2 rounded-lg transition-colors action-btn-view no-underline"
            title="View"
          >
            <FaEye size={18} />
          </Link>
          <Link
            to={`${productState[i]?._id}`}
            className="p-2 rounded-lg transition-colors action-btn-edit no-underline"
            title="Edit"
          >
            <BiEdit size={18} />
          </Link>
          <button
            className="p-2 rounded-lg transition-colors action-btn-delete bg-transparent border-0"
            onClick={() => showModal(productState[i]?._id)}
            title="Delete"
          >
            <AiFillDelete size={18} />
          </button>
        </div>
      ),
    });
  }
  const deleteProduct = async (e) => {
    try {
      setOpen(false);
      const user = JSON.parse(localStorage.getItem("user"));
      const userId = user?._id;

      const product = productState.find((item) => item?._id === e);
      await dispatch(deleteAProduct({ id: e, userId })).unwrap();
      const images = Array.isArray(product?.images) ? product.images : [];
      images.forEach((img) => {
        if (img?.public_id) dispatch(delImg(img.public_id));
      });
      
      // Invalidate cache and refetch
      dispatch(invalidateCache("products"));
      if (userId) {
        dispatch(invalidateCache(`merchant-products:${userId}`));
      }
      await dispatch(getProducts()).unwrap();
      toast.success("Product deleted successfully!");
    } catch (error) {
      console.error("Failed to delete product:", error);
      setOpen(false);
      toast.error("Failed to delete product: " + (error?.message || error?.response?.data?.message || "Unknown error"));
    }
  };
  return (
    <div className="bg-white rounded-lg shadow-sm">
      <div className="px-6 py-4 border-b border-gray-200">
        <h3 className="text-xl font-semibold text-gray-800 mb-0">Products</h3>
      </div>
      <div className="p-6">
        {isInitialLoading ? (
          <TableSkeleton columns={columns.length} />
        ) : (
          <TableScrollWrapper title="Products">
            <Table 
              columns={columns} 
              dataSource={data1}
              className="custom-table"
              bordered
              pagination={{
                pageSize: 10,
                showSizeChanger: true,
                showTotal: (total, range) => `${range[0]}-${range[1]} of ${total} items`,
              }}
            />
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

export default Productlist;
