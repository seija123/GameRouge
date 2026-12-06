local BigEyeBehaviourStateBase = require("Character.Monster.MonsterBehaviour.BigEyeHumanBehaviour.BigEyeHumanBehaviour_BaseState")
local LuaDelegate = require("Tools.LuaDelegate")
local BigEyeBehaviourState = require("Character.Monster.MonsterBehaviour.BigEyeHumanBehaviour.BigEyeBehaviourState")

local ctor = function(self, monsterBehaviour)
    self.monsterBehaviour = monsterBehaviour
    self.monsterBehaviour:AddAnimEventListener("AttackEnd", LuaDelegate(self, self.OnAttackAnimEnd))
end

local BigEyeBehaviour_AttackToPlayer = Class(BigEyeBehaviourStateBase, ctor)

--virtual
function BigEyeBehaviour_AttackToPlayer:OnEnter(...)
    self.monsterBehaviour:SetAnim("sk|Attack")
    self.monsterBehaviour:LookAtTarget(GetPlayer())
end

function BigEyeBehaviour_AttackToPlayer:IsPlayInAttackRange()
    local player = GetPlayer()
    if player:IsDied() then
        return false
    end
    
    local attackRange = self.monsterBehaviour.attackRange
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

function BigEyeBehaviour_AttackToPlayer:OnAttackAnimEnd()
    local player = GetPlayer()
    if self:IsPlayInAttackRange() then
        GetPlayer():Attacked(self.monsterBehaviour.monster.damage)
    end
    
    self.monsterBehaviour:SetCurrentState(BigEyeBehaviourState.idel)
    return
end

--virtual
function BigEyeBehaviour_AttackToPlayer:OnTick(intervalTime)
    
end

--virtual
function BigEyeBehaviour_AttackToPlayer:OnExit()
    
end

--virtual
function BigEyeBehaviour_AttackToPlayer:OnDisepose()
    
end

return BigEyeBehaviour_AttackToPlayer