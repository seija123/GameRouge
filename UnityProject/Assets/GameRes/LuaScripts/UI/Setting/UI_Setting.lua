local UIBase = require("UI.UIBase")

local ctor = function (self)
    self._base._ctor(self)
    self.uiPath = "Assets/GameRes/UI/UI_Setting.prefab"
    self.layer = "Tip"
    self.gameUIRoot = CS.UnityEngine.GameObject.Find("UIRoot(Clone)"):GetComponent("RectTransform")
end

local UI_Setting = Class(UIBase, ctor)

function UI_Setting:OnInit()
    self:GetWidget("Close_Button", "Button").onClick:AddListener(function ()
        self:ShowUI(false)
    end)

    self.soundVolumeSilder = self:GetWidget("Sound_Slider", "Slider")
    self.soundVolumeSilder.normalizedValue = Main.gameSound:GetSoundVolume()
    self.soundVolumeSilder.onValueChanged:AddListener(function (val)
        Main.gameSound:SetSoundVolume(val)
    end)

    self.BGMVolumeSilder = self:GetWidget("BGM_Slider", "Slider")
    self.BGMVolumeSilder.normalizedValue = Main.gameSound:GetBGMVolume()
    self.BGMVolumeSilder.onValueChanged:AddListener(function (val)
        Main.gameSound:SetBGMVolume(val)
    end)


    self.resolutionDropDown = self:GetWidget("resolution_Dropdown", "Dropdown")
    self.resolutionDropDown.onValueChanged:AddListener(function (val)
        if val == 0 then
            CS.UnityEngine.Screen.SetResolution(1280, 720, false);
        elseif val == 1 then
            CS.UnityEngine.Screen.SetResolution(1920, 1080, false);
        elseif val == 2 then
            CS.UnityEngine.Screen.SetResolution(2560, 1440, false);
        end
        CS.UnityEngine.UI.LayoutRebuilder.ForceRebuildLayoutImmediate(self.gameUIRoot);
        CS.UnityEngine.PlayerPrefs.SetInt("Resolution", val)
    end)
    self.resolutionDropDown.value = CS.UnityEngine.PlayerPrefs.GetInt("Resolution")

    self.languageDropDown = self:GetWidget("language_Dropdown", "Dropdown")
    self.languageDropDown.onValueChanged:AddListener(function (val)
        if val == 0 then
            Main.localizationMgr:SetCurrentLanguage("jtzw")
        elseif val == 1 then
            Main.localizationMgr:SetCurrentLanguage("english")
        end
        CS.UnityEngine.PlayerPrefs.SetInt("language", val)
    end)
    self.languageDropDown.value = CS.UnityEngine.PlayerPrefs.GetInt("language")
end

return UI_Setting
