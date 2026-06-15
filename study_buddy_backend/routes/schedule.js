const express      = require('express');
const router       = express.Router();
const db           = require('../db');
const { askGroq }  = require('../groqClient');


router.post('/generate', async (req, res) => {
  try {
    const { subjects, hoursPerDay, userId } = req.body;
    if (!subjects || !subjects.length) {
      return res.status(400).json({ error: 'Subjects are required.' });
    }

   let raw = await askGroq([{
  role: 'user',
  content: `Create a weekly study schedule.
Subjects: ${JSON.stringify(subjects)}
Available hours per day: ${hoursPerDay || 4}

Return ONLY valid JSON, no markdown, no explanation:
{
  "Mon": [{"start_time":"09:00","end_time":"10:00","subject":"Math","task":"Practice equations"}],
  "Tue": [...],
  "Wed": [...],
  "Thu": [...],
  "Fri": [...],
  "Sat": [...],
  "Sun": [...]
}
All 7 days must be included.`
}], 2048);




    raw = raw.replace(/```json/g, '').replace(/```/g, '').trim();

    const start = raw.indexOf('{');
    const end   = raw.lastIndexOf('}');
    if (start === -1 || end === -1) {
      return res.status(500).json({ error: 'AI returned invalid format. Try again.' });
    }
    raw = raw.substring(start, end + 1);

    const schedule = JSON.parse(raw);

    // Save to DB
    if (userId) {
      // Clear old schedule for this user first
      await db.query('DELETE FROM schedules WHERE user_id = ?', [userId]);

      for (const [day, slots] of Object.entries(schedule)) {
        if (Array.isArray(slots)) {
          for (const slot of slots) {
            await db.query(
              'INSERT INTO schedules (user_id, day, subject, start_time, end_time, task) VALUES (?,?,?,?,?,?)',
              [userId, day, slot.subject, slot.start_time, slot.end_time, slot.task]
            );
          }
        }
      }
    }

    res.json({ schedule });

  } catch (err) {
    console.error('Schedule error:', err.message);
    res.status(500).json({ error: 'Schedule generation failed: ' + err.message });
  }
});

module.exports = router;