local UIBase = require("UI.UIBase")

local ctor = function(self)
    self._base._ctor(self)
    self.uiPath = "Assets/GameRes/UI/UI_Main.prefab"

    self.onClickEnterSelectHero = nil  --luaDelegate
end

local UIMain = Class(UIBase, ctor)

function UIMain:OnInit()
    --self._base
    print("Init UIMain!!!")
    local textWidget = self:GetWidget("GameObject/GameStart", "Button")
    textWidget.onClick:AddListener(function()
        if self.onClickEnterSelectHero == nil then
            return
        end
        self.onClickEnterSelectHero:Invoke()
    end)

    self:GetWidget("GameObject/GameSetting", "Button").onClick:AddListener(function()
        Main.ui_Setting:ShowUI(true)
    end)
end

return UIMain