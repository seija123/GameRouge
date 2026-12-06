local LinkActionBase = require("Character.Player.LinkActionSystem.LinkActionBase")
local LinkAction_SpareBlade = require("Character.Player.LinkActionSystem.LinkAction_SpareBlade")
local LinkAction_SpareBullet = require("Character.Player.LinkActionSystem.LinkAction_SpareBullet")
local LinkAction_LargeBlade = require("Character.Player.LinkActionSystem.LinkAction_LargeBlade")
local LinkActionConfig = require("LuaGameConfig.linkAction_data")
local LuaEvent = require("Tools.LuaEvent")

local function ctor(self, player)
    self.player = player
    self.linkActionNodes = {}  --有可能不是连续的列表，所有谨慎使用ipairs进行遍历
    self.maxCount = 3    

    self.onLinkNodeChanged = LuaEvent()
end

local LinkActionNodeManager = Class(ctor)

function LinkActionNodeManager:GetNode(index)
    return self.linkActionNodes[index] or nil
end

function LinkActionNodeManager:AddNodeByConfigId(linkIndex, configID)
    if linkIndex > self.maxCount then
        error("[LinkActionNodeManager][AddNodeByConfigId] linkIndex is out of range!!!!")
        return
    end

    if self.linkActionNodes[linkIndex] ~= nil then
        self.linkActionNodes[linkIndex]:Dispose()
    end
    local mainId, subId = table.unpack(Split(tostring(configID), "."))
    local nodeData = LinkActionConfig[tonumber(mainId)][tonumber(subId)]
    local nodeClass = require(nodeData["classPath"])
    self.linkActionNodes[linkIndex] = nodeClass(linkIndex, nodeData)

    self.onLinkNodeChanged:Invoke(self)
end

function LinkActionNodeManager:AddNode(configData)
    local emptyIndex = nil
    for i = 1, self.maxCount do
        if self.linkActionNodes[i] == nil then
            emptyIndex = i
        end
    end
    --有空的位置就直接加上去
    if emptyIndex ~= nil then
        self:AddNodeByConfigId(emptyIndex, configData)
        return true
    end

    --找同级进行升级
    --for i, v in ipairs(self.linkActionNodes) do
    --    local mainId, subId = table.unpack(Split(tostring(configData["id"]), "."))
    --    if v.id == mainId and v.tier < 4 then
    --        local newTier = 0
    --        if v.tier == subId then --合成
    --            newTier = tonumber(v.tier) + 1
    --        elseif v.tier < subId then --覆盖
    --            newTier = subId
    --            --把之前的卖掉
    --        end
    --         
    --        local tierUpConfigData = LinkActionConfig[tonumber(mainId)][newTier]
    --        if tierUpConfigData ~= nil then
    --            self:AddNodeByConfigId(tierUpConfigData.id)
    --            return true
    --        end
    --    end
    --end

    return false
end

function LinkActionNodeManager:ChangeSort(index1, index2)
    if self.linkActionNodes[index1] == nil then
        print("[LinkActionNodeManager:ChangeSort] index1 is empty")
        return
    end

    if self.linkActionNodes[index2] == nil then
        print("[LinkActionNodeManager:ChangeSort] index2 is empty")
        return
    end

    self.linkActionNodes[index1].linkIndex = index2
    self.linkActionNodes[index2].linkIndex = index1

    local temp = self.linkActionNodes[index1]
    self.linkActionNodes[index1] = self.linkActionNodes[index2]
    self.linkActionNodes[index2] = temp

    self.onLinkNodeChanged:Invoke(self)
end

function LinkActionNodeManager:FindSameNodeIndex(configData)
    local id, tier = GetConfigDataIdAndTier(configData)
    for i = 1, self.maxCount do
        if self.linkActionNodes[i] ~= nil then
            if self.linkActionNodes[i].id == id and self.linkActionNodes[i].tier == tier then
                return i
            end
        end
    end
    return nil
end

function LinkActionNodeManager:FindSameTypeAndLowerTierNodeIndex(configData)
    local id, tier = GetConfigDataIdAndTier(configData)
    for i = 1, self.maxCount do
        if self.linkActionNodes[i] ~= nil then
            if self.linkActionNodes[i].id == id and self.linkActionNodes[i].tier < tier then
                return i
            end
        end
    end
    return nil
end

function LinkActionNodeManager:OverrideNode(index, configData)
    self:AddNodeByConfigId(index, configData.id)
end

function LinkActionNodeManager:FindEmptyLinkNodeSocketIndex()
    for i = 1, self.maxCount do
        if self.linkActionNodes[i] == nil then
            return i
        end
    end
    return nil
end

function LinkActionNodeManager:RandomGetLinkNode()
    local allLinkNodes = {}
    for i = 1, self.maxCount do
        local node = self.linkActionNodes[i]
        if node ~= nil then
            table.insert(allLinkNodes, node)
        end
    end

    local count = #allLinkNodes
    if count <= 0 then
        return nil
    end
    return allLinkNodes[math.random(1, count)]
end

function LinkActionNodeManager:SellNode(nodeIndex)
    if self:GetNode(nodeIndex) == nil then
        print("[LinkActionNodeManager:SellNode] NodeIndex " .. tostring(nodeIndex) .. "is nil. Cant sold it!!!!")
        return
    end
    --给玩家钱
    local sellingPrice = self:GetNodeSellingPrice(nodeIndex)
    self.player:ModifyGoldNum(sellingPrice)
    --把原来的设置为空
    self.linkActionNodes[nodeIndex]:Dispose()
    self.linkActionNodes[nodeIndex] = nil
    --把后面的节点往前移动。
    for i = nodeIndex, self.maxCount do
        if self.linkActionNodes[i + 1] == nil then
            break
        end
        self.linkActionNodes[i] = self.linkActionNodes[i + 1]
        self.linkActionNodes[i].linkIndex = nodeIndex
        self.linkActionNodes[i + 1] = nil
    end
    --广播一下linkNode变化了
    self.onLinkNodeChanged:Invoke(self)
end

function LinkActionNodeManager:GetNodeSellingPrice(nodeIndex)
    local node = self:GetNode(nodeIndex)
    if node == nil then
        print("[LinkActionNodeManager:GetNodeSellingPrice] NodeIndex " .. tostring(nodeIndex) .. "is nil. Cant Get Selling Price!!!!")
        return
    end
    return node.configData["cost"] * 0.6
end

return LinkActionNodeManager