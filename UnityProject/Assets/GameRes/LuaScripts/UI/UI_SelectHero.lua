local UIBase = require("UI.UIBase")
local UITools = require("Tools.UITools")
local WeaponScrollView = require("UI.CommonWidget.WeaponAttrWidget")
require("Character.Player.PlayerAttributeUtils")

local ctor = function(self)
    self._base._ctor(self)
    self.uiPath = "Assets/GameRes/UI/UI_SelectHero.prefab"

    self.enterSceneBtn = nil
    self.onClickEnterGame = nil --LuaDelegates

    self.onSelectCharacter = nil --LuaDelegate

    self.onClickBack = nil --luaDelegate

    self.heroConfigID = 1

    self.weaponAttrWidget = nil
    
    self.allPlayerAttrWidegtList = {}
end

local UI_SelectHero = Class(UIBase, ctor)

function UI_SelectHero:OnInit()
    self.enterSceneBtn = self:GetWidget("EnterScene_Button", "Button")
    self.enterSceneBtn.onClick:AddListener(function()
        self:OnClick_EnterGame()
    end)

    self.selectHeroContentWidget = self:GetWidget("SelectHero_ScrollView/Viewport/Content")
    self.heroImage = self:GetWidget("Character_RawImage", "RawImage")

    self:InitCharacters(require("LuaGameConfig.player_character_data"))
    self:ChangeCurrentHero(1)

    self:GetWidget("Back_Button", "Button").onClick:AddListener(function()
        if self.onClickBack then
            self.onClickBack:Invoke()
        end
    end)

end

function UI_SelectHero:InitCharacters(charactersConfig)
    local tempHeroWidget = self.selectHeroContentWidget:GetChild(0).gameObject
    tempHeroWidget:SetActive(false);

    for k, v in ipairs(charactersConfig) do
        local widget = CS.UnityEngine.GameObject.Instantiate(tempHeroWidget)
        widget:SetActive(true);
        widget.transform:SetParent(self.selectHeroContentWidget.transform)
        widget.transform.localScale = CS.UnityEngine.Vector3.one
        local nameText = UITools.FindChildOrChildComponent(widget, "nameBase/name_Text", "Text")
        nameText.text = Main.localizationMgr:GetLocalizationText(v["localizationId"])
        local headImage = UITools.FindChildOrChildComponent(widget, "head_Image", "RawImage")
        headImage.texture = CS.ResManager.Instance:SyncLoadAssetForXLua(v["UIHeadImage"]);
        
        widget:GetComponent("Button").onClick:AddListener(function()
            self:ChangeCurrentHero(k)
        end)
    end
end

--local showAttrList = {
--    {["attrNameText"] = "基础伤害: ", ["attrName"] = "BaseDamage", ["iconPath"] = "Assets/GameRes/UI/Common/Character/atk.png"},
--    {["attrNameText"] = "攻击速度: ", ["attrName"] = "AttackSpeed", ["iconPath"] = "Assets/GameRes/UI/Common/Character/atkSpeed.png"},
--    {["attrNameText"] = "暴击率: ", ["attrName"] = "criticalChance", ["iconPath"] = "Assets/GameRes/UI/Common/Character/criticalAtk.png"},
--    {["attrNameText"] = "暴击伤害: ", ["attrName"] = "criticalDamageFactor", ["iconPath"] = "Assets/GameRes/UI/Common/Character/criticalDamage.png"},
--}
--
--local SetWeaponAttrItemWidget = function (widegt, spritePath, textContent)
--    widegt:Find("attr_Image").gameObject:GetComponent("Image").sprite = CS.ResManager.Instance:LoadSprite(spritePath)
--    widegt:Find("Text").gameObject:GetComponent("Text").text = textContent
--end

function UI_SelectHero:UpdateWeaponPanel(weaponConfigId)
    local mainId, subId = table.unpack(Split(tostring(weaponConfigId), "."))
    local weaponConfig = require("LuaGameConfig.weapon_data")[tonumber(mainId)][tonumber(subId)]

    self:GetWidget("Weapon/weapon_Text", "Text").text = Main.localizationMgr:GetLocalizationText(weaponConfig["localizationId"])
    self:GetWidget("Weapon/weaponFrame/weapon_Image", "Image").sprite = CS.ResManager.Instance:LoadSprite(weaponConfig["icon"])

    if self.weaponAttrWidegt == nil then
        self.weaponAttrWidegt = WeaponScrollView(self:GetWidget("Weapon/Scroll View/Viewport/Content"), weaponConfig)
    end
    self.weaponAttrWidegt:UpdateWeaponPanel(weaponConfig)

    --local scrollViewContentTrans = self:GetWidget("Weapon/Scroll View/Viewport/Content")
--
    --local weaponAttrWidegt = scrollViewContentTrans:GetChild(0).gameObject
    --weaponAttrWidegt:SetActive(false)
    ----SetWeaponAttrItemWidget(weaponAttrWidegt, "Assets/GameRes/UI/Common/Character/atk.png", "基础伤害: " .. tostring(weaponConfig["BaseDamage"]))
