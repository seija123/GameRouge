local UITools = require("Tools.UITools")

--res: 所属 UI 的 ResHolder，图标等资源跟随 UI 释放
local function ctor(self, widget, res)
    assert(res ~= nil, "WeaponNodeWidget: need a ResHolder (pass the owner ui.res)")
    self.res = res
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
    self.iconImage.sprite = self.res:LoadSprite(weapon.configData["icon"])
    self.frameImage.sprite = self.res:LoadSprite(UITools.GetLevelFrameImagePath(weapon.tier))
end

function WeaponNodeWidget:SetEmpty()
    self.iconImage.enabled = false
    self.frameImage.sprite = self.res:LoadSprite(UITools.GetLevelFrameImagePath(1))
end

return WeaponNodeWidget