/**
 * Auth Middleware
 * Validates that userId is present and numeric in the request.
 * Can be extended to validate JWT tokens in the future.
 */
module.exports = function authMiddleware(req, res, next) {
  const userId = req.body?.userId || req.params?.userId || req.query?.userId;
  
  if (!userId || isNaN(parseInt(userId))) {
    return res.status(400).json({
      success: false,
      error:   'Missing or invalid userId'
    });
  }
  
  // Attach parsed userId to request
  req.userId = parseInt(userId);
  next();
};
