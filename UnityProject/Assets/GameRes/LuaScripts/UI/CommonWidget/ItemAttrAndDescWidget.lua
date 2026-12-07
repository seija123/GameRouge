local itemAttributes_data = require("LuaGameConfig.itemAttributes_data")

--res: 所属 UI 的 ResHolder，图标等资源跟随 UI 释放
local ctor = function (self, widegt, itemConfig, res)
    assert(res ~= nil, "ItemAttrAndDescWidget: need a ResHolder (pass the owner ui.res)")
    self.res = res
    self.widegt = widegt
    self.itemConfig = itemConfig
    self.contentWidget = self.widegt.transform:Find("Viewport/Content")
    self.descWidget = self.contentWidget:GetChild(0).gameObject
    self.descWidget:SetActive(false)
    self.attrWidget = self.contentWidget:GetChild(1).gameObject
    self.attrWidget:SetActive(false)

    self.attrWidgets = {}

    self:SetItem(self.itemConfig)
end

local ItemAttrAndDescWidget = Class(ctor)

function ItemAttrAndDescWidget:SetItem(itemConfig)
    self.itemConfig = itemConfig

    for i, value in ipairs(self.attrWidgets) do
        value:SetActive(false)
    end

    local attrId = itemConfig["attributeId"]
    if attrId then
        local attrs = itemAttributes_data[attrId]
        for index, value in ipairs(attrs) do
            local widget = self.attrWidgets[index]
            if widget == nil then
                widget = CS.UnityEngine.GameObject.Instantiate(self.attrWidget)
                table.insert(self.attrWidgets, widget)
                widget.transform:SetParent(self.contentWidget)
                widget.transform.localScale = CS.UnityEngine.Vector3.one
            end
            widget:SetActive(true)

            local iconPath = PlayerAttributeUtils.allAttrIconPath[value["attrName"]]
            if iconPath ~= "" and iconPath ~= nil then
                widget.transform:Find("attr_Image").gameObject:GetComponent("Image").sprite = self.res:LoadSprite(iconPath)
                widget.transform:Find("attr_Image").gameObject:SetActive(true)
            else
                widget.transform:Find("attr_Image").gameObject:SetActive(false)
            end
            widget.transform:Find("Text").gameObject:GetComponent("Text").text = PlayerAttributeUtils.GetOperatorText(value["attrName"], value["operator"], value["val"])
        end
    end

    local ItemClass = require(self.itemConfig["luaClassPath"] or "Character/Player/PlayerItem/PlayerItemBase")
    local descText = ItemClass.GetDesc_Static()
    if descText then
        self.descWidget.transform:GetChild(0):GetComponent("Text").text = descText
        self.descWidget:SetActive(true)
    else
        self.descWidget:SetActive(false)
    end

end

function ItemAttrAndDescWidget:SetPlayerItemDesc(playerItem)
    if playerItem == nil then
        return
    end
    local descText = playerItem:GetDesc()
    if descText then
        self.descWidget.transform:GetChild(0):GetComponent("Text").text = descText
        self.descWidget:SetActive(true)
    else
        self.descWidget:SetActive(false)
    end
end

return ItemAttrAndDescWidget