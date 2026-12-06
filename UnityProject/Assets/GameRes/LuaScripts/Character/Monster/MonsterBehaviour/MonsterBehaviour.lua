local VectorTool = require("Tools.LuaVectorTool")
-- 一个比较通用的怪物状态机，就是进入攻击范围就攻击

local ctor = function(self, monster)
    --print("MonsterBehaviourMachine ctor!!!!")
    self.monster = monster

    self.state = "idel"  -- idel, moveToPlayer, attack, moveToPlayerNearRandomPos
    self.isFreezed = false
    self.canRun = true

    self.currentTime = 0 --计时专用
    self.isAttacked = false

    self.attackTime = 0.8 --攻击判定时机,表里面可以设置
    self.endAttackTime = 0.8 --攻击后摇,表里面可以设置
    self.attackRange = 1.5 --攻击范围,表里面可以设置

    self.attackSound = nil

    self.updateTimeInterval = 0.1
end

local MonsterBehaviourMachine = Class(ctor)

--virtual
function MonsterBehaviourMachine:SetData(data)
    self.data = data
    self.attackTime = data["attackTime"]
    self.endAttackTime = data["endAttackTime"]
    self.attackRange = data["attackRange"]
    self.attackSound = data["attackSound"]
end

--virtual
function MonsterBehaviourMachine:OnEnable()
    
end

--virtual
function MonsterBehaviourMachine:Update()
    local player = GetPlayer()
    if player == nil or GetPlayer():IsDied() then
        return
    end

    if self.monster:IsDied() then
        return
    end

    if self.state == "idel" then
        self.currentTime = self.currentTime + self.updateTimeInterval
        if self.currentTime >= self.updateTimeInterval * 2 then
            self:SetState("moveToPlayerNearRandomPos")
        end
    elseif self.state == "moveToPlayerNearRandomPos" then
        self.currentTime = self.updateTimeInterval + self.currentTime
        if self.currentTime >= math.random(1, 2) then
            if math.random() > 0.8 then
                self:SetState("moveToPlayer")
            else
                self:SetState("moveToPlayerNearRandomPos")
            end
            self.currentTime = 0
        end

        local monsterPos = self.monster.bind.transform.position
        local playerPos = GetPlayer().bind.transform.position
        if CS.UnityEngine.Vector3.Distance(monsterPos, playerPos) <= self.attackRange + 2 then
            --self:GetMonsterMoveComponent():StopMove()
            self:SetState("moveToPlayer")
        end

    elseif self.state == "moveToPlayer" then
        self:MoveToPlayerUpdate()
    elseif self.state == "attack" then
        self:AttackUpdate()
    end
end

--virtual
function MonsterBehaviourMachine:SetState(state)
    if self.isFreezed then
        return
    end

    self.state = state
    if self.state == "idel" then
        self.currentTime = 0
        self.monster.animCtrl:SetAnim("idel")
    elseif self.state == "moveToPlayerNearRandomPos" then
        self.monster.animCtrl:SetAnim("run")
        local distance = math.random(2, 8)
        local nearVec = CS.UnityEngine.Vector3(math.sin(math.random(360)) * distance, 0, math.cos(math.sin(math.random(360)) * distance))
        self:GetMonsterMoveComponent():MoveTo(GetPlayer().bind.transform.position + nearVec, self.attackRange)
        self:GetMonsterMoveComponent().onMoveEnd = function()
            self:OnMoveToPlayerEnd()
        end
    elseif self.state == "moveToPlayer" then    
        --pass
        self.monster.animCtrl:SetAnim("run")
        self:GetMonsterMoveComponent():MoveTo(GetPlayer().bind.transform.position, self.attackRange)
        self:GetMonsterMoveComponent().onMoveEnd = function()
            self:OnMoveToPlayerEnd()
        end
    elseif self.state == "attack" then
        self.currentTime = 0   
        self.isAttacked = false
        self.monster.animCtrl:SetAnim("attack")
    end

end

