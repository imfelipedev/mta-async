--[[
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
                        Async Library for MTA:SA                        
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
                             MTA: zFelpsada                             
                          Github: imfelipedev                           
              Repository: github.com/imfelipedev/mta-async              
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
]]

Async = {}

Async.__index = Async

setmetatable(Async, {
    __call = function(self, fn)
        return self.new(fn)
    end
})

function Async.new(cb)
    local ctx = setmetatable({
        timers        = {},
        alive         = true,
        thread        = false,
        timeout_timer = false
    }, Async)

    ctx.thread = coroutine.create(function()
        cb(ctx)
        ctx:destroy()
    end)

    ctx:resume()
    return ctx
end

function Async:timeout(ms)
    if self.timeout_timer and isTimer(self.timeout_timer) then
        killTimer(self.timeout_timer)
    end

    self.timeout_timer = setTimer(function()
        if not self.alive then
            return false
        end
        
        self:destroy()
    end, ms, 1)
    return self
end

function Async:wait(ms)
    if not self.alive then
        return false
    end

    local timer 
    timer = setTimer(function()
        if self.alive and self.timers then
            self.timers[timer] = nil 
        end

        self:resume()
    end, ms, 1)

    self.timers[timer] = true
    return coroutine.yield()
end

function Async:resume(...)
    if not self.alive then 
        return false 
    end

    if coroutine.status(self.thread) ~= "suspended" then 
        return false
    end
    
    local status = coroutine.resume(self.thread, ...)
    if not status then
        self:destroy()
        return false
    end
    return true
end

function Async:destroy()
    if not self.alive then
        return false
    end

    for t, _ in pairs(self.timers) do
        if isTimer(t) then 
            killTimer(t) 
        end
    end

    if self.timeout_timer and isTimer(self.timeout_timer) then
        killTimer(self.timeout_timer)
    end

    self.alive = nil
    self.timers = nil
    self.thread = nil
    self.timeout_timer = nil
    setmetatable(self, nil)
    return true
end

function Async:query(connection, query, ...)
    if not self.alive then
        return false
    end

    dbQuery(function(handle)
        if not self.alive then
            dbFree(handle)
            return false
        end

        local result, rows, lastId = dbPoll(handle, 0)
        self:resume(result, rows, lastId)
    end, {}, connection, query, ...)
    return coroutine.yield()
end

function Async:hashPassword(password)
    if not self.alive then
        return false 
    end

    passwordHash(password, "bcrypt", {}, function(hash)
        if not self.alive then
            return false
        end
        
        self:resume(hash)
    end)
    return coroutine.yield()
end

function Async:verifyPassword(password, hash)
    if not self.alive then
        return false
    end

    passwordVerify(password, hash, {}, function(result)
        if not self.alive then
            return false
        end

        self:resume(result)
    end)
    return coroutine.yield()
end