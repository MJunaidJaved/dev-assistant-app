const axios = require('axios');
require('dotenv').config();

const callAI = async (prompt) => {
  const provider = process.env.AI_PROVIDER;
  const timeout = 30000; // 30 seconds timeout

  try {
    if (provider === 'gemini') {
      console.log('Calling Gemini API...');
      const response = await axios.post(
        `https://generativelanguage.googleapis.com/v1beta/models/${process.env.AI_MODEL}:generateContent?key=${process.env.AI_API_KEY}`,
        {
          contents: [{ parts: [{ text: prompt }] }]
        },
        { timeout }
      );
      return response.data.candidates[0].content.parts[0].text;
    }

    if (provider === 'openrouter') {
      let modelId = process.env.AI_MODEL;
      // Map custom agent name to valid OpenRouter model ID
      if (modelId === 'flash_liste gemini 001') {
        modelId = 'google/gemini-2.0-flash-001';
      }

      console.log(`Calling OpenRouter API with model: ${modelId}...`);
      const response = await axios.post(
        'https://openrouter.ai/api/v1/chat/completions',
        {
          model: modelId,
          messages: [{ role: 'user', content: prompt }]
        },
        {
          headers: {
            'Authorization': `Bearer ${process.env.AI_API_KEY}`,
            'Content-Type': 'application/json',
            'HTTP-Referer': 'https://localhost:3000', // Optional, for OpenRouter analytics
            'X-Title': 'Dev Assistant App' // Optional
          },
          timeout
        }
      );
      
      if (!response.data.choices || response.data.choices.length === 0) {
        throw new Error('OpenRouter returned no choices');
      }
      
      return response.data.choices[0].message.content;
    }

    throw new Error(`No valid AI provider configured: ${provider}`);
  } catch (error) {
    console.error('AI Service Error:', error.response?.data || error.message);
    if (error.code === 'ECONNABORTED') {
      throw new Error('AI request timed out. Please try again.');
    }
    throw new Error('Failed to get response from AI service');
  }
};

module.exports = { callAI };