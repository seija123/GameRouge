local LuaEvent = require("Tools.LuaEvent")

local ctor = function(self)
    self.allEvents = {}
end

local GameEventManager = Class(ctor)

function GameEventManager:AddListener(eventName, caller, func)
    if self.allEvents[eventName] == nil then
        self.allEvents[eventName] = LuaEvent()
    end
    return self.allEvents[eventName]:Add(caller, func)
end

function GameEventManager:FireEvent(eventName, ...)
    if self.allEvents[eventName] == nil then
        return
    end
    self.allEvents[eventName]:Invoke(...)
end

function GameEventManager:RemoveListener(eventName, eventID)
    if self.allEvents[eventName] == nil then
        return
    end
    self.allEvents[eventName]:Remove(eventID)
end

return GameEventManager