local function ctor(self, buff)

end

local MonsterBuffActionBase = Class(ctor)

--virtual
function MonsterBuffActionBase:OnInitData(data)
    
end

--virtual  是否可以将这个buff加上去
function MonsterBuffActionBase:IsCanAdd(monster)
    return true
end

--virtual
function MonsterBuffActionBase:OnAdd(monster)
    
end

--virtual
function MonsterBuffActionBase:OnExcute(monster)
    
end

--virtual
function MonsterBuffActionBase:OnExtend(monster)
    
end

--virtual
function MonsterBuffActionBase:OnRemove(monster)
    
end

return MonsterBuffActionBase