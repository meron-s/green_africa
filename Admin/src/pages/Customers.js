import React from "react";
import { Table } from "antd";
import { useSelector } from "react-redux";
import { getUsers } from "../features/cutomers/customerSlice";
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
    title: "Email",
    dataIndex: "email",
  },
  {
    title: "Mobile",
    dataIndex: "mobile",
  },
];

const Customers = () => {
  const customerstate = useSelector((state) => state?.customer?.customers) || [];
  const { isInitialLoading } = useCachedFetch(
    "all-users",
    getUsers,
    undefined,
    { hasData: customerstate.length > 0 }
  );
  const data1 = [];
  for (let i = 0; i < customerstate.length; i++) {
    if (customerstate[i]?.role !== "admin") {
      data1.push({
        key: i + 1,
        name: (customerstate[i]?.firstname || '') + " " + (customerstate[i]?.lastname || ''),
        email: customerstate[i]?.email,
        mobile: customerstate[i]?.mobile,
      });
    }
  }

  return (
    <div>
      <h3 className="mb-4 title">Customers</h3>
      <div>
        {isInitialLoading ? (
          <TableSkeleton columns={columns.length} />
        ) : (
          <TableScrollWrapper title="Customers">
            <Table columns={columns} dataSource={data1} />
          </TableScrollWrapper>
        )}
      </div>
    </div>
  );
};

export default Customers;
