import React, { useState, useEffect } from "react";
import { useSelector } from "react-redux";
import { getPackages } from "../../features/package/packageSlicer";
import { PageSkeleton } from "../../components/Skeletons";
import useCachedFetch from "../../hooks/useCachedFetch";
import CustomInput from "../../components/CustomInput";
import { LuPackageCheck } from "react-icons/lu";
import { BsCheckCircleFill } from "react-icons/bs";

const PaymentForm = () => {
  const [name, setName] = useState("");
  const [email, setEmail] = useState("");
  const [selectedPackage, setSelectedPackage] = useState(null);
  const [user, setUser] = useState(null);

  const { packages = [], error } = useSelector((state) => state.package);
  const { isInitialLoading } = useCachedFetch(
    "packages",
    getPackages,
    undefined,
    { hasData: packages.length > 0 }
  );

  useEffect(() => {
    const storedUser = JSON.parse(localStorage.getItem("user") || "null");
    if (storedUser) {
      setUser(storedUser);
      setName(`${storedUser.firstname || ""} ${storedUser.lastname || ""}`.trim() || storedUser.firstname || "");
      setEmail(storedUser.email || "");
    }
  }, []);

  const handleSubmit = (e) => {
    e.preventDefault();

    if (name.trim() && email.trim() && selectedPackage) {
      alert(`Proceeding with payment for ${selectedPackage.name} (${selectedPackage.amount} ETB)`);
    } else {
      alert("Please select a package tier and complete your contact details.");
    }
  };

  if (isInitialLoading) return <PageSkeleton />;

  return (
    <div className="max-w-4xl mx-auto px-4 py-6 sm:py-10">
      <div className="mb-6 pb-4 border-b border-gray-200 text-center sm:text-left">
        <h1 className="text-2xl sm:text-3xl font-bold text-gray-900 tracking-tight">
          Select Merchant Membership Package
        </h1>
        <p className="text-sm sm:text-base text-gray-500 mt-1">
          Choose a subscription tier to unlock unlimited agricultural product listings and store features
        </p>
      </div>

      <div className="bg-white rounded-2xl p-6 sm:p-8 shadow-sm border border-gray-100">
        {error && (
          <div className="mb-6 p-3.5 rounded-xl bg-red-50 border border-red-200 text-sm text-red-600 font-medium">
            {error}
          </div>
        )}

        <form onSubmit={handleSubmit} className="space-y-8">
          {/* User Details */}
          <div>
            <h2 className="text-lg sm:text-xl font-bold text-gray-900 mb-4 pb-2 border-b border-gray-100">
              1. Contact Information
            </h2>
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-5">
              <CustomInput
                type="text"
                label="Full Name"
                value={name}
                onChange={(e) => setName(e.target.value)}
                placeholder="e.g. Abebe Bikila"
                required
                id="fullName"
              />

              <CustomInput
                type="email"
                label="Email Address"
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                placeholder="e.g. vendor@domain.com"
                required
                id="emailAddress"
              />
            </div>
          </div>

          {/* Package Selection */}
          <div>
            <h2 className="text-lg sm:text-xl font-bold text-gray-900 mb-4 pb-2 border-b border-gray-100 flex items-center justify-between">
              <span>2. Choose Subscription Tier</span>
              {selectedPackage && (
                <span className="text-sm font-semibold text-emerald-700 bg-emerald-50 px-3.5 py-1.5 rounded-full flex items-center gap-1.5">
                  <BsCheckCircleFill className="text-emerald-600 text-base" /> {selectedPackage.name} Selected
                </span>
              )}
            </h2>

            <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-5">
              {packages.length ? (
                packages.map((pkg) => {
                  const isSelected = selectedPackage?._id === pkg._id;
                  return (
                    <div
                      key={pkg._id}
                      onClick={() => setSelectedPackage(pkg)}
                      className={`relative p-6 rounded-2xl border-2 transition-all cursor-pointer flex flex-col justify-between ${
                        isSelected
                          ? "border-emerald-600 bg-emerald-50/40 shadow-md ring-2 ring-emerald-600/20"
                          : "border-gray-200 bg-white hover:border-emerald-300 hover:shadow-sm"
                      }`}
                    >
                      {isSelected && (
                        <div className="absolute top-4 right-4 text-emerald-600 text-xl">
                          <BsCheckCircleFill />
                        </div>
                      )}
                      <div>
                        <div className="w-12 h-12 rounded-xl bg-emerald-100/70 text-emerald-800 flex items-center justify-center text-2xl mb-3">
                          <LuPackageCheck />
                        </div>
                        <h3 className="text-xl font-bold text-gray-900">{pkg.name}</h3>
                        <p className="text-sm text-gray-500 mt-1">
                          Duration: <span className="font-semibold text-gray-700">{pkg.duration} {pkg.duration > 1 ? "months" : "month"}</span>
                        </p>
                      </div>

                      <div className="mt-6 pt-4 border-t border-gray-100">
                        <span className="text-2xl sm:text-3xl font-extrabold text-gray-900">{pkg.amount}</span>
                        <span className="text-sm font-semibold text-gray-500 ml-1.5">ETB</span>
                      </div>
                    </div>
                  );
                })
              ) : (
                <p className="text-center text-gray-500 col-span-full py-6 text-base">
                  No subscription packages currently available.
                </p>
              )}
            </div>
          </div>

          <div className="pt-2">
            <button
              type="submit"
              disabled={!selectedPackage}
              className="w-full sm:w-auto inline-flex items-center justify-center px-9 py-4 rounded-xl text-base font-semibold text-white bg-emerald-600 hover:bg-emerald-700 shadow-sm transition disabled:opacity-40 disabled:cursor-not-allowed"
            >
              Proceed to Payment ({selectedPackage ? `${selectedPackage.amount} ETB` : "Select a Plan"})
            </button>
          </div>
        </form>
      </div>
    </div>
  );
};

export default PaymentForm;
