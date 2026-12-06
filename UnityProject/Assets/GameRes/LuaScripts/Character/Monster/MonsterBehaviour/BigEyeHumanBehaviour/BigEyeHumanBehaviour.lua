local MonsterBehaviourBase = require("Character.Monster.MonsterBehaviour.MonsterBehaviourBase")
local IdelStateClass = require("Character.Monster.MonsterBehaviour.BigEyeHumanBehaviour.BigEyeBehaviour_IdelState")
local BigEyeBehaviourState = require("Character.Monster.MonsterBehaviour.BigEyeHumanBehaviour.BigEyeBehaviourState")
local AttackState = require("Character.Monster.MonsterBehaviour.BigEyeHumanBehaviour.BigEyeBehaviour_AttackToPlayerState")
local ShotState = require("Character.Monster.MonsterBehaviour.BigEyeHumanBehaviour.Behaviour_ShotToPlayer")
local SprintState = require("Character.Monster.MonsterBehaviour.BigEyeHumanBehaviour.Behaviour_Sprint")
local SummonState = require("Character.Monster.MonsterBehaviour.BigEyeHumanBehaviour.Behaviour_Summon")
local RotationAttackState = require("Character.Monster.MonsterBehaviour.BigEyeHumanBehaviour.Behaviour_RotationAttack")

local ctor = function(self, monster)
    self.monster = monster
    self.updateTimeInterval = 0.1

    self.state = nil --BigEyeBehaviourState.idel --
    self.allState = {
        [BigEyeBehaviourState.idel] = IdelStateClass(self),
        [BigEyeBehaviourState.runToPlayer] = require("Character.Monster.MonsterBehaviour.BigEyeHumanBehaviour.BigEyeBehaviour_RunState")(self),
        [BigEyeBehaviourState.attackToPlayer] =  AttackState(self),
        [BigEyeBehaviourState.shotToPlayer] = ShotState(self),
        [BigEyeBehaviourState.sprintToPlayer] = SprintState(self),
        [BigEyeBehaviourState.summon] = SummonState(self),
        [BigEyeBehaviourState.rotationAttack] = RotationAttackState(self),
    }
    self.currentState = nil
end

local BigEyeHumanBehaviour = Class(MonsterBehaviourBase, ctor)

--override
function BigEyeHumanBehaviour:SetData(data)
    self._base.SetData(self, data)
    self.data = data
    self.attackTime = data["attackTime"]
    self.endAttackTime = data["endAttackTime"]
    self.attackRange = data["attackRange"]
    self.attackSound = data["attackSound"]
    self.summonId = data["summonMonsterId"]
end

--override
function BigEyeHumanBehaviour:OnEnable()
    self:SetCurrentState(BigEyeBehaviourState.idel)
end

--override
function BigEyeHumanBehaviour:Update()
    if self.currentState == nil or self.monster:IsDied() then
        return
    end
    --print("[Test!!!]" .. self.state .. " OnTick")
    self.currentState:OnTick(self.updateTimeInterval)
end

--override
function BigEyeHumanBehaviour:OnEnd()
    for k, v in pairs(self.allState) do
        v:OnDisepose()
    end
end

function BigEyeHumanBehaviour:SetCurrentState(stateName, ...)
    --if stateName == self.state then
    --    PrintWarring("[BigEyeHumanBehaviour:SetCurrentState]" .. stateName .. " is Repeat enter！！！")
    --end

    local state = self.allState[stateName]
    if state == nil then
        error("[BigEyeHumanBehaviour:SetCurrentState] " .. tostring(stateName) .. "is not existed")
    end

    if self.currentState ~= nil then
        --print("[Test!!!]" .. self.state .. " is Exit!!!")
        self.currentState:OnExit()
    end
    self.state = stateName
    self.currentState = self.allState[stateName]
    --print("[Test!!!]" .. stateName .. " enter !!!")
    self.currentState:OnEnter(...)
end

function BigEyeHumanBehaviour:SetAnim(animName)
    self.monster.animCtrl:SetAnim(animName)
end

function BigEyeHumanBehaviour:AddAnimEventListener(eventName, luaDelegate)
    self.monster.animCtrl:AddEvent(eventName, luaDelegate)
end

function BigEyeHumanBehaviour:LookAtTarget(target)
    local pos = target.bind.transform.position
    self.monster.bind.transform.forward = pos - self.monster.bind.transform.position
    --self.monster.bind.transform:LookAt(pos)
    local rotation = self.monster.bind.transform.eulerAngles
    self.monster.bind.transform.eulerAngles = CS.UnityEngine.Vector3(0, rotation.y, 0)
    --self.monster.bind.transform.forward = pos - self.monster.bind.transform.position
end

function BigEyeHumanBehaviour:IsPlayerInAttackRange()
    local player = GetPlayer()
    if player:IsDied() then
        return false
    end
    
    local attackRange = self.monster.attackRange
    local playerPos = player.bind.transform.position
    local monsterPos = self.monster.bind.transform.position
    local monsterForwardDir = self.monster.bind.transform.forward
    local monsterToPlayerDir = playerPos - monsterPos
    if CS.UnityEngine.Vector3.Distance(playerPos, monsterPos) <= attackRange and
        CS.UnityEngine.Vector3.Angle(monsterForwardDir, monsterToPlayerDir) <= 60 then
        return true
    end

    return false
end

return BigEyeHumanBehaviour
