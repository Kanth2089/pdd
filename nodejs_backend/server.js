const express = require('express');
const cors = require('cors');
const axios = require('axios');

const app = express();
app.use(cors());
app.use(express.json());

// Forward requests to Python NLP engine
app.post('/api/chat', async (req, res) => {
    try {
        const { userId, sessionId, message } = req.body;
        
        // Fetch user profile from Firestore here (Level 4 User Awareness)
        // const userProfile = await firebaseService.getUserProfile(userId);
        
        // Forward to Python NLP engine
        const nlpResponse = await axios.post('http://127.0.0.1:8002/api/nlp', {
            userId,
            sessionId,
            message,
            // profile: userProfile
        });
        
        res.json(nlpResponse.data);
    } catch (error) {
        console.error('Error:', error.message);
        res.status(500).json({ error: 'Internal Server Error' });
    }
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
    console.log(`Node.js backend running on port ${PORT}`);
});
