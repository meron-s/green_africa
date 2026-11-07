import React, { useState } from "react";
import { Table } from "antd";
import { BiEdit } from "react-icons/bi";
import { AiFillDelete } from "react-icons/ai";
import { Link } from "react-router-dom";
import { useDispatch, useSelector } from "react-redux";
import { deleteABlog, getBlogs } from "../features/blogs/blogSlice";
import { invalidateCache } from "../features/cache/cacheSlice";
import CustomModal from "../components/CustomModal";
import { delImg } from "../features/upload/uploadSlice";
import { TableSkeleton } from "../components/Skeletons";
import useCachedFetch from "../hooks/useCachedFetch";
import TableScrollWrapper from "../components/TableScrollWrapper";
import { getDashboardBasePath, getRecordId } from "../utils/dashboardPath";
import { toast } from "react-toastify";

const columns = [
  {
    title: "SNo",
    dataIndex: "key",
  },
  {
    title: "Title",
    dataIndex: "name",
  },
  {
    title: "Category",
    dataIndex: "category",
  },
  {
    title: "Action",
    dataIndex: "action",
  },
];

const Bloglist = () => {
  const [open, setOpen] = useState(false);
  const [blogId, setblogId] = useState("");
  const showModal = (e) => {
    setOpen(true);
    setblogId(e);
  };

  const hideModal = () => {
    setOpen(false);
  };
  const dispatch = useDispatch();
  const basePath = getDashboardBasePath();
  const getBlogState = useSelector((state) => state.blogs.blogs) || [];
  const { isInitialLoading } = useCachedFetch("blogs", getBlogs, undefined, {
    hasData: getBlogState.length > 0,
    ttl: 30000,
  });
  const data1 = [];
  for (let i = 0; i < getBlogState.length; i++) {
    data1.push({
      key: i + 1,
      name: getBlogState[i].title,
      category: getBlogState[i].category,

      action: (
        <>
          <Link
            to={`${basePath}/blog/${getRecordId(getBlogState[i])}`}
            className=" fs-3 text-danger"
          >
            <BiEdit />
          </Link>
          <button
            className="ms-3 fs-3 text-danger bg-transparent border-0"
            onClick={() => showModal(getRecordId(getBlogState[i]))}
          >
            <AiFillDelete />
          </button>
        </>
      ),
    });
  }
  const deleteBlog = async (id) => {
    const blog = getBlogState.find((item) => getRecordId(item) === id);
    try {
      await dispatch(deleteABlog(id)).unwrap();
      dispatch(invalidateCache("blogs"));
      dispatch(getBlogs());
      toast.success("Ad deleted successfully");
      const images = Array.isArray(blog?.images) ? blog.images : [];
      images.forEach((img) => {
        if (img?.public_id) dispatch(delImg(img.public_id));
      });
    } catch (error) {
      console.error(error);
      dispatch(invalidateCache("blogs"));
      dispatch(getBlogs());
      toast.error(error?.message || "Failed to delete ad");
    }
    setOpen(false);
  };
  return (
    <div>
      <h3 className="mb-4 title">Ads List</h3>
      <div>
        {isInitialLoading ? (
          <TableSkeleton columns={columns.length} />
        ) : (
          <TableScrollWrapper title="Ads List">
            <Table columns={columns} dataSource={data1} />
          </TableScrollWrapper>
        )}
      </div>
      <CustomModal
        hideModal={hideModal}
        open={open}
        performAction={() => {
          deleteBlog(blogId);
        }}
        title="Are you sure you want to delete this blog?"
      />
    </div>
  );
};

export default Bloglist;
