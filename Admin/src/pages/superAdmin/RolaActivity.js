import React, { useState } from "react";
import { useSelector } from "react-redux";
import { getActivities } from "../../features/Activity/ActivitySlice";
import { Link } from "react-router-dom";
import Loading from "../../utils/Loading.js";
import useCachedFetch from "../../hooks/useCachedFetch";

const RoleBasedActivity = ({ role }) => {
  const activityLogs = useSelector(
    (state) => state.activity.activitiesByRole?.[role]
  ) || [];
  const error = useSelector((state) => state.activity.error);
  const [page, setPage] = useState(1);
  const [limit] = useState(10);

  const { isInitialLoading } = useCachedFetch(
    `activities:role:${role}`,
    getActivities,
    { role },
    { enabled: Boolean(role), hasData: activityLogs.length > 0 }
  );

  if (isInitialLoading)
    return (
      <div className="flex items-center justify-center h-40">
        <Loading />
      </div>
    );

  if (error)
    return (
      <div className="text-center text-xl text-red-500 font-semibold">
        {error.message}
      </div>
    );

  if (!activityLogs.length)
    return (
      <div className="flex flex-col items-center justify-center h-40 text-gray-500">
        <svg
          className="w-12 h-12 mb-2"
          xmlns="http://www.w3.org/2000/svg"
          fill="none"
          viewBox="0 0 24 24"
          stroke="currentColor"
        >
          <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M9 12h6m-6 4h3m4-8h.01M4 6h16M4 18h16" />
        </svg>
        <p>No activity found for this role.</p>
      </div>
    );

  // Function to determine action color
  const getActionColor = (action) => {
    if (action.toLowerCase().includes("delete")) return "text-red-600 font-semibold";
    if (action.toLowerCase().includes("update")) return "text-yellow-600 font-semibold";
    if (action.toLowerCase().includes("add") || action.toLowerCase().includes("create")) return "text-green-600 font-semibold";
    return "text-gray-800";
  };

  return (
    <div className="max-w-6xl mx-auto p-6">
      <h2 className="text-3xl font-bold text-center text-gray-800 mb-6">
        {role.charAt(0).toUpperCase() + role.slice(1)} Activity Logs
      </h2>

      <div className="overflow-x-auto">
        <table className="w-full">
          <thead>
            <tr>
              <th>Action</th>
              <th>Timestamp</th>
              <th>Details</th>
            </tr>
          </thead>
          <tbody>
            {activityLogs.map((log) => (
              <tr key={log._id}>
                <td className="font-semibold">
                  <span className={`status-pill ${getActionColor(log.action).includes("red") ? "status-rejected" : getActionColor(log.action).includes("green") ? "status-delivered" : "status-intransit"}`}>
                    {log.action}
                  </span>
                </td>
                <td className="text-gray-600">
                  {new Date(log.timestamp).toLocaleString()}
                </td>
                <td>
                  <Link
                    to={`/superAdmin/activitylog/${log._id}`}
                    className="text-[#1B4332] hover:text-blue-800 font-medium text-sm inline-flex items-center gap-1 hover:underline"
                  >
                    View Details →
                  </Link>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>

      {/* Pagination Controls */}
      <div className="flex justify-between items-center mt-6">
        <button
          onClick={() => setPage((prev) => Math.max(prev - 1, 1))}
          disabled={page === 1}
          className="px-4 py-2 bg-gray-300 text-gray-700 rounded-lg disabled:opacity-50 hover:bg-gray-400 transition-all"
        >
          Previous
        </button>
        <div className="text-gray-800 font-medium">Page {page}</div>
        <button
          onClick={() => setPage((prev) => prev + 1)}
          disabled={activityLogs.length < limit}
          className="px-4 py-2 bg-gray-300 text-gray-700 rounded-lg disabled:opacity-50 hover:bg-gray-400 transition-all"
        >
          Next
        </button>
      </div>
    </div>
  );
};

export default RoleBasedActivity;
