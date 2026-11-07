import React, { useState } from "react";
import { Table } from "antd";
import { BiEdit } from "react-icons/bi";
import { AiFillDelete } from "react-icons/ai";
import { useDispatch, useSelector } from "react-redux";
import { Link } from "react-router-dom";
import { toast } from "react-toastify";
import {
    deleteABlogSubCategory,
    getSubCategories,
} from "../features/bSubCategory/bSubCategorySlice";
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

const Subcategorylist = () => {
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
    const bSubCatStat = useSelector((state) => state.bSubcategory.bSubCategories) || [];
    const { isInitialLoading } = useCachedFetch(
        "blog-subcategories",
        getSubCategories,
        undefined,
        { hasData: bSubCatStat.length > 0 }
    );
    const data1 = [];
    for (let i = 0; i < bSubCatStat.length; i++) {
        data1.push({
            key: i + 1,
            name: bSubCatStat[i].title,
            action: (
                <>
                    <Link
                        to={`${basePath}/blogSubcategory/${getRecordId(bSubCatStat[i])}`}
                        className=" fs-3 text-danger"
                    >
                        <BiEdit />
                    </Link>
                    <button
                        className="ms-3 fs-3 text-danger bg-transparent border-0"
                        onClick={() => showModal(getRecordId(bSubCatStat[i]))}
                    >
                        <AiFillDelete />
                    </button>
                </>
            ),
        });
    }
    const deleteCategory = async (e) => {
        try {
            await dispatch(deleteABlogSubCategory(e)).unwrap();
            toast.success("Subcategory has been deleted!");
            dispatch(getSubCategories());
        } catch (error) {
            toast.error("Failed to delete subcategory");
        }
        setOpen(false);
    };
    return (
        <div>
            <h3 className="mb-4 title">Ads Subcategories</h3>
            <div>
                {isInitialLoading ? (
                    <TableSkeleton columns={columns.length} />
                ) : (
                    <TableScrollWrapper title="Subcategories">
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
                title="Are you sure you want to delete this Blog Subcategory?"
            />
        </div>
    );
};

export default Subcategorylist;
