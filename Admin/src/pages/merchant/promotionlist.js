import React, { useEffect, useState } from "react";
import { Table, Select } from "antd";
import { BiEdit } from "react-icons/bi";
import { AiFillDelete } from "react-icons/ai";
import { useDispatch, useSelector } from "react-redux";
import { Link, useLocation } from "react-router-dom";
import {
  deletePromotion,
  getPromotions,
  updatePromotionStatus,
} from "../../features/promotion/promotionSlice";
import CustomModal from "../../components/CustomModal";
import TableScrollWrapper from "../../components/TableScrollWrapper";

const { Option } = Select;

const baseColumns = [
  {
    title: "SNo",
    dataIndex: "key",
  },
  {
    title: "Code",
    dataIndex: "code",
    sorter: (a, b) => a.code.localeCompare(b.code),
  },
  {
    title: "Discount Type",
    dataIndex: "discountType",
    sorter: (a, b) => a.discountType.localeCompare(b.discountType),
  },
  {
    title: "Amount",
    dataIndex: "amount",
    sorter: (a, b) => a.amount - b.amount,
  },
  {
    title: "Expiration Date",
    dataIndex: "expirationDate",
    render: (date) => new Date(date).toLocaleDateString(),
    sorter: (a, b) => new Date(a.expirationDate) - new Date(b.expirationDate),
  },
  {
    title: "Min Order Amount",
    dataIndex: "minOrderAmount",
  },
  {
    title: "Max Discount Amount",
    dataIndex: "maxDiscountAmount",
  },
  {
    title: "Action",
    dataIndex: "action",
  },
];

const PromotionList = () => {
  const [open, setOpen] = useState(false);
  const [promotionId, setPromotionId] = useState("");
  const location = useLocation();
  const role = location.pathname.split("/")[1];

  const dispatch = useDispatch();

  useEffect(() => {
    dispatch(getPromotions());
  }, [dispatch]);

  const promotionState = useSelector((state) => state.promotion?.promotions || []);

  const showModal = (id) => {
    setOpen(true);
    setPromotionId(id);
  };

  const hideModal = () => {
    setOpen(false);
  };

  const data = promotionState.map((promotion, index) => ({
    key: index + 1,
    _id: promotion._id,
    code: promotion.code,
    discountType: promotion.discountType,
    amount: promotion.amount,
    expirationDate: promotion.expirationDate,
    minOrderAmount: promotion.minOrderAmount,
    maxDiscountAmount: promotion.maxDiscountAmount,
    status: promotion.active ? "Active" : "Inactive",
    action: (
      <>
        {(role === "merchant" || role === "admin") && (
          <>
            <Link
              to={`/${role}/promotion/${promotion._id}`}
              className="fs-3 text-success"
            >
              <BiEdit />
            </Link>
            <button
              className="ms-3 fs-3 text-danger bg-transparent border-0"
              onClick={() => showModal(promotion._id)}
            >
              <AiFillDelete />
            </button>
          </>
        )}
      </>
    ),
  }));

  const columns = [
    ...baseColumns,
    {
      title: "Status",
      dataIndex: "status",
      render: (text, record) => (
        <Select
          defaultValue={record.status}
          onChange={(value) => handleChangeStatus(value, record._id)}
          disabled={role !== "merchant"}
        >
          <Option value="active">Active</Option>
          <Option value="inactive">Inactive</Option>
        </Select>
      ),
    },
  ];

  const handleChangeStatus = (value, promotionId) => {
    dispatch(updatePromotionStatus({ id: promotionId, status: value }));
  };

  const deletePromotionById = (id) => {
    dispatch(deletePromotion(id));
    setOpen(false);
    setTimeout(() => {
      dispatch(getPromotions());
    }, 100);
  };

  return (
    <div>
      <h3 className="mb-4 title">Promotions</h3>
      <div>
        <TableScrollWrapper title="Promotions">
          <Table columns={columns} dataSource={data} />
        </TableScrollWrapper>
      </div>
      <CustomModal
        hideModal={hideModal}
        open={open}
        performAction={() => deletePromotionById(promotionId)}
        title="Are you sure you want to delete this Promotion?"
      />
    </div>
  );
};

export default PromotionList;
