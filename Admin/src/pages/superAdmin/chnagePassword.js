import React from 'react';

const PasswordChangeSuccessPage = () => {
  return (
    <div className="flex flex-col items-center justify-center min-h-screen bg-gray-50 p-6">
      <h1 className="text-3xl font-semibold text-green-600 mb-6">
        Password Changed Successfully!
      </h1>
      <p className="text-lg text-gray-700 mb-4">
        Your password has been successfully changed. You can now log in with your new password.
      </p>
      <p className="text-md text-gray-500 mb-8">
        If you did not make this change, please contact support immediately.
      </p>
      <button
        className="px-6 py-2 text-white bg-green-600 rounded-md hover:bg-green-700 transition"
        onClick={() => window.location.href = '/'}
      >
        Go to Login
      </button>
    </div>
  );
};

export default PasswordChangeSuccessPage;
