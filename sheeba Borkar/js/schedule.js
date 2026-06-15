async function generateSchedule() {
  const user = JSON.parse(localStorage.getItem('user'));
  const hours = document.getElementById('hours').value;

  const subjects = Array.from(document.querySelectorAll('.subject-row')).map(row => ({
    name: row.querySelector('.sub-name').value,
    priority: row.querySelector('.sub-priority').value,
    difficulty: row.querySelector('.sub-difficulty').value,
  })).filter(s => s.name);

  const data = await apiPost('/schedule/generate', {
    subjects, hoursPerDay: hours, userId: user.id
  });

  renderSchedule(data.schedule);
}

function renderSchedule(schedule) {
  const days = ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];
  let html = '<div style="display:grid; grid-template-columns: repeat(auto-fill, minmax(200px, 1fr)); gap:14px; margin-top:24px">';
  days.forEach(day => {
    const slots = schedule[day] || [];
    html += `<div class="card">
      <div style="font-weight:800; color:var(--peach-300); margin-bottom:10px">${day}</div>`;
    slots.forEach(s => {
      html += `<div style="background:rgba(92,52,120,0.5); border-radius:8px; padding:8px 10px; margin-bottom:8px; font-size:13px">
        <div style="color:var(--peach-500); font-weight:700">${s.start_time} – ${s.end_time}</div>
        <div style="font-weight:600">${s.subject}</div>
        <div style="color:var(--text-muted); font-size:12px">${s.task}</div>
      </div>`;
    });
    html += '</div>';
  });
  html += '</div>';
  document.getElementById('schedule-output').innerHTML = html;
}