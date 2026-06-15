const history = [];

function addBubble(text, isUser) {
  const box = document.getElementById('chat-box');
  const div = document.createElement('div');
  div.className = isUser ? 'bubble-user' : 'bubble-ai';
  div.textContent = text;
  box.appendChild(div);
  box.scrollTop = box.scrollHeight;
}

async function sendMessage() {
  const input = document.getElementById('chat-input');
  const text = input.value.trim();
  if (!text) return;
  input.value = '';

  addBubble(text, true);
  history.push({ role: 'user', content: text });

  // Show spinner
  const spinner = document.createElement('div');
  spinner.className = 'bubble-ai';
  spinner.innerHTML = '<span class="spinner"></span>';
  spinner.id = 'typing';
  document.getElementById('chat-box').appendChild(spinner);

  const data = await apiPost('/ai/chat', { messages: history });
  document.getElementById('typing')?.remove();

  addBubble(data.reply, false);
  history.push({ role: 'assistant', content: data.reply });
}