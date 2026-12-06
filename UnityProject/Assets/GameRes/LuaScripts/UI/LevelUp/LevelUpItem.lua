local UITools = require("Tools.UITools")

local ctor = function(self, uiWidget)
    self.uiWidget = uiWidget
    self.configData = nil
    self.tier = 1

    self.attrIcon = self.uiWidget:Find("attrIcon"):GetComponent("Image")
    self.attrName = self.uiWidget:Find("attrName"):GetComponent("Text")
    self.attrTierBg = self.uiWidget:GetComponent("Image")

    self.selectBtn = self.uiWidget:Find("SelectBtn"):GetComponent("Button")
    self.selectBtn.onClick:AddListener(function()
        self:OnSelected()
    end)

    self.onSelected = nil

end

local LevelUpItem = Class(ctor)

function LevelUpItem:InitData(configData, tier, onSelected)
    self.configData = configData
    local iconPath = configData["icon"]
    local nameText = Main.localizationMgr:GetLocalizationText(configData["localizationId"]) --configData["name"]
    self.tier = tier
    self.attrIcon.sprite = CS.ResManager.Instance:LoadSprite(iconPath)
    self.attrName.text = nameText .. " " .. tostring(configData["level".. tostring(tier) .. "Val"])
    self.attrTierBg.sprite = CS.ResManager.Instance:LoadSprite(UITools.GetLevelFrameImagePath(tier))
    self.onSelected = onSelected
end

function LevelUpItem:OnSelected()
    if self.onSelected == nil then
        return
    end
    self.onSelected:Invoke(self.configData, self.tier)
end

return LevelUpItem