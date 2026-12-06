local PlayerAttrUtils = require("Character.Player.PlayerAttributeUtils")
local LinkActionUtils = require("Character.Player.LinkActionSystem.LinkActionUtils")

local ctor = function (self, widget, linkActionConfig)
    self.widget = widget
    self.linkActionConfig = linkActionConfig

    self.descTextWidget = self.widget.transform:Find("DescItem/Text"):GetComponent("Text")

    self.damageItem = self.widget.transform:Find("attrItem").gameObject

    self:Update(self.linkActionConfig)
end

local LinkActionAttrAndDescWidget = Class(ctor)

--PlayerAttributeUtils:GetLocalizationText(name) .. Main.localizationMgr:GetLocalizationText(26) 
function LinkActionAttrAndDescWidget:Update(linkActionConfig)
    local desc = Main.localizationMgr:GetLocalizationText(linkActionConfig["descLocalizationId"])--linkActionConfig["desc"]
    self.descTextWidget.text = desc

    if linkActionConfig["Damage"] ~= nil then
        local damageText = Main.localizationMgr:GetLocalizationText(7) .. tostring(linkActionConfig["Damage"]) -- .. "+ (" .. .. ")"

        for key, value in pairs(linkActionConfig["damageRatios"]) do
            damageText = damageText .. "+ (" .. PlayerAttrUtils:GetLocalizationText(key) .. "*" .. tostring(value) .. ")"
        end
        self.damageItem.transform:GetChild(0).gameObject:GetComponent("Text").text = damageText
        self.damageItem:SetActive(true)
    else
        self.damageItem:SetActive(false)
    end

    self.widget.transform:GetChild(2):GetChild(0).gameObject:GetComponent("Text").text = Main.localizationMgr:GetLocalizationText(197) .. tostring(linkActionConfig["cd"]) .. "s" --"cd:" .. tostring(linkActionConfig["cd"])
    self.widget.transform:GetChild(3):GetChild(0).gameObject:GetComponent("Text").text = Main.localizationMgr:GetLocalizationText(198) ..  LinkActionUtils:GetConditionDesc(linkActionConfig["conditionType"], linkActionConfig["conditionParam"]) --"条件:" .. LinkActionUtils:GetConditionDesc(linkActionConfig["conditionType"], linkActionConfig["conditionParam"])
end

return LinkActionAttrAndDescWidget