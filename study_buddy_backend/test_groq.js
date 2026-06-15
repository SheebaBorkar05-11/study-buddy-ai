require('dotenv').config();


const { askGroq } = require('./groqClient');

async function test() {
  try {
    console.log('Testing Groq connection...');
    const reply = await askGroq([
      { role: 'user', content: 'Say hello in one sentence.' }
    ], 50);
    console.log('✅ Groq works!');
    console.log('Response:', reply);
  } catch (err) {
    console.error('❌ Groq failed:', err.message);
  }
}

test();