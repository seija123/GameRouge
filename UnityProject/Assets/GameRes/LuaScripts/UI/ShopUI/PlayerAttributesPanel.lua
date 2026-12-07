require("Character.Player.PlayerAttributeUtils")

--res: 所属 UI 的 ResHolder，图标等资源跟随 UI 释放
local ctor = function (self, widget, res)
    assert(res ~= nil, "PlayerAttributesPanel: need a ResHolder (pass the owner ui.res)")
    self.res = res
    self.widget = widget
    self.allPlayerAttrWidegtList = {}
    self.allAttrTitles = {}

    self:InitPlayerState()
end

local PlayerAttributesPanel = Class(ctor)

function PlayerAttributesPanel:InitPlayerState()
    local player = GetPlayer()
    self.onAttributeChangedEventId = player.attribute.onAttributeChanged:Add(self, self.UpdatePlayerState)
    self:UpdatePlayerState()
end

local PlayerAttrTypesOrder = {
    "battle",
    "survival",
    "growth",
    "other"
}

local PlayerAttrTypes = {
    ["battle"] = {"physicsDamage", "lingLiDamage", "AtkSpeed", "damageBonus", "criticalChance", "criticalDamageFactor"},
    ["survival"] = {"maxHealth", "regeneration", "vampire", "defense", "dodgeChance", "MoveSpeed"},
    ["growth"] = {"luck", "XPBonus", "Harvest"},
    ["other"] = {"PickUpRange", "freeRefreshCount", "ProductCostRatio"}
}

function PlayerAttributesPanel:UpdatePlayerState()
    local playerStateListNode = self.widget:Find("Viewport/PlayerState")
    local titleNodeWidget = playerStateListNode:GetChild(0)
    local attrNode = playerStateListNode:GetChild(1)
    titleNodeWidget.gameObject:SetActive(false)
    attrNode.gameObject:SetActive(false)

    for index, value in ipairs(self.allAttrTitles) do
        value:SetActive(false)
    end

    for index, value in ipairs(self.allPlayerAttrWidegtList) do
        value:SetActive(false)
    end

    local titleWidgetIndex = 1
    local attrWidgetIndex = 1
    for index, attrTitle in pairs(PlayerAttrTypesOrder) do
        local attrsTitle = attrTitle
        local attrs = PlayerAttrTypes[attrsTitle]
        --属性标题
        local titleWidget = self.allAttrTitles[titleWidgetIndex]
        titleWidgetIndex = titleWidgetIndex + 1
        if titleWidget == nil then
            titleWidget = CS.UnityEngine.GameObject.Instantiate(titleNodeWidget.gameObject)
            titleWidget.transform:SetParent(playerStateListNode)
            titleWidget.transform.localScale = CS.UnityEngine.Vector3.one
            table.insert(self.allAttrTitles, titleWidget)
        end
        titleWidget:SetActive(true)

        local titleText = ""
        if attrsTitle == "battle" then
            titleText = Main.localizationMgr:GetLocalizationText(74) --"战斗"
        elseif attrsTitle == "survival" then
            titleText = Main.localizationMgr:GetLocalizationText(75)  --"生存"
        elseif attrsTitle == "growth" then
            titleText = Main.localizationMgr:GetLocalizationText(76)  --"成长"
        elseif attrsTitle == "other" then
            titleText = Main.localizationMgr:GetLocalizationText(77) --"其他"
        end
        titleWidget.transform:GetChild(1).gameObject:GetComponent("Text").text = titleText

        for index, value in ipairs(attrs) do
            --print(value)
            local attrWidget = self.allPlayerAttrWidegtList[attrWidgetIndex]
            attrWidgetIndex = attrWidgetIndex + 1
            if attrWidget == nil then
                attrWidget = CS.UnityEngine.GameObject.Instantiate(attrNode.gameObject)
                attrWidget.transform:SetParent(playerStateListNode)
                attrWidget.transform.localScale = CS.UnityEngine.Vector3.one
                table.insert(self.allPlayerAttrWidegtList, attrWidget)
            end
            attrWidget:SetActive(true)

            local iconPath = PlayerAttributeUtils.allAttrIconPath[value]
            if iconPath ~= "" then
                attrWidget.transform:GetChild(0).gameObject:GetComponent("Image").sprite = self.res:LoadSprite(PlayerAttributeUtils.allAttrIconPath[value])
                attrWidget.transform:GetChild(0).gameObject:SetActive(true)
            else
                attrWidget.transform:GetChild(0).gameObject:SetActive(false)
            end

            attrWidget.transform:GetChild(1).gameObject:GetComponent("Text").text = PlayerAttributeUtils:GetLocalizationText(value) .. ": " .. tostring(GetPlayer().attribute:GetAttrValWithModifiers(value))
        end
    end
end

function PlayerAttributesPanel:Dispose()
    local player = GetPlayer()
    if player == nil then
        return
    end
    player.attribute.onAttributeChanged:Remove(self.onAttributeChangedEventId)
end

return PlayerAttributesPanel
