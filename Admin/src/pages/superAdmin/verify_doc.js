import React, { useState } from "react";
import { useDispatch, useSelector } from "react-redux";
import { getDocuments, updateDocument } from "../../features/Document/DocumentSlice";
import { toast } from "react-toastify"; // Import toast for notifications
import 'react-toastify/dist/ReactToastify.css';
import ImageModal from "../../components/ImageModel"; // Import the modal
import { CardGridSkeleton } from "../../components/Skeletons";
import useCachedFetch from "../../hooks/useCachedFetch";

const DocumentsList = () => {
  const dispatch = useDispatch();
  const { documents, isError } = useSelector((state) => state.document);
  const newDocuments = documents?.data || [];
  const { isInitialLoading } = useCachedFetch(
    "documents",
    getDocuments,
    undefined,
    { hasData: newDocuments.length > 0 }
  );
  
  // State for controlling the modal visibility and selected image
  const [isModalOpen, setIsModalOpen] = useState(false);
  const [selectedImage, setSelectedImage] = useState("");

  const handleAccept = (id) => {
    dispatch(updateDocument({ id, status: "approved" }))
      .unwrap()
      .then(() => {
        toast.success(`Document with ID ${id} has been accepted.`);
      })
      .catch((err) => toast.error(`Failed to accept document with ID ${id}: ${err.message}`));
  };

  const handleReject = (id) => {
    dispatch(updateDocument({ id, status: "rejected" }))
      .unwrap()
      .then(() => {
        toast.success(`Document with ID ${id} has been rejected.`);
      })
      .catch((err) => toast.error(`Failed to reject document with ID ${id}: ${err.message}`)); 
  };

  const openModal = (imageUrl) => {
    setSelectedImage(imageUrl);
    setIsModalOpen(true);
  };

  const closeModal = () => {
    setIsModalOpen(false);
    setSelectedImage("");
  };

  if (isInitialLoading) {
    return <CardGridSkeleton cards={6} />;
  }

  if (isError) {
    return (
      <div className="flex items-center justify-center min-h-screen bg-gray-100">
        <div className="text-red-500 text-2xl font-semibold">No documents available.</div>
      </div>
    );
  }

  return (
    <div className="p-8 bg-gray-50 min-h-screen">
      <h1 className="text-3xl font-bold text-center text-gray-800 mb-8">Documents List</h1>
      {newDocuments && newDocuments.length > 0 ? (
        <div className="grid gap-6 lg:grid-cols-3 md:grid-cols-2 sm:grid-cols-1">
          {newDocuments.map((doc) => (
            <div
              key={doc._id}
              className="bg-white rounded-lg shadow-lg p-6 hover:shadow-xl transition-shadow duration-300 flex flex-col"
            >
              <h3 className="text-2xl font-semibold text-gray-800 mb-4">{doc.TinNumber}</h3>
              <p className="text-sm text-gray-600 mb-4">
                <span className="font-semibold text-gray-700">Status:</span> {doc.status}
              </p>
              <div className="mb-4">
                <h4 className="text-lg font-semibold text-gray-700 mb-2">Images:</h4>
                <div className="flex gap-4 overflow-auto">
                  {doc.images && doc.images.length > 0 ? (
                    doc.images.map((img, index) => (
                      <img
                        key={index}
                        src={img.secure_url}
                        alt={`document-image-${index}`}
                        className="rounded-lg border border-gray-200 w-full max-w-xs h-auto object-contain cursor-pointer"
                        onClick={() => openModal(img.secure_url)} // Open modal on image click
                      />
                    ))
                  ) : (
                    <p className="text-sm text-gray-500">No images available</p>
                  )}
                </div>
              </div>
              <div className="mb-6">
                <h4 className="text-lg font-semibold text-gray-700 mb-2">ID Card Images:</h4>
                <div className="flex gap-4 overflow-auto">
                  {doc.idCardImages && doc.idCardImages.length > 0 ? (
                    doc.idCardImages.map((img, index) => (
                      <img
                        key={index}
                        src={img.secure_url}
                        alt={`id-card-image-${index}`}
                        className="rounded-lg border border-gray-200 w-full max-w-xs h-auto object-contain cursor-pointer"
                        onClick={() => openModal(img.secure_url)} // Open modal on image click
                      />
                    ))
                  ) : (
                    <p className="text-sm text-gray-500">No ID card images available</p>
                  )}
                </div>
              </div>
              <div className="flex gap-4 justify-between mt-auto">
                <button
                  onClick={() => handleAccept(doc._id)}
                  className="flex-1 bg-green-500 text-white font-semibold py-2 px-4 rounded-lg shadow hover:bg-green-600 transition duration-300"
                >
                  Accept
                </button>
                <button
                  onClick={() => handleReject(doc._id)}
                  className="flex-1 bg-red-500 text-white font-semibold py-2 px-4 rounded-lg shadow hover:bg-red-600 transition duration-300"
                >
                  Reject
                </button>
              </div>
            </div>
          ))}
        </div>
      ) : (
        <div className="text-center text-gray-500 text-lg font-semibold">
          No documents available.
        </div>
      )}

      {/* Image Modal */}
      <ImageModal isOpen={isModalOpen} imageUrl={selectedImage} onClose={closeModal} />
    </div>
  );
};

export default DocumentsList;
