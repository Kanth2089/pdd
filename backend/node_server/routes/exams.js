const express = require('express');
const router = express.Router();

router.get('/', (req, res) => {
  res.json({
    success: true,
    exams: [
      { id: 'police_si', name: 'Police SI', subjects: ['GK', 'Reasoning', 'Aptitude', 'English'] },
      { id: 'banking',   name: 'Banking (IBPS/SBI)', subjects: ['Quantitative Aptitude', 'Reasoning', 'English', 'GK', 'Computer'] },
      { id: 'railway',   name: 'Railway (RRB)', subjects: ['Mathematics', 'Reasoning', 'General Science', 'GK'] },
      { id: 'upsc',      name: 'UPSC', subjects: ['History', 'Geography', 'Polity', 'Economics', 'Science'] },
      { id: 'ssc',       name: 'SSC CGL/CHSL', subjects: ['Mathematics', 'English', 'Reasoning', 'GK'] },
      { id: 'appsc',     name: 'APPSC', subjects: ['GK', 'Telugu', 'Reasoning', 'Aptitude'] },
      { id: 'tspsc',     name: 'TSPSC', subjects: ['GK', 'Telugu', 'Reasoning', 'Aptitude'] },
      { id: 'jee',       name: 'JEE', subjects: ['Mathematics', 'Physics', 'Chemistry'] },
      { id: 'neet',      name: 'NEET', subjects: ['Biology', 'Chemistry', 'Physics'] },
      { id: 'groups',    name: 'Groups (APPSC/TSPSC)', subjects: ['GS', 'History', 'Polity', 'Geography'] },
    ],
  });
});

module.exports = router;