function MonsterBehaviourMachine:OnMoveToPlayerEnd()
    local monsterPos = self.monster.bind.transform.position
    local playerPos = GetPlayer().bind.transform.position
    if CS.UnityEngine.Vector3.Distance(monsterPos, playerPos) <= self.attackRange then
        self:SetState("attack")
    else
        self:SetState("moveToPlayer")
    end
end

--弃用！！！
function MonsterBehaviourMachine:MoveToPlayerUpdateOld()
    if not self.canRun then
        return
    end

    local monsterPos = self.monster.bind.transform.position
    local playerPos = GetPlayer().bind.transform.position

    if CS.UnityEngine.Vector3.Distance(monsterPos, playerPos) <= self.attackRange then
        self:SetState("attack")
        return
    end

    local moveDir = (playerPos - monsterPos).normalized
    local deltaTime = CS.UnityEngine.Time.deltaTime

    --c#对象判断是否为空
    if CS.LuaUtils.IsNull(self.monster.moveComponent) then
        return
    end

    --print(self.monster.moveComponent)

    --这里有个坑好像在初始化的时候位置设置了没用还是从00点开始了。所以先进idel等几秒进追玩家试试。
    --经过测试对的！
    --移动性能好差呀，可以掉几十帧
    self:GetMonsterMoveComponent():Move(moveDir * deltaTime * self.monster.speed)
    self.monster.bind.transform:LookAt(playerPos)
end

function MonsterBehaviourMachine:MoveToPlayerUpdate()
    local deltaTime = self.updateTimeInterval 
    self.currentTime = self.currentTime + deltaTime

    if self.currentTime <= 1 then
        return
    end

    if CS.LuaUtils.IsNull(self.monster.moveComponent) then
        return
    end

    self.currentTime = 0

    --更新一下目标玩家！！！
    if math.random() < 0.1 and CS.UnityEngine.Vector3.Distance(GetPlayer().bind.transform.position, self.monster.bind.transform.position) >= self.attackRange * 2 then
        self:SetState("moveToPlayerNearRandomPos")
    else
        self:GetMonsterMoveComponent():MoveTo(GetPlayer().bind.transform.position, self.attackRange)
    end
    
end

function MonsterBehaviourMachine:AttackUpdate()
    local deltaTime = self.updateTimeInterval --CS.UnityEngine.Time.deltaTime
    self.currentTime = self.currentTime + deltaTime
    if self.currentTime >= self.attackTime and self.isAttacked == false then
        self.monster.bind.transform:LookAt(GetPlayer().bind.transform.position)
        self:CastAttack()
        self.isAttacked = true
    end

    if self.currentTime >= self.endAttackTime + self.attackTime then
        if math.random() > 0.8 then
            self:SetState("moveToPlayer")
        else
            self:SetState("moveToPlayerNearRandomPos")
        end
    end

end

--virtual
function MonsterBehaviourMachine:CastAttack()
    if self.attackSound then
        Main.gameSound:PlaySound(self.attackSound)
    end

    if self:IsPlayerInAttackRange() then
        GetPlayer():Attacked(self.monster.damage, self.monster)
    end
end

function MonsterBehaviourMachine:IsPlayerInAttackRange()
    local monsterPos = self.monster.bind.transform.position
    local playerPos = GetPlayer().bind.transform.position
    return CS.UnityEngine.Vector3.Distance(monsterPos, playerPos) <= self.attackRange + 0.5
end

function MonsterBehaviourMachine:OnEnd()
    if not CS.LuaUtils.IsNull(self.monster.moveComponent) then
        self.monster.moveComponent.onMoveEnd = nil
    end
end

--有时会报这个组件找不到的情况。。。用了这个好像没有相关报错了。不知道是哪里的情况诶诶诶。。。
function MonsterBehaviourMachine:GetMonsterMoveComponent()
    if CS.LuaUtils.IsNull(self.monster.moveComponent) then
        self.monster.moveComponent = self.monster.bind:GetComponent(typeof(CS.MonsterMove))
        if self.monster.moveComponent == nil then
            self.monster.moveComponent = self.monster.bind:AddComponent(typeof(CS.MonsterMove))
        end
    end
    return self.monster.moveComponent
end

return MonsterBehaviourMachine