import React, { useState } from "react";
import axios from "axios";

const MerchantPaymentPage = () => {
  const [selectedPackage, setSelectedPackage] = useState(null);

  const packages = [
    { id: 1, name: "1 Month", price: 10 },
    { id: 2, name: "3 Months", price: 25 },
    { id: 3, name: "6 Months", price: 45 },
    { id: 4, name: "1 Year", price: 80 },
  ];

  const handlePackageSelect = (pkg) => {
    setSelectedPackage(pkg);
  };

  const handlePayment = async () => {
    if (!selectedPackage) {
      alert("Please select a package to proceed.");
      return;
    }

    const chapaPaymentUrl = "http://localhost:8080/api/pay";

    try {
      const response = await axios.post(chapaPaymentUrl, {
        amount: selectedPackage.price,
        currency: "ETB",
        description: `Payment for ${selectedPackage.name} package`,
        email: "customer@example.com",
        first_name: "John",
        last_name: "Doe",
      });

      if (response.data.checkout_url) {
        window.location.href = response.data.checkout_url;
      } else {
        alert("Payment initiation failed. Please try again.");
      }
    } catch (error) {
      console.error("Payment Error:", error);
      alert("An error occurred while initiating payment.");
    }
  };

  return (
    <div className="container mx-auto p-8">
      <h1 className="text-3xl font-extrabold text-center text-gray-800 mb-8">
        Choose Your Subscription Plan
      </h1>
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-6">
        {packages.map((pkg) => (
          <div
            key={pkg.id}
            className={`flex flex-col justify-between p-6 border-2 rounded-xl shadow-lg transition-all transform hover:scale-105 ${
              selectedPackage?.id === pkg.id
                ? "border-[#1B4332] bg-emerald-50 shadow-blue-300"
                : "border-gray-200 bg-white"
            }`}
            onClick={() => handlePackageSelect(pkg)}
          >
            <div>
              <h3 className="text-2xl font-bold text-gray-700 mb-2">
                {pkg.name}
              </h3>
              <p className="text-gray-500 text-lg mb-4">Access for {pkg.name}</p>
              <p className="text-xl font-semibold text-gray-800">
                ${pkg.price.toFixed(2)}
              </p>
            </div>
            <div className="mt-4">
              {selectedPackage?.id === pkg.id ? (
                <button
                  className="w-full py-2 text-white bg-[#1B4332] rounded-md font-medium transition hover:bg-[#1B4332]"
                  disabled
                >
                  Selected
                </button>
              ) : (
                <button className="w-full py-2 text-[#1B4332] border-2 border-[#1B4332] rounded-md font-medium transition hover:bg-[#1B4332] hover:text-white">
                  Select
                </button>
              )}
            </div>
          </div>
        ))}
      </div>
      <div className="mt-8 text-center">
        <button
          className={`px-8 py-3 font-bold text-white rounded-lg transition-all ${
            selectedPackage
              ? "bg-emerald-500 hover:bg-[#1B4332] hover:shadow-lg hover:shadow-blue-300"
              : "bg-gray-400 cursor-not-allowed"
          }`}
          onClick={handlePayment}
          disabled={!selectedPackage}
        >
          Proceed to Payment
        </button>
      </div>
    </div>
  );
};

export default MerchantPaymentPage;
