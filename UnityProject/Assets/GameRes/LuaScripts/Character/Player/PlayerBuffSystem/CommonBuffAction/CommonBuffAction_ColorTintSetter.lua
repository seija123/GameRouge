local CommonBuffActionBase = require("Character.Player.PlayerBuffSystem.CommonBuffAction.CommonBuffActionBase")

local function ctor(self, buff)
    self.color = nil
    self.monsterColorTintId = nil
end

local CommonBuffAction_ColorTintSetter = Class(CommonBuffActionBase, ctor)

--override
function CommonBuffAction_ColorTintSetter:OnInitData(data)
    local color = data.color
    self.color = CS.UnityEngine.Color(color.r, color.g, color.b)
end

function CommonBuffAction_ColorTintSetter:OnAdd(character)
    self.monsterColorTintId = character:SetColorTintEffect(self.color)
end

function CommonBuffAction_ColorTintSetter:OnExtend(character)

end

function CommonBuffAction_ColorTintSetter:OnRemove(character)
    character:RemoveColorTintEffect(self.monsterColorTintId)
end

return CommonBuffAction_ColorTintSetter