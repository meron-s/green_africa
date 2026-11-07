import React, { useEffect } from "react";
import CustomInput from "../../components/CustomInput";
import { useLocation, useNavigate } from "react-router-dom";
import { toast } from "react-toastify";
import * as yup from "yup";
import { useFormik } from "formik";
import { useDispatch, useSelector } from "react-redux";
import { createReport, getReports, resetState, updateReport } from "../../features/Report/reportIssueSlice";
import { MdOutlineReportProblem } from "react-icons/md";
import { AiOutlineArrowLeft, AiOutlineInfoCircle } from "react-icons/ai";

const schema = yup.object().shape({
  title: yup.string().trim().required("Title is required"),
  description: yup.string().trim().required("Description is required"),
  issueType: yup.string().required("Issue Type is required"),
  priority: yup.string().required("Priority is required"),
});

const ReportIssue = () => {
  const dispatch = useDispatch();
  const location = useLocation();
  const getIssueId = location.pathname.split("/")[3]; 
  const navigate = useNavigate();

  const issueState = useSelector((state) => state.issue) || {};
  const { isSuccess, isError, isLoading, createdIssue, updatedIssue } = issueState;

  useEffect(() => {
    if (getIssueId) {
      dispatch(getReports(getIssueId));  
    } else {
      dispatch(resetState());  
    }
  }, [getIssueId, dispatch]);

  useEffect(() => {
    if (isSuccess && createdIssue) {
      toast.success("Issue Reported Successfully!");
      dispatch(resetState());
    }
    if (isSuccess && updatedIssue) {
      toast.success("Issue Updated Successfully!");
      dispatch(resetState());
      navigate("/merchant/report_list");
    }
    if (isError) {
      toast.error("Something Went Wrong!");
    }
  }, [isSuccess, isError, createdIssue, updatedIssue, navigate, dispatch]);

  const formik = useFormik({
    enableReinitialize: true,
    initialValues: {
      title: createdIssue?.title || "",
      description: createdIssue?.description || "",
      issueType: createdIssue?.issueType || "",
      priority: createdIssue?.priority || "",
    },
    validationSchema: schema,
    onSubmit: (values) => {
      const user = JSON.parse(localStorage.getItem("user") || "null");

      if (!user || !user._id) {
        toast.error("User data missing. Please log in again.");
        return;
      }

      const reportData = {
        ...values,
        user: user._id,
        createdById: user._id,
        email: user.email,
        role: user.role
      };

      if (getIssueId) {
        const data = { id: getIssueId, issueData: reportData };
        dispatch(updateReport(data));
      } else {
        dispatch(createReport(reportData));
        formik.resetForm();
      }
    },
  });

  return (
    <div className="max-w-3xl mx-auto px-4 py-6 sm:py-10">
      <div className="flex items-center justify-between mb-6 pb-4 border-b border-gray-200">
        <div>
          <h1 className="text-2xl sm:text-3xl font-bold text-gray-900 tracking-tight">
            {getIssueId ? "Edit" : "Report"} Support Issue
          </h1>
          <p className="text-sm sm:text-base text-gray-500 mt-1">
            Submit bugs, transaction issues, or request vendor assistance
          </p>
        </div>
        <button
          type="button"
          onClick={() => navigate("/merchant/report_list")}
          className="inline-flex items-center gap-1.5 text-sm sm:text-base font-medium text-emerald-700 hover:text-emerald-800 bg-emerald-50 hover:bg-emerald-100 px-4 py-2.5 rounded-xl transition"
        >
          <AiOutlineArrowLeft /> Back to Issues
        </button>
      </div>

      <div className="bg-white rounded-2xl p-6 sm:p-8 shadow-sm border border-gray-100">
        <div className="flex items-center gap-3 pb-4 mb-6 border-b border-gray-100">
          <div className="w-11 h-11 rounded-xl bg-emerald-50 text-[#1B4332]700 flex items-center justify-center text-2xl font-bold">
            <MdOutlineReportProblem />
          </div>
          <div>
            <h2 className="text-lg sm:text-xl font-bold text-gray-900">Issue Details</h2>
            <p className="text-sm text-gray-500">Provide clear diagnostic information to expedite resolution</p>
          </div>
        </div>

        <form onSubmit={formik.handleSubmit} className="space-y-6">
          <CustomInput
            type="text"
            label="Issue Summary / Title"
            name="title"
            onChng={formik.handleChange}
            onBlr={formik.handleBlur}
            val={formik.values.title}
            error={formik.errors.title}
            touched={formik.touched.title}
            placeholder="e.g. Payout reconciliation mismatch on Order #8231"
            i_id="issueTitle"
          />

          <div className="grid grid-cols-1 sm:grid-cols-2 gap-5">
            <div>
              <label className="block text-base sm:text-lg font-semibold text-gray-800 mb-2">
                Issue Category <span className="text-red-500">*</span>
              </label>
              <select
                name="issueType"
                onChange={formik.handleChange}
                onBlur={formik.handleBlur}
                value={formik.values.issueType}
                className={`w-full px-4.5 py-3.5 rounded-xl border text-base sm:text-lg text-gray-800 transition bg-white min-h-[52px] ${
                  formik.touched.issueType && formik.errors.issueType
                    ? "border-red-400 focus:border-red-500 focus:ring-red-400/20"
                    : "border-gray-200 focus:border-emerald-600 focus:ring-emerald-600/20"
                } focus:outline-none focus:ring-2`}
              >
                <option value="">Select Issue Type</option>
                <option value="bug">Technical Bug / Error</option>
                <option value="transaction_issue">Transaction & Payment</option>
                <option value="product_approval">Product Listing Approval</option>
                <option value="shipping_tracking">Logistics & Tracking</option>
                <option value="account_access">Account & Verification</option>
                <option value="return_refund">Returns & Disputes</option>
                <option value="promotions_discounts">Promotions & Coupons</option>
                <option value="enhancement">Feature Request / Feedback</option>
                <option value="other">Other Inquiry</option>
              </select>
              {formik.touched.issueType && formik.errors.issueType && (
                <p className="text-sm text-red-600 mt-1.5 flex items-center gap-1 font-medium">
                  <AiOutlineInfoCircle /> {formik.errors.issueType}
                </p>
              )}
            </div>

            <div>
              <label className="block text-base sm:text-lg font-semibold text-gray-800 mb-2">
                Urgency Priority <span className="text-red-500">*</span>
              </label>
              <select
                name="priority"
                onChange={formik.handleChange}
                onBlur={formik.handleBlur}
                value={formik.values.priority}
                className={`w-full px-4.5 py-3.5 rounded-xl border text-base sm:text-lg text-gray-800 transition bg-white min-h-[52px] ${
                  formik.touched.priority && formik.errors.priority
                    ? "border-red-400 focus:border-red-500 focus:ring-red-400/20"
                    : "border-gray-200 focus:border-emerald-600 focus:ring-emerald-600/20"
                } focus:outline-none focus:ring-2`}
              >
                <option value="">Select Priority Level</option>
                <option value="low">Low (General Question)</option>
                <option value="medium">Medium (Standard Request)</option>
                <option value="high">High (Impacting Operations)</option>
                <option value="critical">Critical (Store Blocker / Urgent)</option>
              </select>
              {formik.touched.priority && formik.errors.priority && (
                <p className="text-sm text-red-600 mt-1.5 flex items-center gap-1 font-medium">
                  <AiOutlineInfoCircle /> {formik.errors.priority}
                </p>
              )}
            </div>
          </div>

          <div>
            <label className="block text-base sm:text-lg font-semibold text-gray-800 mb-2">
              Detailed Description <span className="text-red-500">*</span>
            </label>
            <textarea
              rows={4}
              name="description"
              onChange={formik.handleChange}
              onBlur={formik.handleBlur}
              value={formik.values.description}
              placeholder="Describe what happened, error codes or messages, and steps to reproduce..."
              className={`w-full px-4.5 py-3.5 rounded-xl border text-base sm:text-lg text-gray-800 transition bg-white placeholder-gray-400 ${
                formik.touched.description && formik.errors.description
                  ? "border-red-400 focus:border-red-500 focus:ring-red-400/20"
                  : "border-gray-200 focus:border-emerald-600 focus:ring-emerald-600/20"
              } focus:outline-none focus:ring-2`}
            />
            {formik.touched.description && formik.errors.description && (
              <p className="text-sm text-red-600 mt-1.5 flex items-center gap-1 font-medium">
                <AiOutlineInfoCircle /> {formik.errors.description}
              </p>
            )}
          </div>

          <div className="pt-2 flex flex-col sm:flex-row gap-3">
            <button
              type="submit"
              disabled={isLoading}
              className="w-full sm:w-auto inline-flex items-center justify-center px-7 py-3.5 rounded-xl text-base font-semibold text-white bg-emerald-600 hover:bg-emerald-700 shadow-sm transition disabled:opacity-50"
            >
              {isLoading ? "Submitting..." : getIssueId ? "Update Issue" : "Submit Ticket"}
            </button>
            <button
              type="button"
              onClick={() => navigate("/merchant/report_list")}
              className="w-full sm:w-auto inline-flex items-center justify-center px-7 py-3.5 rounded-xl text-base font-semibold text-gray-700 bg-gray-100 hover:bg-gray-200 transition"
            >
              Cancel
            </button>
          </div>
        </form>
      </div>
    </div>
  );
};

export default ReportIssue;
