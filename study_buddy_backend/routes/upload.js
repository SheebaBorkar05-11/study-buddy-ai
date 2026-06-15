const express = require('express');
const router = express.Router();
const multer = require('multer');
const pdfParse = require('pdf-parse');
const db = require('../db');
const path = require('path');
const fs = require('fs');

const storage = multer.diskStorage({
  destination: (req, file, cb) => cb(null, 'uploads/'),
  filename: (req, file, cb) => cb(null, Date.now() + path.extname(file.originalname))
});
const upload = multer({ storage });

// Make uploads folder
if (!fs.existsSync('uploads')) fs.mkdirSync('uploads');

router.post('/notes', upload.single('file'), async (req, res) => {
  const { userId, subjectId, title } = req.body;
  let content = '';

  if (req.file && req.file.mimetype === 'application/pdf') {
    const data = await pdfParse(fs.readFileSync(req.file.path));
    content = data.text;
  }

  await db.query(
    'INSERT INTO notes (user_id, subject_id, title, content, file_path) VALUES (?,?,?,?,?)',
    [userId, subjectId, title, content, req.file?.path || '']
  );
  res.json({ message: 'Notes saved', content });
});

module.exports = router;