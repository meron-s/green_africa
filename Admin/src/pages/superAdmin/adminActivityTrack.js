import React, { useState } from 'react';
import { useSelector } from 'react-redux';
import { getUserActivities } from '../../features/Activity/ActivitySlice';
import { useParams } from 'react-router-dom';
import { PageSkeleton } from '../../components/Skeletons';
import useCachedFetch from '../../hooks/useCachedFetch';

const Activity = () => {
  const activityLogs = useSelector(
    (state) => state.activity.activitiesByUser?.[id]
  ) || [];
  const error = useSelector((state) => state.activity.error);
  const [page, setPage] = useState(1);
  const [limit, setLimit] = useState(10);
  const { id } = useParams();

  const [openLogs, setOpenLogs] = useState({});

  const { isInitialLoading } = useCachedFetch(
    `activities:user:${id}`,
    getUserActivities,
    id,
    { enabled: Boolean(id), hasData: activityLogs.length > 0 }
  );

  const toggleLog = (logId) => {
    setOpenLogs((prev) => ({
      ...prev,
      [logId]: !prev[logId],
    }));
  };

  return (
    <div className="container mx-auto p-4">
      <h2 className="text-3xl font-semibold text-center mb-6">Admin Activity</h2>
      {isInitialLoading ? (
        <PageSkeleton />
      ) : error ? (
        <div className="text-center py-12 text-xl text-red-600">{error?.message || 'An error occurred'}</div>
      ) : !activityLogs.length ? (
        <div className="text-center py-12 text-lg text-gray-600">No activity found for this admin.</div>
      ) : (
        <>
          <div className="bg-white shadow-md rounded-lg p-4">
            <ul className="space-y-4">
              {activityLogs.map((log) => (
                <li key={log._id} className="border-b border-gray-300 pb-4">
                  <div className="flex justify-between items-center mb-2">
                    <div>
                      <strong className="text-xl text-gray-800">{log.action}</strong>
                      <span className="text-gray-500 ml-4">{log.timestamp}</span>
                    </div>
                    <button
                      onClick={() => toggleLog(log._id)}
                      className="text-[#2D6A4F] text-sm"
                    >
                      {openLogs[log._id] ? 'Hide Details' : 'Show Details'}
                    </button>
                  </div>
                  {openLogs[log._id] && (
                    <div className="mt-2">
                      <p className="text-gray-700">
                        <strong>Target:</strong> {log.target}
                      </p>
                      <p className="text-gray-700">
                        <strong>Details:</strong> {log.details}
                      </p>
                      {log.changes && log.changes.length > 0 && (
                        <div className="mt-2">
                          <strong className="text-gray-800">Changes:</strong>
                          {log.changes.map((change, index) => (
                            <div key={index} className="text-gray-600 ml-4">
                              <p>
                                <strong>Field:</strong> {change.field}
                              </p>
                              <p>
                                <strong>Old Value:</strong> {change.oldValue}
                              </p>
                              <p>
                                <strong>New Value:</strong> {change.newValue}
                              </p>
                            </div>
                          ))}
                        </div>
                      )}
                    </div>
                  )}
                </li>
              ))}
            </ul>
          </div>
          <div className="flex justify-between items-center mt-6">
            <button
              onClick={() => setPage(page - 1)}
              disabled={page === 1}
              className="px-4 py-2 bg-gray-300 text-gray-800 rounded-lg disabled:opacity-50"
            >
              Previous
            </button>
            <div className="text-gray-700">Page {page}</div>
            <button
              onClick={() => setPage(page + 1)}
              disabled={activityLogs.length < limit}
              className="px-4 py-2 bg-gray-300 text-gray-800 rounded-lg disabled:opacity-50"
            >
              Next
            </button>
          </div>
        </>
      )}
    </div>
  );
};

export default Activity;
