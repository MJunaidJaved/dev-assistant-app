const db = require('../db');

const insertResource = async (req, res) => {
  try {
    const {
      title, category, short_description, detailed_content,
      worth, popularity_level, popularity_score, difficulty,
      image_url, pdf_url, word_url, documentation_url
    } = req.body;

    if (!title || !category || !short_description || !detailed_content) {
      return res.status(400).json({ error: 'title, category, short_description and detailed_content are required' });
    }

    const [result] = await db.execute(
      `INSERT INTO learning_resources 
       (title, category, short_description, detailed_content, worth, popularity_level, popularity_score, difficulty, image_url, pdf_url, word_url, documentation_url)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [title, category, short_description, detailed_content, worth || null,
       popularity_level || 'high', popularity_score || 80, difficulty || 'intermediate',
       image_url || null, pdf_url || null, word_url || null, documentation_url || null]
    );

    res.status(201).json({ message: 'Resource inserted successfully', id: result.insertId });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Failed to insert resource' });
  }
};

const getAllResources = async (req, res) => {
  try {
    const { category } = req.query;
    let query = 'SELECT * FROM learning_resources';
    let params = [];

    if (category) {
      query += ' WHERE category = ?';
      params.push(category);
    }

    query += ' ORDER BY created_at DESC';
    const [rows] = await db.execute(query, params);
    res.json({ total: rows.length, resources: rows });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Failed to fetch resources' });
  }
};

const getResourceById = async (req, res) => {
  try {
    const [rows] = await db.execute('SELECT * FROM learning_resources WHERE id = ?', [req.params.id]);
    if (rows.length === 0) return res.status(404).json({ error: 'Resource not found' });
    res.json(rows[0]);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Failed to fetch resource' });
  }
};

const insertFaq = async (req, res) => {
  try {
    const { question, answer, category, related_resource_id } = req.body;

    if (!question || !answer) {
      return res.status(400).json({ error: 'question and answer are required' });
    }

    const [result] = await db.execute(
      'INSERT INTO faqs (question, answer, category, related_resource_id) VALUES (?, ?, ?, ?)',
      [question, answer, category || null, related_resource_id || null]
    );

    res.status(201).json({ message: 'FAQ inserted successfully', id: result.insertId });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Failed to insert FAQ' });
  }
};

module.exports = { insertResource, getAllResources, getResourceById, insertFaq };