local UITools = require("Tools.UITools")
local ShopUtils = require("Character.Shop.ShopUtils")
local WeaponScrollView = require("UI.CommonWidget.WeaponAttrWidget")
local ItemScrollView = require("UI.CommonWidget.ItemAttrAndDescWidget")
local LinkNodeScrollView = require("UI.CommonWidget.LinkActionAttrAndDescWidget")


--res: 所属 UI 的 ResHolder，图标等资源跟随 UI 释放
local function ctor(self, index, uiWidget, res)
    assert(res ~= nil, "ProductWidget: need a ResHolder (pass the owner ui.res)")
    self.res = res
    self.index = index
    self.uiWidget = uiWidget.gameObject
    self.nameText = self.uiWidget.transform:Find("name"):GetComponent("Text")
    self.typeText = self.uiWidget.transform:Find("type"):GetComponent("Text")

    self.costText = self.uiWidget.transform:Find("Purchase_Button/cost_Text"):GetComponent("Text")
    self.onAttributeChangedEventId = GetPlayer().attribute.onAttributeChanged:Add(self, self.UpdateCostText) 

    self.isLocked = false
    self.onClickedLockBtn = nil

    self.lockImage = self.uiWidget.transform:Find("Lock_Button/lock_Image"):GetComponent("Image")
    self.unlockImage = self.uiWidget.transform:Find("Lock_Button/unlock_Image"):GetComponent("Image")
    self.lockText = self.uiWidget.transform:Find("Lock_Button/Text"):GetComponent("Text")

    self.lockBtn = self.uiWidget.transform:Find("Lock_Button"):GetComponent("Button")
    self.lockBtn.onClick:AddListener(function()
        self:SetLock(not self.isLocked)

        if self.onClickedLockBtn then
            self.onClickedLockBtn:Invoke(self.isLocked)
        end
    end)

    self.icon = self.uiWidget.transform:Find("Product_Image"):GetComponent("Image")--Product_Image
    self.purchaseBtn = self.uiWidget.transform:Find("Purchase_Button"):GetComponent("Button")--Purchase_Button

    self.levelFrame = self.uiWidget:GetComponent("Image")

    self.configData = nil
    self.onPurchased = nil --LuaDelegate
    self.purchaseBtn.onClick:AddListener(function()
        if self.onPurchased == nil then
            return
        end
        local isPurchased = self.onPurchased:Invoke(self.configData, self.productType, self.index)
        if isPurchased then
            --isSealed !!!
            self:SetLock(false)
            self.uiWidget:SetActive(false)
        end
    end)

    self.descText = self.uiWidget.transform:Find("desc_Text"):GetComponent("Text")--desc_Text
    self.descText.text = ""

    self.weaponAtrrScrollView = nil
    self.itemAttrScrollView = nil
    self.linkNodeScrollView = nil
end

local ProductWidget = Class(ctor)

local ProductTypeLocalizationId = {
    ["weapon"] = 5,--"武器",
    ["item"] = 78,--"道具",
    ["linkNode"] = 79, --"神器",
}

local function GetProductTypeLocalization(productType)
    return Main.localizationMgr:GetLocalizationText(ProductTypeLocalizationId[productType])
end

function ProductWidget:UpdateWidget(data, productType)
    self.configData = data
    self.productType = productType

    self.nameText.text = Main.localizationMgr:GetLocalizationText(data["localizationId"] or data["name_localizationId"])--data["name"] localizationId
    self.typeText.text = GetProductTypeLocalization(productType) 
    self.icon.sprite = self:GetSprite(data, productType)
    --self.descText.text = data['description']
    self:UpdateDesc(data, productType)

    self:UpdateCostText()

    self:SetLevelFrame(self:GetLevel())

    --self.purchaseBtn.enabled = true
    self.uiWidget:SetActive(true)
end

function ProductWidget:GetSprite(data, productType)
    if productType == "linkNode" then
        return self.res:LoadSpriteFromAtlas(AllAtlasPath.LinkNode, data['icon'])
    end
    return self.res:LoadSprite(data['icon'])
end

function ProductWidget:UpdateDesc(configData, productType)
    if productType == "item" then
        --self:UpdateItemDesc(configData)
        self.uiWidget.transform:Find("LinkNode_Scroll View").gameObject:SetActive(false)
        self.uiWidget.transform:Find("Weapon_Scroll View").gameObject:SetActive(false)
        if self.itemAttrScrollView == nil then
            self.itemAttrScrollView = ItemScrollView(self.uiWidget.transform:Find("Item_Scroll View"), configData, self.res)
        end
        self.uiWidget.transform:Find("Item_Scroll View").gameObject:SetActive(true)
        self.itemAttrScrollView:SetItem(configData)
    elseif productType == "linkNode" then
        --self.descText.text = configData["desc"]
        if self.linkNodeScrollView == nil then
            self.linkNodeScrollView = LinkNodeScrollView(self.uiWidget.transform:Find("LinkNode_Scroll View/Viewport/Content"), configData)
        end
        self.linkNodeScrollView:Update(configData)
        self.uiWidget.transform:Find("Weapon_Scroll View").gameObject:SetActive(false)
        self.uiWidget.transform:Find("Item_Scroll View").gameObject:SetActive(false)
        self.uiWidget.transform:Find("LinkNode_Scroll View").gameObject:SetActive(true)

    elseif productType == "weapon" then
        self.uiWidget.transform:Find("LinkNode_Scroll View").gameObject:SetActive(false)
        self.uiWidget.transform:Find("Item_Scroll View").gameObject:SetActive(false)
        if self.weaponAtrrScrollView == nil then
            self.weaponAtrrScrollView = WeaponScrollView(self.uiWidget.transform:Find("Weapon_Scroll View/Viewport/Content"), configData, self.res)
        end
        self.weaponAtrrScrollView:UpdateWeaponPanel(configData)
        self.uiWidget.transform:Find("Weapon_Scroll View").gameObject:SetActive(true)
    end
end

function ProductWidget:UpdateItemDesc(configData)
    self.descText.text = ShopUtils.GetItemDesc(configData.id)
end

function ProductWidget:UpdateCostText()
    if self.configData == nil then
        return
    end
    --print(self.configData["name"])
    self.costText.text = ShopUtils.GetProductCost(self.configData["cost"])
end

function ProductWidget:GetLevel()
    if self.productType == "item" then
        local level = self.configData["grade"]
        return level
    end
    return tonumber(Split(tostring(self.configData["id"]), ".")[2])
end

function ProductWidget:SetLevelFrame(level)
    self.levelFrame.sprite = self.res:LoadSprite(UITools.GetLevelFrameImagePath(level));
end

function ProductWidget:SetLock(islock)
    self.isLocked = islock
    if self.isLocked then
        self.unlockImage.enabled = false
        self.lockImage.enabled = true
        self.lockText.text = Main.localizationMgr:GetLocalizationText(209) --"解锁"
    else
        self.unlockImage.enabled = true
        self.lockImage.enabled = false
        self.lockText.text = Main.localizationMgr:GetLocalizationText(208)--"锁定"
    end
end

return ProductWidget