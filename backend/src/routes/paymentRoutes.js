const express = require('express');
const { payment } = require('../controllers/paymentController');
const { authMiddleware } = require('../middleware/middlewareAuth')

const router = express.Router()

router.post('/create', authMiddleware, payment)

module.exports = router