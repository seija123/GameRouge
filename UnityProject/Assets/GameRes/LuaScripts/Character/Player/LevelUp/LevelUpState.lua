local attributes_up_data = require("LuaGameConfig.attributes_up_data")
local shopUtils = require("Character.Shop.ShopUtils")
local LuaDelegate = require("Tools.LuaDelegate")

local ctor = function(self)
    self.levelUpUI = Main.uiMgr:OpenUI("UI/LevelUp/LevelUpUIMain")
    self.levelUpUI:ShowUI(false)
    self.levelUpUI.onClickRefresh = LuaDelegate(self, self.OnClickedRefresh)
    self.onLevelUpEnd = nil  -- luaDelegate

    self.randomCount = 0

    self.currentLevel = 1
end

local LevelUpState = Class(ctor)

function LevelUpState:IsLevelUp()
    local player = GetPlayer()
    return player.level > self.currentLevel
end

function LevelUpState:EnterLevelUp()
    if not self:IsLevelUp() then
        error("[LevelUpState:EnterLevelUp] Player is not LevelUp. But still enter this state")
        self:ExitLevelUpState()
        return
    end

    self.randomCount = 1

    if self.levelUpUI == nil then
        self.levelUpUI = Main.uiMgr:OpenUI("UI/LevelUp/LevelUpUIMain")
        self.levelUpUI.onClickRefresh = LuaDelegate(self, self.OnClickedRefresh)
    end

    self.levelUpUI:ShowUI(true)
    self.levelUpUI:SetRefreshCostText(tostring(self:GetRefreshCost()))
    self:RefreshLevelUpAttrItem()
end

function LevelUpState:OnClickedRefresh()
    if GetPlayer().goldNum < self:GetRefreshCost() then
        return
    end
    GetPlayer():ModifyGoldNum(-self:GetRefreshCost())

    self.randomCount = self.randomCount + 1
    self:RefreshLevelUpAttrItem()
    self.levelUpUI:SetRefreshCostText(tostring(self:GetRefreshCost()))
end

function LevelUpState:RefreshLevelUpAttrItem()
    local configs = clone(attributes_up_data)

    local OnSelectAttrItemDelegate = require("Tools.LuaDelegate")(self, self.OnSelectAttrItem)

    --玩家偏好的属性，运气越好越容易的得到
    local preferLevelUpAttrIds = clone(GetPlayer().playerCharacterData["preferLevelUpAttrIds"]) or {}

    local results = {}

    --先把幸运的弄出来
    local luckCount = 0
    for i = 1, 4 do
        if #preferLevelUpAttrIds <= 0 then
            break
        end
        if 100 / (GetPlayer().attribute:GetAttrValWithModifiers("luck") + 100) <= math.random() then
            luckCount = luckCount + 1
            local randIndex = table.remove(preferLevelUpAttrIds, math.random(#preferLevelUpAttrIds))
            --没随机到的话就退出
            if randIndex == nil then
                break
            end
            table.insert(results, configs[randIndex])
            configs[randIndex] = nil
        end
    end

    --把空的干掉
    for index, value in ipairs(configs) do
        if value == nil then
            table.remove(configs, index)
        end
    end
    
    for i = 1, 4 - luckCount do
        local result = table.remove(configs, math.random(#configs))
        table.insert(results, result)
    end

    for i, value in ipairs(results) do
        self.levelUpUI:SetAttrItem(i, value, shopUtils:GetTier(), OnSelectAttrItemDelegate)
    end

end

function LevelUpState:OnSelectAttrItem(configData, tier)
    local modifierClass = require("Character.Player.PlayerBuffSystem.PlayerAttributeModifier")
    local modifier = modifierClass(configData["attrName"], configData["operator"], configData["level".. tostring(tier) .."Val"])
    GetPlayer().attribute.modifierManager:AddModifier(configData["attrName"], modifier)

    self:OnFinshedSelectAttrItem()
end

function LevelUpState:OnFinshedSelectAttrItem()
    self.currentLevel = self.currentLevel + 1
    if self.currentLevel >= GetPlayer().level then
        self:ExitLevelUpState()
        return
    end
    self:RefreshLevelUpAttrItem()
end

function LevelUpState:ExitLevelUpState()
    self.levelUpUI:ShowUI(false)
    if self.onLevelUpEnd ~= nil then
        self.onLevelUpEnd:Invoke()
    end
end

function LevelUpState:GetRefreshCost()
    local currentWave = GetGamingMode().currentWave
    return math.floor(math.max(currentWave + currentWave * 0.5 * (1 + self.randomCount), 1))
end

function LevelUpState:Reset()
    self.currentLevel = 1
    self.randomCount = 0
    if self.levelUpUI then
        self.levelUpUI:Dispose()
        Main.uiMgr:CloseUI("UI/LevelUp/LevelUpUIMain")
        self.levelUpUI = nil
    end
end

return LevelUpState