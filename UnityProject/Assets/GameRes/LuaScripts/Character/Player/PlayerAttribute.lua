local LuaEvent = require("Tools.LuaEvent")
local ModifierManager = require("Character.Player.PlayerBuffSystem.PlayerAttributeModifierManager")

local ctor = function(self)
    self.allAttributes = {
        maxHealth = 100,
        regeneration = 1,   --自愈
        vampire = 0, --吸血概率
        physicsDamage = 0, --物理伤害
        lingLiDamage = 0,  --灵力伤害
        ElementalAtk = 0,  --元素伤害 
        AtkSpeed = 1,  --攻速
        MoveSpeed = 5, --移动速度
        --friendsDamage = 0, --伙伴伤害
        damageBonus = 0, --总伤害百分比加成。
        criticalChance = 0, --暴击率
        criticalDamageFactor = 0, --暴击伤害倍率
        dodgeChance = 0, --闪避几率
        defense = 0,     --防御
        luck = 0,        --幸运
        XPBonus = 1,     --经验加成
        freeRefreshCount = 0,  --免费刷新次数
        PickUpRange = 0,  --拾取范围
        ProductCostRatio = 1,  --折扣
        Harvest = 0,     --收获
    }

    --self.allAttrLocalizationNames = {
    --    maxHealth = "血量",
    --    regeneration = "自愈",   
    --    vampire = "吸血", --吸血概率
    --    physicsDamage = "物理", --物理伤害
    --    lingLiDamage = "灵力",  --灵力伤害
    --    AtkSpeed = "攻速",  -- 攻速
    --    MoveSpeed = "移动速度",
    --    damageBonus = "终极伤害加成", --总伤害百分比加成。
    --    criticalChance = "暴击", --暴击率
    --    criticalDamageFactor = "爆伤", --暴击伤害倍率
    --    dodgeChance = "闪避", --闪避几率
    --    defense = "防御",     --防御
    --    luck = "幸运",        --幸运
    --    freeRefreshCount = "免费刷新次数",  --免费刷新次数
    --    Harvest = "收获",
    --    XPBonus = "经验加成",
    --    PickUpRange = "拾取范围",
    --    ProductCostRatio = "折扣",
    --}
--
    --self.allAttrIconPath = {
    --    maxHealth = "Assets/GameRes/UI/Common/Character/health.png",
    --    regeneration = "Assets/GameRes/UI/Common/Character/regeneration.png",   
    --    vampire = "Assets/GameRes/UI/Common/Character/vampire.png", --吸血概率
    --    physicsDamage = "Assets/GameRes/UI/Common/Character/physic.png", --物理伤害
    --    lingLiDamage = "Assets/GameRes/UI/Common/Character/lingli.png",  --灵力伤害
    --    AtkSpeed = "Assets/GameRes/UI/Common/Character/atkSpeed.png",  -- 攻速
    --    MoveSpeed = "Assets/GameRes/UI/Common/Character/moveSpeed.png",
    --    damageBonus = "Assets/GameRes/UI/Common/Character/damageBonus.png", --总伤害百分比加成。
    --    criticalChance = "Assets/GameRes/UI/Common/Character/criticalAtk.png", --暴击率
    --    criticalDamageFactor = "Assets/GameRes/UI/Common/Character/criticalDamage.png", --暴击伤害倍率
    --    dodgeChance = "Assets/GameRes/UI/Common/Character/dodge.png", --闪避几率
    --    defense = "Assets/GameRes/UI/Common/Character/defense.png",     --防御
    --    luck = "Assets/GameRes/UI/Common/Character/luck.png",        --幸运
    --    freeRefreshCount = "",  --免费刷新次数
    --    Harvest = "",
    --    XPBonus = "",
    --    PickUpRange = "",
    --    ProductCostRatio = "",
    --}

    self.attributeCalculateCahce = {}  --专门给modifier用的暂时保存所有的结果

    self.onAttributeChanged = LuaEvent() --LuaDelegate

    self.modifierManager = ModifierManager()
    self.modifierManager.onModifierChanged:Add(self, self.OnModifierChanged)
end

local PlayerAttribute = Class(ctor)

function PlayerAttribute:GetAttrVal(attrName)
    return self.allAttributes[attrName]
end

--设置基础数值
function PlayerAttribute:SetAttrVal(attrName, val, reason)
    self.allAttributes[attrName] = val
    local modifierList = self.modifierManager.allModifiers[attrName]
    self:UpdateAttributeCalculateCahce(attrName, modifierList)
    return self:GetAttrValWithModifiers(attrName)
end

function PlayerAttribute:OnModifierChanged(attrName, modifierList)
    --print("PlayerAttribute:OnModifierChanged")
    if self:GetAttrVal(attrName) == nil then
        print("Attribute dont has the " .. attrName)
        return
    end
    self:UpdateAttributeCalculateCahce(attrName, modifierList)
end

function PlayerAttribute:UpdateAttributeCalculateCahce(attrName, modifierList)
    local result = self:GetAttrVal(attrName)
    if modifierList ~= nil then
        for i, m in ipairs(modifierList) do
            result = m:CalculateResult(result)
        end
    end
    self.attributeCalculateCahce[attrName] = result

    if self.onAttributeChanged ~= nil then
        self.onAttributeChanged:Invoke(attrName, result, "")
    end

    --local tabUtils = require("Tools/TableUtility")
    --print(tabUtils:ToString(self.attributeCalculateCahce))
end

function PlayerAttribute:GetAttrValWithModifiers(attrName)
    return self.attributeCalculateCahce[attrName] or self:GetAttrVal(attrName)
end

function PlayerAttribute:GetAttrLocalizationName(attrName)
    return  Main.localizationMgr:GetLocalizationText(require("Character.Player.PlayerAttributeUtils").allAttrLocalizationNames[attrName])
end

function PlayerAttribute:PrintAllAttribute()
    PrintTable(self.allAttributes)
end

return PlayerAttribute