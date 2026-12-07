--res: 所属 UI 的 ResHolder，图标等资源跟随 UI 释放
local ctor = function(self, widegt, weaponConfig, res)
    assert(res ~= nil, "WeaponAttrWidget: need a ResHolder (pass the owner ui.res)")
    self.res = res
    self.scrollViewContentTrans = widegt.transform
    self.weaponConfig = weaponConfig
    self.weaponAttrWidegtList = {}

    self:UpdateWeaponPanel(weaponConfig)
end

local WeaponAttrWidget = Class(ctor)

local showAttrList = {
    {["attrNameText"] = "基础伤害: ", ["languageId"] = 7, ["attrName"] = "BaseDamage", ["iconPath"] = "Assets/GameRes/UI/Common/Character/atk.png"},
    {["attrNameText"] = "攻击速度: ", ["languageId"] = 8, ["attrName"] = "AttackSpeed", ["iconPath"] = "Assets/GameRes/UI/Common/Character/atkSpeed.png"},
    {["attrNameText"] = "暴击率: ", ["languageId"] = 9, ["attrName"] = "criticalChance", ["iconPath"] = "Assets/GameRes/UI/Common/Character/criticalAtk.png"},
    {["attrNameText"] = "暴击伤害: ", ["languageId"] = 10, ["attrName"] = "criticalDamageFactor", ["iconPath"] = "Assets/GameRes/UI/Common/Character/criticalDamage.png"},
}

local SetWeaponAttrItemWidget = function (res, widegt, spritePath, textContent)
    widegt:Find("attr_Image").gameObject:GetComponent("Image").sprite = res:LoadSprite(spritePath)
    widegt:Find("Text").gameObject:GetComponent("Text").text = textContent
end

function WeaponAttrWidget:UpdateWeaponPanel(weaponConfig)
    local scrollViewContentTrans = self.scrollViewContentTrans

    local weaponAttrWidegt = scrollViewContentTrans:GetChild(0).gameObject
    weaponAttrWidegt:SetActive(false)

    for key, value in ipairs(self.weaponAttrWidegtList) do
        value.gameObject:SetActive(false)
    end

    local weaponAttrWidegtCount = #self.weaponAttrWidegtList

    local index = 1
    for index1, value in ipairs(showAttrList) do
        local attrWidegt = nil
        if index1 <= weaponAttrWidegtCount then
            attrWidegt = self.weaponAttrWidegtList[index1]
        else
            attrWidegt = CS.UnityEngine.GameObject.Instantiate(weaponAttrWidegt).transform
            table.insert(self.weaponAttrWidegtList, attrWidegt)
        end

        SetWeaponAttrItemWidget(self.res, attrWidegt, value["iconPath"], Main.localizationMgr:GetLocalizationText(value["languageId"]).. ": " .. tostring(weaponConfig[value["attrName"]]))
        attrWidegt:SetParent(scrollViewContentTrans)
        attrWidegt.transform.localScale = CS.UnityEngine.Vector3.one
        attrWidegt.gameObject:SetActive(true)
        index = index1
    end

    index = index + 1

    --武器的属性加成设置
    
    for name, value in pairs(weaponConfig["damageRatios"]) do
        local attrWidegt = nil
        if index <= weaponAttrWidegtCount then
            attrWidegt = self.weaponAttrWidegtList[index]
        else
            attrWidegt = CS.UnityEngine.GameObject.Instantiate(weaponAttrWidegt).transform
            table.insert(self.weaponAttrWidegtList, attrWidegt)
        end

        SetWeaponAttrItemWidget(self.res, attrWidegt, PlayerAttributeUtils.allAttrIconPath[name], PlayerAttributeUtils:GetLocalizationText(name) .. Main.localizationMgr:GetLocalizationText(26) .. ": " .. tostring(value))
        attrWidegt:SetParent(scrollViewContentTrans)
        attrWidegt.transform.localScale = CS.UnityEngine.Vector3.one
        attrWidegt.gameObject:SetActive(true)
        index = index + 1
    end

end

return WeaponAttrWidget