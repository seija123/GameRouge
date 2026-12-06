local BehaviourState = require("Character.Monster.MonsterBehaviour.ThreeChickenBehaviour.BehaviourStateEnum")
local BehaviourStateBase = require("Character.Monster.MonsterBehaviour.ThreeChickenBehaviour.StateBase")

local ctor = function (self, monsterBehaviour)
    self.monsterBehaviour = monsterBehaviour
    self.currentTime = 0
    self.idelTime = 0
    self.rotationAttackCD = 10
    self.lastRotationAttackTime = 0
end

local IdelState = Class(BehaviourStateBase, ctor)


function IdelState:OnEnter(...)
    local data = {...}
    self.idelTime = data.idelTime or (math.random() * 0.5)

    self.monsterBehaviour:SetAnim("Armature|Idel")
end

function IdelState:OnTick(intervalTime)
    self.currentTime = self.currentTime + intervalTime
    if self.idelTime > self.currentTime then
        return
    end
    self:RandomEnterNextState()
    --BehaviourState.rotationAttack
    --self.monsterBehaviour:SetCurrentState(BehaviourState.moveToPlayerNear)
end

function IdelState:RandomEnterNextState()
    --满足攻击范围的话优先攻击
    if self.monsterBehaviour:IsPlayerInAttackRange() then
        if self:IsPlayerTooNear() and math.random() < 0.5 then --太近了有百分之50的概率远离玩家。
            self.monsterBehaviour:SetCurrentState(BehaviourState.stayAwayFromPlayer)
        else --直接攻击！！！
            self:EnterAttackState()
        end
    else
        if self:IsPlayerTooFarAwayFromPlayer() then
            --传送！！！
            self.monsterBehaviour:SetCurrentState(BehaviourState.teleporteToNearPlayer)
        else
            self.monsterBehaviour:SetCurrentState(BehaviourState.moveToPlayerNear)
        end
    end
end

function IdelState:EnterAttackState()
    if math.random() < 0.3 and not self:IsRotationAttackInCD() then
        self.monsterBehaviour:SetCurrentState(BehaviourState.rotationAttack)
    else
        self.monsterBehaviour:SetCurrentState(BehaviourState.shotToPlayer)
    end
    
end

--旋转攻击给个cd！！！
function IdelState:IsRotationAttackInCD()
    return self.rotationAttackCD + self.lastRotationAttackTime >= CS.UnityEngine.Time.realtimeSinceStartup
end

--玩家太近了！！！
function IdelState:IsPlayerTooNear()
    return CS.UnityEngine.Vector3.Distance(self.monsterBehaviour.monster.bind.transform.position, GetPlayer().bind.transform.position) <= 1
end

--玩家太远了！
function IdelState:IsPlayerTooFarAwayFromPlayer()
    return CS.UnityEngine.Vector3.Distance(
            self.monsterBehaviour.monster.bind.transform.position, 
            GetPlayer().bind.transform.position) 
            >= self.monsterBehaviour.attackRange * 1.5
end

function IdelState:OnExit()
    self.currentTime = 0
    self.idelTime = 0
end

return IdelState
