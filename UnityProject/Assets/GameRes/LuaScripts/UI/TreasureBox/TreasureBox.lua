local UIBase = require("UI.UIBase")
local UITools = require("Tools.UITools")
local ItemAttrAndDescWidget = require("UI.CommonWidget.ItemAttrAndDescWidget")

local ctor = function (self)
    self._base._ctor(self)
    self.uiPath = "Assets/GameRes/UI/Shop/UI_TreasureBox.prefab"
    self.onClickGet = nil
    self.onClickSell = nil
    self.onToggleChanged = nil
    self.itemConfig = nil
    self.itemAttrsAndDescWidget = nil
end

local TreasureBox = Class(UIBase, ctor)

--override
function TreasureBox:OnInit()
    self.nameText = self:GetWidget("Product1/name", "Text")
    self.typeText = self:GetWidget("Product1/type", "Text")
    self.itemImage = self:GetWidget("Product1/Product_Image", "Image")
    self.itemFrame = self:GetWidget("Product1", "Image")

    self.treasureCountText = self:GetWidget("leftTextureBox_Text", "Text")

    self:GetWidget("Get_Button", "Button").onClick:AddListener(function ()
        if self.onClickGet then
            self.onClickGet:Invoke(self.itemConfig)
        end
    end)

    self:GetWidget("Sell_Button", "Button").onClick:AddListener(function ()
        if self.onClickSell then
            self.onClickSell:Invoke(self.itemConfig)
        end
    end)

    self:GetWidget("excuteType_Toggle", "Toggle").onValueChanged:AddListener(function (isOn)
        if self.onToggleChanged then
            self.onToggleChanged:Invoke(isOn)
        end
    end)
end

function TreasureBox:SetToggleIsOn(isOn)
    self:GetWidget("excuteType_Toggle", "Toggle").isOn = isOn
end

function TreasureBox:SetProductWidget(productData)
    self.itemConfig = productData
    self.nameText.text = Main.localizationMgr:GetLocalizationText(productData["localizationId"])--productData["name"]
    self.typeText.text = Main.localizationMgr:GetLocalizationText(78)--"道具"
    self.itemImage.sprite = CS.ResManager.Instance:LoadSprite(productData['icon'])
    self.itemFrame.sprite = CS.ResManager.Instance:LoadSprite(UITools.GetLevelFrameImagePath(productData["grade"]));
    if self.itemAttrsAndDescWidget == nil then
        self.itemAttrsAndDescWidget = ItemAttrAndDescWidget(self:GetWidget("Product1/Scroll View"), productData)
    else
        self.itemAttrsAndDescWidget:SetItem(productData)
    end

end

function TreasureBox:SetTreasureCount(count)
    self.treasureCountText.text = Main.localizationMgr:GetLocalizationText(226) .. tostring(count) --"剩余宝箱 * " .. tostring(count)
end

return TreasureBox