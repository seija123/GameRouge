local LuaEvent = require("Tools.LuaEvent")

local function ctor(self, player)
    self.player = player
    self.allPlayerItem = {} --{"ItemId" = PlayerItem}
    self.onPlayerItemsChanged = LuaEvent()
    
    -- Test!!!
    local itemConfigs = require("LuaGameConfig.item_data")
    --self:AddItemByItemConfig(require("LuaGameConfig.item_data")[4])
    --self:AddItemByItemConfig(require("LuaGameConfig.item_data")[4])
    --self:AddItemByItemConfig(require("LuaGameConfig.item_data")[4])
    --self:AddItemByItemConfig(require("LuaGameConfig.item_data")[4])
    ----
end

local PlayerItemManager = Class(ctor)

function PlayerItemManager:AddItemByItemConfig(itemConfig)
    local item = self.allPlayerItem[itemConfig["id"]]
    if item then
        item:OnExtend()
        self.onPlayerItemsChanged:Invoke()
        return true
    end

    local itemClass = require(itemConfig["luaClassPath"] or "Character/Player/PlayerItem/PlayerItemBase")
    item = itemClass(self.player, itemConfig)
    item:OnAdd()
    self.allPlayerItem[itemConfig["id"]] = item

    self.onPlayerItemsChanged:Invoke()

    return true
end

function PlayerItemManager:RemoveItemByItemConfigId(configId)
    local item = self.allPlayerItem[configId]
    if item == nil then
        return
    end
    item:OnRemove()
    self.allPlayerItem[configId] = nil
    self.onPlayerItemsChanged:Invoke()
end

return PlayerItemManager
