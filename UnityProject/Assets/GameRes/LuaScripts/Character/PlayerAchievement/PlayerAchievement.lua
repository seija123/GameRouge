--以后估计可能会接入成就sdk什么的，相关逻辑聚集在这边吧！
local ctor = function (self)
    self.playerMaxDamage = 0
    self.killedMonsterCount = 0
    self.allGotCoin = 0
end

local PlayerAchievement = Class(ctor)

function PlayerAchievement:SetAchievementValue(name, value)
    if self[name] >= value then
        return
    end
    self[name] = value
end

function PlayerAchievement:ResetAll()
    self.playerMaxDamage = 0
    self.killedMonsterCount = 0
    self.allGotCoin = 0
end

return PlayerAchievement
