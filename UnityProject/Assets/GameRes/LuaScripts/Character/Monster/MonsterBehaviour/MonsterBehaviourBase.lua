--怪物行为的基类。

local ctor = function(self, monster)
    self.monster = monster

    self.state = "idel"  -- idel, moveToPlayer, attack, 

    self.data = nil

end

local MonsterBehaviourBase = Class(ctor)

--virtual
function MonsterBehaviourBase:SetData(data)
    self.data = data
end

--virtual
function MonsterBehaviourBase:OnEnable()
    
end

--virtual
function MonsterBehaviourBase:Update()
    
end

--virtual
function MonsterBehaviourBase:SetState(state)

end

--virtual
function MonsterBehaviourBase:OnEnd()
    
end

return MonsterBehaviourBase