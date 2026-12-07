local UITools = require("Tools.UITools")
local LinkNodeWidget = require("UI.ShopUI.LinkNodeWidget")
local WeaponNodeWidget = require("UI.ShopUI.WeaponNodeWidget")
local LuaDelegate = require("Tools.LuaDelegate")
local WeaponScrollView = require("UI.CommonWidget.WeaponAttrWidget")
local LinkNodeScrollView = require("UI.CommonWidget.LinkActionAttrAndDescWidget")

--res: 所属 UI 的 ResHolder，传给子 widget，图标等资源跟随 UI 释放
local function ctor(self, uiPanel, res)
    assert(res ~= nil, "PlayerWeaponAndLinkNodePanels: need a ResHolder (pass the owner ui.res)")
    self.res = res
    self.panel = uiPanel

    self.weaponDescScrollView = nil--WeaponScrollView()
    self.linkNodeDescScrollView = nil

    self.weaponAndLinkActionNodeDescPanel = self.panel:Find("WeaponDesc")
    self.weaponAndLinkActionNodeDescPanel:GetComponent("Button").onClick:AddListener(function()
        self.weaponAndLinkActionNodeDescPanel.gameObject:SetActive(false)
    end)

    self.weaponNode = WeaponNodeWidget(UITools.FindChildOrChildComponent(self.panel, "Weapon"), self.res)
    self.weaponNode.widget:GetComponent("Button").onClick:AddListener(function()
        self:OnOpenWeaponDesc()
    end)

    self.weaponChangedListenerId = GetPlayer().onWeaponChanged:Add(self, self.OnWeaponChanged)

    self:InitPlayerWeapon()

    local luaDelegate = LuaDelegate(self, self.OnDragLinkNodeEnd)
    local onClickLinkNodeDelegate = LuaDelegate(self, self.OnOpenLinkNodeDesc)

    local linkNodeUINode1 = UITools.FindChildOrChildComponent(self.panel, "CurrentPlayerLinkNodes/Node1")
    self.linkNode1 = LinkNodeWidget(linkNodeUINode1, 1, self.res)
    self.linkNode1.onDragEnd = luaDelegate
    self.linkNode1.onClick = onClickLinkNodeDelegate
    local linkNodeUINode2 = UITools.FindChildOrChildComponent(self.panel, "CurrentPlayerLinkNodes/Node2")
    self.linkNode2 = LinkNodeWidget(linkNodeUINode2, 2, self.res)
    self.linkNode2.onDragEnd = luaDelegate
    self.linkNode2.onClick = onClickLinkNodeDelegate
    local linkNodeUINode3 = UITools.FindChildOrChildComponent(self.panel, "CurrentPlayerLinkNodes/Node3")
    self.linkNode3 = LinkNodeWidget(linkNodeUINode3, 3, self.res)
    self.linkNode3.onDragEnd = luaDelegate
    self.linkNode3.onClick = onClickLinkNodeDelegate

    self.linkNodeChangedListenerId = GetPlayer().linkActionNodeManager.onLinkNodeChanged:Add(self, self.OnLinkNodeChanged)
    self:InitLinkNodes()

end

local PlayerWeaponAndLinkNodePanels = Class(ctor)

--不能卖装备，编辑连锁什么的...
function PlayerWeaponAndLinkNodePanels:InitOnlyForShow()
    self.linkNode1:SetDragEnabled(false)
    self.linkNode2:SetDragEnabled(false)
    self.linkNode3:SetDragEnabled(false)

    self.weaponAndLinkActionNodeDescPanel:Find("Sell_Button").gameObject:SetActive(false)
end

function PlayerWeaponAndLinkNodePanels:InitPlayerWeapon()
    self:OnWeaponChanged(GetPlayer().weapon)
end

function PlayerWeaponAndLinkNodePanels:InitLinkNodes()
    self:OnLinkNodeChanged(GetPlayer().linkActionNodeManager)
end

function PlayerWeaponAndLinkNodePanels:OnLinkNodeChanged(linkActionMgr)
    --是不是写个迭代器好点呀。
    --local count = linkActionMgr.maxCount
    --就直接先默认3个吧
    for i = 1, 3 do
        local node = linkActionMgr:GetNode(i)
        if node ~= nil then
            self["linkNode" .. tostring(i)]:UpdateNode(node)
        else
            self["linkNode" .. tostring(i)]:SetEmpty()
        end
    end
end

function PlayerWeaponAndLinkNodePanels:OnWeaponChanged(weapon)
    if weapon == nil then
        self.weaponNode:SetEmpty()
    end

    self.weaponNode:UpdateNode(weapon)
