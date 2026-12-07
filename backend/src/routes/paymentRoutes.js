const express = require('express');
const { payment, updatePayment } = require('../controllers/paymentController');
const { authMiddleware } = require('../middleware/middlewareAuth')

const router = express.Router()

router.post('/create', authMiddleware, payment)
router.put('/update', authMiddleware, updatePayment)

module.exports = router