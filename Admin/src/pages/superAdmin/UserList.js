import React, { useState } from "react";
import { Table, Select, Button } from "antd";
import { BiEdit } from "react-icons/bi";
import { AiFillDelete } from "react-icons/ai";
import { useDispatch, useSelector } from "react-redux";
import { useNavigate } from "react-router-dom";
import { toast } from "react-toastify";
import { deleteUser, getUsers, updateUserStatus } from "../../features/UserList/UserListSlice";
import CustomModal from "../../components/CustomModal";
import { TableSkeleton } from "../../components/Skeletons";
import useCachedFetch from "../../hooks/useCachedFetch";
import TableScrollWrapper from "../../components/TableScrollWrapper";

const { Option } = Select;

const baseColumns = (role) => [
  { title: "SNo", dataIndex: "key" },
  { title: "First Name", dataIndex: "firstname" },
  { title: "Last Name", dataIndex: "lastname" },
  { title: "Email", dataIndex: "email" },
  { title: "Phone", dataIndex: "mobile" },
  ...(role === "admin"
    ? [
        { title: "WhatsApp", dataIndex: "whatsapp" },
        { title: "Telegram", dataIndex: "telegram" },
      ]
    : []),
  { title: "Activity", dataIndex: "ShowInDetail" },
];

const UserList = ({ role }) => {
  const [open, setOpen] = useState(false);
  const [userId, setUserId] = useState("");
  const [expandedRowKeys, setExpandedRowKeys] = useState([]);
  const dispatch = useDispatch();
  const navigate = useNavigate();

  const userState = useSelector(
    (state) => state?.userList?.listsByRole?.[role]
  ) || {};
  const hasUsers = Array.isArray(userState.users) && userState.users.length > 0;
  const { isInitialLoading } = useCachedFetch(
    `users:${role}`,
    getUsers,
    role,
    { hasData: hasUsers }
  );

  const viewRecentActivity = (user) => {
    navigate(`/superAdmin/Profile/${user._id || user.id}`);
  };

  const showModal = (id) => {
    setOpen(true);
    setUserId(id);
  };

  const hideModal = () => {
    setOpen(false);
  };

  const handleChangeStatus = async (value, targetUserId) => {
    try {
      await dispatch(updateUserStatus({ id: targetUserId, status: value, role })).unwrap();
      toast.success("User status updated successfully!");
      dispatch(getUsers(role));
    } catch (error) {
      toast.error(error?.message || "Failed to update user status");
    }
  };

  const deleteUserHandler = async (id) => {
    try {
      await dispatch(deleteUser({ userId: id, role })).unwrap();
      toast.success("User deleted successfully!");
      dispatch(getUsers(role));
    } catch (error) {
      toast.error(error?.message || "Failed to delete user");
    } finally {
      setOpen(false);
    }
  };

  const data = Array.isArray(userState.users)
    ? userState.users.map((user, index) => ({
        key: index + 1,
        userId: user._id || user.id,
        firstname: user.firstname,
        lastname: user.lastname,
        email: user.email,
        mobile: user.mobile,
        whatsapp: user.whatsapp || "—",
        telegram: user.telegram || "—",
        ShowInDetail: (
          <Button
            type="link"
            className="text-[#2D6A4F] p-0"
            onClick={() => viewRecentActivity(user)}
          >
            Show
          </Button>
        ),
        stores: role === "merchant" ? (
          <Button
            type="link"
            className="text-[#2D6A4F] p-0"
            onClick={() => navigate(`/superAdmin/merchantList/list-Store/${user._id || user.id}`)}
          >
            Show Stores
          </Button>
        ) : null,
        status: user.isActive ? "active" : "inactive",
        action: (
          <div className="flex items-center">
            <Button
              type="link"
              className="fs-3 text-success p-0"
              onClick={() => navigate(`/superAdmin/Profile/${user._id || user.id}`)}
              title="Edit Profile"
            >
              <BiEdit />
            </Button>
            <button
              className="ms-3 fs-3 text-danger bg-transparent border-0 cursor-pointer"
              onClick={() => showModal(user._id || user.id)}
              title="Delete User"
            >
              <AiFillDelete />
            </button>
          </div>
        ),
        details: (
          <div className="p-3 bg-gray-50 dark:bg-gray-700/50 rounded-lg text-sm space-y-1">
            <p>
              <strong>Full Name:</strong> {user.firstname} {user.lastname}
            </p>
            <p>
              <strong>Email:</strong> {user.email}
            </p>
            <p>
              <strong>Contact:</strong> {user.mobile || "N/A"}
            </p>
            <p>
              <strong>Status:</strong> {user.isActive ? "Active" : "Inactive"}
            </p>
            <p>
              <strong>Is Blocked:</strong> {user.isBlocked ? "Yes" : "No"}
            </p>
            <p>
              <strong>Created At:</strong> {user.createdAt ? new Date(user.createdAt).toLocaleDateString() : "N/A"}
            </p>
            {role === "merchant" && user.stores && (
              <div className="mt-2">
                <strong>Stores:</strong>
                <ul className="list-disc list-inside mt-1">
                  {user.stores.map((store) => (
                    <li key={store._id || store.id}>{store.storeName || store.name}</li>
                  ))}
                </ul>
              </div>
            )}
          </div>
        ),
      }))
    : [];

  const columns = [
    ...baseColumns(role),
    {
      title: "Status",
      dataIndex: "status",
      render: (text, record) => (
        <Select
          defaultValue={record.status === "active" ? "active" : "inactive"}
          onChange={(value) => handleChangeStatus(value, record.userId)}
          className="w-28"
        >
          <Option value="active">Active</Option>
          <Option value="inactive">Inactive</Option>
        </Select>
      ),
    },
    {
      title: "Actions",
      dataIndex: "action",
      render: (_, record) => (
        <div className="flex items-center">
          <Button
            type="link"
            className="fs-3 text-success p-0"
            onClick={() => navigate(`/superAdmin/Profile/${record.userId}`)}
            title="Edit Profile"
          >
            <BiEdit />
          </Button>
          <button
            className="ms-3 fs-3 text-danger bg-transparent border-0 cursor-pointer"
            onClick={() => showModal(record.userId)}
            title="Delete User"
          >
            <AiFillDelete />
          </button>
        </div>
      ),
    },
  ];

  const expandedRowRender = (record) => <div>{record.details}</div>;

  return (
    <div>
      <h3 className="mb-4 title">{`${role.charAt(0).toUpperCase() + role.slice(1)} List`}</h3>
      {isInitialLoading ? (
        <TableSkeleton columns={columns.length} />
      ) : (
        <TableScrollWrapper title={`${role.charAt(0).toUpperCase() + role.slice(1)} List`}>
          <Table
            columns={columns}
            dataSource={data}
            expandedRowKeys={expandedRowKeys}
            onExpand={(expanded, record) => {
              if (expanded) {
                setExpandedRowKeys([...expandedRowKeys, record.key]);
              } else {
                setExpandedRowKeys(expandedRowKeys.filter((key) => key !== record.key));
              }
            }}
            expandedRowRender={expandedRowRender}
          />
        </TableScrollWrapper>
      )}
      <CustomModal
        hideModal={hideModal}
        open={open}
        performAction={() => deleteUserHandler(userId)}
        title={`Are you sure you want to delete this ${role}?`}
      />
    </div>
  );
};

export default UserList;
