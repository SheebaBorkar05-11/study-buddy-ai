require('dotenv').config();
const Groq = require('groq-sdk');

if (!process.env.GROQ_API_KEY) {
  console.error('❌ GROQ_API_KEY is missing from .env file!');
  process.exit(1);
}

const client = new Groq({
  apiKey: process.env.GROQ_API_KEY,
});

async function askGroq(messages, maxTokens = 1024) {
  try {
    const response = await client.chat.completions.create({
      model: process.env.GROQ_MODEL || 'llama-3.1-8b-instant',
      messages,
      max_tokens: maxTokens,
      temperature: 0.7,
    });
    return response.choices[0].message.content;
  } catch (err) {
    console.error('Groq API error:', err.message);
    throw new Error('AI request failed: ' + err.message);
  }
}

module.exports = { client, askGroq };