
const express      = require('express');
const router       = express.Router();
const db           = require('../db');
const { askGroq }  = require('../groqClient');

router.post('/generate', async (req, res) => {
  try {
    const { notesText, userId, subjectId } = req.body;
    if (!notesText) {
      return res.status(400).json({ error: 'Notes text is required.' });
    }

let raw = await askGroq([{
  role: 'user',
  content: `Generate exactly 10 multiple choice questions from these notes.
Return ONLY a valid JSON array. No markdown, no backticks, no explanation.
Format exactly like this:
[{"question":"...","options":["A. ...","B. ...","C. ...","D. ..."],"answer":"A"}]

Notes:
${notesText}`
}], 2048);




    // Strip markdown code blocks if Groq adds them
    raw = raw.replace(/```json/g, '').replace(/```/g, '').trim();

    // Find the JSON array in the response
    const start = raw.indexOf('[');
    const end   = raw.lastIndexOf(']');
    if (start === -1 || end === -1) {
      return res.status(500).json({ error: 'AI returned invalid format. Try again.' });
    }
    raw = raw.substring(start, end + 1);

    const questions = JSON.parse(raw);

    // Save to database
    if (userId) {
      await db.query(
        'INSERT INTO quizzes (user_id, subject_id, questions) VALUES (?, ?, ?)',
        [userId, subjectId || 1, JSON.stringify(questions)]
      );
    }

    res.json({ questions });

  } catch (err) {
    console.error('Quiz error:', err.message);
    res.status(500).json({ error: 'Quiz generation failed: ' + err.message });
  }
});

module.exports = router;