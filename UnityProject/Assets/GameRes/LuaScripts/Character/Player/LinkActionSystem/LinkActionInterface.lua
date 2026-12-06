local LinkActionTrigger = require("Character.Player.LinkActionSystem.LinkActionTrigger")

local function ctor(self, bindLuaGameObject, index, player)
    self.player = player
    self.index = index
    self.linkActionTrigger = LinkActionTrigger(bindLuaGameObject, index)
end

--连锁接口。所有可以支持连锁的都继承这个类吧。。。
local LinkActionInterface = Class(ctor)


return LinkActionInterface