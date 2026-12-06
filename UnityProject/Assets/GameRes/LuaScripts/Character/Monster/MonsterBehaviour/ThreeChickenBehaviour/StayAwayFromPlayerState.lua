local BehaviourState = require("Character.Monster.MonsterBehaviour.ThreeChickenBehaviour.BehaviourStateEnum")
local BehaviourStateBase = require("Character.Monster.MonsterBehaviour.ThreeChickenBehaviour.StateBase")

local ctor = function (self, monsterBehaviour)
    self.monsterBehaviour = monsterBehaviour
    self.currentTime = 0

    self.maxMoveTime = 2 --最多移动这些时间，因为没有做寻路的关系所以有可能卡住boss移动，过了这三秒直接进入idel进行其他决策！
end

local StayAwayFromPlayerState = Class(BehaviourStateBase, ctor)


function StayAwayFromPlayerState:OnEnter(...)
    local data = {...}
    self.monsterBehaviour:SetAnim("Armature|Run")
    self:StartMove()
end

--好像跟靠近玩家差不太多的！，就一个距离不一样的。先这样！
function StayAwayFromPlayerState:StartMove()
    local moveComponent = self.monsterBehaviour.monster.moveComponent
    local monsterTrans = self.monsterBehaviour.monster.bind.transform
    local nearVec = (monsterTrans.position - GetPlayer().bind.transform.position).normalized
    local attackRange = self.monsterBehaviour.attackRange
    nearVec = CS.UnityEngine.Quaternion.AngleAxis(math.random(-30, 30), CS.UnityEngine.Vector3.up) * nearVec * math.random(math.floor(attackRange * 0.8),math.floor(attackRange))
    moveComponent:MoveTo(GetPlayer().bind.transform.position + nearVec, 0.1)
    moveComponent.onMoveEnd = function()
        self:OnMoveEnd()
    end
end

function StayAwayFromPlayerState:OnMoveEnd()
    self.monsterBehaviour:SetCurrentState(BehaviourState.idel)
    self.currentTime = 0
end

function StayAwayFromPlayerState:OnTick(intervalTime)
    self.currentTime = self.currentTime + intervalTime
    if self.currentTime < self.maxMoveTime then
        return
    end
    self:OnMoveEnd()
end

function StayAwayFromPlayerState:OnExit()
    self.monsterBehaviour.monster.moveComponent.onMoveEnd = nil
    self.currentTime = 0
    self.idelTime = 0
end

return StayAwayFromPlayerState
