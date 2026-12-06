local PlayerItemBase = require("Character.Player.PlayerItem.PlayerItemBase")
local ShopUtils = require("Character.Shop.ShopUtils")

local ctor = function(self, player, configData)
    self._base._ctor(self, player, configData)
    self.goldNum = 0
end

local PlayerItem_LuckBag = Class(PlayerItemBase, ctor)

function PlayerItem_LuckBag:OnAdd()
    self._base.OnAdd(self)
    local num = 0
    --运气好必定不亏钱
    if (100 / (GetPlayer().attribute:GetAttrValWithModifiers("luck") + 100) <= math.random()) then
        num = math.random(math.min(ShopUtils.GetProductCost(self.configData["cost"]), 50), 50)
    else
        num = math.random(10, 50)
    end
    
    GetPlayer():ModifyGoldNum(num)
    self.goldNum = self.goldNum + num

    print("PlayerItem_LuckBag:OnAdd" .. tostring(num))
end

function PlayerItem_LuckBag:OnExtend()
    self._base.OnExtend(self)
    local num = 0
    --运气好必定不亏钱
    if (100 / (GetPlayer().attribute:GetAttrValWithModifiers("luck") + 100) <= math.random()) then
        num = math.random(math.min(ShopUtils.GetProductCost(self.configData["cost"]), 50), 50)
    else
        num = math.random(10, 50)
    end
    GetPlayer():ModifyGoldNum(num)
    self.goldNum = self.goldNum + num

    print("PlayerItem_LuckBag:OnExtend" .. tostring(num))
end

function PlayerItem_LuckBag:OnRemove()
    self._base.OnRemove(self)
end

function PlayerItem_LuckBag.GetDesc_Static()
    return Main.localizationMgr:GetLocalizationText(123)--"随机获得10 ~ 50金币"
end

function PlayerItem_LuckBag:GetDesc()
    return string.format(Main.localizationMgr:GetLocalizationText(124), self.goldNum) --"已获得" .. tostring(self.goldNum)
end

return PlayerItem_LuckBag
