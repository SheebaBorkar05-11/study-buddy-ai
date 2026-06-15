

const express = require('express');
const router  = express.Router();
const db      = require('../db');

// Save notes
router.post('/save', async (req, res) => {
  try {
    const { userId, title, content, subjectId } = req.body;
    if (!userId || !content) {
      return res.status(400).json({ error: 'userId and content are required.' });
    }
    await db.query(
      'INSERT INTO notes (user_id, subject_id, title, content) VALUES (?, ?, ?, ?)',
      [userId, subjectId || 1, title || 'Untitled', content]
    );
    res.json({ message: 'Notes saved successfully!' });
  } catch (err) {
    console.error('Save notes error:', err.message);
    res.status(500).json({ error: 'Failed to save notes: ' + err.message });
  }
});

// Get all notes for a user
router.get('/:userId', async (req, res) => {
  try {
    const [rows] = await db.query(
      'SELECT * FROM notes WHERE user_id = ? ORDER BY created_at DESC',
      [req.params.userId]
    );
    res.json({ notes: rows });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

module.exports = router;