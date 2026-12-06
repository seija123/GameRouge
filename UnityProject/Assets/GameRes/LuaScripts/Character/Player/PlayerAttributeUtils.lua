local allAttrLocalizationNamesOldxxxx = {
        maxHealth = "血量",
        regeneration = "自愈",   
        vampire = "吸血", --吸血概率
        physicsDamage = "物理", --物理伤害
        lingLiDamage = "灵力",  --灵力伤害
        AtkSpeed = "攻速",  -- 攻速
        MoveSpeed = "移动速度",
        damageBonus = "伤害加成", --总伤害百分比加成。
        criticalChance = "暴击", --暴击率
        criticalDamageFactor = "爆伤", --暴击伤害倍率
        dodgeChance = "闪避", --闪避几率
        defense = "防御",     --防御
        luck = "幸运",        --幸运
        freeRefreshCount = "免费刷新次数",  --免费刷新次数
        Harvest = "收获",
        XPBonus = "经验加成",
        PickUpRange = "拾取范围",
        ProductCostRatio = "折扣",
    }


PlayerAttributeUtils = {
    allAttrLocalizationNames = {
        maxHealth = 11,
        regeneration = 12,   
        vampire = 13, --吸血概率
        physicsDamage = 14, --物理伤害
        lingLiDamage = 15,  --灵力伤害
        AtkSpeed = 8,  -- 攻速
        MoveSpeed = 16,
        damageBonus = 17, --总伤害百分比加成。
        criticalChance = 9, --暴击率
        criticalDamageFactor = 10, --暴击伤害倍率
        dodgeChance = 18, --闪避几率
        defense = 19,     --防御
        luck = 20,        --幸运
        freeRefreshCount = 21,  --免费刷新次数
        Harvest = 22,
        XPBonus = 23,
        PickUpRange = 24,
        ProductCostRatio = 25,
    },

    allAttrIconPath = {
        maxHealth = "Assets/GameRes/UI/Common/Character/health.png",
        regeneration = "Assets/GameRes/UI/Common/Character/regeneration.png",   
        vampire = "Assets/GameRes/UI/Common/Character/vampire.png", --吸血概率
        physicsDamage = "Assets/GameRes/UI/Common/Character/physic.png", --物理伤害
        lingLiDamage = "Assets/GameRes/UI/Common/Character/lingli.png",  --灵力伤害
        AtkSpeed = "Assets/GameRes/UI/Common/Character/atkSpeed.png",  -- 攻速
        MoveSpeed = "Assets/GameRes/UI/Common/Character/moveSpeed.png",
        damageBonus = "Assets/GameRes/UI/Common/Character/damageBonus.png", --总伤害百分比加成。
        criticalChance = "Assets/GameRes/UI/Common/Character/criticalAtk.png", --暴击率
        criticalDamageFactor = "Assets/GameRes/UI/Common/Character/criticalDamage.png", --暴击伤害倍率
        dodgeChance = "Assets/GameRes/UI/Common/Character/dodge.png", --闪避几率
        defense = "Assets/GameRes/UI/Common/Character/defense.png",     --防御
        luck = "Assets/GameRes/UI/Common/Character/luck.png",        --幸运
        freeRefreshCount = "",  --免费刷新次数
        Harvest = "",
        XPBonus = "",
        PickUpRange = "",
        ProductCostRatio = "",
    },
    
    GetLocalizationText = function (self, attrName)
        return Main.localizationMgr:GetLocalizationText(self.allAttrLocalizationNames[attrName])
    end,

    GetOperatorText = function (attrName , operator, value)
        local operatorText = ""
        local isRed = false
        if operator == "add" then
            if value > 0 then
                operatorText = "+"
            else
                operatorText = ""
                isRed = true
            end
        elseif operator == "mul" then
            operatorText = "*"
            if value < 1 then
                isRed = true
            end

            if attrName == "ProductCostRatio" then
                if value < 1 then
                    isRed = false
                else
                    isRed = true
                end
            end

        elseif operator == "mulAdd" then
            operatorText = "*+"
            if value < 0 then
                isRed = true
            end
        elseif operator == "set" then
            operatorText = "="
        end

        local valStr = tostring(value)
        if isRed then
            valStr = "<color=#FF0000>".. valStr .."</color>"
        end
        return PlayerAttributeUtils:GetLocalizationText(attrName) .. "：" .. operatorText .. valStr
    end,
}

return PlayerAttributeUtils