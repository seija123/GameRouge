local DamageUtils = {}

--player 触发玩家
--baseDamage 基础伤害
--attackConfigs 属性加成 {{"lingLiDamage" = 1}, {"physicsDamage" = 1}, ...}
function DamageUtils.CalculateDamage(player, baseDamage, damageRatios, weapon)
    local criticalChance = player.attribute:GetAttrValWithModifiers("criticalChance")
    local criticalDamageFactor = player.attribute:GetAttrValWithModifiers("criticalDamageFactor")

    if weapon then
        criticalChance = criticalChance + weapon.configData["criticalChance"]
        criticalDamageFactor = criticalDamageFactor + weapon.configData["criticalDamageFactor"]
    else
        criticalDamageFactor = criticalDamageFactor + 1 --一般连锁装置里面不会有暴击伤害的基础值，这边默认给1
    end

    --玩家属性伤害加成系数
    local damage = baseDamage
    for k, v in pairs(damageRatios) do
        local attrName = k
        local damageRatio = v
        damage = damage + player.attribute:GetAttrValWithModifiers(attrName) * damageRatio
    end

    --总伤害加成系数
    damage = damage + player.attribute:GetAttrValWithModifiers("damageBonus") * damage

    --计算暴击
    local isCritical = false
    if math.random() <= criticalChance then
        damage = damage + damage * (criticalDamageFactor - 1)
        isCritical = true
    end
    --伤害数据
    return damage, isCritical
end

function DamageUtils.PlayerAttackMonster(player, baseDamage, damageRatios, monster, weapon)
    local damage, isCritical = DamageUtils.CalculateDamage(player, baseDamage, damageRatios, weapon)

    --有易伤伤害增加百分之50！！！
    if monster.buffManager:HasTag("Vulnerable") then
        damage = damage + damage * 0.5
    end

    --攻击怪物
    monster:Attacked(damage)

    --玩家吸血
    if damage >= 0 then
        player.vampire:Vampire()
    end
    return {isCritical = isCritical}
end

return DamageUtils