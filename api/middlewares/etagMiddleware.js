const crypto = require('crypto');

/**
 * ETag middleware for efficient caching
 * Generates ETags for responses and handles conditional requests
 */
const etagMiddleware = (req, res, next) => {
  // Only apply to GET and HEAD requests
  if (req.method !== 'GET' && req.method !== 'HEAD') {
    return next();
  }

  // Chat must never be cached — empty lists would stick for 5 minutes
  const url = req.originalUrl || req.url || '';
  if (url.includes('/api/chat')) {
    res.set('Cache-Control', 'no-store, no-cache, must-revalidate');
    res.set('Pragma', 'no-cache');
    return next();
  }

  // Store original json function
  const originalJson = res.json.bind(res);

  // Override json function to add ETag
  res.json = (body) => {
    // Generate ETag from response body
    const bodyString = JSON.stringify(body);
    const etag = crypto
      .createHash('md5')
      .update(bodyString)
      .digest('hex');

    // Set ETag header
    res.set('ETag', `"${etag}"`);
    
    // Set Cache-Control headers - require revalidation so mutations update immediately
    res.set('Cache-Control', 'no-cache, must-revalidate');
    res.set('Pragma', 'no-cache');

    // Check if client has matching ETag
    const clientETag = req.headers['if-none-match'];
    if (clientETag === `"${etag}"`) {
      // Return 304 Not Modified
      return res.status(304).end();
    }

    // Send the response
    return originalJson(body);
  };

  next();
};

module.exports = etagMiddleware;
