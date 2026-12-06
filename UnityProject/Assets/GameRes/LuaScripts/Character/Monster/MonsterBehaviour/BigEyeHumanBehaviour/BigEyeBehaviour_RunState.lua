local BehaviourStateBase = require("Character.Monster.MonsterBehaviour.BigEyeHumanBehaviour.BigEyeHumanBehaviour_BaseState")
local BehaviourState = require("Character.Monster.MonsterBehaviour.BigEyeHumanBehaviour.BigEyeBehaviourState")


local ctor = function (self, monsterBehaviour)
    self.monsterBehaviour = monsterBehaviour
    self.currentTime = 0
    self.nextState = BehaviourState.attackToPlayer
end

local BigEyeBehaviour_Run = Class(BehaviourStateBase, ctor)

local nextStates = {
    BehaviourState.attackToPlayer,
    BehaviourState.sprintToPlayer,
    BehaviourState.shotToPlayer,
    BehaviourState.summon,
    BehaviourState.rotationAttack
}

--override
function BigEyeBehaviour_Run:OnEnter(...)
    self.monsterBehaviour:SetAnim("sk|run")
    self.monsterBehaviour:LookAtTarget(GetPlayer())
    self.nextState = nextStates[math.random(#nextStates)]

    if self.nextState == BehaviourState.attackToPlayer or self.nextState == BehaviourState.rotationAttack then
        local moveComponent = self.monsterBehaviour.monster.moveComponent
        moveComponent:MoveToTarget(GetPlayer().bind, self.monsterBehaviour.attackRange - 0.5)
        moveComponent.onMoveEnd = function()
            self:OnMoveToPlayerEnd()
        end
    else--if self.nextState == BehaviourState.shotToPlayer then
        local moveComponent = self.monsterBehaviour.monster.moveComponent
        moveComponent:MoveToTarget(GetPlayer().bind, 5)
        moveComponent.onMoveEnd = function()
            self:OnMoveToPlayerEnd()
        end
    end
    
end

function BigEyeBehaviour_Run:OnMoveToPlayerEnd()
    --if self.nextState == BehaviourState.attackToPlayer then
    --    self.monsterBehaviour:SetCurrentState(self.nextState)
    --end
    --好像都是跑到位置就攻击了。
    self.monsterBehaviour:SetCurrentState(self.nextState)
end

--override
function BigEyeBehaviour_Run:OnTick(intervalTime)
    self.currentTime = self.currentTime + intervalTime
    if self.nextState == BehaviourState.attackToPlayer then
        --老追不上
        if self.currentTime >= math.random(2, 4) then
            self.monsterBehaviour:SetCurrentState(BehaviourState.shotToPlayer)
        end
    end
end

--override
function BigEyeBehaviour_Run:OnExit()
    self.currentTime = 0
    self.nextState = BehaviourState.attackToPlayer
    self.monsterBehaviour.monster.moveComponent:StopMove()
    self.monsterBehaviour.monster.moveComponent.onMoveEnd = nil
end

return BigEyeBehaviour_Run