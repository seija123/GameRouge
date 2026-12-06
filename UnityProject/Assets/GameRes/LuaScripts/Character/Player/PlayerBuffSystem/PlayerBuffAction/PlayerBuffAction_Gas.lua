local PlayerBuffActionBase = require("Character.Player.PlayerBuffSystem.PlayerBuffAction.PlayerBuffActionBase")

local function ctor(self, buff)
    self.damageInterval = 0.2
    self.damage = 2
    self.currentTime = 0

    self.instigator = nil
end

local PlayerBuffAction_Gas = Class(PlayerBuffActionBase, ctor)

--override
function PlayerBuffAction_Gas:OnInitData(data)
    self.instigator = data.instigator
    self.damageInterval = data.damageInterval
    self.damage = data.damage
end

--override
function PlayerBuffAction_Gas:OnAdd(player)
    
end

--override
function PlayerBuffAction_Gas:OnExcute(player)
    self.currentTime = self.currentTime + CS.UnityEngine.Time.deltaTime
    if self.currentTime <= self.damageInterval then
        return
    end
    self.currentTime = 0
    local damage = player:GetMaxHealth() * self.damage / 100
    damage = math.max(damage, 1)
    player:ModifyHp(-damage, self.instigator)
end

--override
function PlayerBuffAction_Gas:OnRemove(player)
    
end

return PlayerBuffAction_Gas