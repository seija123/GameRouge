local ShopUtils = require "Character.Shop.ShopUtils"
local ItemCommonWidget = require("UI.CommonWidget.ItemAttrAndDescWidget")
local UITools = require("Tools.UITools")

--res: 所属 UI 的 ResHolder，图标等资源跟随 UI 释放
local function ctor(self, widget, res)
    assert(res ~= nil, "PlayerItemsPanel: need a ResHolder (pass the owner ui.res)")
    self.res = res
    self.widget = widget
    self.itemsContainerWidget = widget:Find("Viewport/CurrentPlayerItem")

    self.itemDescWidget = widget:Find("ItemDesc")
    self.itemDescWidget:GetComponent("Button").onClick:AddListener(function()
        self.itemDescWidget.gameObject:SetActive(false)
    end) 

    self.allCurrentItemsWidget = {}

    self.itemDescScrollView = nil

    self:Init()
end

local PlayerItemsPanel = Class(ctor)

function PlayerItemsPanel:Init()
    local player = GetPlayer()
    player.playerItemsManager.onPlayerItemsChanged:Add(self, self.Update)
    self:Update()
end

function PlayerItemsPanel:Update()
    local player = GetPlayer()
    local itemWidgetTemplate = self.itemsContainerWidget:GetChild(0)
    itemWidgetTemplate.gameObject:SetActive(false)

    local itemWidgets = self.allCurrentItemsWidget
    local allPlayerItems = player.playerItemsManager.allPlayerItem

    for k,v in pairs(itemWidgets) do
        v.gameObject:SetActive(false)
    end

    local index = 1
    for k, v in pairs(allPlayerItems) do
        local itemWidget = self.allCurrentItemsWidget[index]
        if itemWidget == nil then
            itemWidget = CS.UnityEngine.Object.Instantiate(itemWidgetTemplate)
            table.insert(self.allCurrentItemsWidget, itemWidget)
            itemWidget.transform:SetParent(self.itemsContainerWidget)
            itemWidget.transform.localScale = CS.UnityEngine.Vector3.one
        end
        itemWidget.gameObject:SetActive(true)
        itemWidget:Find("icon_Image"):GetComponent("Image").sprite = self.res:LoadSprite(v.configData["icon"])
        itemWidget:Find("num_Text"):GetComponent("Text").text = v.extendCount + 1
        itemWidget.gameObject:GetComponent("Image").sprite = self.res:LoadSprite(UITools.GetLevelFrameImagePath(v.configData["grade"]))
        local button = itemWidget:GetComponent("Button")
        button.onClick:RemoveAllListeners()
        button.onClick:AddListener(function()
            self:OnOpenItemDesc(v)
            self.itemDescWidget.position = itemWidget.transform.position + CS.UnityEngine.Vector3(100, 0, 0)
        end)

        index = index + 1
    end


    --for k, v in pairs(allPlayerItems) do
    --    local itemWidget = CS.UnityEngine.Object.Instantiate(itemWidgetTemplate)
    --    table.insert(self.allCurrentItemsWidget, itemWidget)
    --    itemWidget.gameObject:SetActive(true)
    --    itemWidget.transform:SetParent(self.itemsContainerWidget)
    --    itemWidget.transform.localScale = CS.UnityEngine.Vector3.one
    --    itemWidget:Find("icon_Image"):GetComponent("Image").sprite = self.res:LoadSprite(v.configData["icon"])
    --    itemWidget:Find("num_Text"):GetComponent("Text").text = v.extendCount + 1
    --    itemWidget.gameObject:GetComponent("Image").sprite = self.res:LoadSprite(UITools.GetLevelFrameImagePath(v.configData["grade"]))
    --    local button = itemWidget:GetComponent("Button")
    --    button.onClick:RemoveAllListeners()
    --    button.onClick:AddListener(function()
    --        self:OnOpenItemDesc(v)
    --        self.itemDescWidget.position = itemWidget.transform.position + CS.UnityEngine.Vector3(100, 0, 0)
    --    end)
    --end
end

function PlayerItemsPanel:OnOpenItemDesc(item)
    self.itemDescWidget.gameObject:SetActive(true)
    self.itemDescWidget:Find("Name"):GetComponent("Text").text = Main.localizationMgr:GetLocalizationText(item.configData["localizationId"]) .. "(" .. tostring(item.extendCount + 1) .. ")"--item.configData["name"] 

    if self.itemDescScrollView == nil then
        self.itemDescScrollView = ItemCommonWidget(self.itemDescWidget:Find("Scroll View"), item.configData, self.res)
    end
    self.itemDescScrollView:SetItem(item.configData)
    self.itemDescScrollView:SetPlayerItemDesc(item)
    --self.itemDescWidget:Find("Desc"):GetComponent("Text").text = ShopUtils.GetItemDesc(item.configData.id)
end

return PlayerItemsPanel