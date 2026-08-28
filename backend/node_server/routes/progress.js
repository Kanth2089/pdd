const express = require('express');
const nlpService = require('../services/nlpService');
const router = express.Router();

router.get('/:userId', async (req, res) => {
  const userId = parseInt(req.params.userId);
  const result = await nlpService.getProgress(userId).catch(e => ({
    success: false, error: e.message
  }));
  res.json(result);
});

module.exports = router;
