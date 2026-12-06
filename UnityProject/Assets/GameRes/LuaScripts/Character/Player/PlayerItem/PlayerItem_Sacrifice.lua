local PlayerItemBase = require("Character.Player.PlayerItem.PlayerItemBase")
local PlayerAttributeModifier = require("Character.Player.PlayerBuffSystem.PlayerAttributeModifier")

local ctor = function(self, player, configData)
    self._base._ctor(self, player, configData)
    self.onLevelStartEventId = nil
    self.onLevelEndEventId = nil
    self.modifier = nil
    self.timerId = nil

    self.physicsDamageGain = 2
end

local PlayerItem_Sacrifice = Class(PlayerItemBase, ctor)

--override
function PlayerItem_Sacrifice:OnAdd()
    self._base.OnAdd(self)
    self.onLevelStartEventId = Main.gameEventManager:AddListener("OnLevelStart", self, self.OnLevelStart)
    self.onLevelEndEventId = Main.gameEventManager:AddListener("OnLevelEnd", self, self.OnLevelEnd)
end

--override
function PlayerItem_Sacrifice:OnExtend()
    self._base.OnExtend(self)
    self.physicsDamageGain = self.physicsDamageGain + 0.5
end

--override
function PlayerItem_Sacrifice:OnRemove()
    Main.gameEventManager:RemoveListener("OnLevelStart", self.onLevelStartEventId)
    Main.gameEventManager:RemoveListener("OnLevelEnd", self.onLevelEndEventId)
end

function PlayerItem_Sacrifice:HitPlayer()
    if self.player:IsDied() then
        return
    end

    local val = self.player:GetMaxHealth() * 0.02
    if val <= 1 then
        val = 1
    end
    self.player:Attacked(val)
end

function PlayerItem_Sacrifice:OnLevelStart()
    self.modifier = PlayerAttributeModifier("damageBonus", "mul", self.physicsDamageGain)
    self.player.attribute.modifierManager:AddModifier("damageBonus", self.modifier)

    self.timerId = Main.timerManager:AddRepeatTimer(self, self.HitPlayer, 1)
end

function PlayerItem_Sacrifice:OnLevelEnd()
    self.player.attribute.modifierManager:RemoveModifier("damageBonus", self.modifier)

    Main.timerManager:CancelTimer(self.timerId)
end

function PlayerItem_Sacrifice.GetDesc_Static()
    return string.format(Main.localizationMgr:GetLocalizationText(122), 2, 2)--"伤害*2，但是会受到血量上限*0.01每秒的伤害。"
end

function PlayerItem_Sacrifice:GetDesc()
    return string.format(Main.localizationMgr:GetLocalizationText(122), self.physicsDamageGain, 2) --"伤害*" .. tostring(self.physicsDamageGain) .. ",但是会受到血量上限*0.01每秒的伤害。"
end

return PlayerItem_Sacrifice