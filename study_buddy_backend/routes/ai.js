const express     = require('express');
const router      = express.Router();
const { askGroq } = require('../groqClient'); // ← this imports the shared client

// ── Chatbot ────────────────────────────────────────────────
router.post('/chat', async (req, res) => {
  try {
    const { messages } = req.body;

    if (!messages || !messages.length) {
      return res.status(400).json({ error: 'Messages are required.' });
    }

    const allMessages = [
      {
        role: 'system',
        content: `You are StudyBuddy, a warm friendly AI tutor for students.
You explain topics simply, create study tips, help with academics,
and offer gentle mental health support.
Always be encouraging, concise, and age-appropriate.
Never give harmful advice. If a student seems in crisis,
gently suggest speaking to a trusted adult or counselor.`
      },
      ...messages
    ];

    const reply = await askGroq(allMessages, 1024);
    res.json({ reply });

  } catch (err) {
    console.error('Chat error:', err.message);
    res.status(500).json({ error: 'Chat failed: ' + err.message });
  }
});

// ── Summarize ──────────────────────────────────────────────
router.post('/summarize', async (req, res) => {
  try {
    const { text } = req.body;

    if (!text) {
      return res.status(400).json({ error: 'Text is required.' });
    }

    const summary = await askGroq([{
      role: 'user',
      content: `Summarize these student notes clearly and concisely.
Use simple language. Structure your response as:

📌 KEY CONCEPTS:
- list main concepts

📝 IMPORTANT DEFINITIONS:
- list key terms

⭐ REMEMBER FOR EXAMS:
- list critical points

Notes:
${text}`
    }], 1024);

    res.json({ summary });

  } catch (err) {
    console.error('Summarize error:', err.message);
    res.status(500).json({ error: 'Summarize failed: ' + err.message });
  }
});

// ── Mental Health ──────────────────────────────────────────
router.post('/mental-health', async (req, res) => {
  try {
    const { mood, detail } = req.body;

    if (!mood) {
      return res.status(400).json({ error: 'Mood is required.' });
    }

    const reply = await askGroq([{
      role: 'user',
      content: `A student feels "${mood}". 
${detail ? `They said: "${detail}"` : ''}

Respond warmly as a caring study companion:
1. Brief empathetic acknowledgement (1-2 sentences)
2. 2-3 gentle practical suggestions suited to their mood
3. Short encouraging closing message

Keep tone warm, non-clinical, age-appropriate.`
    }], 512);

    res.json({ reply });

  } catch (err) {
    console.error('Mental health error:', err.message);
    res.status(500).json({ error: 'Failed: ' + err.message });
  }
});

module.exports = router;