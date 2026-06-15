let questions = [];
let current = 0;
let score = 0;

async function generateQuiz() {
  const notesText = document.getElementById('notes-input').value;
  const user = JSON.parse(localStorage.getItem('user'));
  document.getElementById('generate-btn').disabled = true;
  document.getElementById('generate-btn').textContent = 'Generating...';

  const data = await apiPost('/quiz/generate', {
    notesText,
    userId: user.id,
    subjectId: 1
  });

  questions = data.questions;
  current = 0;
  score = 0;
  document.getElementById('input-section').style.display = 'none';
  document.getElementById('quiz-section').style.display = 'block';
  showQuestion();
}

function showQuestion() {
  if (current >= questions.length) return showResult();
  const q = questions[current];
  document.getElementById('question-text').textContent = `Q${current + 1}. ${q.question}`;
  const optBox = document.getElementById('options');
  optBox.innerHTML = '';
  q.options.forEach(opt => {
    const btn = document.createElement('button');
    btn.className = 'btn-secondary';
    btn.style = 'width:100%; margin-bottom:10px; text-align:left';
    btn.textContent = opt;
    btn.onclick = () => checkAnswer(opt[0], btn);
    optBox.appendChild(btn);
  });
}

function checkAnswer(selected, btn) {
  const correct = questions[current].answer;
  if (selected === correct) {
    btn.style.background = '#2e7d32';
    score++;
  } else {
    btn.style.background = '#c62828';
  }
  document.querySelectorAll('#options button').forEach(b => b.disabled = true);
  setTimeout(() => { current++; showQuestion(); }, 900);
}

function showResult() {
  document.getElementById('quiz-section').innerHTML = `
    <div style="text-align:center; padding:40px">
      <div style="font-size:52px">🎉</div>
      <h2 style="margin:16px 0 8px">Quiz Complete!</h2>
      <p style="color:var(--text-muted)">You scored</p>
      <div style="font-size:48px; font-weight:800; color:var(--peach-500)">${score}/${questions.length}</div>
      <button class="btn-primary" style="margin-top:24px" onclick="location.reload()">Try Again</button>
    </div>`;
}