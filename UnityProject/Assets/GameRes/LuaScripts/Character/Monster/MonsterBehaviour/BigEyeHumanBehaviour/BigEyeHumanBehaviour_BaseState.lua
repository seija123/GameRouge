local ctor = function (self, monsterBehaviour)
    self.monsterBehaviour = monsterBehaviour
    self.currentTime = 0
end

local BigEyeBehaviour_BaseState = Class(ctor)

--virtual
function BigEyeBehaviour_BaseState:OnEnter(...)
    
end

--virtual
function BigEyeBehaviour_BaseState:OnTick(intervalTime)
    
end

--virtual
function BigEyeBehaviour_BaseState:OnExit()
    
end

--virtual
function BigEyeBehaviour_BaseState:OnDisepose()
    
end

return BigEyeBehaviour_BaseState