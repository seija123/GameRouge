local MonsterBehaviour = require("Character.Monster.MonsterBehaviour.MonsterBehaviour")
local UnityGameObjectLoader = require("Tools.UnityGameObjectLoader")
local MonsterBulletClass = require("Character.Monster.MonsterBullet.MonsterBullet")

local ctor = function(self, monster)
    self._base._ctor(self, monster)
    self.monster = monster
    self.state = "idel"

    self.currentTime = 0
    self.sprintTarget = CS.UnityEngine.Vector3.zero

    self.updateTimeInterval = 0.05

    self.oldSpeed = 4
end

local SprintMonsterBehaviour = Class(MonsterBehaviour, ctor)

--override
function SprintMonsterBehaviour:SetData(data)
    self.data = data
    self.attackTime = data["attackTime"]
    self.endAttackTime = data["endAttackTime"]
    self.attackRange = data["attackRange"]

    self.attackSound = data["attackSound"]
end

--override
function SprintMonsterBehaviour:Update()
    local player = GetPlayer()
    if player == nil or GetPlayer():IsDied() then
        return
    end

    if self.state == "idel" then
        self.currentTime = self.currentTime + self.updateTimeInterval --CS.UnityEngine.Time.deltaTime
        if self.currentTime >= self.updateTimeInterval * 2 then
            self:SetState("moveToPlayer")
        end
    elseif self.state == "moveToPlayer" then
        self:MoveToPlayerUpdate()
    elseif self.state == "attackReady" then
        self:AttackReadyUpdate()
    elseif self.state == "attacking" then
        self:AttackingUpdate()
    elseif self.state == "idel2" then
        self.currentTime = self.currentTime + self.updateTimeInterval --CS.UnityEngine.Time.deltaTime
        if self.currentTime >= 0.8 then
            self:SetState("moveToPlayer")
        end
    end
end

--override
function SprintMonsterBehaviour:SetState(state)
    if self.isFreezed then
        return
    end

    self.state = state
    if self.state == "idel" then
        self.currentTime = 0
        self.monster.animCtrl:SetAnim("idel")
        self.isCanCtrled = true
        --重置速度
        self.monster.speed = self.oldSpeed
        self.monster.moveComponent.speed = self.monster.speed
    elseif self.state == "moveToPlayer" then
        self.monster.animCtrl:SetAnim("run")
        self.monster.moveComponent:MoveTo(GetPlayer().bind.transform.position, self.attackRange)
        self.monster.moveComponent.onMoveEnd = function ()
            self:OnMoveToPlayerEnd()
        end
    elseif self.state == "attackReady" then
        self.isCanCtrled = false
        self.currentTime = 0
        self.monster.animCtrl:SetAnim("sprint_ready")
        self.monster.bind.transform:LookAt(self.sprintTarget)
    elseif self.state == "attacking" then
        self.oldSpeed = self.monster.speed
        self.currentTime = 0
        self.monster.animCtrl:SetAnim("sprint")
        self.sprintTarget = GetPlayer().bind.transform.position

        local moveDir = (self.sprintTarget - self.monster.bind.transform.position).normalized
        self.monster.moveComponent:MoveTo(moveDir * 10 , 0.2)
        self.monster.moveComponent.speed = self.monster.speed * 1.5
        self.monster.moveComponent.onMoveEnd = function ()
            self:OnMoveToPlayerEnd()
        end

        self.monster.bind.transform:LookAt(self.sprintTarget)
    elseif self.state == "idel2" then
        self.currentTime = 0
        self.monster.animCtrl:SetAnim("idel")
        --重置速度
        self.monster.speed = self.oldSpeed
        self.monster.moveComponent.speed = self.monster.speed
        self.isCanCtrled = true
    end
end

function SprintMonsterBehaviour:AttackReadyUpdate()
    self.currentTime = self.currentTime + self.updateTimeInterval --CS.UnityEngine.Time.deltaTime
    if self.currentTime < self.attackTime then
        return
    end
    self:SetState("attacking")

    if self.attackSound then
        Main.gameSound:PlaySound(self.attackSound)
    end

end

function SprintMonsterBehaviour:AttackingUpdate()
    --冲刺的时间
    self.currentTime = self.currentTime + self.updateTimeInterval --CS.UnityEngine.Time.deltaTime
    if self.currentTime > self.endAttackTime then
        self:SetState("idel2")
        return
    end

    --撞到玩家造成伤害并且进入idel
    if CS.UnityEngine.Vector3.Distance(self.monster.bind.transform.position, GetPlayer().bind.transform.position) <= 1.2 then
        GetPlayer():Attacked(self.monster.damage, self.monster)
        self:SetState("idel2")
        return
    end
end

--override
function SprintMonsterBehaviour:OnMoveToPlayerEnd()
    local monsterPos = self.monster.bind.transform.position
    local playerPos = GetPlayer().bind.transform.position
    if CS.UnityEngine.Vector3.Distance(monsterPos, playerPos) <= self.attackRange then
        self:SetState("attackReady")
    else
        self:SetState("moveToPlayer")
    end
end

--override
function SprintMonsterBehaviour:MoveToPlayerUpdateOld()
    if not self.canRun then
        return
    end

    local monsterPos = self.monster.bind.transform.position
    local playerPos = GetPlayer().bind.transform.position

    if CS.UnityEngine.Vector3.Distance(monsterPos, playerPos) <= self.attackRange then
        self:SetState("attackReady")
        return
    end

    local moveDir = (playerPos - monsterPos).normalized
    local deltaTime = CS.UnityEngine.Time.deltaTime

    --c#对象判断是否为空
    if CS.LuaUtils.IsNull(self.monster.moveComponent) then
        return
    end

    self.monster.moveComponent:Move(moveDir * deltaTime * self.monster.speed)
    self.monster.bind.transform:LookAt(playerPos)
end


return SprintMonsterBehaviour