--lua代理
local ctor = function(self, callObj, func)
    --print("LuaDelegate ctor!!!!!!")
    self.callObj = callObj
    self.callFunc = func
    self.errorCount = 0
    self.errorMessage = ""
end

--同一个委托最多打多少次错误日志
local MaxErrorLogCount = 3

local LuaDelegate = Class(ctor)

function LuaDelegate:OnError(err)
    self.errorCount = self.errorCount + 1
    self.errorMessage = err
    --同一个回调反复出错（比如挂在 updateEvent 上每帧都炸）只打前几次，避免刷屏
    if self.errorCount <= MaxErrorLogCount then
        CS.UnityEngine.Debug.LogError(tostring(err) .. "\n" .. debug.traceback())
        if self.errorCount == MaxErrorLogCount then
            CS.UnityEngine.Debug.LogError("[LuaDelegate] this delegate has errored " .. MaxErrorLogCount .. " times, further errors will not be logged")
        end
    end
end

--回调出错不会影响后续调用，每次 Invoke 都会真正执行回调
function LuaDelegate:Invoke(...)
    local ress = {xpcall(self.callFunc, function(err) self:OnError(err) end, self.callObj, ...)}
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
