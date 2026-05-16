const db = require('../db');
const { callAI } = require('../services/aiService');

const askChatbot = async (req, res) => {
  try {
    const { question } = req.body;

    if (!question || question.trim() === '') {
      return res.status(400).json({ error: 'Question is required' });
    }

    // Search relevant resources from MySQL by keyword
    const keywords = question.toLowerCase().split(' ').filter(w => w.length > 3);
    let resources = [];

    if (keywords.length > 0) {
      const likeClause = keywords.map(() => 'title LIKE ? OR short_description LIKE ?').join(' OR ');
      const params = keywords.flatMap(k => [`%${k}%`, `%${k}%`]);
      const [rows] = await db.execute(
        `SELECT * FROM learning_resources WHERE ${likeClause} LIMIT 3`,
        params
      );
      resources = rows;
    }

    // Build scoped prompt
    const context = resources.length > 0
      ? resources.map(r => `Topic: ${r.title}\n${r.detailed_content}`).join('\n\n')
      : '';

    const prompt = `You are a software development learning assistant. 
Answer ONLY questions related to software development, web development, or mobile app development.
If the question is unrelated to these topics, politely refuse and say it is outside your scope.

${context ? `Use the following learning content as context:\n${context}\n\n` : ''}
Student question: ${question}

Give a clear and concise answer.`;

    // Call AI
    const answer = await callAI(prompt);

    // Pick resource links if available
    const resource = resources[0] || null;

    // Save to chat_logs
    await db.execute(
      `INSERT INTO chat_logs (question, answer, response_type, image_url, pdf_url, word_url, model_used)
       VALUES (?, ?, ?, ?, ?, ?, ?)`,
      [
        question, answer,
        resource?.image_url && resource?.pdf_url ? 'text_image_document' :
        resource?.image_url ? 'text_with_image' :
        resource?.pdf_url ? 'text_with_document' : 'text',
        resource?.image_url || null,
        resource?.pdf_url || null,
        resource?.word_url || null,
        process.env.AI_MODEL || 'gemini-2.5-flash'
      ]
    );

    res.json({
      answer,
      image_url: resource?.image_url || null,
      pdf_url: resource?.pdf_url || null,
      word_url: resource?.word_url || null,
      model_used: process.env.AI_MODEL || 'gemini-2.5-flash'
    });

  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Chatbot failed to respond' });
  }
};

module.exports = { askChatbot };