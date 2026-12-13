const express = require('express');
const { payment, updatePayment, fetchPayments } = require('../controllers/paymentController');
const { authMiddleware } = require('../middleware/middlewareAuth')

const router = express.Router()

router.post('/create', authMiddleware, payment)
router.put('/update', authMiddleware, updatePayment)
router.get('/fetch', authMiddleware, fetchPayments)

module.exports = router