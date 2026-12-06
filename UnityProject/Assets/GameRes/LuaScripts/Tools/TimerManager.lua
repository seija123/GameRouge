local LuaDelegate = require("Tools.LuaDelegate")

local TimerCtor = function(self, isRepeat, delayTime, luaDelegate, timerManager, timerId)
    self.timerManager = timerManager
    self.timerId = timerId
    self.isRepeat = isRepeat
    self.duration = delayTime
    self.currentTime = CS.UnityEngine.Time.time
    self.startTime = self.currentTime
    self.luaDelegate = luaDelegate
end

local Timer = Class(TimerCtor)

function Timer:Update(deltaTime)
    self.currentTime = self.currentTime + deltaTime
    if self.currentTime < self.startTime + self.duration then
        return
    end
    self.luaDelegate:Invoke()
    self.startTime = self.currentTime
    if not self.isRepeat then
        self.timerManager:CancelTimer(self.timerId)
    end
end


local ctor = function(self)
    self.allTimer = {}
    self.currentId = 0

    --self.eventId = Main.updateEvent:Add(self, self.Update)
end

local TimerManager = Class(ctor)

function TimerManager:AddTimer(caller, func, delayTime)
    local callBack = LuaDelegate(caller, func)
    self.currentId = self.currentId + 1
    local timer = Timer(false, delayTime, callBack, self, self.currentId)
    self.allTimer[self.currentId] = timer
    return self.currentId
end

function TimerManager:AddRepeatTimer(caller, func, delayTime)
    local callBack = LuaDelegate(caller, func)
    self.currentId = self.currentId + 1
    local timer = Timer(true, delayTime, callBack, self, self.currentId)
    self.allTimer[self.currentId] = timer
    return self.currentId
end

function TimerManager:CancelTimer(timerId)
    if timerId == nil then
        PrintWarring("timerId is nil !!!!")
        return
    end
    self.allTimer[timerId] = nil
end

function TimerManager:Update()
    local deltaTime = CS.UnityEngine.Time.deltaTime
    for k, v in pairs(self.allTimer) do
        v:Update(deltaTime)
    end
end

function Timer:Dispose()
    --Main.updateEvent:Remove(self.eventId)
end

return TimerManager