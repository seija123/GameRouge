local UIBase = require("UI.UIBase")

local ctor = function(self)
    self._base._ctor(self)
    self.uiPath = "Assets/GameRes/UI/BattleMain/UI_BattleMain.prefab"
end

local UI_BattleMain = Class(UIBase, ctor)

function UI_BattleMain:OnInit()
    self.healthSlider = self:GetWidget("health_Slider", "Slider")
    self.healthText = self:GetWidget("health_Slider/health_Text", "Text")
    self.coinText = self:GetWidget("Coin_Text", "Text")
    self.settingBtn = self:GetWidget("Setting_Button", "Button")

    self.settingBtn.onClick:AddListener(function ()
        Main.ui_Setting:ShowUI(true)
    end)

    self.time_Text = self:GetWidget("time_Text", "Text")
    self.wave_Text = self:GetWidget("wave_Text", "Text")

    self.expSlider = self:GetWidget("exp_Slider", "Slider")
    self.lvText = self:GetWidget("exp_Slider/exp_Text", "Text")

    Main.gameEventManager:AddListener("OnExpChanged", self, self.OnPlayerExpChanged)
    self:OnPlayerExpChanged(0, 1, 1)
end

function UI_BattleMain:SetHealth(current, max)
    if max == 0 then
        self.healthSlider.normalizedValue = 0
    else
        self.healthSlider.normalizedValue = current / max
    end
    self.healthText.text = current .. "/" .. max
end

function UI_BattleMain:SetCoin(count)
    self.coinText.text = count
end

function UI_BattleMain:OnPlayerExpChanged(exp, needExp, level)
    self.expSlider.normalizedValue = exp / needExp
    self.lvText.text = level
end

local FormatTime = function(timeStamp)
    if timeStamp <= 0 then
        return "00:00"
    end

    local minute = math.floor(timeStamp // 60)
    local second = math.floor(timeStamp - minute * 60)

    local str = ""
    if minute >= 10 then
        str = tostring(minute)
    else
        str = "0"..tostring(minute)
    end

    str = str .. ":"

    if second >= 10 then
        str = str .. tostring(second)
    else
        str = str .. "0"..tostring(second)
    end
    return str
end

function UI_BattleMain:SetTime(timeStamp)
    self.time_Text.text = FormatTime(timeStamp)
end

function UI_BattleMain:SetWave(waveNum)
    local text = Main.localizationMgr:GetLocalizationText(67)
    text = string.format(text, waveNum)
    self.wave_Text.text = text --"第" .. tostring(waveNum) .. "波"
end

function UI_BattleMain:Reset()
    self.wave_Text.text = 0
    self:SetCoin(0)
    self:OnPlayerExpChanged(0, 1, 1)
end

return UI_BattleMain