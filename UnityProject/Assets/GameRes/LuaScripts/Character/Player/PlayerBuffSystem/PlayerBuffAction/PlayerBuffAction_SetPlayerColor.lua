local PlayerBuffActionBase = require("Character.Player.PlayerBuffSystem.PlayerBuffAction.PlayerBuffActionBase")

local function ctor(self, buff)
    self.buff = buff
    self.player = buff.player
    self.colorData = nil
    self.colorModifierId = nil
end

local PlayerBuffAction_ModifyAttribute = Class(PlayerBuffActionBase, ctor)

--override
function PlayerBuffAction_ModifyAttribute:OnInitData(data)
    self.colorData = data
end

--override
function PlayerBuffAction_ModifyAttribute:OnAdd(player)
    self.colorModifierId = self.player:AddColorModifier(self.colorData)
end

--override
function PlayerBuffAction_ModifyAttribute:OnExcute(player)
    
end

--override
function PlayerBuffAction_ModifyAttribute:OnRemove(player)
    self.player:RemoveColorModifer(self.colorModifierId)
end

return PlayerBuffAction_ModifyAttribute