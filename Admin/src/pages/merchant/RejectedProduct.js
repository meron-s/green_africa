import React, { useEffect, useState } from "react";
import { Table, Modal, Input } from "antd";
import { useDispatch, useSelector } from "react-redux";
import { getNotApprovedProducts, deleteAProduct } from "../../features/product/productSlice";
import { toast, ToastContainer } from "react-toastify";
import "react-toastify/dist/ReactToastify.css";
import { useNavigate } from "react-router-dom";
import { TableSkeleton } from "../../components/Skeletons";
import useCachedFetch from "../../hooks/useCachedFetch";
import TableScrollWrapper from "../../components/TableScrollWrapper";

const { TextArea } = Input;

const columns = (handleViewRejectionReason, handleDelete, handleEdit) => [
  {
    title: "SNo",
    dataIndex: "key",
  },
  {
    title: "Title",
    dataIndex: "title",
    sorter: (a, b) => a.title.length - b.title.length,
  },
  {
    title: "Category",
    dataIndex: "category",
    sorter: (a, b) => a.category.length - b.category.length,
  },
  {
    title: "Quantity",
    dataIndex: "quantity",
  },
  {
    title: "Price",
    dataIndex: "price",
    sorter: (a, b) => a.price - b.price,
  },
  {
    title: "Status",
    dataIndex: "ProductApproved",
  },
  {
    title: "Rejection Reason",
    dataIndex: "rejectionReason",
    render: (text, record) => (
      <button
        className="fs-5 text-info bg-transparent border-0"
        onClick={() => handleViewRejectionReason(record.rejectionReason)}
      >
        Reason Detail
      </button>
    ),
  },
  {
    title: "Action",
    dataIndex: "action",
    render: (text, record) => (
      <>
        <button
          className="fs-5 text-danger bg-transparent border-0"
          onClick={() => handleDelete(record)}
        >
          Delete
        </button>
        <button
          className="fs-5 text-info bg-transparent border-0 ms-3"
          onClick={() => handleEdit(record)}
        >
          Edit
        </button>
      </>
    ),
  },
];

const RejectedProduct = () => {
  const dispatch = useDispatch();
  const [openRejectionModal, setOpenRejectionModal] = useState(false);
  const [selectedRejectionReason, setSelectedRejectionReason] = useState("");
  const [selectedSuggested_Changes, setSelectedSuggested_Changes] = useState("");
  const [selectedRejectionDate, setSelectedRejectionDate] = useState("");
  const [editingProduct, setEditingProduct] = useState(null);
  const status = "rejected";
  const navigate=useNavigate()
  const [userId,setUserId]=useState("")

  useEffect(() => {

    const user = JSON.parse(localStorage.getItem("user")); 
    if (user) {
      setUserId(user._id); 
    }
  }, []);

  const rejectedPayload = useSelector(
    (state) => state?.product?.approvalProductsByStatus?.rejected
  );
  const products = rejectedPayload?.products || rejectedPayload?.data || [];
  const { isInitialLoading } = useCachedFetch(
    "approval-products:rejected",
    getNotApprovedProducts,
    status,
    { hasData: products.length > 0 }
  );
  
  // Refetch rejected products when component mounts to ensure fresh data
  useEffect(() => {
    dispatch(getNotApprovedProducts("rejected"));
  }, [dispatch]);
  const tableData = products.map((product, index) => ({
    
    key: index + 1,
    title: product.title,
    category: product.category,
    quantity: product.quantity,
    price: `${product.price}`,
    ProductApproved: product.ProductApproved,
    rejectionReason: product.rejectionReason || "N/A",
    product_id: product._id,
    action: (
      <>
        <button
          className="fs-5 text-danger bg-transparent border-0"
          onClick={() => handleDelete(product)}
        >
          Delete
        </button>
        <button
          className="fs-5 text-info bg-transparent border-0 ms-3"
          onClick={() => handleEdit(product)}
        >
          Edit
        </button>
      </>
    ),
  }));

  // Delete Handler
  const handleDelete = async (pro) => {
    console.log("Deleting product with id:", pro.product_id);
    
    try {
      // Pass product_id and userId to the delete action
      await dispatch(deleteAProduct({ id: pro.product_id, userId })).unwrap();
      toast.success("Product Deleted Successfully!");
      
      // Refetch rejected products to update the list
      dispatch(getNotApprovedProducts("rejected"));
    } catch (error) {
      console.error("Delete failed:", error);
      toast.error("Failed to Delete Product");
    }
  };
  

  // View Rejection Reason Handler
  const handleViewRejectionReason = (rejectionReason) => {
    console.log(rejectionReason)
    setSelectedRejectionReason(rejectionReason?.Reason || "No reason provided");
    setSelectedSuggested_Changes(rejectionReason?.Suggested_Changes ||  "No Suggested Change provided");
    setSelectedRejectionDate(rejectionReason?.Rejection_Date || "No Date provided" )
    setOpenRejectionModal(true);
  };

  // Close Rejection Reason Modal
  const handleCloseRejectionModal = () => {
    setOpenRejectionModal(false);
  };
 

  // Edit Handler
  const handleEdit = (productId) => {
    setEditingProduct(productId);
    console.log("Editing product", productId.product_id);
    navigate(`/merchant/product/${productId.product_id}`)
  };

  return (
    <div>
      <h3 className="mb-4 title">Not Approved Products</h3>
      {isInitialLoading ? (
        <TableSkeleton columns={8} />
      ) : (
        <TableScrollWrapper title="Rejected Products">
          <Table columns={columns(handleViewRejectionReason, handleDelete, handleEdit)} dataSource={tableData} />
        </TableScrollWrapper>
      )}

      {/* Rejection Reason Modal */}
      <Modal
        title="Rejection Reason"
        open={openRejectionModal}
        onCancel={handleCloseRejectionModal}
        footer={null}
        width={600}
      >
        <div className="p-6 bg-gray-50 rounded-lg shadow-md">
  <h5 className="text-lg font-semibold text-gray-800 mb-4">Rejection Reason Detail:</h5>
  <TextArea
    value={selectedRejectionReason}
    rows={4}
    readOnly
    className="w-full p-3 border border-gray-300 rounded-md bg-gray-100 text-gray-700 focus:ring-2 focus:ring-[#2D6A4F] focus:border-[#1B4332] mb-4"
  />
  
  <h5 className="text-lg font-semibold text-gray-800 mb-4">Suggested Changes</h5>
  <TextArea
    value={selectedSuggested_Changes}
    rows={4}
    readOnly
    className="w-full p-3 border border-gray-300 rounded-md bg-gray-100 text-gray-700 focus:ring-2 focus:ring-[#2D6A4F] focus:border-[#1B4332] mb-4"
  />
  
  <h5 className="text-lg font-semibold text-gray-800 mb-4">Rejection Date</h5>
  <TextArea
    value={selectedRejectionDate}
    rows={1}
    readOnly
    className="w-full p-3 border border-gray-300 rounded-md bg-gray-100 text-gray-700 focus:ring-2 focus:ring-[#2D6A4F] focus:border-[#1B4332]"
  />
</div>

      </Modal>

      <ToastContainer />
    </div>
  );
};

export default RejectedProduct;
