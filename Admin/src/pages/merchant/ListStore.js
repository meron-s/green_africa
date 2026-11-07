import React, { useState } from "react";
import { Button } from "antd";
import { BiEdit } from "react-icons/bi";
import { AiFillDelete } from "react-icons/ai";
import { useDispatch, useSelector } from "react-redux";
import { Link } from "react-router-dom";
import { toast } from "react-toastify";
import {
  deleteStore,
  getEachUserStores,
} from "../../features/Store/StoreSlice";
import CustomModal from "../../components/CustomModal";
import { CardGridSkeleton } from "../../components/Skeletons";
import useCachedFetch from "../../hooks/useCachedFetch";

const ListStore = () => {
  const [open, setOpen] = useState(false);
  const [storeId, setStoreId] = useState("");
  const dispatch = useDispatch();
  const user = JSON.parse(localStorage.getItem("user"));
  const storeState = useSelector(
    (state) => state?.store?.storesByOwner?.[user?._id]
  ) || [];
  const { isInitialLoading } = useCachedFetch(
    `stores:${user?._id || "unknown"}`,
    getEachUserStores,
    user?._id,
    { enabled: Boolean(user?._id), hasData: storeState.length > 0 }
  );

  // Function to show the modal
  const showModal = (e) => {
    setOpen(true);
    setStoreId(e);
  };

  const hideModal = () => {
    setOpen(false);
  };

  // Function to delete the store
  const deleteAStore = async (id) => {
    try {
      // Dispatching the delete store action
      await dispatch(deleteStore(id)).unwrap();
      toast.success("Store has been deleted!");

    } catch (error) {
      console.error("Error deleting store:", error);
      toast.error("Failed to delete the store.");
    } finally {
      hideModal();
    }
  };

  return (
    <div className="container mx-auto px-4 py-6">
      <h3 className="mb-6 text-2xl font-semibold">Stores</h3>
      {isInitialLoading ? (
        <CardGridSkeleton />
      ) : (
      <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 lg:grid-cols-4 gap-6">
        {storeState && storeState.length > 0 ? (
          storeState.map((store) => (
            <div key={store._id} className="bg-white shadow-lg rounded-lg p-6">
              <h4 className="text-xl font-medium mb-4">{store.storeName}</h4>
              <p className="text-gray-600 mb-4">
                <strong>Address:</strong> {store.address}
              </p>
              <div className="flex space-x-3">
                {/* Link to the products page of this store */}
                <Link
                  to={`store/${store._id}`}
                  className="text-[#2D6A4F] hover:text-[#1B4332] font-medium"
                >
                  View Products
                </Link>
                <Link to={`${store._id}`} className="text-red-500 hover:text-red-700">
                  <BiEdit className="w-5 h-5" />
                </Link>
                <Button
                  type="text"
                  danger
                  icon={<AiFillDelete />}
                  onClick={() => showModal(store._id)}
                />
              </div>
            </div>
          ))
        ) : (
          <p className="text-center col-span-full">No stores found.</p>
        )}
      </div>
      )}

      {/* Modal for Delete Confirmation */}
      <CustomModal
        hideModal={hideModal}
        open={open}
        performAction={() => deleteAStore(storeId)}
        title="Are you sure you want to delete this store?"
      />
    </div>
  );
};

export default ListStore;
