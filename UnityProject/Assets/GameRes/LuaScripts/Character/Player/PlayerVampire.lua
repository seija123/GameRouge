local Time = CS.UnityEngine.Time

local function ctor(self, player)
    self.player = player
    self.healTime = Time.time
end

local PlayerVampire = Class(ctor)

function PlayerVampire:Vampire()
    --0.05s的cd
    if Time.time < self.healTime + 0.05 then
        return
    end

    local vampireChance = self.player.attribute:GetAttrVal("vampire") * 0.5
    if math.random() <= vampireChance then
        self.player:ModifyHp(math.max(self.player:GetMaxHealth() * 0.02, 1))
        self.healTime = Time.time
    end
end

return PlayerVampire