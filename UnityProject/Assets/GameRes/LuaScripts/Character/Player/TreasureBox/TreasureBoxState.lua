local LuaDelegate = require "Tools.LuaDelegate"

local ctor = function (self)
    self.treasureBoxUI = nil
    self.onEnd = nil --luaDelegate
    self.isContinueSellOrGet = false
end

local TreasureBoxState = Class(ctor)

function TreasureBoxState:EnterState()
    if not self:HasTreasureBox() then
        error("[TreasureBoxState:EnterState] GetPlayer().pickedUpTreasureBoxCount <= 0 !!!!")
        return
    end
    self.treasureBoxUI = Main.uiMgr:OpenUI("UI/TreasureBox/TreasureBox")
    self.treasureBoxUI:ShowUI(true)
    self.treasureBoxUI.onClickGet = LuaDelegate(self, self.OnClickGet)
    self.treasureBoxUI.onClickSell = LuaDelegate(self, self.OnClickSell)
    self.treasureBoxUI:SetToggleIsOn(self.isContinueSellOrGet)
    self.treasureBoxUI.onToggleChanged = LuaDelegate(self, self.OnClickToggle)

    self.treasureBoxUI:SetTreasureCount(GetPlayer().pickedUpTreasureBoxCount)

    self:RandomItem()
end

function TreasureBoxState:HasTreasureBox()
    return GetPlayer().pickedUpTreasureBoxCount > 0
end

function TreasureBoxState:RandomItem()
    local itemData = GetGamingMode():GetShop():RandomItem(1)[1]
    self.treasureBoxUI:SetProductWidget(itemData)
    return itemData
end

function TreasureBoxState:OnClickGet(itemConfig)
    GetPlayer().playerItemsManager:AddItemByItemConfig(itemConfig)
    GetPlayer().pickedUpTreasureBoxCount = GetPlayer().pickedUpTreasureBoxCount - 1
    self.treasureBoxUI:SetTreasureCount(GetPlayer().pickedUpTreasureBoxCount)

    if not self:HasTreasureBox() then
        self:OnExit()
        return
    end

    local itemData = self:RandomItem()

    if self.isContinueSellOrGet then
        self:OnClickGet(itemData)
    end
end

function TreasureBoxState:OnClickSell(itemConfig)
    GetPlayer():ModifyGoldNum(self:GetItemSellCoin(itemConfig))
    GetPlayer().pickedUpTreasureBoxCount = GetPlayer().pickedUpTreasureBoxCount - 1
    self.treasureBoxUI:SetTreasureCount(GetPlayer().pickedUpTreasureBoxCount)

    if not self:HasTreasureBox() then
        self:OnExit()
        return
    end

    local itemData = self:RandomItem()

    if self.isContinueSellOrGet then
        self:OnClickSell(itemData)
    end

end

function TreasureBoxState:OnClickToggle(isOn)
    self.isContinueSellOrGet = isOn
end

function TreasureBoxState:GetItemSellCoin(itemConfig)
    return itemConfig["cost"] * 0.7
end

function TreasureBoxState:OnExit()
    self.treasureBoxUI:ShowUI(false)
    if self.onEnd then
        self.onEnd:Invoke()
    end
end

return TreasureBoxState