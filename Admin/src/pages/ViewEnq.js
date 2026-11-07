import React, { useEffect } from "react";
import { useDispatch, useSelector } from "react-redux";
import { useLocation, useNavigate, useParams } from "react-router-dom";
import {
  getAEnquiry,
  resetState,
  updateAEnquiry,
} from "../features/enquiry/enquirySlice";
import { BiArrowBack } from "react-icons/bi";
import { FiUser, FiPhone, FiMail, FiMessageSquare, FiInfo } from "react-icons/fi";

const ViewEnq = () => {
  const { id } = useParams();
  const location = useLocation();
  const dispatch = useDispatch();
  const navigate = useNavigate();
  const getEnqId = id || location.pathname.split("/").pop();
  const enqState = useSelector((state) => state.enquiry);
  const { enqName, enqMobile, enqEmail, enqComment, enqStatus } = enqState;

  useEffect(() => {
    if (getEnqId) {
      dispatch(getAEnquiry(getEnqId));
    }
  }, [getEnqId, dispatch]);

  const goBack = () => {
    navigate(-1);
  };

  const setEnquiryStatus = (e, i) => {
    const data = { id: i, enqData: e };
    dispatch(updateAEnquiry(data));
    dispatch(resetState());
    setTimeout(() => {
      dispatch(getAEnquiry(getEnqId));
    }, 100);
  };

  return (
    <div className="max-w-4xl mx-auto p-2 sm:p-6">
      <div className="flex flex-col sm:flex-row sm:items-center justify-between pb-4 mb-6 border-b border-gray-100 gap-4">
        <div>
          <h3 className="text-xl sm:text-2xl font-bold text-gray-900 tracking-tight">View Enquiry</h3>
          <p className="text-xs sm:text-sm text-gray-500 mt-0.5">Enquiry Reference #{getEnqId?.slice(0, 8)}</p>
        </div>
        <button
          className="inline-flex items-center gap-2 px-4 py-2 text-sm font-medium text-gray-700 bg-white border border-gray-200 rounded-xl hover:bg-gray-50 transition shadow-xs cursor-pointer"
          onClick={goBack}
        >
          <BiArrowBack className="text-lg" /> Back to Enquiries
        </button>
      </div>

      <div className="bg-white rounded-2xl border border-gray-100 p-6 sm:p-8 shadow-xs space-y-6">
        <div className="grid grid-cols-1 sm:grid-cols-2 gap-6">
          <div className="p-4 rounded-xl bg-gray-50/70 border border-gray-100 flex items-start gap-3.5">
            <div className="p-2.5 bg-emerald-50 text-emerald-600 rounded-lg">
              <FiUser className="text-lg" />
            </div>
            <div>
              <span className="text-xs font-semibold text-gray-400 uppercase tracking-wider block">Customer Name</span>
              <span className="text-base sm:text-lg font-bold text-gray-900 mt-0.5 block">{enqName || "N/A"}</span>
            </div>
          </div>

          <div className="p-4 rounded-xl bg-gray-50/70 border border-gray-100 flex items-start gap-3.5">
            <div className="p-2.5 bg-emerald-50 text-emerald-600 rounded-lg">
              <FiPhone className="text-lg" />
            </div>
            <div>
              <span className="text-xs font-semibold text-gray-400 uppercase tracking-wider block">Phone Number</span>
              {enqMobile ? (
                <a href={`tel:${enqMobile}`} className="text-base sm:text-lg font-bold text-emerald-700 hover:underline mt-0.5 block">
                  {enqMobile}
                </a>
              ) : (
                <span className="text-base sm:text-lg font-bold text-gray-900 mt-0.5 block">N/A</span>
              )}
            </div>
          </div>

          <div className="p-4 rounded-xl bg-gray-50/70 border border-gray-100 flex items-start gap-3.5">
            <div className="p-2.5 bg-emerald-50 text-emerald-600 rounded-lg">
              <FiMail className="text-lg" />
            </div>
            <div>
              <span className="text-xs font-semibold text-gray-400 uppercase tracking-wider block">Email Address</span>
              {enqEmail ? (
                <a href={`mailto:${enqEmail}`} className="text-base sm:text-lg font-bold text-emerald-700 hover:underline mt-0.5 block">
                  {enqEmail}
                </a>
              ) : (
                <span className="text-base sm:text-lg font-bold text-gray-900 mt-0.5 block">N/A</span>
              )}
            </div>
          </div>

          <div className="p-4 rounded-xl bg-gray-50/70 border border-gray-100 flex items-start gap-3.5">
            <div className="p-2.5 bg-emerald-50 text-emerald-600 rounded-lg">
              <FiInfo className="text-lg" />
            </div>
            <div className="w-full">
              <span className="text-xs font-semibold text-gray-400 uppercase tracking-wider block">Current Status</span>
              <select
                value={enqStatus || "Submitted"}
                className="mt-1.5 w-full border border-gray-200 rounded-xl px-3.5 py-2 text-sm sm:text-base font-semibold bg-white text-gray-800 focus:outline-none focus:ring-2 focus:ring-emerald-500"
                onChange={(e) => setEnquiryStatus(e.target.value, getEnqId)}
              >
                <option value="Submitted">Submitted</option>
                <option value="Contacted">Contacted</option>
                <option value="In Progress">In Progress</option>
                <option value="Resolved">Resolved</option>
              </select>
            </div>
          </div>
        </div>

        <div className="p-5 rounded-xl bg-gray-50/70 border border-gray-100">
          <div className="flex items-center gap-2 mb-2 text-gray-700 font-semibold text-sm sm:text-base">
            <FiMessageSquare className="text-emerald-600" />
            <span>Enquiry Message / Comment</span>
          </div>
          <p className="text-sm sm:text-base text-gray-800 leading-relaxed whitespace-pre-wrap">
            {enqComment || "No comment provided."}
          </p>
        </div>
      </div>
    </div>
  );
};

export default ViewEnq;
