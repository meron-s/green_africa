import React, { useState } from "react";

import { Table } from "antd";
import { useDispatch, useSelector } from "react-redux";
import {
  deleteAEnquiry,
  getEnquiries,
  updateAEnquiry,
} from "../features/enquiry/enquirySlice";
import { AiFillDelete, AiOutlineEye } from "react-icons/ai";
import { Link } from "react-router-dom";
import CustomModal from "../components/CustomModal";
import { TableSkeleton } from "../components/Skeletons";
import useCachedFetch from "../hooks/useCachedFetch";
import TableScrollWrapper from "../components/TableScrollWrapper";

const columns = [
  {
    title: "SNo",
    dataIndex: "key",
  },
  {
    title: "Name",
    dataIndex: "name",
  },
  {
    title: "Email",
    dataIndex: "email",
  },
  {
    title: "Mobile",
    dataIndex: "mobile",
  },
  {
    title: "Staus",
    dataIndex: "status",
  },

  {
    title: "Action",
    dataIndex: "action",
  },
];

const Enquiries = () => {
  const dispatch = useDispatch();
  const [open, setOpen] = useState(false);
  const [enqId, setenqId] = useState("");
  const showModal = (e) => {
    setOpen(true);
    setenqId(e);
  };

  const hideModal = () => {
    setOpen(false);
  };
  const enqState = useSelector((state) => state.enquiry.enquiries) || [];
  const { isInitialLoading } = useCachedFetch(
    "enquiries",
    getEnquiries,
    undefined,
    { hasData: enqState.length > 0 }
  );
  const data1 = [];
  for (let i = 0; i < enqState.length; i++) {
    const id = enqState[i]._id || enqState[i].id;
    data1.push({
      key: i + 1,
      name: <span className="font-semibold text-gray-900 text-sm sm:text-base">{enqState[i].name}</span>,
      email: <span className="text-gray-600 text-sm sm:text-base">{enqState[i].email}</span>,
      mobile: <span className="text-gray-600 text-sm sm:text-base">{enqState[i].mobile}</span>,
      status: (
        <select
          defaultValue={enqState[i].status ? enqState[i].status : "Submitted"}
          className="border border-gray-200 rounded-lg px-2.5 py-1.5 text-xs sm:text-sm font-medium bg-white text-gray-700 focus:outline-none focus:ring-2 focus:ring-emerald-500"
          onChange={(e) => setEnquiryStatus(e.target.value, id)}
        >
          <option value="Submitted">Submitted</option>
          <option value="Contacted">Contacted</option>
          <option value="In Progress">In Progress</option>
          <option value="Resolved">Resolved</option>
        </select>
      ),

      action: (
        <div className="flex items-center gap-3">
          <Link
            className="p-1.5 rounded-lg text-emerald-600 hover:text-emerald-800 hover:bg-emerald-50 transition text-lg sm:text-xl inline-flex items-center justify-center"
            to={`${id}`}
            title="View Details"
          >
            <AiOutlineEye />
          </Link>
          <button
            className="p-1.5 rounded-lg text-red-500 hover:text-red-700 hover:bg-red-50 transition text-lg sm:text-xl bg-transparent border-0 cursor-pointer inline-flex items-center justify-center"
            onClick={() => showModal(id)}
            title="Delete Enquiry"
          >
            <AiFillDelete />
          </button>
        </div>
      ),
    });
  }
  const setEnquiryStatus = (e, i) => {
    const data = { id: i, enqData: e };
    dispatch(updateAEnquiry(data));
  };
  const deleteEnq = (e) => {
    dispatch(deleteAEnquiry(e));
    setOpen(false);
  };
  return (
    <div className="p-2 sm:p-4">
      <div className="flex justify-between items-center mb-6 pb-3 border-b border-gray-100">
        <div>
          <h3 className="text-xl sm:text-2xl font-bold text-gray-900 tracking-tight">Customer Enquiries</h3>
          <p className="text-xs sm:text-sm text-gray-500 mt-0.5">Manage customer inquiries, contacts, and questions</p>
        </div>
      </div>
      <div>
        {isInitialLoading ? (
          <TableSkeleton columns={columns.length} />
        ) : (
          <TableScrollWrapper title="Enquiries">
            <Table columns={columns} dataSource={data1} />
          </TableScrollWrapper>
        )}
      </div>
      <CustomModal
        hideModal={hideModal}
        open={open}
        performAction={() => {
          deleteEnq(enqId);
        }}
        title="Are you sure you want to delete this enquiry?"
      />
    </div>
  );
};

export default Enquiries;
