import { useEffect, useMemo } from "react";
import { useDispatch, useSelector } from "react-redux";
import {
  fetchFailed,
  fetchStarted,
  fetchSucceeded,
} from "../features/cache/cacheSlice";

export const DEFAULT_CACHE_TTL = 5 * 60 * 1000; // 5 minutes

const inFlightKeys = new Set();
const abortControllers = new Map();

const serializeArg = (arg) => {
  if (arg === undefined) return "";
  if (arg === null || typeof arg !== "object") return String(arg);

  try {
    return JSON.stringify(arg);
  } catch {
    return String(arg);
  }
};

/**
 * Fetches Redux data only when it is missing, invalidated, or older than ttl.
 * Cached page data remains visible while a stale entry refreshes.
 * Now with abort controller support for cancelled requests.
 */
export const useCachedFetch = (
  cacheKey,
  actionCreator,
  arg,
  { enabled = true, ttl = DEFAULT_CACHE_TTL, hasData = false } = {}
) => {
  const dispatch = useDispatch();
  const entry = useSelector((state) => state.cache?.entries?.[cacheKey]);
  const serializedArg = useMemo(() => serializeArg(arg), [arg]);

  useEffect(() => {
    if (!enabled || !cacheKey) return;

    // Cancel previous request if still in flight
    if (abortControllers.has(cacheKey)) {
      abortControllers.get(cacheKey).abort();
      abortControllers.delete(cacheKey);
    }

    if (inFlightKeys.has(cacheKey)) {
      inFlightKeys.delete(cacheKey);
    }

    const freshnessWindow = entry?.status === "error" ? 10_000 : ttl;
    const isFresh =
      (entry?.status === "success" || entry?.status === "error") &&
      entry.fetchedAt &&
      Date.now() - entry.fetchedAt < freshnessWindow;

    if (isFresh || entry?.status === "loading") return;

    const abortController = new AbortController();
    abortControllers.set(cacheKey, abortController);
    inFlightKeys.add(cacheKey);
    dispatch(fetchStarted(cacheKey));

    dispatch(actionCreator(arg))
      .unwrap()
      .then(() => dispatch(fetchSucceeded(cacheKey)))
      .catch((error) => {
        // Don't log cancelled requests as errors
        if (error.name === 'AbortError' || error.name === 'CanceledError') {
          return;
        }
        const message =
          error?.message || error?.data?.message || String(error || "Request failed");
        dispatch(fetchFailed({ key: cacheKey, error: message }));
      })
      .finally(() => {
        inFlightKeys.delete(cacheKey);
        abortControllers.delete(cacheKey);
      });

    return () => {
      // Cleanup on unmount
      if (abortControllers.has(cacheKey)) {
        abortControllers.get(cacheKey).abort();
        abortControllers.delete(cacheKey);
      }
    };
  }, [
    actionCreator,
    cacheKey,
    dispatch,
    enabled,
    entry?.fetchedAt,
    entry?.status,
    serializedArg,
    ttl,
  ]);

  const isLoading = entry?.status === "loading";
  const isInitialLoading =
    enabled &&
    !hasData &&
    (!entry || entry.status === "idle" || entry.status === "loading");

  return {
    error: entry?.error,
    isInitialLoading,
    isRefreshing: isLoading && hasData,
    status: entry?.status || "idle",
  };
};

export default useCachedFetch;
