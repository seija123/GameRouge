local LuaDelegate = require("Tools.LuaDelegate")
local ShopUtils = require("Character.Shop.ShopUtils")
local weaponConfigs = require("LuaGameConfig.weapon_data")
local itemConfigs = require("LuaGameConfig.item_data")
local linkNodeConfigs = require("LuaGameConfig.linkAction_data")

local function ctor(self)
    self.onClosed = nil --LuaDelegate    
    self.shopUI = Main.uiMgr:OpenUI("UI/ShopUI/ShopUI")
    self.shopUI:ShowUI(false)
    self.shopUI.onClickCloseShop = LuaDelegate(self, self.OnCloseShopUI)
    self.shopUI.onProductPurchased = LuaDelegate(self, self.OnPurchaseShopProduct)
    self.shopUI.onClickRefreshProduct = LuaDelegate(self, self.OnClickRandomProduct)

    GetPlayer().attribute.onAttributeChanged:Add(self, self.OnPlayerAttributeChanged)

    self.refreshCost = 10
    self.refreshCount = 0

    self.freeRefreshCount = 0

    self.itemConfigs = clone(itemConfigs)
end

local Shop = Class(ctor)

function Shop:OpenShop()
    self.shopUI:ShowUI(true)
    self.shopUI:SetLevelText(GetGamingMode().currentWave)
    self:RandomProduct()

    self.refreshCount = 0
    self.freeRefreshCount = GetPlayer().attribute:GetAttrValWithModifiers("freeRefreshCount")
    self:UpdateRefreshCostText()
end

function Shop:RandomProduct()
    --随机数量
    local weaponCount = 0
    local linkNodeCount = 0
    local itemCount = 0
    --第一关一定会刷新一把武器, 还一定要有一个连锁节点
    if GetGamingMode().currentWave < 2 and GetGamingMode():MustHasWeaponAndLinkNode() then
        weaponCount = 1
        linkNodeCount = 1
    end
    --刷新商品数量
    for i = 1, 4 - weaponCount - linkNodeCount do
        local randomNum = math.random()
        
        if randomNum <= 0.45 then
            itemCount = itemCount + 1
        elseif randomNum <= 0.7 and weaponCount < 1 then --每次最多就一把武器出现好了，因为大部分都用不到什么。
            weaponCount = weaponCount + 1
        else
            linkNodeCount = linkNodeCount + 1
        end
    end
    -----------------
    local weapon_datas = self:RandomWeapon(weaponCount)
    local item_datas = self:RandomItem(itemCount)
    local linkNodes = self:RandomLinkNode(linkNodeCount)

    --print(weaponCount)
    --print(itemCount)
    --print(linkNodeCount)

    local tabUtils = require("Tools.TableUtility")
    --print(tabUtils:ToString(weapon_datas))
    --print(tabUtils:ToString(item_datas))
    --print(tabUtils:ToString(linkNodes))

    for i = 1, weaponCount do
        if not self.shopUI:IsProductNodeLocked(i) then
            self.shopUI:SetProductNode(i, weapon_datas[i], "weapon")
        end
    end

    for i = 1, linkNodeCount do
        if not self.shopUI:IsProductNodeLocked(i + weaponCount) then
            self.shopUI:SetProductNode(i + weaponCount, linkNodes[i], "linkNode")
        end
    end

    for i = 1, itemCount do
        if not self.shopUI:IsProductNodeLocked(i + weaponCount + linkNodeCount) then
            self.shopUI:SetProductNode(i + weaponCount + linkNodeCount, item_datas[i], "item")
        end
    end
end

function Shop:OnPlayerAttributeChanged(attrName, val)
    if attrName ~= "freeRefreshCount" then
        return
    end
    self:UpdateRefreshCostText()
end

