local ctor = function(self, widget)
    self.widget = widget
    self.slider = self.widget.gameObject:GetComponent("Slider")
end

local HealthSliderItem = Class(ctor)

function HealthSliderItem:SetTarget(target, offsetY)
    self.widget.gameObject:GetComponent("UI_SceneObjFollower"):SetTarget(target, offsetY)
end

function HealthSliderItem:SetValue(val)
    self.slider.value = val
end

return HealthSliderItem