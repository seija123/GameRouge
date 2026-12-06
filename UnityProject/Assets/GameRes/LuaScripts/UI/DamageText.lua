local UIBase = require("UI.UIBase")
local DamageTextItem = require("UI.DamageTextItem")

local ctor = function(self)
    self._base._ctor(self)
    self.uiPath = "Assets/GameRes/UI/DamageText/DamageText.prefab"
    self.layer = "GameScene"

    self.camera = CS.UnityEngine.Camera.main

    self.textTemplate = nil

    self.texts = {}
    self.maxCahceCount = 100
end

local DamageText = Class(UIBase, ctor)

function DamageText:OnInit()
    self.textTemplate = self:GetWidget("text", "Text")
end

function DamageText:ShowText(content, worldPosition, color, fontSize)
    local textItem = self:GetTextItem()
    textItem:SetText(content, worldPosition, color, fontSize)

    local function RecycleTextWeight(self)
        if #self.texts >= self.maxCahceCount then
            textItem:Destroy()
            return
        end
        self.texts[#self.texts + 1] = textItem
        textItem:SetVisible(false)
    end

    Main.timerManager:AddTimer(self, RecycleTextWeight, 0.8)
end

function DamageText:GetTextItem()
    local textItem = self.texts[#self.texts]
    self.texts[#self.texts] = nil
    if textItem == nil then
        local textWidget = CS.UnityEngine.Object.Instantiate(self.textTemplate)
        textWidget.transform:SetParent(self.root.transform)

        textItem = DamageTextItem(textWidget, self.camera)
    end
    return textItem
end

function DamageText:OnClosed()
    Main.updateEvent:Remove(self.updateEventId)
end

return DamageText