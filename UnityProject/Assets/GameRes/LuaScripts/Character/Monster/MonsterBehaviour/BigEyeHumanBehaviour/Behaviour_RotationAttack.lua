local BehaviourStateBase = require("Character.Monster.MonsterBehaviour.BigEyeHumanBehaviour.BigEyeBehaviour_AttackToPlayerState")
local LuaDelegate        = require("Tools.LuaDelegate")
local BigEyeBehaviourState = require("Character.Monster.MonsterBehaviour.BigEyeHumanBehaviour.BigEyeBehaviourState")

local ctor = function (self, monsterBehaviour)
    self.monsterBehaviour = monsterBehaviour
    self.attackIntervalTime = 0.5
    self.attackCount = 10
    self.count = 0
    self.currentTime = 0

    self.isRotating = false
    
    self.oldSpeed = 0
end

local Behaviour_RotationAttack = Class(BehaviourStateBase, ctor)


function Behaviour_RotationAttack:OnEnter(...)
    self.isRotating = false
    --sk|rotationAttackReady
    self.monsterBehaviour:SetAnim("sk|rotationAttackReady")
    self.monsterBehaviour:AddAnimEventListener("rotationAttackReady", LuaDelegate(self, self.OnReadyed))
end

function Behaviour_RotationAttack:OnReadyed()
    self.isRotating = true
    self.monsterBehaviour:SetAnim("sk|rotationAttack")
    self.monsterBehaviour.monster.moveComponent:MoveToTarget(GetPlayer().bind, 0.5)
    self.monsterBehaviour.monster.moveComponent.speed = self.monsterBehaviour.monster.moveComponent.speed * 0.5
end

function Behaviour_RotationAttack:OnTick(intervalTime)
    if not self.isRotating then
        return
    end

    self.currentTime = self.currentTime + intervalTime
    if self.currentTime < self.attackIntervalTime then
        return
    end
    self.currentTime = 0
    if self:IsPlayerInAttackRange() then
       GetPlayer():Attacked(self.monsterBehaviour.monster.damage * 0.5) 
    end

    self.count = self.count + 1
    if self.count >= self.attackCount then
        self.monsterBehaviour:SetCurrentState(BigEyeBehaviourState.idel)
        return
    end

end

function Behaviour_RotationAttack:IsPlayerInAttackRange()
    local player = GetPlayer()
    if player:IsDied() then
        return false
    end
    
    local attackRange = self.monsterBehaviour.attackRange
    local playerPos = player.bind.transform.position
    local monsterPos = self.monsterBehaviour.monster.bind.transform.position
    if CS.UnityEngine.Vector3.Distance(playerPos, monsterPos) <= attackRange then
        return true
    end

    return false
end

function Behaviour_RotationAttack:OnExit()
    self.count = 0
    self.monsterBehaviour.monster.moveComponent:StopMove()
    self.monsterBehaviour.monster.moveComponent.onMoveEnd = nil
    self.monsterBehaviour.monster.moveComponent.speed = self.monsterBehaviour.monster.moveComponent.speed * 2
    self.monsterBehaviour:AddAnimEventListener("rotationAttackReady", nil)
end

return Behaviour_RotationAttack
