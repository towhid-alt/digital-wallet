const express = require('express')
const { db } = require('../prisma/db.ts')
const redis = require('../client.js')
const { fetchCacheKey } = require('./chatsController.js')
const { and, or } = require("@prisma/orm-postgres/orm-client")

async function invalidateChatsCache(senderId, receiverId) {
    //Invalidating cache because of stale cache data
    try {
        const cacheKey = fetchCacheKey(senderId, receiverId)
        await redis.del(cacheKey)
    } catch (e) {
        console.error("Error invalidating cache: ", e)
    }
}

async function invalidateOwesCache(senderId, receiverId) {
    try {
        const cacheKey1 = `owes:${senderId}`
        await redis.del(cacheKey1)
        const cacheKey2 = `owes:${receiverId}`
        await redis.del(cacheKey2)
    } catch (e) {
        console.error("Error invalidating owes cache: ",e)
    }
}

async function deleteOwe(req, res) {
    const data = req.body
    try {
        invalidateChatsCache(data.senderId, data.receiverId)
        invalidateOwesCache(data.senderId, data.receiverId)
        const rejectedOwe = db.orm.public.Owes.where({ id: data.oweId })
            .update({ status: "REJECTED" })
        return res.status(200).json({ message: "Owe rejected" })
    } catch (e) {
        console.error("Error updating owe to REJECTED")
        return res.status(401).json({ message: "Error updating owe to REJ" })
    }
}

async function oweAccept(req, res) {
    const data = req.body

    try {
        invalidateChatsCache(data.senderId, data.receiverId)
        invalidateOwesCache(data.senderId, data.receiverId)
        const acceptOwe = db.orm.public.Owes.where({ id: data.oweId })
            .update({ status: "ACCEPTED" })
        return res.status(200).json({ message: "Owe accepted" })
    } catch (e) {
        console.error("Error updating owe to Accepted")
        return res.status(401).json({ message: "Error updating owe to ACCEPTED" })
    }
}

async function fetchOwes(req, res) {//FIXME: after 10 minutes owes are not fetched
    const user = req.user
    try {
        try {
            const cacheKey = `owes:${user.id}`
            const cachedOwes = await redis.get(cacheKey)
            if (cachedOwes) {
                return res.status(200).json(JSON.parse(cachedOwes))
            }
        } catch (e) {
            console.error("Error fetching owes from cache: ", e)
        }
        // Check if owes are catched in Redis

        const owes = await db.orm.public.Owes.where((p) => and(
            or(p.receiverId.eq(user.id), p.senderId.eq(user.id)),
            p.status.eq('ACCEPTED')))
            .include("sender", (sender) => sender.select("username"))
            .all()
        if (owes) {
            //Caching the owes for 10 minutes to reduce database load
            try {
                const cacheKey = `owes:${user.id}`
                await redis.set(cacheKey, JSON.stringify(owes), 'EX', 600)
            } catch (e) {
                console.error("Error caching owes: ", e)
            }
            return res.status(200).json(owes)
        } else {
            return res.status(302).json({ message: "No Owes" })
        }
    } catch (e) {
        console.error("Error fetching Owes: ", e)
        return res.status(501).json({ message: "Error fetching Owes" })
    }
}

module.exports = { deleteOwe, oweAccept, fetchOwes, invalidateOwesCache }