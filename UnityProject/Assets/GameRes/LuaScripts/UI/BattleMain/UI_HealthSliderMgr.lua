local UIBase = require("UI.UIBase")
local HpSliderClass = require("UI.BattleMain.HealthSliderItem")

local ctor = function(self)
    self._base._ctor(self)
    self.uiPath = "Assets/GameRes/UI/Common/UI_HealthSliderPanel.prefab"

    self.healthSliderPrefab = nil
end

local UI_HealthSliderMgr = Class(UIBase, ctor)

--override
function UI_HealthSliderMgr:OnInit()
    self.healthSliderPrefab = self:GetWidget("Health_Slider").gameObject
end

--target LuaUnityGameObject
function UI_HealthSliderMgr:GenerateNewHealthSlider(target, offsetY)
    local newSlider = CS.UnityEngine.GameObject.Instantiate(self.healthSliderPrefab)
    newSlider:SetActive(true)
    newSlider.transform:SetParent(self.root.transform)

    local HpSlider = HpSliderClass(newSlider)
    HpSlider:SetTarget(target.bind, offsetY)
    return HpSlider
end

function UI_HealthSliderMgr:DestroySlider(slider)
    if slider.widget and not CS.LuaUtils.IsNull(slider.widget) then
        CS.UnityEngine.GameObject.Destroy(slider.widget)
    end
end

return UI_HealthSliderMgr