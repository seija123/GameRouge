local UnityGameObjectLoader = require("Tools.UnityGameObjectLoader")
local LinkActionTrigger = require("Character.Player.LinkActionSystem.LinkActionTrigger")
local DamageUtils = require("Tools.DamageUtils")

local ctor = function(self)
    self.bind = nil

    self.position = nil

    self.delayDestroyTimerId = nil

    self.linkActionTrigger = LinkActionTrigger(self, 1)

    self.damage = 100

    --约定俗成伤害配置数据，计算伤害传递专用的。
    self.attackConfigData = nil  

    self.speed = 10

    self.piercing = 2
    self.bounce = 0

    self.weapon = nil

    self.hitBuffIDList = {}

    self.config = nil
end

local Bullet = Class(ctor)

function Bullet:OnInitData(initData)
    self.position = initData.position
    self.yaw = initData.yaw
    self.weapon = initData.weapon

    local bulletConfig = initData["bulletConfig"]
    if initData then
        self.damage = bulletConfig["damage"]
        self.piercing = bulletConfig["piercing"]
        self.bounce = bulletConfig["bounce"] or 0

        self.life = bulletConfig["life"] or 1

        self.hitBuffIDList = bulletConfig["hitBuffIdList"] or {}

        self.speed = bulletConfig["speed"] or 15
        self.sound = bulletConfig["sound"] or ""
    end
    self.config = bulletConfig
end

function Bullet:AfterGameObjectInstantiated(gameObject)
    self.bind = gameObject
    self.bind.transform.position = self.position
    --self.bind.transform.forward = self.dir
    self.bind.transform.eulerAngles = CS.UnityEngine.Vector3(0, self.yaw, 0)
    self.delayDestroyTimerId = Main.timerManager:AddTimer(self, self.DelayDestroy, self.life)
    --GetPlayer().attribute:SetAttrVal("AtkSpeed", 10000)
    Main.gameSound:PlaySound(self.sound)
end

function Bullet:DelayDestroy()
    UnityGameObjectLoader:Destroy_BindingLuaGameObject(self)
end

function Bullet:Update()
    local newPos = self.bind.transform.position + CS.UnityEngine.Time.deltaTime * self.speed * self.bind.transform.forward
    self.bind.transform.position = newPos
end

function Bullet:GetCollisionBindLuaObj(collision)
    local bindLuaObjComp = collision.gameObject:GetComponent(typeof(CS.BindLuaObj))
    if bindLuaObjComp == nil then
        return nil
    end

    return bindLuaObjComp:GetBindLuaObj()
end

function Bullet:OnTriggerEnter(collision)
    --是否撞墙！
    if self.bounce > 0 then
        local isT = collision.gameObject.layer == CS.UnityEngine.LayerMask.NameToLayer("Border");
        if isT then
            self:Rebound()
            return
        end
    end

    local target = self:GetCollisionBindLuaObj(collision)

    if target == nil then
        return
    end

    if target.tag == nil or target.tag ~= CharacterTag.monster then
        return
    end

    --local damage = DamageUtils.CalculateDamage(self.player, self.damage, self.attackConfigData)
    --target:Attacked(self.damage)

    self:AttackToMonster(target)

    if self.bounce > 0 then
        self:Rebound()
        return
    end

    self.piercing = self.piercing - 1

    if self.piercing <= 0 then
        UnityGameObjectLoader:Destroy_BindingLuaGameObject(self)
    end
end

function Bullet:AttackToMonster(target)
    local damageData = DamageUtils.PlayerAttackMonster(GetPlayer(), self.damage, self.attackConfigData, target, self.weapon)
    self.linkActionTrigger:OnTrigger(self, target, damageData)

    self:AddBuffToTarget(target)
end

function Bullet:AddBuffToTarget(target)
    for i, v in ipairs(self.hitBuffIDList) do
        target.buffManager:AddMonsterBuffByConfigID(v)
    end
end

function Bullet:Rebound()
    self.bounce = self.bounce - 1
    self.bind.transform.forward = -self.bind.transform.forward
end

function Bullet:OnCollisionEnter(collision)
    --print("OnCollisionEnterOnCollisionEnter!!!")
    --if collision.gameObject.layer == 7 and self.bounce > 0 then
    --    self:Rebound()
    --end
end

function Bullet:OnDestroyed()
    Main.timerManager:CancelTimer(self.delayDestroyTimerId)
end

return Bullet