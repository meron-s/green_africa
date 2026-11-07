import React, { useState } from "react";
import { Table, Modal, Input, DatePicker } from "antd";
import { useDispatch, useSelector } from "react-redux";
import { getNotApprovedProducts, updateProductStatus } from "../../features/product/productSlice";
import { toast, ToastContainer } from "react-toastify";
import "react-toastify/dist/ReactToastify.css";
import { TableSkeleton } from "../../components/Skeletons";
import useCachedFetch from "../../hooks/useCachedFetch";
import TableScrollWrapper from "../../components/TableScrollWrapper";

const { TextArea } = Input;

const columns = [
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
    title: "Action",
    dataIndex: "action",
  },
];

const NotApprovedProductList = () => {
  const dispatch = useDispatch();
  const [openRejectModal, setOpenRejectModal] = useState(false);
  const [selectedProductId, setSelectedProductId] = useState(null);
  const [rejectionReason, setRejectionReason] = useState("");
  const [suggestedChanges, setSuggestedChanges] = useState("");
  const [rejectionDate, setRejectionDate] = useState(null);

  const pendingProducts = useSelector(
    (state) => state?.product?.approvalProductsByStatus?.pending
  );
  const products = pendingProducts?.products || pendingProducts?.data || [];
  const { isInitialLoading } = useCachedFetch(
    "approval-products:pending",
    getNotApprovedProducts,
    undefined,
    { hasData: products.length > 0 }
  );
  
  // Refetch pending products when component mounts to ensure fresh data
  React.useEffect(() => {
    dispatch(getNotApprovedProducts("pending"));
  }, [dispatch]);

  const tableData = products.map((product, index) => ({
    key: index + 1,
    title: product.title,
    category: product.category,
    quantity: product.quantity,
    price: `${product.price}`,
    ProductApproved: product.ProductApproved,
    action: (
      <>
        <button
          className="ms-3 fs-5 text-primary bg-transparent border-0"
          onClick={() => handleApprove(product._id)}
        >
          Approve
        </button>
        <button
          className="ms-3 fs-5 text-warning bg-transparent border-0"
          onClick={() => handleReject(product._id)}
        >
          Reject
        </button>
      </>
    ),
  }));

  // Approve Handler
  const handleApprove = async (productId) => {
    const payloadApprove = {
      productId,
      ProductApproved: "Approved",
      rejectionReason: null,
    };

    try {
      await dispatch(updateProductStatus(payloadApprove)).unwrap();
      toast.success("Product Approved Successfully!");
      
      // Refetch pending products to update the list
      dispatch(getNotApprovedProducts("pending"));
    } catch (error) {
      toast.error("Failed to Approve Product");
    }
  };

  // Reject Handler
  const handleReject = (productId) => {
    setSelectedProductId(productId);
    setOpenRejectModal(true);
    setRejectionReason("");
    setSuggestedChanges("");
    setRejectionDate(null);
  };

  const handleRejectSubmit = () => {
    if (!rejectionReason.trim()) {
      toast.error("Please provide a rejection reason.");
      return;
    }

    const rejectionDetails = {
      Reason: rejectionReason,
      Suggested_Changes: suggestedChanges || "None",
      Rejection_Date: new Date().toISOString().split("T")[0],
    };

    const payload = {
      productId: selectedProductId,
      ProductApproved: "Rejected",
      rejectionReason: rejectionDetails,
    };

    dispatch(updateProductStatus(payload))
      .then(() => {
        toast.success("Product Rejected Successfully!");
        setOpenRejectModal(false);
        
        // Refetch pending products to update the list
        dispatch(getNotApprovedProducts("pending"));
      })
      .catch(() => {
        toast.error("Failed to Reject Product");
      });
  };

  const handleRejectCancel = () => {
    setOpenRejectModal(false);
    setSelectedProductId(null);
  };

  return (
    <div>
      <h3 className="mb-4 title">Not Approved Products</h3>
      {isInitialLoading ? (
        <TableSkeleton columns={columns.length} />
      ) : (
        <TableScrollWrapper title="Pending Products">
          <Table columns={columns} dataSource={tableData} />
        </TableScrollWrapper>
      )}

      {/* Reject Modal */}
      <Modal
        title="Reject Product"
        open={openRejectModal}
        onOk={handleRejectSubmit}
        onCancel={handleRejectCancel}
        okText="Submit"
        cancelText="Cancel"
      >
        <div className="mt-3">
          {/* Rejection Reason */}
          <label className="form-label">Rejection Reason:</label>
          <TextArea
            rows={2}
            value={rejectionReason}
            onChange={(e) => setRejectionReason(e.target.value)}
            placeholder="Enter the reason for rejection"
          />

          {/* Suggested Changes */}
          <label className="form-label mt-3">Suggested Changes:</label>
          <TextArea
            rows={2}
            value={suggestedChanges}
            onChange={(e) => setSuggestedChanges(e.target.value)}
            placeholder="Enter any suggested changes"
          />
        </div>
      </Modal>

      <ToastContainer />
    </div>
  );
};

export default NotApprovedProductList;
