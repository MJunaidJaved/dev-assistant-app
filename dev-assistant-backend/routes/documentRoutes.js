const express = require('express');
const router = express.Router();
const {
  insertResource,
  getAllResources,
  getResourceById,
  insertFaq
} = require('../controllers/documentController');

router.post('/resources', insertResource);
router.get('/resources', getAllResources);
router.get('/resources/:id', getResourceById);
router.post('/faqs', insertFaq);

module.exports = router;