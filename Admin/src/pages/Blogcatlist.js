import React, { useState } from "react";
import { Table } from "antd";
import { BiEdit } from "react-icons/bi";
import { AiFillDelete } from "react-icons/ai";
import { useDispatch, useSelector } from "react-redux";
import { Link } from "react-router-dom";
import {
  deleteABlogCat,
  getCategories,
} from "../features/bcategory/bcategorySlice";
import CustomModal from "../components/CustomModal";
import { TableSkeleton } from "../components/Skeletons";
import useCachedFetch from "../hooks/useCachedFetch";
import TableScrollWrapper from "../components/TableScrollWrapper";
import { getDashboardBasePath, getRecordId } from "../utils/dashboardPath";

const columns = [
  {
    title: "SNo",
    dataIndex: "key",
  },
  {
    title: "Name",
    dataIndex: "name",
    sorter: (a, b) => a.name.length - b.name.length,
  },

  {
    title: "Action",
    dataIndex: "action",
  },
];

const Blogcatlist = () => {
  const [open, setOpen] = useState(false);
  const [blogCatId, setblogCatId] = useState("");
  const showModal = (e) => {
    setOpen(true);
    setblogCatId(e);
  };

  const hideModal = () => {
    setOpen(false);
  };
  const dispatch = useDispatch();
  const basePath = getDashboardBasePath();
  const bCatState = useSelector((state) => state.bCategory.bCategories) || [];
  const { isInitialLoading } = useCachedFetch(
    "blog-categories",
    getCategories,
    undefined,
    { hasData: bCatState.length > 0 }
  );
  const data1 = [];
  for (let i = 0; i < bCatState.length; i++) {
    data1.push({
      key: i + 1,
      name: bCatState[i].title,
      action: (
        <>
          <Link
            to={`${basePath}/blog-category/${getRecordId(bCatState[i])}`}
            className=" fs-3 text-danger"
          >
            <BiEdit />
          </Link>
          <button
            className="ms-3 fs-3 text-danger bg-transparent border-0"
            onClick={() => showModal(getRecordId(bCatState[i]))}
          >
            <AiFillDelete />
          </button>
        </>
      ),
    });
  }
  const deleteBlogCategory = async (e) => {
    try {
      await dispatch(deleteABlogCat(e)).unwrap();
      dispatch(getCategories());
    } catch (error) {
      console.error(error);
    }
    setOpen(false);
  };
  return (
    <div>
      <h3 className="mb-4 title">Ads Categories</h3>
      <div>
        {isInitialLoading ? (
          <TableSkeleton columns={columns.length} />
        ) : (
          <TableScrollWrapper title="Ad Categories">
            <Table columns={columns} dataSource={data1} />
          </TableScrollWrapper>
        )}
      </div>
      <CustomModal
        hideModal={hideModal}
        open={open}
        performAction={() => {
          deleteBlogCategory(blogCatId);
        }}
        title="Are you sure you want to delete this blog category?"
      />
    </div>
  );
};

export default Blogcatlist;
