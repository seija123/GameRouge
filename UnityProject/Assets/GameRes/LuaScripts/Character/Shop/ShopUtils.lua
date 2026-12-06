-- 最小波次， 基本概率， 波次修正， 最大概率
local TierChanceData = {
    {0, 1.0, 0.0, 1.0},
    {0, 0.0, 0.08, 0.6},
    {2, 0.0, 0.03, 0.3},
    {6, 0.0, 0.004, 0.1},
}

local ShopUtils = {}

function ShopUtils.GetTierFromWave(wave)
    local rand = math.random()
    local tier = 1
    local luck = GetPlayer().attribute:GetAttrValWithModifiers('luck') / 100.0

    for i = 4, 1, -1 do
        local waveBaseChance = math.max(0, ((wave - 1) - TierChanceData[i][1]) * TierChanceData[i][3])
        local waveChance = 0

        if luck >= 0 then
            waveChance = waveBaseChance * (1.0 + luck)
        else
            waveChance = waveBaseChance / (1.0 + math.abs(luck))
        end

        local chance = TierChanceData[i][2] + waveChance
        local maxChance = TierChanceData[i][4]

        if rand <= math.min(chance, maxChance) then
            tier = i
            break
        end
    end

    return tier
end

function ShopUtils.OverrideTierChanceData(tierChanceData)
    TierChanceData = tierChanceData
end

function ShopUtils.RestTierChanceData()
    TierChanceData = {
    {0, 1.0, 0.0, 1.0},
    {0, 0.0, 0.08, 0.6},
    {2, 0.0, 0.03, 0.3},
    {6, 0.0, 0.004, 0.1},
}
end

function ShopUtils:GetTier()
    return self.GetTierFromWave(GetGamingMode().currentWave)
end

function ShopUtils.GetLuckChance()
    local luck = GetPlayer().attribute:GetAttrValWithModifiers('luck') / 100.0
    if luck >= 0 then
        return luck
    else
        return 0
    end
end


--获取商品价格
function ShopUtils.GetProductCost(baseCost)
    local currentWave = GetGamingMode().currentWave
    local costRatio = GetPlayer().attribute:GetAttrValWithModifiers("ProductCostRatio")
    local result = (baseCost + currentWave + (baseCost * 0.1 * currentWave)) * costRatio
    if result < 0 then
        result = 0
    end
    return math.floor(result)
end

function ShopUtils.GetOperatorLetter(operator)
    if operator == "add" then
        return "+"
    elseif operator == "mul" then
        return "*"
    elseif operator == "mulAdd" then
        return "*+"
    elseif operator == "set" then
        return "="
    end
    return operator
end

--旧旧旧不用了！
function ShopUtils.GetItemDesc(itemID)
    local itemConfig = require("LuaGameConfig.item_data")[itemID]
    local itemAttributeConfig = require("LuaGameConfig.itemAttributes_data")[itemConfig["attributeId"]]
    local descContent = ""
    if itemAttributeConfig["descShow"] ~= nil then
        descContent = descContent .. itemAttributeConfig["descShow"] .. "\n"
    end
    for index, value in ipairs(itemAttributeConfig) do
        descContent = descContent .. GetAttributeLocalizationName(value["attrName"]) .. "  " .. tostring(ShopUtils.GetOperatorLetter(value["operator"])) .. "  " .. tostring(value["val"]) .. "\n"
    end
    if itemConfig['description'] ~= nil then
        descContent = descContent .. itemConfig['description']
    end
    return descContent
end

return ShopUtils