function Shop:RandomWeapon(count)
    local weaponConfigResult = {}
    if count == 0 then
        return weaponConfigResult
    end

    local sameWeaponProbability = 0.05 + ShopUtils.GetLuckChance()  --同款武器类型概率
    if GetGamingMode().currentWave <= 2 then
        sameWeaponProbability = sameWeaponProbability + 0.3
    end

    for i = 1, count do
        local tier = ShopUtils.GetTierFromWave(GetGamingMode().currentWave)
        local isSameWeapon = false
        if math.random() <= sameWeaponProbability then
            isSameWeapon = true
        end
        local playerWeapon = GetPlayer().weapon
        if isSameWeapon and playerWeapon ~= nil then
            local weaponConfig = weaponConfigs[playerWeapon.id][tier]
            table.insert(weaponConfigResult, weaponConfig)
        else
            local configCount = #weaponConfigs
            local weaponConfigId = math.random(1, configCount)
            local weaponConfig = weaponConfigs[weaponConfigId][tier]
            table.insert(weaponConfigResult, weaponConfig)
        end
    end
    return weaponConfigResult
end

function Shop:RandomItem(count)
    local result = {}
    if count <= 0 then
        return result
    end

    local items = self:RandomSortItemConfigs()
    for i = 1, count do
        local tier = ShopUtils.GetTierFromWave(GetGamingMode().currentWave)
        --print("tier is " .. tostring(tier))
        for k, v in pairs(items) do
           if v["grade"] == tier then
                table.insert(result, v)
                items[k] = nil
                break
           end
        end
    end

    return result
end

function Shop:RandomSortItemConfigs()
    local items = clone(self.itemConfigs)
    local itemsLength = #items 
    for i = 1, itemsLength do
        local randomIndex = math.random(i, itemsLength)
        local temp = items[randomIndex]
        items[randomIndex] = items[i]
        items[i] = temp
    end
    return items
end

