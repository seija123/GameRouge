local function ctor(self, bindLuaGameObject, linkIndex)
    self.bind = bindLuaGameObject
    self.linkIndex = linkIndex
end

local LinkActionTrigger = Class(ctor)

function LinkActionTrigger:OnTrigger(caster, target, damageData)
    --print("[LinkActionTrigger:OnTrigger]self.linkIndex: " .. tostring(self.linkIndex))
    local linkAction = GetPlayer().linkActionNodeManager:GetNode(self.linkIndex)

    if linkAction == nil then
        return
    end
    linkAction:OnTrigger(caster, target, damageData)
end

return LinkActionTrigger