import axios from "axios";

// Create axios instance with optimized settings
const axiosInstance = axios.create({
  timeout: 15000, // 15 second timeout
  headers: {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  },
});

// Request interceptor for adding auth token
axiosInstance.interceptors.request.use(
  (config) => {
    const user = localStorage.getItem("user");
    if (user) {
      try {
        const { token } = JSON.parse(user);
        if (token) {
          config.headers.Authorization = `Bearer ${token}`;
        }
      } catch (error) {
        console.error("Error parsing user token:", error);
      }
    }
    
    // Add cache headers for GET requests
    if (config.method === 'get') {
      config.headers['Cache-Control'] = 'public, max-age=300';
    }
    
    return config;
  },
  (error) => Promise.reject(error)
);

// Response interceptor for handling common errors and caching
axiosInstance.interceptors.response.use(
  (response) => {
    // Log cache hit/miss for debugging
    if (response.headers['x-cache']) {
      console.debug(`Cache ${response.headers['x-cache']}: ${response.config.url}`);
    }
    return response;
  },
  (error) => {
    if (error.response) {
      // Handle 401 Unauthorized
      if (error.response.status === 401) {
        localStorage.removeItem("user");
        window.location.href = "/login";
      }
      
      // Handle 403 Forbidden
      if (error.response.status === 403) {
        console.error("Access denied");
      }
    }
    
    return Promise.reject(error);
  }
);

// Debounce helper for API calls
const debounceMap = new Map();

export const debouncedRequest = (key, fn, delay = 300) => {
  if (debounceMap.has(key)) {
    clearTimeout(debounceMap.get(key));
  }
  
  return new Promise((resolve, reject) => {
    const timeoutId = setTimeout(() => {
      fn()
        .then(resolve)
        .catch(reject)
        .finally(() => debounceMap.delete(key));
    }, delay);
    
    debounceMap.set(key, timeoutId);
  });
};

// Batch request helper
let batchQueue = [];
let batchTimeout = null;

export const batchRequest = (request) => {
  return new Promise((resolve, reject) => {
    batchQueue.push({ request, resolve, reject });
    
    if (!batchTimeout) {
      batchTimeout = setTimeout(() => {
        const requests = batchQueue.map(item => item.request);
        const promises = requests.map(req => axiosInstance(req));
        
        Promise.allSettled(promises).then(results => {
          results.forEach((result, index) => {
            if (result.status === 'fulfilled') {
              batchQueue[index].resolve(result.value);
            } else {
              batchQueue[index].reject(result.reason);
            }
          });
          
          batchQueue = [];
          batchTimeout = null;
        });
      }, 50); // Batch requests within 50ms window
    }
  });
};

export default axiosInstance;
