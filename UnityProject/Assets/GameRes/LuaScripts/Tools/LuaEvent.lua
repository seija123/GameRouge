local LuaDelegate = require("Tools.LuaDelegate")

--事件（多播委托）。
--
--  local id = event:Add(self, self.OnXxx)   -- 返回 id，用它 Remove
--  event:Remove(id)
--  event:Invoke(...)
--
--关于 Invoke 期间改动监听表：
--  * 回调里 Remove 自己或别人：安全。pairs 遍历中把已有 key 置 nil 是 Lua 明确允许的，
--    被删掉的监听本轮不会再被调到。
--  * 回调里 Add：不能直接写进正在遍历的表（遍历中插入新 key 是未定义行为，Lua 5.3 下
--    会报 invalid key to 'next'，整轮 Invoke 中断）。所以 Invoke 期间的 Add 先放进
--    pendingAdds，等最外层 Invoke 结束后再并入，新监听从下一轮开始生效。
local function ctor(self)
    self.allLuaDelegates = {}   -- id -> LuaDelegate
    self.eventId = 0
    self.invokeDepth = 0        -- 支持 Invoke 里嵌套 Invoke
    self.pendingAdds = nil      -- Invoke 期间新增的监听，id -> LuaDelegate
end

local LuaEvent = Class(ctor)

function LuaEvent:Add(caller, func)
    if func == nil then
        error("LuaEvent:Add function is nil !!!!!!!!")
    end

    self.eventId = self.eventId + 1
    local id = self.eventId
    local delegate = LuaDelegate(caller, func)

    if self.invokeDepth > 0 then
        if self.pendingAdds == nil then
            self.pendingAdds = {}
        end
        self.pendingAdds[id] = delegate
    else
        self.allLuaDelegates[id] = delegate
    end
    return id
end

--eventId 为 nil 或已经移除过时什么都不做
function LuaEvent:Remove(eventId)
    if eventId == nil then
        return
    end
    self.allLuaDelegates[eventId] = nil
    if self.pendingAdds ~= nil then
        self.pendingAdds[eventId] = nil
    end
end

function LuaEvent:Invoke(...)
    self.invokeDepth = self.invokeDepth + 1
    --LuaDelegate:Invoke 内部有 xpcall，回调报错不会把这里打断
    for _, delegate in pairs(self.allLuaDelegates) do
        delegate:Invoke(...)
    end
    self.invokeDepth = self.invokeDepth - 1

    if self.invokeDepth == 0 and self.pendingAdds ~= nil then
        local pending = self.pendingAdds
        self.pendingAdds = nil
        for id, delegate in pairs(pending) do
            self.allLuaDelegates[id] = delegate
        end
    end
end

function LuaEvent:Count()
    local count = 0
    for _ in pairs(self.allLuaDelegates) do
        count = count + 1
    end
    if self.pendingAdds ~= nil then
        for _ in pairs(self.pendingAdds) do
            count = count + 1
        end
    end
    return count
end

--移除全部监听。Invoke 期间调用也安全：正在遍历的表只是被清空，不会插入新 key。
function LuaEvent:Clear()
    for id in pairs(self.allLuaDelegates) do
        self.allLuaDelegates[id] = nil
    end
    self.pendingAdds = nil
end

return LuaEvent
