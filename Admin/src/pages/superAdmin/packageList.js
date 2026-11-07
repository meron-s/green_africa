import React, { useState } from "react";
import { Table, Button } from "antd";
import { BiEdit } from "react-icons/bi";
import { AiFillDelete } from "react-icons/ai";
import { Link, useNavigate } from "react-router-dom";
import { useDispatch, useSelector } from "react-redux";
import { toast } from "react-toastify";
import { deletePackage, getPackages } from "../../features/package/packageSlicer";
import CustomModal from "../../components/CustomModal";
import { TableSkeleton } from "../../components/Skeletons";
import useCachedFetch from "../../hooks/useCachedFetch";
import TableScrollWrapper from "../../components/TableScrollWrapper";

const columns = [
  {
    title: "SNo",
    dataIndex: "key",
  },
  {
    title: "Package Name",
    dataIndex: "name",
  },
  {
    title: "Duration (months)",
    dataIndex: "duration",
  },
  {
    title: "Amount (ETB)",
    dataIndex: "amount",
  },
  {
    title: "Action",
    dataIndex: "action",
  },
];

const PackageList = () => {
  const [open, setOpen] = useState(false);
  const [packageId, setPackageId] = useState("");
  const dispatch = useDispatch();
  const navigate = useNavigate();

  const showModal = (e) => {
    setOpen(true);
    setPackageId(e);
  };

  const hideModal = () => {
    setOpen(false);
  };

  const getPackageState = useSelector((state) => state.package.packages) || [];
  const { isInitialLoading } = useCachedFetch(
    "packages",
    getPackages,
    undefined,
    { hasData: getPackageState.length > 0 }
  );

  const data1 = (getPackageState || []).map((pkg, index) => ({
    key: index + 1,
    name: pkg.name,
    duration: pkg.duration,
    amount: pkg.amount,
    action: (
      <div className="flex items-center">
        <Link
          to={`/superAdmin/Package/${pkg._id || pkg.id}`}
          className="fs-3 text-success p-0"
          title="Edit Package"
        >
          <BiEdit />
        </Link>
        <button
          className="ms-3 fs-3 text-danger bg-transparent border-0 cursor-pointer"
          onClick={() => showModal(pkg._id || pkg.id)}
          title="Delete Package"
        >
          <AiFillDelete />
        </button>
      </div>
    ),
  }));

  const deletePackages = async (id) => {
    try {
      await dispatch(deletePackage(id)).unwrap();
      toast.success("Package deleted successfully!");
      dispatch(getPackages());
    } catch (err) {
      toast.error(err?.message || "Failed to delete package");
    } finally {
      setOpen(false);
    }
  };

  return (
    <div>
      <h3 className="mb-4 title">Package List</h3>
      <Button
        type="primary"
        style={{ marginBottom: "20px" }}
        onClick={() => navigate("/superAdmin/Package")}
      >
        Add New Package
      </Button>
      {isInitialLoading ? (
        <TableSkeleton columns={columns.length} />
      ) : (
        <TableScrollWrapper title="Packages">
          <Table columns={columns} dataSource={data1} />
        </TableScrollWrapper>
      )}
      <CustomModal
        hideModal={hideModal}
        open={open}
        performAction={() => {
          deletePackages(packageId);
        }}
        title="Are you sure you want to delete this package?"
      />
    </div>
  );
};

export default PackageList;
