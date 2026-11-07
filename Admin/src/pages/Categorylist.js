import React, { useState } from "react";
import { Table } from "antd";
import { BiEdit } from "react-icons/bi";
import { AiFillDelete } from "react-icons/ai";
import { useDispatch, useSelector } from "react-redux";
import { Link } from "react-router-dom";
import { toast } from "react-toastify";
import {
  deleteAProductCategory,
  getCategories,
} from "../features/pcategory/pcategorySlice";
import CustomModal from "../components/CustomModal";
import { TableSkeleton } from "../components/Skeletons";
import useCachedFetch from "../hooks/useCachedFetch";
import TableScrollWrapper from "../components/TableScrollWrapper";
import { getDashboardBasePath, getRecordId } from "../utils/dashboardPath";
import { extractImageUrl } from "../utils/imageUrl";

const columns = [
  {
    title: "SNo",
    dataIndex: "key",
    width: 70,
  },
  {
    title: "Image",
    dataIndex: "image",
    width: 90,
  },
  {
    title: "Name",
    dataIndex: "name",
    sorter: (a, b) => (a.name || "").localeCompare(b.name || ""),
  },

  {
    title: "Action",
    dataIndex: "action",
    width: 120,
  },
];

const Categorylist = () => {
  const [open, setOpen] = useState(false);
  const [pCatId, setpCatId] = useState("");
  const showModal = (e) => {
    setOpen(true);
    setpCatId(e);
  };

  const hideModal = () => {
    setOpen(false);
  };
  const dispatch = useDispatch();
  const basePath = getDashboardBasePath();
  const pCatStat = useSelector((state) => state.pCategory.pCategories) || [];
  const { isInitialLoading } = useCachedFetch(
    "categories",
    getCategories,
    undefined,
    { hasData: pCatStat.length > 0 }
  );
  const data1 = [];
  for (let i = 0; i < pCatStat.length; i++) {
    const cat = pCatStat[i];
    const catImage = extractImageUrl(cat.image);
    data1.push({
      key: i + 1,
      image: catImage ? (
        <img
          src={catImage}
          alt={cat.title}
          className="w-12 h-12 object-cover rounded-xl border border-gray-100 shadow-xs"
        />
      ) : (
        <div className="w-12 h-12 rounded-xl bg-emerald-50 text-emerald-600 flex items-center justify-center font-bold text-xs border border-emerald-100">
          No img
        </div>
      ),
      name: cat.title,
      action: (
        <>
          <Link
            to={`${basePath}/category/${getRecordId(cat)}`}
            className=" fs-3 text-danger"
          >
            <BiEdit />
          </Link>
          <button
            className="ms-3 fs-3 text-danger bg-transparent border-0"
            onClick={() => showModal(getRecordId(cat))}
          >
            <AiFillDelete />
          </button>
        </>
      ),
    });
  }
  const deleteCategory = async (e) => {
    try {
      await dispatch(deleteAProductCategory(e)).unwrap();
      toast.success("Category has been deleted!");
      dispatch(getCategories());
    } catch (error) {
      toast.error("Failed to delete category");
    }
    setOpen(false);
  };
  return (
    <div>
      <h3 className="mb-4 title">Product Categories</h3>
      <div>
        {isInitialLoading ? (
          <TableSkeleton columns={columns.length} />
        ) : (
          <TableScrollWrapper title="Categories">
            <Table columns={columns} dataSource={data1} />
          </TableScrollWrapper>
        )}
      </div>
      <CustomModal
        hideModal={hideModal}
        open={open}
        performAction={() => {
          deleteCategory(pCatId);
        }}
        title="Are you sure you want to delete this Product Category?"
      />
    </div>
  );
};

export default Categorylist;
