const { db } = require('../prisma/db.ts')
const { and, or } = require("@prisma/orm-postgres/orm-client")
const redis = require('../client.js')

async function invalidateSenderOwesCache(id) {
  try{
  const cacheKey = `owes:${id}`
  redis.del(cacheKey)
  } catch(e) {
    console.error('Error invalidating owe cache: $e')
  }
}

async function payment(req, res) {
  const user = req.user
  try {
    const { oweId } = req.body;

    // Fetch the owe record
    const owe = await db.orm.public.Owes.whereUnique({
      id: oweId
    }).first()

    if (!owe) {
      return res.status(404).json({
        message: 'Owe not found'
      });
    }

    // Check that logged-in user owes the money
    if (owe.receiverId !== req.user.id) {
      return res.status(403).json({
        message: 'Not authorized'
      });
    }

    const receiver = await db.orm.public.User.whereUnique({
      id: owe.senderId
    }).first();

    if (!receiver?.upiId) {
      return res.status(400).json({
        message: 'Receiver has not added a UPI ID'
      });
    }

    const transactionId = `OWES${Date.now()}${Math.floor(Math.random() * 10000)}`;

    const payment = await db.orm.public.Payment.create({

      transactionId,
      oweId: owe.id,
      payerId: owe.receiverId,
      receiverId: owe.senderId,
      amount: owe.amount,
      status: 'INITIATED'

    });

    return res.status(200).json({
      transactionId: payment.transactionId,
      amount: payment.amount.toString(),
      receiverName: receiver.username,
      receiverUpiId: receiver.upiId
    });

  } catch (error) {
    console.error(error);

    return res.status(500).json({
      message: 'Payment creation failed'
    });
  }
}

async function updatePayment(req, res) {
  const user = req.user
  const { oweId, oweStatus, paymentStatus } = req.body
  try {
    const result = await db.transaction(async (tx) => {
      const updateOwe = await tx.orm.public.Owes.where({
        id: oweId
      }).update({ status: oweStatus })

      const updatePayment = await tx.orm.public.Payment.where({
        oweId: oweId
      }).update({ status: paymentStatus })

      return { success: true }
    })
    if (paymentStatus == 'UNSUCCESSFUL') {
      const deletedPayment = await db.orm.public.Payment.where({
        status: 'UNSUCCESSFUL'
      }).delete()
    }
    if (result.success) {
      invalidatePaymentsCache(user.id)
      invalidateSenderOwesCache(user.id)
      return res.status(200).json({ success: true })
    } else {
      console.log('Unsuccessful transaction')
      return res.status(500).json({ message: "transaction unsuccessful" })
    }

  } catch (e) {
    console.log('Catch block error...')
    console.error(e)
    return res.status(500).json({ message: "Payment status update failed" })
  }
}

async function fetchPayments(req, res) {
  const user = req.user
  const cacheKey = `payments:${user.id}`

  try {
    //Fetching from cache
    try {
      const payments = await redis.get(cacheKey)
      if(payments){
      return res.status(200).json(JSON.parse(payments))
      }
    } catch (e) {
      console.error('Error fetching payments from cache: $e')
    }

    //Fetching from Database
    const payments = await db.orm.public.Payment.where((p) => and(
      p.receiverId.eq(user.id), p.status.eq('SUCCESSFUL')))
      .include('sender', (sender) => sender.select("username"))
      .all()

    //Caching Payment data
    if (payments) {
      try {
        await redis.set(cacheKey, JSON.stringify(payments), 'EX', 600)
      } catch (e) {
        console.error("Error caching owes: ", e)
      }
    }
    return res.status(200).json(payments)

  } catch (e) {
    console.error(e)
    return res.status(500).json({ message: 'Internal server error' })
  }
}

async function invalidatePaymentsCache(userId) {
  const cacheKey = `payments:${userId}`
  try {
    await redis.del(cacheKey)
  } catch (e) {
    console.error('Error invalidating payments cahce: $e')
  }
}

module.exports = { payment, updatePayment, fetchPayments }