----
    ----local atkSpeedWidegt = CS.UnityEngine.GameObject.Instantiate(weaponAttrWidegt)
    ----SetWeaponAttrItemWidget(atkSpeedWidegt, CS.ResManager.Instance:LoadSprite("Assets/GameRes/UI/Common/Character/atkSpeed.png"), "攻击速度: " .. tostring(weaponConfig["AttackSpeed"]))
    --for key, value in ipairs(self.weaponAttrWidegtList) do
    --    value.gameObject:SetActive(false)
    --end
    --
    --local weaponAttrWidegtCount = #self.weaponAttrWidegtList
--
    --local index = 1
    --for index1, value in ipairs(showAttrList) do
    --    local attrWidegt = nil
    --    if index1 <= weaponAttrWidegtCount then
    --        attrWidegt = self.weaponAttrWidegtList[index1]
    --    else
    --        attrWidegt = CS.UnityEngine.GameObject.Instantiate(weaponAttrWidegt).transform
    --        table.insert(self.weaponAttrWidegtList, attrWidegt)
    --    end
--
    --    SetWeaponAttrItemWidget(attrWidegt, value["iconPath"], value["attrNameText"] .. tostring(weaponConfig[value["attrName"]]))
    --    attrWidegt:SetParent(scrollViewContentTrans)
    --    attrWidegt.gameObject:SetActive(true)
    --    index = index1
    --end
--
    --index = index + 1
--
    ----武器的属性加成设置
    --
    --for name, value in pairs(weaponConfig["damageRatios"]) do
    --    local attrWidegt = nil
    --    if index <= weaponAttrWidegtCount then
    --        attrWidegt = self.weaponAttrWidegtList[index]
    --    else
    --        attrWidegt = CS.UnityEngine.GameObject.Instantiate(weaponAttrWidegt).transform
    --        table.insert(self.weaponAttrWidegtList, attrWidegt)
    --    end
--
    --    SetWeaponAttrItemWidget(attrWidegt, PlayerAttributeUtils.allAttrIconPath[name], PlayerAttributeUtils.allAttrLocalizationNames[name] .. "倍率: " .. tostring(value))
    --    attrWidegt:SetParent(scrollViewContentTrans)
    --    attrWidegt.gameObject:SetActive(true)
    --    index = index + 1
    --end

end

local heroInitAttrs = {
    "maxHealth", "defense",	"regeneration",	"MoveSpeed", "dodgeChance", "vampire", "luck"
}

function UI_SelectHero:ChangeHeroAttr(heroConfig)
    local playerStateListNode = self:GetWidget("PlayerState_ScrollView/Viewport/PlayerState")
    local attrNode = playerStateListNode:GetChild(0)
    attrNode.gameObject:SetActive(false)

    for index, value in ipairs(self.allPlayerAttrWidegtList) do
        value:SetActive(false)
    end

    for index, value in ipairs(heroInitAttrs) do
        if heroConfig[value] == nil or heroConfig[value] == 0 then
            --pass
        else
            local widget = self.allPlayerAttrWidegtList[index]
            if widget == nil then
                widget = CS.UnityEngine.GameObject.Instantiate(attrNode.gameObject)
                widget.transform:SetParent(playerStateListNode)
                widget.transform.localScale = CS.UnityEngine.Vector3.one
                table.insert(self.allPlayerAttrWidegtList, widget)
            end
            widget.transform:Find("AttrNameText").gameObject:GetComponent("Text").text = PlayerAttributeUtils:GetLocalizationText(value) .. ": " .. tostring(heroConfig[value])
            widget.transform:Find("attrIcon").gameObject:GetComponent("Image").sprite = CS.ResManager.Instance:LoadSprite(PlayerAttributeUtils.allAttrIconPath[value])
            widget:SetActive(true)
        end
    end

end

function UI_SelectHero:SetHeroFrameHighLight(heroConfigID)
    for i = 1, 4 do
        self.selectHeroContentWidget:GetChild(i):Find("highLight_Image").gameObject:SetActive(false)
    end
    self.selectHeroContentWidget:GetChild(heroConfigID):Find("highLight_Image").gameObject:SetActive(true)
end

function UI_SelectHero:ChangeCurrentHero(heroConfigID)
    self.heroConfigID = heroConfigID
    local heroConfig = require("LuaGameConfig.player_character_data")[heroConfigID]
    local headImagePath = heroConfig["UIHeadImage"]
    self.heroImage.texture = CS.ResManager.Instance:SyncLoadAssetForXLua(headImagePath)

    self:UpdateWeaponPanel(require("LuaGameConfig.player_character_data")[heroConfigID]["WeaponID"])
    self:ChangeHeroAttr(heroConfig)
    self:SetHeroFrameHighLight(heroConfigID)
end

function UI_SelectHero:OnClick_EnterGame()
    if self.onClickEnterGame == nil then
        return
    end
    self.onClickEnterGame:Invoke(self.heroConfigID)
end


return UI_SelectHero