local LuaDelegate = require("Tools.LuaDelegate")

local function ctor(self)
    self.allLuaDelegates = {}
    self.eventId = 0
end

local LuaEvent = Class(ctor)

function LuaEvent:Add(caller, func)
    if func == nil then
        error("function is nil !!!!!!!!")
    end

    self.eventId = self.eventId + 1
    self.allLuaDelegates[self.eventId] = LuaDelegate(caller, func)
    return self.eventId
end

function LuaEvent:Remove(eventId)
    self.allLuaDelegates[eventId] = nil
end

function LuaEvent:Invoke(...)
    for k, v in pairs(self.allLuaDelegates) do
        v:Invoke(...)
    end
end

return LuaEvent