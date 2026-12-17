const { Redis } = require("ioredis")
const dotenv = require('dotenv');

dotenv.config();

const client = new Redis(process.env.REDIS_URL)

module.exports = client