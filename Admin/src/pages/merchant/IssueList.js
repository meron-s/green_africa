import React, { useState } from "react";
import { useSelector } from "react-redux";
import { getReports } from "../../features/Report/reportIssueSlice";
import { format } from "date-fns";
import { TableSkeleton } from "../../components/Skeletons";
import useCachedFetch from "../../hooks/useCachedFetch";

import StatusPill from "../../components/StatusPill";

const IssueList = () => {
  const user = JSON.parse(localStorage.getItem("user"));
  const { reports, isError } = useSelector((state) => state.reportIssue) || {};
  
  const [filterStatus, setFilterStatus] = useState("");

  const { isInitialLoading } = useCachedFetch(
    `reports:${user?._id || "unknown"}`,
    getReports,
    user?._id,
    { enabled: Boolean(user?._id), hasData: Boolean(reports?.length) }
  );

  const filteredReports = (reports || []).filter(report => !filterStatus || report.status === filterStatus);

  return (
    <div className="container mx-auto p-4">
      <h3 className="mb-4 text-2xl font-bold">Your Reported Issues</h3>
      {isInitialLoading ? (
        <TableSkeleton columns={6} />
      ) : isError ? (
        <p className="text-center py-8 text-red-500">Error loading issues.</p>
      ) : (
        <>

      {/* Filter Dropdown */}
      <div className="mb-4 flex items-center gap-2">
        <label className="font-medium text-gray-700">Filter by Status:</label>
        <select
          className="table-select"
          value={filterStatus}
          onChange={(e) => setFilterStatus(e.target.value)}
        >
          <option value="">All</option>
          <option value="open">Open</option>
          <option value="in_progress">In Progress</option>
          <option value="closed">Closed</option>
        </select>
      </div>

      {/* Issues Table */}
      <div className="overflow-x-auto">
        <table className="w-full">
          <thead>
            <tr>
              <th>Title</th>
              <th>Issue Type</th>
              <th>Priority</th>
              <th>Status</th>
              <th>Admin Response</th>
              <th>Created At</th>
            </tr>
          </thead>
          <tbody>
            {filteredReports.length > 0 ? (
              filteredReports.map((report) => (
                <tr key={report._id}>
                  <td className="font-semibold text-gray-900">{report.title}</td>
                  <td>{report.issueType}</td>
                  <td className="capitalize">{report.priority}</td>
                  <td>
                    <StatusPill status={report.status} />
                  </td>
                  <td className="text-gray-600">
                    {report.adminResponse ? report.adminResponse : "No response yet"}
                  </td>
                  <td className="text-gray-500">
                    {format(new Date(report.createdAt), "yyyy-MM-dd HH:mm")}
                  </td>
                </tr>
              ))
            ) : (
              <tr>
                <td colSpan="6" className="text-center text-gray-500 py-6">
                  No issues reported yet.
                </td>
              </tr>
            )}
          </tbody>
        </table>
      </div>
        </>
      )}
    </div>
  );
};

export default IssueList;
