local UITools = require("Tools.UITools")

--res: 所属 UI 的 ResHolder，图标等资源跟随 UI 释放
local ctor = function(self, uiWidget, res)
    assert(res ~= nil, "LevelUpItem: need a ResHolder (pass the owner ui.res)")
    self.res = res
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
    self.attrIcon.sprite = self.res:LoadSprite(iconPath)
    self.attrName.text = nameText .. " " .. tostring(configData["level".. tostring(tier) .. "Val"])
    self.attrTierBg.sprite = self.res:LoadSprite(UITools.GetLevelFrameImagePath(tier))
    self.onSelected = onSelected
end

function LevelUpItem:OnSelected()
    if self.onSelected == nil then
        return
    end
    self.onSelected:Invoke(self.configData, self.tier)
end

return LevelUpItem