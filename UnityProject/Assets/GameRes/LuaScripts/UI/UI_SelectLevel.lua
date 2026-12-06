local UIBase = require("UI.UIBase")

local ctor = function(self)
    self._base._ctor(self)
    self.uiPath = "Assets/GameRes/UI/UI_SelectLevel.prefab"

    self.onSelectedBack = nil --luaDelegate

    self.onSelectedLevel = nil --luaDelegate

    self.allLevelBtns = {}
end

local UI_SelectHero = Class(UIBase, ctor)

--override
function UI_SelectHero:OnInit()
    self:GetWidget("Back_Button", "Button").onClick:AddListener(function()
        if self.onSelectedBack then
            self.onSelectedBack:Invoke()
        end
    end)
end

function UI_SelectHero:InitSelectLevel(levelConfig)
    local levelWidget = self:GetWidget("Scroll View/Viewport/Content")
    local levelBtn = levelWidget:GetChild(0).gameObject
    levelBtn:SetActive(false)

    for index, value in ipairs(levelConfig) do
        local btn = self.allLevelBtns[index]
        if btn == nil then
            btn = CS.UnityEngine.GameObject.Instantiate(levelBtn)
            btn:SetActive(true)
            btn.transform:SetParent(levelWidget)
            btn.transform.localScale = CS.UnityEngine.Vector3.one
            table.insert(self.allLevelBtns, btn)
        end
        btn:GetComponent("Button").onClick:AddListener(function ()
            if self.onSelectedLevel then
                self.onSelectedLevel:Invoke(value)
            end
        end)
        btn.transform:Find("Text").gameObject:GetComponent("Text").text = Main.localizationMgr:GetLocalizationText(value["localizationId"]) --value["sceneName"]
        btn:GetComponent("Image").sprite = CS.ResManager.Instance:LoadSprite(value["buttonIcon"] or "Assets/GameRes/UI/Common/image/itemQualityFrame1.png")
        if index ~= 1 then
            btn.transform:Find("lock").gameObject:SetActive(true)
            btn:GetComponent("Button").enabled = false
        else
            btn.transform:Find("lock").gameObject:SetActive(false)
            btn:GetComponent("Button").enabled = true
        end
    end
    local passedLevelIndex = CS.UnityEngine.PlayerPrefs.GetInt("passedLevel");
    if passedLevelIndex > #levelConfig then
        passedLevelIndex = #levelConfig
    end
    for index = 1, passedLevelIndex do
        self.allLevelBtns[index].transform:Find("lock").gameObject:SetActive(false)
        self.allLevelBtns[index]:GetComponent("Button").enabled = true
    end
end

return UI_SelectHero