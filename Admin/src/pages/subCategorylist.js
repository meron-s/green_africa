import React, { useState } from "react";
import { Table } from "antd";
import { BiEdit } from "react-icons/bi";
import { AiFillDelete } from "react-icons/ai";
import { useDispatch, useSelector } from "react-redux";
import { Link } from "react-router-dom";
import { toast } from "react-toastify";
import {
    deleteAProductSubCategory,
    getSubCategories,
} from "../features/pSubCategory/pSubCategorySlice";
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
        title: "Subcategory Name",
        dataIndex: "name",
        sorter: (a, b) => a.name.localeCompare(b.name),
    },
    {
        title: "Parent Category",
        dataIndex: "category",
        sorter: (a, b) => (a.category || "").localeCompare(b.category || ""),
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
    const pSubCatStat = useSelector((state) => state.pSubcategory.pSubCategories) || [];
    const { isInitialLoading } = useCachedFetch(
        "subcategories",
        getSubCategories,
        undefined,
        { hasData: pSubCatStat.length > 0 }
    );
    const data1 = [];
    for (let i = 0; i < pSubCatStat.length; i++) {
        data1.push({
            key: i + 1,
            name: pSubCatStat[i].title,
            category: pSubCatStat[i].category || "—",
            action: (
                <>
                    <Link
                        to={`${basePath}/subcategory/${getRecordId(pSubCatStat[i])}`}
                        className=" fs-3 text-danger"
                    >
                        <BiEdit />
                    </Link>
                    <button
                        className="ms-3 fs-3 text-danger bg-transparent border-0"
                        onClick={() => showModal(getRecordId(pSubCatStat[i]))}
                    >
                        <AiFillDelete />
                    </button>
                </>
            ),
        });
    }
    const deleteCategory = async (e) => {
        try {
            await dispatch(deleteAProductSubCategory(e)).unwrap();
            toast.success("Subcategory has been deleted!");
            dispatch(getSubCategories());
        } catch (error) {
            toast.error("Failed to delete subcategory");
        }
        setOpen(false);
    };
    return (
        <div>
            <h3 className="mb-4 title">Product Subcategories</h3>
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
                title="Are you sure you want to delete this Product Subcategory?"
            />
        </div>
    );
};

export default Subcategorylist;
