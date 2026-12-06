
local function ctor(self, player)
    self.player = player

    local playerRegeneration = self.player.attribute:GetAttrValWithModifiers("regeneration")
    self.regenerationTimerId = Main.timerManager:AddRepeatTimer(self, self.Regenerate, self:get_hp_regeneration_timer(playerRegeneration))
    
    self.player.attribute.onAttributeChanged:Add(self, self.OnPlayerRegenerationAttributeChanged)
end

local PlayerRegeneration = Class(ctor)

function PlayerRegeneration:get_hp_regeneration_timer(hp_regen)
    if hp_regen <= 0 then
        return 99.0
    end

    local timer_duration = 5.0 / (1.0 + (math.abs(hp_regen - 1) / 2.25))
    return timer_duration
end

function PlayerRegeneration:OnPlayerRegenerationAttributeChanged(attrName, val, reason)
    if attrName == "regeneration" then
        Main.timerManager:CancelTimer(self.regenerationTimerId)
        local playerRegeneration = val--self.player.attribute:GetAttrVal("regeneration")
        self.regenerationTimerId = Main.timerManager:AddRepeatTimer(self, self.Regenerate, self:get_hp_regeneration_timer(playerRegeneration))
    end
end

-- 自动回血
function PlayerRegeneration:Regenerate()
    local hp = 1  
    self.player:ModifyHp(hp)
end

function PlayerRegeneration:Dispose()
    Main.timerManager:CancelTimer(self.regenerationTimerId)
end

return PlayerRegeneration