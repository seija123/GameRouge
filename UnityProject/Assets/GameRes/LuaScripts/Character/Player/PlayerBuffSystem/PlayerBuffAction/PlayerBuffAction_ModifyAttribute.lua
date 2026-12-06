local PlayerBuffActionBase = require("Character.Player.PlayerBuffSystem.PlayerBuffAction.PlayerBuffActionBase")
local PlayerAttrModifier = require("Character.Player.PlayerBuffSystem.PlayerAttributeModifier")

local function ctor(self, buff)
    self.buff = buff
    self.player = buff.player
    self.modifier = nil
    self.attrName = nil
    self.data = nil
end

local PlayerBuffAction_ModifyAttribute = Class(PlayerBuffActionBase, ctor)

--override
function PlayerBuffAction_ModifyAttribute:OnInitData(data)
    self.attrName = data["attrName"]
    self.data = data
end

--override
function PlayerBuffAction_ModifyAttribute:OnAdd(player)
    --print("PlayerBuffAction_ModifyAttribute:OnAdd")
    self.modifier = PlayerAttrModifier(self.data["attrName"], self.data["operator"], self.data["val"])
    self.player.attribute.modifierManager:AddModifier(self.data["attrName"], self.modifier)
end

--override
function PlayerBuffAction_ModifyAttribute:OnExcute(player)
    
end

--override
function PlayerBuffAction_ModifyAttribute:OnRemove(player)
    --print("PlayerBuffAction_ModifyAttribute:OnRemove")
    self.player.attribute.modifierManager:RemoveModifier(self.attrName, self.modifier)
end

return PlayerBuffAction_ModifyAttribute