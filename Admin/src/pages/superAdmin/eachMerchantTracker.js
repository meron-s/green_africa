import React from "react";
import { useSelector } from "react-redux";
import { getEachActivities } from "../../features/Activity/ActivitySlice";
import { useParams } from "react-router-dom";
import { PageSkeleton } from "../../components/Skeletons";
import useCachedFetch from "../../hooks/useCachedFetch";

const ActivityDetail = () => {
  const { id } = useParams(); // Get the ID from URL params

  const activityLogs = useSelector(
    (state) => state.activity.activityDetailsById?.[id]
  );
  const { isInitialLoading } = useCachedFetch(
    `activities:detail:${id}`,
    getEachActivities,
    id,
    { enabled: Boolean(id), hasData: Boolean(activityLogs?.length) }
  );

  // Render nested object (details) recursively
  const renderNestedObject = (data) => {
    if (!data || typeof data !== "object") return <span>{String(data)}</span>;

    return (
      <div className="ml-6 border-l-2 border-gray-200 pl-4">
        {Object.entries(data).map(([key, value]) => (
          <div key={key} className="mb-2">
            {/* Check if it's an image URL */}
            {key === "secure_url" && typeof value === "string" ? (
              <div className="flex flex-col items-start">
                <strong className="block mb-1">{key}:</strong>
                <img
                  src={value}
                  alt="Product"
                  className="w-40 h-40 object-cover rounded-lg shadow-md"
                />
              </div>
            ) : typeof value === "object" && value !== null ? (
              // Recursive call for nested objects
              <div>
                <strong>{key}:</strong>
                {renderNestedObject(value)} 
              </div>
            ) : (
              <div>
                <strong>{key}:</strong> {value !== undefined ? String(value) : "N/A"}
              </div>
            )}
          </div>
        ))}
      </div>
    );
  };

  return (
    <div className="container mx-auto p-6">
      <h2 className="text-3xl font-bold text-center mb-6">Activity Log</h2>
      {isInitialLoading ? (
        <PageSkeleton />
      ) : !activityLogs || activityLogs.length === 0 ? (
        <div className="text-center py-12 text-lg text-gray-600">No activity found.</div>
      ) : (
        <div className="bg-gray-50 shadow rounded-lg p-6">
        <ul className="space-y-6">
          {activityLogs.map((log) => (
            <li key={log._id} className="bg-white shadow rounded-lg p-4">
              <div className="flex justify-between items-center">
                <div>
                  <h3 className="text-xl font-semibold text-gray-800">
                    {log.action}
                  </h3>
                  <p className="text-gray-500 text-sm">
                    {new Date(log.timestamp).toLocaleString()}
                  </p>
                </div>
              </div>
              <div className="mt-4 border-t border-gray-200 pt-4">
                <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                  <div>
                    <p className="text-gray-700">
                      <strong>Resource:</strong> {log.resource}
                    </p>
                    <p className="text-gray-700">
                      <strong>Role:</strong> {log.role}
                    </p>
                    <p className="text-gray-700">
                      <strong>User:</strong> {log.user}
                    </p>
                    <p className="text-gray-700">
                      <strong>Timestamp:</strong>{" "}
                      {new Date(log.timestamp).toLocaleString()}
                    </p>
                  </div>
                  <div>
                    <h4 className="text-gray-800 font-semibold mb-2">
                      Additional Details:
                    </h4>
                    {renderNestedObject(log.details)} {/* Render all details */}
                  </div>
                </div>
              </div>
            </li>
          ))}
        </ul>
      </div>
      )}
    </div>
  );
};

export default ActivityDetail;
