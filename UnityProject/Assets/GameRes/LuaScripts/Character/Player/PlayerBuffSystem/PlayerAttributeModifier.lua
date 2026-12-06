
local function ctor(self, attributeName, operator, val)
    self.attributeName = attributeName
    self.operator = operator -- Add 加 Mul 乘 Set 设置
    self.val = val
end

local PlayerAttributeModifier = Class(ctor)

function PlayerAttributeModifier:IsVaild()

end

function PlayerAttributeModifier:CalculateResult(val)
    if self.operator == "add" then
        return val + self.val
    elseif self.operator == "mul" then
        return val * self.val
    elseif self.operator == "mulAdd" then
        return val * self.val + val
    elseif self.operator == "set" then
        return self.val
    end
    return val
end

function PlayerAttributeModifier:GetDesc()
    local desc = ""

    return desc
end 

return PlayerAttributeModifier
