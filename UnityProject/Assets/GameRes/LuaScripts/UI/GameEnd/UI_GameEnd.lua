local UIBase = require("UI.UIBase")
local WeaponPanel = require("UI.ShopUI.PlayerWeaponAndLinkNodePanels")
local ItemPanel = require("UI.ShopUI.PlayerItemsPanel")
local PlayerAttr = require("UI.ShopUI.PlayerAttributesPanel")

local ctor = function(self)
    self._base._ctor(self)
    self.uiPath = "Assets/GameRes/UI/UI_GameEnd.prefab"
end

local GameEnd = Class(UIBase, ctor)

function GameEnd:OnInit()
    --self._base
    print("Init GameEnd!!!")
    self.querenButton = self:GetWidget("queren_Button", "Button")
    self.querenButton.onClick:AddListener(function()
        Main.gameModeManger:ChangeGameMode("GameStart")
    end)

    self.againBtn = self:GetWidget("again_Button", "Button")
    self.againBtn.onClick:AddListener(function()
        Main.gameModeManger:ChangeGameMode("Gameing", GetGamingMode().levelConfigData)
    end)

    self.weaponPanel = WeaponPanel(self:GetWidget("WeaponAndLinkNodesPanel"), self.res)
    self.weaponPanel:InitOnlyForShow()

    self.itemPanel = ItemPanel(self:GetWidget("Items_ScrollView"), self.res)
    self.itemPanel:Update()
    self.attrPanel = PlayerAttr(self:GetWidget("PlayerState_ScrollView"), self.res)
end



function GameEnd:SetPlayerWeapon(weapon, linkActionNodeManager)
    self.weaponPanel:InitOnlyForShow()
    self.itemPanel:Update()
    self.attrPanel:UpdatePlayerState()
    self.weaponPanel:OnWeaponChanged(weapon)
    self.weaponPanel:OnLinkNodeChanged(linkActionNodeManager)
    self:SetPlayerIcon()
    self:InitSettlement()
end

function GameEnd:SetPlayerIcon()
    local playerConfig = GetPlayer().playerCharacterData
    self:GetWidget("Character/PlayerHeadWidget/head_Image").gameObject:GetComponent("RawImage").texture = self:LoadAsset(playerConfig["UIHeadImage"])
    self:GetWidget("Character/PlayerHeadWidget/nameBase/name_Text").gameObject:GetComponent("Text").text = Main.localizationMgr:GetLocalizationText(playerConfig["localizationId"])--playerConfig["name"]
end

local settlementKeys = {"sceneName", "currentWave", "playerMaxDamage", "killedMonsterCount", "allGotCoin"}

function GameEnd:InitSettlement()
    local settlementPanel = self:GetWidget("Settlement/Scroll View/Viewport/Content")
    for index, value in ipairs(settlementKeys) do
        if value == "sceneName" then
            settlementPanel:GetChild(index - 1).gameObject:GetComponent("Text").text = Main.localizationMgr:GetLocalizationText(219) .. Main.localizationMgr:GetLocalizationText(GetGamingMode().levelConfigData["localizationId"])  --"关卡名字："
        elseif value == "currentWave" then
            settlementPanel:GetChild(index - 1).gameObject:GetComponent("Text").text = Main.localizationMgr:GetLocalizationText(220) .. tostring(GetGamingMode().currentWave) -- .."最终关卡："
        elseif value == "playerMaxDamage" then
            settlementPanel:GetChild(index - 1).gameObject:GetComponent("Text").text = Main.localizationMgr:GetLocalizationText(221) .. tostring(Main.gameAchievement.playerMaxDamage) --"最高伤害："
        elseif value == "killedMonsterCount" then
            settlementPanel:GetChild(index - 1).gameObject:GetComponent("Text").text = Main.localizationMgr:GetLocalizationText(222) .. tostring(Main.gameAchievement.killedMonsterCount) --"击杀怪物：" .. tostring(Main.gameAchievement.killedMonsterCount)
        elseif value == "allGotCoin" then
            settlementPanel:GetChild(index - 1).gameObject:GetComponent("Text").text = Main.localizationMgr:GetLocalizationText(223) .. tostring(Main.gameAchievement.allGotCoin)--"获得金币：" .. tostring(Main.gameAchievement.allGotCoin)
        end
    end
end

function GameEnd:SetWin(isWin, isEndless)
    local showText = ""
    if isWin then
        showText = Main.localizationMgr:GetLocalizationText(214)--"游戏胜利！"
    else
        showText = Main.localizationMgr:GetLocalizationText(215)--"游戏失败！"
    end

    if isEndless then
        showText = Main.localizationMgr:GetLocalizationText(216)--"过关！"
    end

    self:GetWidget("WinOrFail_Text", "Text").text = showText
end

function GameEnd:Dispose()
    self.attrPanel:Dispose()
end

return GameEnd