import React from "react";

const ImageModal = ({ isOpen, imageUrl, onClose }) => {
  if (!isOpen) return null;

  return (
    <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
      <div className="relative bg-white p-4 rounded-lg max-w-3xl w-full">
        <button
          onClick={onClose}
          className="absolute top-4 right-4 text-white font-bold text-xl bg-gray-800 rounded-full w-8 h-8 flex justify-center items-center"
        >
          X
        </button>
        <img
          src={imageUrl}
          alt="popup-view"
          className="max-w-full max-h-screen object-contain"
        />
      </div>
    </div>
  );
};

export default ImageModal;
