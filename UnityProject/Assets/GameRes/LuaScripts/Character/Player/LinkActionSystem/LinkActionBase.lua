local BulletFactory = require("Character.Player.Bullet.BulletFactory")

local function CheckCondition(conditionType, target, param, damageData, linkAction)
    if conditionType == 1 then
        return target.health / target.maxHealth <= param  -- 数值
    elseif conditionType == 2 then  -- 是否暴击
        return damageData.get("isCritical", false)
    elseif conditionType == 3 then  -- 是否击杀
        return target:IsDied()
    elseif conditionType == 4 then  -- 概率触发
        return math.random() < param
    elseif conditionType == 5 then  -- 定时触发， 在别的地方处理了,不走ontrigger，这里直接返回false
        return false
    elseif conditionType == 6 then  -- 怪物死亡并且还有概率
        local chance = math.random()
        if target:IsDied() and chance < param then
            return true
        else
            return false
        end
    elseif conditionType == 8 then
        return linkAction.killNum >= param
    elseif conditionType == 7 then  -- 受击触发
        return false
    end

    return true
end

local function ctor(self, linkActionIndex, data)
    self.linkIndex = linkActionIndex
    --self.bulletFactory = BulletFactory()
    self.onPlayerAttackedListenerId = nil
    self.lastCastTime = 0
    self.lastNodeKillNum = 0

    self:OnInitData(data)
end

local LinkActionBase = Class(ctor)

function LinkActionBase:CanTrigger(caster, target, damageData)

    if self.conditionType == 7 and target ~= nil and target:IsDied() then
        self.lastNodeKillNum = self.lastNodeKillNum + 1
    end

    if self.conditionType ~= nil then
        return CheckCondition(self.conditionType, target, self.conditionParam, damageData, self)
    end

    if self.conditionType == 7 then
        self.lastNodeKillNum = 0
    end

    return true
end

function LinkActionBase:OnTrigger(caster, target, damageData)
    if not self:CanTrigger(caster, target, damageData) then
        return
    end

    --cd 
    if CS.UnityEngine.Time.time < self.lastCastTime + self.cd then
        return
    end
    self.lastCastTime = CS.UnityEngine.Time.time

    Main.gameSound:PlaySound(self.triggerSound)
    self:Cast(caster, target, damageData)

end

--virtual
function LinkActionBase:OnInitData(data)
    self.configData = data

    self.damage = data["Damage"]
    self.damageRatios = data["damageRatios"]

    self.conditionType = data["conditionType"]
    self.conditionParam = data["conditionParam"]

    self.cd = data["cd"]

    self.id, self.tier = GetConfigDataIdAndTier(data)
    
    self.triggerSound = data["triggerSound"] or ""

    self:InitTriggerCondition(self.conditionType, self.conditionParam)
end

--有一些特别的出发方式做初始化
function LinkActionBase:InitTriggerCondition(conditionType, conditionParam)
    if conditionType == 7 then --当玩家收到攻击时触发
        self.onPlayerAttackedListenerId = GetPlayer().onAttacked:Add(self, self.OnPlayerAttacked)
    end
end

function LinkActionBase:OnPlayerAttacked(damage, instigator)
    if self.conditionType ~= 7 then
        return
    end
    if self.conditionParam <= math.random() then
        return
    end

    --cd 
    if CS.UnityEngine.Time.time < self.lastCastTime + self.cd then
        return
    end
    self.lastCastTime = CS.UnityEngine.Time.time

    local damageData = {
        damage = damage
    }

    Main.gameSound:PlaySound(self.triggerSound)
    self:Cast(GetPlayer(), instigator, damageData)
end

--virtual
function LinkActionBase:Cast(caster, target, damageData)
    
end

--virtual
function LinkActionBase:Dispose()
    if self.conditionType == 7  then
        GetPlayer().onAttacked:Remove(self.onPlayerAttackedListenerId)
    end
end

function LinkActionBase:DebugCurrentNodeDamage()
    local damageUtils = require("Tools.DamageUtils")
    local damage, isCritical = damageUtils.CalculateDamage(GetPlayer(), self.damage, self.damageRatios, nil);
    print("LinkAction index " .. tostring(self.linkIndex) .. " name: " .. self.configData["name"] .. "damage is " .. tostring(damage) .. "isCritical: " .. tostring(isCritical))
end

return LinkActionBase