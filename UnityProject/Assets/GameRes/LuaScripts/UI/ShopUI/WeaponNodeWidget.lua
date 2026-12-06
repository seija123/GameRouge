local UITools = require("Tools.UITools")

local function ctor(self, widget)
    self.widget = widget
    self.iconImage = UITools.FindChildOrChildComponent(self.widget, "icon_Image", "Image") 
    self.frameImage = self.widget:GetComponent("Image")
end

local WeaponNodeWidget = Class(ctor)

function WeaponNodeWidget:UpdateNode(weapon)
    if weapon == nil then
        self:SetEmpty()
        return
    end

    self.iconImage.enabled = true
    self.iconImage.sprite = CS.ResManager.Instance:LoadSprite(weapon.configData["icon"])
    self.frameImage.sprite = CS.ResManager.Instance:LoadSprite(UITools.GetLevelFrameImagePath(weapon.tier))
end

function WeaponNodeWidget:SetEmpty()
    self.iconImage.enabled = false
    self.frameImage.sprite = CS.ResManager.Instance:LoadSprite(UITools.GetLevelFrameImagePath(1))
end

return WeaponNodeWidget