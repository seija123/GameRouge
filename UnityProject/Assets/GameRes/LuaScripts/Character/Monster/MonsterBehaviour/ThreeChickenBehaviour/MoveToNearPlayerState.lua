local BehaviourState = require("Character.Monster.MonsterBehaviour.ThreeChickenBehaviour.BehaviourStateEnum")
local BehaviourStateBase = require("Character.Monster.MonsterBehaviour.ThreeChickenBehaviour.StateBase")

local ctor = function (self, monsterBehaviour)
    self.monsterBehaviour = monsterBehaviour
    self.currentTime = 0

    self.maxMoveTime = 3 --最多移动这些时间，因为没有做寻路的关系所以有可能卡住boss移动，过了这三秒直接进入idel进行其他决策！
end

local MoveToNearPlayerState = Class(BehaviourStateBase, ctor)


function MoveToNearPlayerState:OnEnter(...)
    local data = {...}
    self.monsterBehaviour:SetAnim("Armature|Run")
    self:StartMove()
end

function MoveToNearPlayerState:StartMove()
    local moveComponent = self.monsterBehaviour.monster.moveComponent
    local monsterTrans = self.monsterBehaviour.monster.bind.transform
    local nearVec = (monsterTrans.position - GetPlayer().bind.transform.position).normalized
    local attackRange = self.monsterBehaviour.attackRange
    nearVec = CS.UnityEngine.Quaternion.AngleAxis(math.random(-90, 90), CS.UnityEngine.Vector3.up) * nearVec * math.random(math.floor(attackRange * 0.5),math.floor(attackRange))
    local targetPos = GetPlayer().bind.transform.position + nearVec
    targetPos = SetPositionInSceneRange(targetPos)

    moveComponent:MoveTo(targetPos, 0.1)
    moveComponent.onMoveEnd = function()
        self:OnMoveEnd()
    end
end

function MoveToNearPlayerState:OnMoveEnd()
    self.monsterBehaviour:SetCurrentState(BehaviourState.idel)
    self.monsterBehaviour.monster.moveComponent:StopMove()
    self.currentTime = 0
end

function MoveToNearPlayerState:OnTick(intervalTime)
    self.currentTime = self.currentTime + intervalTime
    if self.currentTime < self.maxMoveTime then
        return
    end
    self:OnMoveEnd()
end

function MoveToNearPlayerState:OnExit()
    self.monsterBehaviour.monster.moveComponent:StopMove()
    self.monsterBehaviour.monster.moveComponent.onMoveEnd = nil
    self.currentTime = 0
    self.idelTime = 0
end

return MoveToNearPlayerState
