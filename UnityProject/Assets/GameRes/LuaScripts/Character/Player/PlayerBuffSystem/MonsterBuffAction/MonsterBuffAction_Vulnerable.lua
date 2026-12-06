local MonsterBuffActionBase = require("Character.Player.PlayerBuffSystem.MonsterBuffAction.MonsterBuffActionBase")

local function ctor(self, buff)
    self.buff = buff
    self.tagId = nil
    self.onMonsterAttackedEventID = nil
end

local MonsterBuffAction_Vulnerable = Class(MonsterBuffActionBase, ctor)

function MonsterBuffAction_Vulnerable:IsCanAdd(monster)
    return not monster.buffManager:HasTag("Vulnerable")
end

function MonsterBuffAction_Vulnerable:OnAdd(monster)
    self.tagId = monster.buffManager:AddTag("Vulnerable")
    self.onMonsterAttackedEventID = monster.onAttacked:Add(self, self.OnMonsterAttacked)
end

function MonsterBuffAction_Vulnerable:OnExtend(monster)
    if monster.buffManager:HasTag("Vulnerable") then
        return  
    end
    self:OnAdd(monster)
end

function MonsterBuffAction_Vulnerable:OnMonsterAttacked(monster, damage)
    monster.onAttacked:Remove(self.onMonsterAttackedEventID)
    monster.buffManager:RemoveTag(self.tagId)
end

function MonsterBuffAction_Vulnerable:OnRemove(monster)
    monster.buffManager:RemoveTag(self.tagId)
end

return MonsterBuffAction_Vulnerable