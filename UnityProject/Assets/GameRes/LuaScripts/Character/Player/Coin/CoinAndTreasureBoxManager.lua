local UnityGameObjectLoader = require("Tools.UnityGameObjectLoader")
local Coin = require("Character.Player.Coin.Coin")
local TreasureBox = require("Character.Player.Coin.TreasureBox")
local HealItem = require("Character.Player.Coin.HealItem")

local ctor = function(self)
    self.coinCurrentId = 0
    self.coinCount = 0
    self.allCoin = {}

    self.allTreasureBox = {}
    self.boxCurrentId = 0
    self.boxCount = 0

    self.allHealItem = {}
    self.healItemCount = 0
    self.healItemId = 0
end

local CoinAndTreasureBoxManager = Class(ctor)

function CoinAndTreasureBoxManager:SpawnCoin(pos, count)
    --最多100个！
    if self.coinCount >= 100 then
        return
    end
    local initData = {
        pos = CS.UnityEngine.Vector3(pos.x, 1, pos.z),
        spawner = self
    }
    local coin = UnityGameObjectLoader:LoadGameObjectAndBindLuaObj("Assets/GameRes/Character/Model/coin/coin.prefab", Coin, initData);
    coin.count = count

    self.coinCurrentId = self.coinCurrentId + 1
    coin.id = self.coinCurrentId
    self.allCoin[self.coinCurrentId] = coin

    self.coinCount = self.coinCount + 1

    Main.gameEventManager:FireEvent("OnSpawnCoin", coin)
end

function CoinAndTreasureBoxManager:DestroyCoin(coin)
    self.allCoin[coin.id] = nil
    UnityGameObjectLoader:Destroy_BindingLuaGameObject(coin)
    self.coinCount = self.coinCount - 1
end

function CoinAndTreasureBoxManager:DestroyAllCoin()
    for key, coin in pairs(self.allCoin) do
        UnityGameObjectLoader:Destroy_BindingLuaGameObject(coin)
    end
    self.allCoin = {}
    self.coinCurrentId = 0
    self.coinCount = 0
end

function CoinAndTreasureBoxManager:CollectAllCoinToPlayer()
    for key, coin in pairs(self.allCoin) do
        coin:MoveToPlayer()
    end
end

function CoinAndTreasureBoxManager:SpawnBox(pos)
    --最多同时存在50个！
    if self.boxCount >= 50 then
        return
    end
    local initData = {
        pos = CS.UnityEngine.Vector3(pos.x, 0, pos.z),
        spawner = self
    }
    local box = UnityGameObjectLoader:LoadGameObjectAndBindLuaObj("Assets/GameRes/Character/Model/TreasureBox/TreasureBox.prefab", TreasureBox, initData);

    self.boxCurrentId = self.boxCurrentId + 1
    box.id = self.boxCurrentId
    self.allTreasureBox[self.boxCurrentId] = box

    self.boxCount = self.boxCount + 1
end

function CoinAndTreasureBoxManager:DestroyBox(box)
    self.allTreasureBox[box.id] = nil
    UnityGameObjectLoader:Destroy_BindingLuaGameObject(box)
    self.boxCount = self.boxCount - 1
end

function CoinAndTreasureBoxManager:ClearAllBox()
    for key, value in pairs(self.allTreasureBox) do
        UnityGameObjectLoader:Destroy_BindingLuaGameObject(value)
    end
    self.allTreasureBox = {}
    self.boxCount = 0
    self.boxCurrentId = 0
end

function CoinAndTreasureBoxManager:SpawnHealItem(pos)
    --最多同时存在50个！
    if self.healItemCount >= 20 then
        return
    end
    local initData = {
        pos = CS.UnityEngine.Vector3(pos.x, 1, pos.z),
        spawner = self,
    }
    local box = UnityGameObjectLoader:LoadGameObjectAndBindLuaObj("Assets/GameRes/Character/Model/shizi/crossLine.prefab", HealItem, initData);

    self.healItemId = self.healItemId + 1
    box.id = self.healItemId
    self.allHealItem[self.healItemId] = box

    self.healItemCount = self.healItemCount + 1
end

function CoinAndTreasureBoxManager:DestroyHealItem(box)
    self.allHealItem[box.id] = nil
    UnityGameObjectLoader:Destroy_BindingLuaGameObject(box)
    self.healItemCount = self.healItemCount - 1
end

function CoinAndTreasureBoxManager:ClearAllHealItem()
    for key, value in pairs(self.allHealItem) do
        UnityGameObjectLoader:Destroy_BindingLuaGameObject(value)
    end
    self.allHealItem = {}
    self.healItemCount = 0
    self.healItemId = 0
end

return CoinAndTreasureBoxManager