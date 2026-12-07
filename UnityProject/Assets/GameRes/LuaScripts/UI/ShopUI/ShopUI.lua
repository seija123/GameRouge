local UIBase = require("UI.UIBase")
local ProductWidgetClass = require("UI.ShopUI.ProductWidget")
local itemConfig = require("LuaGameConfig.item_data")
local LuaDelegate = require("Tools.LuaDelegate")
local PlayerWeaponAndLinkNodePanel = require("UI.ShopUI.PlayerWeaponAndLinkNodePanels")
local PlayerItemsPanel = require("UI.ShopUI.PlayerItemsPanel")
local PlayerAttrPanel = require("UI.ShopUI.PlayerAttributesPanel")

local ctor = function(self)
    self._base._ctor(self)
    self.uiPath = "Assets/GameRes/UI/Shop/Shop.prefab"

    self.onClickCloseShop = nil  --luaDelegate
    self.onProductPurchased = nil  --luaDelegate
    self.onClickRefreshProduct = nil --luaDelegate

    self.playerWeaponAndLinkNodePanel = nil

    self.playerStateViewList = nil
    self.playerItemsPanel = nil
end

local ShopUI = Class(UIBase, ctor)

function ShopUI:OnInit()
    print("Init ShopUI!!!")
    self.closeShopBtn = self:GetWidget("ContinueGame_Button", "Button")
    self.closeShopBtn.onClick:AddListener(function()
        if self.onClickCloseShop == nil then
            return
        end
        self.onClickCloseShop:Invoke()
        self:ShowUI(false)
    end)

    self.refreshBtn = self:GetWidget("Refresh_Button", "Button")
    self.refreshBtn.onClick:AddListener(function()
        if self.onClickRefreshProduct == nil then
            return
        end
        self.onClickRefreshProduct:Invoke()
    end)

    self.refreshCostText = self:GetWidget("Refresh_Button/Text", "Text")

    --玩家金币
    local player = GetPlayer()
    self.coinText = self:GetWidget("coin_Text", "Text")
    self.coinText.text = player.goldNum
    player.onGoldNumChanged:Add(self, self.OnPlayerGoldNumChanged)

    self.playerWeaponAndLinkNodePanel = PlayerWeaponAndLinkNodePanel(self:GetWidget("WeaponAndLinkNodesPanel"), self.res)

    self:InitAllProductNodes()
    self.playerAttrPanel = PlayerAttrPanel(self:GetWidget("PlayerState_ScrollView"), self.res)
    self.playerItemsPanel = PlayerItemsPanel(self:GetWidget("Items_ScrollView"), self.res)
end

function ShopUI:InitAllProductNodes()
    self.productNodes = {}
    local productPanel = self:GetWidget("Products")
    for i = 0, 3 do
        local productWidget = productPanel.transform:GetChild(i)
        local productLuaWidget = ProductWidgetClass(i, productWidget, self.res)
        table.insert(self.productNodes, productLuaWidget)
        productLuaWidget.onPurchased = LuaDelegate(self, self.OnPurchaseShopItem)
    end
end

function ShopUI:OnPlayerGoldNumChanged(currentNum, changeNum)
    self.coinText.text = currentNum
end

function ShopUI:SetProductNode(index, configData, productType)
    if index <= 0 or index > #self.productNodes then
        print("[ShopUI:SetProductNode] index is out of range")
        return
    end
    local nodeWidget = self.productNodes[index]
    nodeWidget:UpdateWidget(configData, productType)
end

function ShopUI:IsProductNodeLocked(nodeIndex)
    if nodeIndex <= 0 or nodeIndex > #self.productNodes then
        print("[ShopUI:IsProductNodeLocked] nodeIndex is out of range")
        return true
    end
    return self.productNodes[nodeIndex].isLocked
end

function ShopUI:OnPurchaseShopItem(configData, productType, productIndex)
    if self.onProductPurchased then
        local isSuccess = false
        isSuccess = self.onProductPurchased:Invoke(configData, productType, productIndex)
        return isSuccess
    end
    return false
end

function ShopUI:SetRefreshCostText(content)
    self.refreshCostText.text = Main.localizationMgr:GetLocalizationText(73).. ": " .. tostring(content)
end

function ShopUI:SetLevelText(content)
    self:GetWidget("Title", "Text").text = string.format(Main.localizationMgr:GetLocalizationText(207), tostring(content))  --"商店(第" .. content .. "波)"
end

function ShopUI:OnClosed()
    self.playerAttrPanel:Dispose()
end

return ShopUI