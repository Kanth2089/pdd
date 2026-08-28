const express = require('express');
const router = express.Router();

// Placeholder: profile is managed directly via MySQL in XAMPP
router.get('/:userId', async (req, res) => {
  res.json({
    success: true,
    message: 'Profile is served directly via PHP/MySQL. Use /api/profile endpoint in PHP.',
    userId: req.params.userId,
  });
});

module.exports = router;
