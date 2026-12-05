const { db } = require('../prisma/db.ts')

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

module.exports = {payment}