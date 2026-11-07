/**
 * Pagination middleware to standardize pagination across all endpoints
 */
const paginationMiddleware = (req, res, next) => {
  // Parse pagination parameters
  const page = parseInt(req.query.page) || 1;
  const limit = Math.min(parseInt(req.query.limit) || 50, 100); // Max 100 items per page
  const skip = (page - 1) * limit;

  // Attach pagination info to request
  req.pagination = {
    page,
    limit,
    skip,
    offset: skip
  };

  // Helper function to send paginated response
  res.paginate = (data, total) => {
    const totalPages = Math.ceil(total / limit);
    const hasNextPage = page < totalPages;
    const hasPrevPage = page > 1;

    return res.json({
      data,
      pagination: {
        currentPage: page,
        totalPages,
        totalItems: total,
        itemsPerPage: limit,
        hasNextPage,
        hasPrevPage,
        nextPage: hasNextPage ? page + 1 : null,
        prevPage: hasPrevPage ? page - 1 : null
      }
    });
  };

  next();
};

module.exports = paginationMiddleware;
