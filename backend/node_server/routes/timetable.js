const express = require('express');
const nlpService = require('../services/nlpService');
const router = express.Router();

router.post('/generate', async (req, res) => {
  const { userId, subject, timeContext, dailyHours, mode } = req.body;
  const result = await nlpService.generateTimetable(userId, { subject, timeContext, dailyHours, mode })
    .catch(e => ({ success: false, error: e.message }));
  res.json(result);
});

router.get('/:userId', async (req, res) => {
  // Pass to AI engine via chat with view_timetable intent
  const userId = parseInt(req.params.userId);
  const result = await nlpService.chat(userId, `session_${userId}`, 'show my timetable')
    .catch(e => ({ success: false, error: e.message }));
  res.json(result);
});

module.exports = router;
