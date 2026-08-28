const nlpService = require('../services/nlpService');

module.exports = {
  async chat(req, res) {
    const { userId, sessionId, message } = req.body;
    if (!message || !message.trim()) {
      return res.status(400).json({ success: false, error: 'Message is required' });
    }
    const result = await nlpService.chat(userId, sessionId || `session_${userId}`, message);
    res.json(result);
  },
};
