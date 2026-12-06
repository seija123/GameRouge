--lua代理
local ctor = function(self, callObj, func)
    --print("LuaDelegate ctor!!!!!!")
    self.callObj = callObj
    self.callFunc = func
    self.isErrored = false
    self.errorMessage = ""
end

local LuaDelegate = Class(ctor)

function LuaDelegate:OnError(err)
    self.isErrored = true
    self.errorMessage = err
    CS.UnityEngine.Debug.LogError(self.errorMessage)
    CS.UnityEngine.Debug.LogError(debug.traceback())
end

function LuaDelegate:Invoke(...)
    if self.isErrored then
        CS.UnityEngine.Debug.LogError(self.errorMessage)
        CS.UnityEngine.Debug.LogError(debug.traceback())
        return 
    end
    local vars = {...}
    local ress = {xpcall(self.callFunc, function(err) self:OnError(err) end, self.callObj, table.unpack(vars))}
    table.remove(ress, 1)
    return table.unpack(ress)
end

function LuaDelegate:GetClosure()
   local function closure(...)
        self:Invoke(...)
   end 
   return closure
end

return LuaDelegate
