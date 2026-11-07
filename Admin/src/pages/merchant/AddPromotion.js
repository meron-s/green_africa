import React, { useState } from "react";
import axios from "axios";
import { toast } from "react-toastify";
import CustomInput from "../../components/CustomInput";
import { RiPriceTag3Line } from "react-icons/ri";

const AddPromotionForm = () => {
  const [formData, setFormData] = useState({
    code: "",
    discountType: "percentage",
    amount: "",
    expirationDate: "",
    minOrderAmount: "",
    maxDiscountAmount: "",
    productIds: [],
    createdBy: "",
  });
  const [isLoading, setIsLoading] = useState(false);

  const handleChange = (e) => {
    const { name, value } = e.target;
    setFormData((prev) => ({
      ...prev,
      [name]:
        name === "amount" || name === "minOrderAmount" || name === "maxDiscountAmount"
          ? value === "" ? "" : Number(value)
          : value,
    }));
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    setIsLoading(true);
    try {
      const response = await axios.post("/api/discounts", formData);
      toast.success("Promotion discount added successfully!");
      setFormData({
        code: "",
        discountType: "percentage",
        amount: "",
        expirationDate: "",
        minOrderAmount: "",
        maxDiscountAmount: "",
        productIds: [],
        createdBy: "",
      });
    } catch (error) {
      toast.error("Error adding promotion discount");
    } finally {
      setIsLoading(false);
    }
  };

  return (
    <div className="max-w-3xl mx-auto px-4 py-6 sm:py-10">
      <div className="mb-6 pb-4 border-b border-gray-200">
        <h1 className="text-2xl sm:text-3xl font-bold text-gray-900 tracking-tight">
          Create Promotion / Discount
        </h1>
        <p className="text-sm sm:text-base text-gray-500 mt-1">
          Offer seasonal discounts, promotional coupons, or bulk order incentives
        </p>
      </div>

      <div className="bg-white rounded-2xl p-6 sm:p-8 shadow-sm border border-gray-100">
        <div className="flex items-center gap-3 pb-4 mb-6 border-b border-gray-100">
          <div className="w-11 h-11 rounded-xl bg-emerald-50 text-[#1B4332]700 flex items-center justify-center text-2xl font-bold">
            <RiPriceTag3Line />
          </div>
          <div>
            <h2 className="text-lg sm:text-xl font-bold text-gray-900">Promotion Parameters</h2>
            <p className="text-sm text-gray-500">Configure discount code, rules, and expiration date</p>
          </div>
        </div>

        <form onSubmit={handleSubmit} className="space-y-6">
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-5">
            <CustomInput
              type="text"
              label="Promo Code"
              name="code"
              placeholder="e.g. AGRISEED20"
              value={formData.code}
              onChange={handleChange}
              required
              id="code"
            />

            <div>
              <label htmlFor="discountType" className="block text-base sm:text-lg font-semibold text-gray-800 mb-2">
                Discount Type <span className="text-red-500">*</span>
              </label>
              <select
                id="discountType"
                name="discountType"
                value={formData.discountType}
                onChange={handleChange}
                className="w-full px-4.5 py-3.5 rounded-xl border border-gray-200 focus:border-emerald-600 focus:ring-2 focus:ring-emerald-600/20 text-base sm:text-lg text-gray-800 transition bg-white min-h-[52px] focus:outline-none"
              >
                <option value="percentage">Percentage (%)</option>
                <option value="fixed">Fixed Amount (ETB)</option>
              </select>
            </div>
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 gap-5">
            <CustomInput
              type="number"
              label="Discount Value"
              name="amount"
              placeholder={formData.discountType === "percentage" ? "e.g. 15" : "e.g. 250"}
              value={formData.amount}
              onChange={handleChange}
              required
              id="amount"
            />

            <CustomInput
              type="date"
              label="Expiration Date"
              name="expirationDate"
              value={formData.expirationDate}
              onChange={handleChange}
              required
              id="expirationDate"
            />
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 gap-5">
            <CustomInput
              type="number"
              label="Min Order Amount (ETB)"
              name="minOrderAmount"
              placeholder="e.g. 1000"
              value={formData.minOrderAmount}
              onChange={handleChange}
              id="minOrderAmount"
            />

            <CustomInput
              type="number"
              label="Max Discount Cap (ETB)"
              name="maxDiscountAmount"
              placeholder="e.g. 500"
              value={formData.maxDiscountAmount}
              onChange={handleChange}
              id="maxDiscountAmount"
            />
          </div>

          <CustomInput
            type="text"
            label="Product IDs (Comma-separated, optional)"
            name="productIds"
            placeholder="e.g. 64b8a..., 64b8b..."
            value={formData.productIds.join(", ")}
            onChange={(e) =>
              setFormData({
                ...formData,
                productIds: e.target.value
                  .split(",")
                  .map((id) => id.trim())
                  .filter(Boolean),
              })
            }
            id="productIds"
          />

          <div className="pt-2">
            <button
              type="submit"
              disabled={isLoading}
              className="w-full sm:w-auto inline-flex items-center justify-center px-8 py-3.5 rounded-xl text-base font-semibold text-white bg-emerald-600 hover:bg-emerald-700 shadow-sm transition disabled:opacity-50"
            >
              {isLoading ? "Adding Promotion..." : "Add Promotion"}
            </button>
          </div>
        </form>
      </div>
    </div>
  );
};

export default AddPromotionForm;
