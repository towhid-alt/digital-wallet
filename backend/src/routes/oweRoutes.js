const express = require('express')
const { deleteOwe, oweAccept, fetchOwes } = require('../controllers/owesController')
const { authMiddleware } = require("../middleware/middlewareAuth.js")
const router = express.Router()

router.post('/delete', deleteOwe)
router.post('/accept', oweAccept)
router.get('/fetch', authMiddleware, fetchOwes)

module.exports = router