local PlayerItemBase = require("Character.Player.PlayerItem.PlayerItemBase")

local ctor = function(self, player, configData)
    self._base._ctor(self, player, configData)
    self.onSpawnCoinListenerId = nil
end

local PlayerItem_GoldSucker = Class(PlayerItemBase, ctor)

function PlayerItem_GoldSucker:OnInitData()
    self.chance = self.configData["param"]["chance"]
end

function PlayerItem_GoldSucker:OnAdd()
    self._base.OnAdd(self)
    Main.gameEventManager:AddListener("OnSpawnCoin", self, self.OnSpawnCoin)
end

function PlayerItem_GoldSucker:OnSpawnCoin(coin)
    if self.chance < math.random() then
        return  
    end
    coin:MoveToPlayer()
end

function PlayerItem_GoldSucker:OnExtend()
    self._base.OnExtend(self)
    self.chance = self.chance + self.configData["param"]["chance"]
end

function PlayerItem_GoldSucker:OnRemove()
    self._base.OnRemove(self)
    Main.gameEventManager:RemoveListener("OnSpawnCoin", self.onSpawnCoinListenerId)
end

function PlayerItem_GoldSucker.GetDesc_Static()
    return string.format(Main.localizationMgr:GetLocalizationText(121), 20) --"20%的概率直接吸到怪物掉落的金币"
end

function PlayerItem_GoldSucker:GetDesc()
    return string.format(Main.localizationMgr:GetLocalizationText(121), self.chance * 100) --tostring(self.chance * 100) .. "%的概率直接吸到怪物掉落的金币"
end

return PlayerItem_GoldSucker
