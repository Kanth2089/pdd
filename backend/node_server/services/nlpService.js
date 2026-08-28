/**
 * StudyTime AI — NLP Service
 * HTTP client for communicating with the Python FastAPI AI engine.
 */

const http = require('http');

const AI_ENGINE_HOST = '127.0.0.1';
const AI_ENGINE_PORT = 8001;
const TIMEOUT_MS     = 30000;

function request(method, path, body = null) {
  return new Promise((resolve, reject) => {
    const bodyStr = body ? JSON.stringify(body) : '';
    const options = {
      hostname: AI_ENGINE_HOST,
      port:     AI_ENGINE_PORT,
      path,
      method,
      headers: {
        'Content-Type':   'application/json',
        'Content-Length': Buffer.byteLength(bodyStr),
      },
    };

    const req = http.request(options, (res) => {
      let data = '';
      res.on('data', chunk => data += chunk);
      res.on('end', () => {
        try {
          resolve(JSON.parse(data));
        } catch (e) {
          reject(new Error(`Invalid JSON from AI engine: ${data.substring(0, 200)}`));
        }
      });
    });

    req.setTimeout(TIMEOUT_MS, () => {
      req.destroy();
      reject(new Error(`AI engine timeout after ${TIMEOUT_MS}ms`));
    });

    req.on('error', (e) => {
      reject(new Error(`AI engine connection error: ${e.message}`));
    });

    if (bodyStr) req.write(bodyStr);
    req.end();
  });
}

module.exports = {
  /**
   * Send a chat message to the AI engine.
   */
  async chat(userId, sessionId, message) {
    try {
      return await request('POST', '/api/chat', { userId, sessionId, message });
    } catch (e) {
      console.error('[NLPService] chat error:', e.message);
      return {
        success:  false,
        type:     'text',
        intent:   'error',
        response: 'AI engine is currently unavailable. Please ensure the Python server is running on port 8001.',
      };
    }
  },

  /**
   * Generate a timetable directly via AI engine.
   */
  async generateTimetable(userId, params = {}) {
    return request('POST', '/api/timetable/generate', { userId, ...params });
  },

  /**
   * Get user progress from AI engine.
   */
  async getProgress(userId) {
    return request('POST', '/api/progress', { userId });
  },

  /**
   * Health check for the AI engine.
   */
  async getHealth() {
    return request('GET', '/api/health');
  },

  /**
   * Clear conversation context for a session.
   */
  async clearSession(sessionId) {
    return request('POST', '/api/session/clear', { sessionId });
  },
};
