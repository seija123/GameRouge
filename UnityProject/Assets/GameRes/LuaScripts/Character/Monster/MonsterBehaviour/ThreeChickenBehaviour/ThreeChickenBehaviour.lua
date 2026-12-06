local MonsterBehaviourBase = require("Character.Monster.MonsterBehaviour.MonsterBehaviourBase")
local BehaviourStateEnum = require("Character.Monster.MonsterBehaviour.ThreeChickenBehaviour.BehaviourStateEnum")
local IdelStateClass = require("Character.Monster.MonsterBehaviour.ThreeChickenBehaviour.IdelState")
local RotationAttackState = require("Character.Monster.MonsterBehaviour.ThreeChickenBehaviour.RotationAttackState")
local MoveToPlayerNearState = require("Character.Monster.MonsterBehaviour.ThreeChickenBehaviour.MoveToNearPlayerState")
local StayAwayFromPlayerState = require("Character.Monster.MonsterBehaviour.ThreeChickenBehaviour.StayAwayFromPlayerState")
local ShotToPlayerState = require("Character.Monster.MonsterBehaviour.ThreeChickenBehaviour.ShotToPlayerState")
local TeleporteToNearPlayerState = require("Character.Monster.MonsterBehaviour.ThreeChickenBehaviour.TeleporteToNearPlayer")
--local AttackState = require("Character.Monster.MonsterBehaviour.ThreeChickenBehaviour.BigEyeBehaviour_AttackToPlayerState")
--local ShotState = require("Character.Monster.MonsterBehaviour.ThreeChickenBehaviour.Behaviour_ShotToPlayer")
--local SprintState = require("Character.Monster.MonsterBehaviour.ThreeChickenBehaviour.Behaviour_Sprint")
--local SummonState = require("Character.Monster.MonsterBehaviour.ThreeChickenBehaviour.Behaviour_Summon")
--local RotationAttackState = require("Character.Monster.MonsterBehaviour.ThreeChickenBehaviour.Behaviour_RotationAttack")

local ctor = function(self, monster)
    self.monster = monster
    self.updateTimeInterval = 0.1

    self.state = nil --BigEyeBehaviourState.idel --
    self.allState = {
        [BehaviourStateEnum.idel] = IdelStateClass(self),
        [BehaviourStateEnum.rotationAttack] = RotationAttackState(self),
        [BehaviourStateEnum.moveToPlayerNear] = MoveToPlayerNearState(self),
        [BehaviourStateEnum.stayAwayFromPlayer] = StayAwayFromPlayerState(self),
        [BehaviourStateEnum.shotToPlayer] = ShotToPlayerState(self),
        [BehaviourStateEnum.teleporteToNearPlayer] = TeleporteToNearPlayerState(self),
    }
    self.currentState = nil
end

local ThreeChickenBehaviour = Class(MonsterBehaviourBase, ctor)

--override
function ThreeChickenBehaviour:SetData(data)
    self._base.SetData(self, data)
    self.data = data
    self.attackTime = data["attackTime"]
    self.endAttackTime = data["endAttackTime"]
    self.attackRange = data["attackRange"] or 4.5
    self.attackSound = data["attackSound"]
end

--override
function ThreeChickenBehaviour:OnEnable()
    self:SetCurrentState(BehaviourStateEnum.idel)
end

--override
function ThreeChickenBehaviour:Update()
    if self.currentState == nil or self.monster:IsDied() then
        return
    end
    --print("[Test!!!]" .. self.state .. " OnTick")
    self.currentState:OnTick(self.updateTimeInterval)
end

--override
function ThreeChickenBehaviour:OnEnd()
    if self.currentState ~= nil then
        self.currentState:OnExit()
    end
    for k, v in pairs(self.allState) do
        v:OnDisepose()
    end
end

function ThreeChickenBehaviour:SetCurrentState(stateName, ...)
    --if stateName == self.state then
    --    PrintWarring("[ThreeChickenBehaviour:SetCurrentState]" .. stateName .. " is Repeat enter！！！")
    --end

    local state = self.allState[stateName]
    if state == nil then
        error("[ThreeChickenBehaviour:SetCurrentState] " .. tostring(stateName) .. "is not existed")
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

function ThreeChickenBehaviour:SetAnim(animName)
    self.monster.animCtrl:SetAnim(animName)
end

function ThreeChickenBehaviour:AddAnimEventListener(eventName, luaDelegate)
    self.monster.animCtrl:AddEvent(eventName, luaDelegate)
end

function ThreeChickenBehaviour:LookAtTarget(target)
    local pos = target.bind.transform.position
    self.monster.bind.transform.forward = pos - self.monster.bind.transform.position
    --self.monster.bind.transform:LookAt(pos)
    local rotation = self.monster.bind.transform.eulerAngles
    self.monster.bind.transform.eulerAngles = CS.UnityEngine.Vector3(0, rotation.y, 0)
    --self.monster.bind.transform.forward = pos - self.monster.bind.transform.position
end

function ThreeChickenBehaviour:IsPlayerInAttackRange()
    local player = GetPlayer()
    if player:IsDied() then
        return false
    end
    
    local attackRange = self.attackRange
    local playerPos = player.bind.transform.position
    local monsterPos = self.monster.bind.transform.position
    if CS.UnityEngine.Vector3.Distance(playerPos, monsterPos) <= attackRange then
        return true
    end

    return false
end

return ThreeChickenBehaviour