function Shop:RandomLinkNode(count)
    local results = {}
    if count <= 0 then
        return results
    end

    local sameNodeProbability = 0.05 + ShopUtils.GetLuckChance()  --同款武器类型概率
    if GetGamingMode().currentWave <= 2 then
        sameNodeProbability = sameNodeProbability + 0.3
    end

    local preferEquipIds = clone(GetPlayer().playerCharacterData["preferEquipIds"])

    for i = 1, count do
        local tier = ShopUtils.GetTierFromWave(GetGamingMode().currentWave)
        local randomNode = self:RandomGetPlayerLinkNode()
        if math.random() <= sameNodeProbability and randomNode ~= nil then
            local linkNodeData = linkNodeConfigs[tonumber(randomNode.id)][tier]
            table.insert(results, linkNodeData)
        elseif preferEquipIds ~= nil and #preferEquipIds >= 0 and 100 / (GetPlayer().attribute:GetAttrValWithModifiers("luck") + 100) <= math.random() then
            local linkNodeData = linkNodeConfigs[table.remove(preferEquipIds, math.random(1, #preferEquipIds))][tier]
            table.insert(results, linkNodeData)
        else
            local node = linkNodeConfigs[math.random(1, #linkNodeConfigs)][tier]
            --print(node)
            table.insert(results, node)
        end
    end
    return results
end

function Shop:OnPurchaseShopProduct(configData, productType)
    local player = GetPlayer()
    local cost = ShopUtils.GetProductCost(configData["cost"] )
    if cost > player.goldNum then
        print("goldNum is not Enough!!!")
        local content = Main.localizationMgr:GetLocalizationText(211)
        Main.uiMgr:OpenUI("UI.UI_QuickTips.UI_QuickTips"):ShowTips(content)
        return false
    end

    local isSuccess = false
    if productType == "item" then
        isSuccess = self:OnPurchaseItem(configData)
    elseif productType == "weapon" then
        isSuccess = self:OnPurchaseWeapon(configData)
    elseif productType == "linkNode" then
        isSuccess = self:OnPurchaseLinkNode(configData)
    end

    if isSuccess then
        player:ModifyGoldNum(-cost)
    end

    return isSuccess
end

function Shop:OnPurchaseItem(configData)
    local player = GetPlayer()
    return player.playerItemsManager:AddItemByItemConfig(configData)
end

function Shop:OnPurchaseWeapon(configData)
    local player = GetPlayer()
    local weapon = player.weapon
    --武器为空的话直接设置武器
    if player.weapon == nil then
        player:SetWeapon(configData)
        --购买成功
        return true
    end

    --下面是不为空的情况
    local configWeaponId, configWeaponTier = table.unpack(Split(tostring(configData.id), "."))
    configWeaponId = tonumber(configWeaponId)
    configWeaponTier = tonumber(configWeaponTier)
    --武器合成逻辑
    --武器相同并且等级相同,还要保证当前武器不是最高等级，走合成，不会退钱
    if configWeaponId == player.weapon.id and weapon.tier == configWeaponTier and player.weapon.tier < 4 then
        local tierUpNumber = player.weapon.tier + 1
        local tierUpConfig = weaponConfigs[player.weapon.id][tierUpNumber]
        player:SetWeapon(tierUpConfig)
        return true
    end

    --武器覆盖,后面可能会做武器出售的逻辑。
    if weapon.tier < configWeaponTier then
        player:SetWeapon(configData)
        return true
    else
        ShowTips(Main.localizationMgr:GetLocalizationText(230)) --你的武器更厉害！
    end

    return false
end

function Shop:OnPurchaseLinkNode(configData)
    local playerLinkActionMgr = GetPlayer().linkActionNodeManager

    local configId, configTier = GetConfigDataIdAndTier(configData)

    -- 先找相同的进行升级
    local sameNodeIndex = playerLinkActionMgr:FindSameNodeIndex(configData)
    if sameNodeIndex ~= nil and configTier < 4 then
        local tierUpNumber = configTier + 1
        local tierUpConfig = linkNodeConfigs[configId][tierUpNumber]
        playerLinkActionMgr:OverrideNode(sameNodeIndex, tierUpConfig)
        return true
    end

    -- 找到等级较低的进行覆盖
    local sameTypeAndLowerTierNodeIndex = playerLinkActionMgr:FindSameTypeAndLowerTierNodeIndex(configData)
    if sameTypeAndLowerTierNodeIndex ~= nil then
        playerLinkActionMgr:OverrideNode(sameTypeAndLowerTierNodeIndex, configData)
        return true
    end

    -- 找空位置往里面塞
    local emptySocketIndex = playerLinkActionMgr:FindEmptyLinkNodeSocketIndex()
    if emptySocketIndex then
        playerLinkActionMgr:AddNodeByConfigId(emptySocketIndex, configData.id)
        return true
    else
        ShowTips(Main.localizationMgr:GetLocalizationText(231)) --没有技能格子了！
    end

    return false
end

function Shop:RandomGetPlayerLinkNode()
    return GetPlayer().linkActionNodeManager:RandomGetLinkNode()
end

function Shop:OnClickRandomProduct()
    if self.freeRefreshCount > 0 then
        self.freeRefreshCount = self.freeRefreshCount - 1
        self:UpdateRefreshCostText()
        self:RandomProduct()
        return
    end

    local player = GetPlayer()
    local refreshCost = self:GetRefreshCost()
    if player.goldNum < refreshCost then
        print("[Shop:OnClickRandomProduct] player.goldNum is not enough")
        return
    end
    player:ModifyGoldNum(-refreshCost)
    self.refreshCount = self.refreshCount + 1

    self:UpdateRefreshCostText()
    self:RandomProduct()
end

function Shop:GetRefreshCost()
    local currentWave = GetGamingMode().currentWave
    return math.floor(math.max(currentWave + currentWave * 0.5 * (1 + self.refreshCount), 1))
end

function Shop:UpdateRefreshCostText()
    if self.freeRefreshCount > 0 then
        self.shopUI:SetRefreshCostText(Main.localizationMgr:GetLocalizationText(224))
        return
    end
    self.shopUI:SetRefreshCostText(self:GetRefreshCost())
end

function Shop:OnCloseShopUI()
    self.shopUI:ShowUI(false)
    if self.onClosed ~= nil then
        self.onClosed:Invoke()
    end
end

function Shop:Dispose()
    Main.uiMgr:CloseUI("UI/ShopUI/ShopUI")
end

return Shop
