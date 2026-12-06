local MonsterBuffActionBase = require("Character.Player.PlayerBuffSystem.MonsterBuffAction.MonsterBuffActionBase")

local ctor = function (self, buff)
    self.factor = 1
    self.attrName = ""
end

local MonsterBuffAction_AttrMuller = Class(MonsterBuffActionBase, ctor)

function MonsterBuffAction_AttrMuller:OnInitData(data)
    self.factor = data["factor"] or 1
    self.attrName = data["attrName"] or ""
end

function MonsterBuffAction_AttrMuller:OnAdd(monster)
    monster[self.attrName] = monster[self.attrName] * self.factor
end

function MonsterBuffAction_AttrMuller:OnRemove(monster)
    monster[self.attrName] = monster[self.attrName] / self.factor
end

return MonsterBuffAction_AttrMuller