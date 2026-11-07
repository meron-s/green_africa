const NodeCache = require('node-cache');

// Create cache instance with 5 minute TTL by default
const cache = new NodeCache({
  stdTTL: 300, // 5 minutes
  checkperiod: 60, // Check for expired keys every 60 seconds
  useClones: false, // Better performance
  deleteOnExpire: true
});

/**
 * Cache middleware that stores responses in memory
 * @param {number} duration - Cache duration in seconds (default: 300)
 */
const cacheMiddleware = (duration = 300) => {
  return (req, res, next) => {
    // Only cache GET requests
    if (req.method !== 'GET') {
      return next();
    }

    // Create cache key from URL and query params
    const key = `__express__${req.originalUrl || req.url}`;
    
    // Check if we have cached response
    const cachedResponse = cache.get(key);
    
    if (cachedResponse) {
      // Set cache hit header
      res.set('X-Cache', 'HIT');
      return res.json(cachedResponse);
    }

    // Store original json function
    const originalJson = res.json.bind(res);

    // Override json function to cache response
    res.json = (body) => {
      // Cache the response
      cache.set(key, body, duration);
      
      // Set cache miss header
      res.set('X-Cache', 'MISS');
      
      // Send the response
      return originalJson(body);
    };

    next();
  };
};

/**
 * Clear cache by pattern
 * @param {string} pattern - Pattern to match keys (e.g., '/api/product')
 */
const clearCache = (pattern) => {
  const keys = cache.keys();
  const matchingKeys = keys.filter(key => key.includes(pattern));
  matchingKeys.forEach(key => cache.del(key));
  return matchingKeys.length;
};

/**
 * Clear all cache
 */
const clearAllCache = () => {
  cache.flushAll();
};

/**
 * Get cache stats
 */
const getCacheStats = () => {
  return cache.getStats();
};

module.exports = {
  cacheMiddleware,
  clearCache,
  clearAllCache,
  getCacheStats,
  cache
};
