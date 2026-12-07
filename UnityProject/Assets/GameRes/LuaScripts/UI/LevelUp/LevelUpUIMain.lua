local UIBase = require("UI.UIBase")
local LevelUpItem = require("UI.LevelUp.LevelUpItem")
local PlayerAttrPanel = require("UI.ShopUI.PlayerAttributesPanel")

local ctor = function(self)
    self._base._ctor(self)
    self.uiPath = "Assets/GameRes/UI/Shop/LevelUpUI.prefab"
    self.allAttrItems = {}

    self.onClickRefresh = nil
end

local LevelUpUIMMain = Class(UIBase, ctor)

function LevelUpUIMMain:OnInit()
    local levelUpItemListNode = self:GetWidget("LevelUpItemList")

    for i = 0, levelUpItemListNode.childCount - 1 do
        local attrItem = levelUpItemListNode:GetChild(i)
        table.insert(self.allAttrItems, LevelUpItem(attrItem, self.res))
    end

    local refreshBtn = self:GetWidget("Refresh_Button", "Button")
    refreshBtn.onClick:AddListener(function()
        if self.onClickRefresh == nil then
            return
        end
        self.onClickRefresh:Invoke()
    end)

    self.playerAttrPanel = PlayerAttrPanel(self:GetWidget("PlayerState_ScrollView"), self.res)
    self.playerAttrPanel:InitPlayerState()
end

function LevelUpUIMMain:SetAttrItem(index, itemConfigData, tier, onSelected)
    if index > 4 then
        error("[LevelUpUIMMain:SetAttrItem] index is out of range")
        return
    end

    local attrItemNode = self.allAttrItems[index]
    attrItemNode:InitData(itemConfigData, tier, onSelected)
end

function LevelUpUIMMain:SetRefreshCostText(num)
    self:GetWidget("Refresh_Button/Text", "Text").text = Main.localizationMgr:GetLocalizationText(73).. ": " .. tostring(num)
end

function LevelUpUIMMain:Dispose()
    self.playerAttrPanel:Dispose()
end

return LevelUpUIMMain