end

--虽然用不太到万一哪天想销毁商店UI呢
function PlayerWeaponAndLinkNodePanels:Dispose()
    GetPlayer().linkActionNodeManager.onLinkNodeChanged:Remove(self.linkNodeChangedListenerId)
    GetPlayer().onWeaponChanged:Remove(self.weaponChangedListenerId)
end

function PlayerWeaponAndLinkNodePanels:OnDragLinkNodeEnd(linkNodeWidget)
    for i = 1, 3 do
        local nodeWidget = self["linkNode" .. tostring(i)]
        if linkNodeWidget ~= nodeWidget and not nodeWidget.isEmpty then
            if CS.UnityEngine.Vector3.Distance(linkNodeWidget.widget.transform.position, nodeWidget.widget.transform.position) <= 60 then
                GetPlayer().linkActionNodeManager:ChangeSort(nodeWidget.index, linkNodeWidget.index)
            end
        end
    end
end

function PlayerWeaponAndLinkNodePanels:OnOpenLinkNodeDesc(widget)
    self.weaponAndLinkActionNodeDescPanel.gameObject:SetActive(true)
    self.weaponAndLinkActionNodeDescPanel.position = widget.position + CS.UnityEngine.Vector3(100, 0, 0)
    
    self.weaponAndLinkActionNodeDescPanel:Find("Name"):GetComponent("Text").text = Main.localizationMgr:GetLocalizationText(widget.linkNode.configData["localizationId"] or widget.linkNode.configData["name_localizationId"]) --widget.linkNode.configData["name_localizationId"]
    --self.weaponAndLinkActionNodeDescPanel:Find("Desc"):GetComponent("Text").text = widget.linkNode.configData["name"]
    if self.linkNodeDescScrollView == nil then
        self.linkNodeDescScrollView = LinkNodeScrollView(self.weaponAndLinkActionNodeDescPanel:Find("LinkNode_Scroll View/Viewport/Content"), widget.linkNode.configData)
    end
    self.linkNodeDescScrollView:Update(widget.linkNode.configData)
    self.weaponAndLinkActionNodeDescPanel:Find("LinkNode_Scroll View").gameObject:SetActive(true)
    self.weaponAndLinkActionNodeDescPanel:Find("Weapon_Scroll View").gameObject:SetActive(false)

    local sellBtn = self.weaponAndLinkActionNodeDescPanel:Find("Sell_Button").gameObject:GetComponent("Button")
    sellBtn.onClick:RemoveAllListeners()
    sellBtn.onClick:AddListener(function()
        GetPlayer().linkActionNodeManager:SellNode(widget.index)
        self.weaponAndLinkActionNodeDescPanel.gameObject:SetActive(false)
    end)

end

function PlayerWeaponAndLinkNodePanels:OnOpenWeaponDesc()
    local playerWeapon = GetPlayer().weapon
    if playerWeapon == nil then
        return
    end

    self.weaponAndLinkActionNodeDescPanel.gameObject:SetActive(true)
    self.weaponAndLinkActionNodeDescPanel.position = self.weaponNode.widget.transform.position + CS.UnityEngine.Vector3(100, 0, 0)
    self.weaponAndLinkActionNodeDescPanel:Find("Name"):GetComponent("Text").text = Main.localizationMgr:GetLocalizationText(playerWeapon.configData["localizationId"] )--playerWeapon.configData["name"]
    --self.weaponAndLinkActionNodeDescPanel:Find("Desc"):GetComponent("Text").text = playerWeapon.configData["name"]
    if self.weaponDescScrollView == nil then
        self.weaponDescScrollView = WeaponScrollView(self.weaponAndLinkActionNodeDescPanel:Find("Weapon_Scroll View/Viewport/Content"), playerWeapon.configData, self.res)
    end
    self.weaponAndLinkActionNodeDescPanel:Find("Weapon_Scroll View").gameObject:SetActive(true)
    self.weaponAndLinkActionNodeDescPanel:Find("LinkNode_Scroll View").gameObject:SetActive(false)
    self.weaponDescScrollView:UpdateWeaponPanel(playerWeapon.configData)

    local sellBtn = self.weaponAndLinkActionNodeDescPanel:Find("Sell_Button").gameObject:GetComponent("Button")
    sellBtn.onClick:RemoveAllListeners()
    sellBtn.onClick:AddListener(function()
        GetPlayer():SellWeapon()
        self.weaponAndLinkActionNodeDescPanel.gameObject:SetActive(false)
    end)
    
end

return PlayerWeaponAndLinkNodePanels