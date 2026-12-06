local BehaviourState = require("Character.Monster.MonsterBehaviour.BigEyeHumanBehaviour.BigEyeBehaviourState")
local BehaviourStateBase = require("Character.Monster.MonsterBehaviour.BigEyeHumanBehaviour.BigEyeHumanBehaviour_BaseState")
local LuaDelegate = require("Tools.LuaDelegate")

local ctor = function (self, monsterBehaviour)
    self.monsterBehaviour = monsterBehaviour
    self.currentTime = 0

    self.targetPos = nil

    self.isSprinting = false
    self.sprintTime = 3
    self.currentTime = 0

    self.oldSpeed = 0
end

local BigEyeBehaviour_Sprint = Class(BehaviourStateBase, ctor)


--一开始的时候就一直追踪玩家好了！
function BigEyeBehaviour_Sprint:OnEnter(...)
    self.monsterBehaviour:SetAnim("sk|sprintReady")
    self.monsterBehaviour:AddAnimEventListener("sprintReadyEnd", LuaDelegate(self, self.OnSprintReadyEnd))
    self.monsterBehaviour:LookAtTarget(GetPlayer())
    self.targetPos = GetPlayer().bind.transform.position
end

function BigEyeBehaviour_Sprint:OnSprintReadyEnd()
    self.monsterBehaviour:SetAnim("sk|sprint")
    local moveComponent = self.monsterBehaviour.monster.moveComponent
    self.oldSpeed = moveComponent.speed
    moveComponent.speed = moveComponent.speed * 2
    moveComponent.onMoveEnd = function()
        self:OnSprintEnd()
    end

    local targetPos = self.targetPos
    local moveDir = (targetPos - self.monsterBehaviour.monster.bind.transform.position).normalized
    moveComponent:MoveTo(moveDir * 8 , 0.2)
    
    self.isSprinting = true
end

function BigEyeBehaviour_Sprint:OnSprintEnd()
    local moveComponent = self.monsterBehaviour.monster.moveComponent
    moveComponent.speed = self.oldSpeed
    moveComponent:StopMove()
    self.monsterBehaviour:SetCurrentState(BehaviourState.idel)
    self.isSprinting = false
end

function BigEyeBehaviour_Sprint:OnTick(intervalTime)
    if not self.isSprinting then
        --self.monsterBehaviour:LookAtTarget(GetPlayer())
        return
    end

    --撞到玩家造成伤害并且进入idel
    if self:IsPlayInAttackRange() then
        GetPlayer():Attacked(self.monsterBehaviour.monster.damage, self.monsterBehaviour.monster)
        self:OnSprintEnd()
        return
    end
    --超时
    self.currentTime = self.currentTime + intervalTime
    if self.currentTime >= self.sprintTime then
        self.currentTime = 0
        self:OnSprintEnd()
        return
    end

    --有bug还是算了。。。
    --速度越来越快
    --self.monsterBehaviour.monster.moveComponent.speed = self.monsterBehaviour.monster.moveComponent.speed + intervalTime * 10
end

function BigEyeBehaviour_Sprint:IsPlayInAttackRange()
    local player = GetPlayer()
    if player:IsDied() then
        return false
    end
    
    local attackRange = 1.5 --self.monsterBehaviour.attackRange
    local playerPos = player.bind.transform.position
    local monsterPos = self.monsterBehaviour.monster.bind.transform.position
    local monsterForwardDir = self.monsterBehaviour.monster.bind.transform.forward
    local monsterToPlayerDir = playerPos - monsterPos
    if CS.UnityEngine.Vector3.Distance(playerPos, monsterPos) <= attackRange and
        CS.UnityEngine.Vector3.Angle(monsterForwardDir, monsterToPlayerDir) <= 60 then
        return true
    end

    return false
end

function BigEyeBehaviour_Sprint:OnExit()
    self.currentTime = 0
    self.monsterBehaviour.monster.moveComponent.speed = self.oldSpeed
    self.monsterBehaviour.monster.moveComponent:StopMove()
    self.monsterBehaviour.monster.moveComponent.onMoveEnd = nil
end

return BigEyeBehaviour_Sprint
