local BehaviourState = require("Character.Monster.MonsterBehaviour.BigEyeHumanBehaviour.BigEyeBehaviourState")
local BehaviourStateBase = require("Character.Monster.MonsterBehaviour.BigEyeHumanBehaviour.BigEyeHumanBehaviour_BaseState")

local ctor = function (self, monsterBehaviour)
    self.monsterBehaviour = monsterBehaviour
    self.currentTime = 0
    self.idelTime = 0
end

local BigEyeBehaviour_Idel = Class(BehaviourStateBase, ctor)


--一开始的时候就一直追踪玩家好了！
function BigEyeBehaviour_Idel:OnEnter(...)
    local data = {...}
    self.idelTime = data.idelTime

    if self.idelTime == nil then
        self.idelTime = math.random() + math.random()
    end

    self.monsterBehaviour:SetAnim("sk|idel")
end

function BigEyeBehaviour_Idel:OnTick(intervalTime)
    self.currentTime = self.currentTime + intervalTime
    if self.idelTime > self.currentTime then
        return
    end

    self.monsterBehaviour:SetCurrentState(BehaviourState.runToPlayer)
end

function BigEyeBehaviour_Idel:OnExit()
    self.currentTime = 0
    self.idelTime = 0
end

return BigEyeBehaviour_Idel
