import React, { useState } from "react";
import { Table } from "antd";
import { BiEdit } from "react-icons/bi";
import { AiFillDelete } from "react-icons/ai";
import { useDispatch, useSelector } from "react-redux";
import { Link } from "react-router-dom";
import { toast } from "react-toastify";
import {
    deleteTag,
    getTags,
} from "../features/tags/tagsSlice";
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
        sorter: (a, b) => a.name.length - b.name.length,
    },

    {
        title: "Action",
        dataIndex: "action",
    },
];

const Taglist = () => {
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
    const tagState = useSelector((state) => state.tag.tags) || [];
    const { isInitialLoading } = useCachedFetch("tags", getTags, undefined, {
        hasData: tagState.length > 0,
    });
    const data1 = [];
    for (let i = 0; i < tagState.length; i++) {
        data1.push({
            key: i + 1,
            name: tagState[i].title,
            action: (
                <>
                    <Link
                        to={`/admin/tag/${tagState[i]._id}`}
                        className=" fs-3 text-danger"
                    >
                        <BiEdit />
                    </Link>
                    <button
                        className="ms-3 fs-3 text-danger bg-transparent border-0"
                        onClick={() => showModal(tagState[i]._id)}
                    >
                        <AiFillDelete />
                    </button>
                </>
            ),
        });
    }
    const deleteCategory = (e) => {
        dispatch(deleteTag(e));
        toast.success("Tag has been deleted!");
        setOpen(false);
    };
    return (
        <div>
            <h3 className="mb-4 title">tags</h3>
            <div>
                {isInitialLoading ? (
                    <TableSkeleton columns={columns.length} />
                ) : (
                    <TableScrollWrapper title="Tags">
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
                title="Are you sure you want to delete this Tag?"
            />
        </div>
    );
};

export default Taglist;
