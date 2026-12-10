local UnityGameObjectLoader = require("Tools.UnityGameObjectLoader")
local GameBase = require("GameMode.GameModeBase")
local MonsterSpawner = require("Character.Monster.MonsterSpawner")
local PlayerCharacterConfig = require("LuaGameConfig.player_character_data")
local Shop = require("Character.Shop.Shop")
local ShopUtil = require("Character.Shop.ShopUtils")
local LuaDelegate = require("Tools.LuaDelegate")
local MonsterGroup = require("LuaGameConfig.MonsterGroup")
local MonsterSpawnerMgr = require("GameLevel.MonsterSpawnerMgr")
local levelConfig = require("LuaGameConfig.LevelData")
local LevelUpState = require("Character.Player.LevelUp.LevelUpState")
local TreasureBoxState = require("Character.Player.TreasureBox.TreasureBoxState")

local ctor = function(self, gameModeManager)
    self._base._ctor(self, gameModeManager)

    self.player = nil

    self.monsterSpawner = MonsterSpawner()

    self.currentTime = 0
    self.waitTime = 5

    self.gameState = nil -- "Shop", "Playing", "LevelUp"
    self.currentWave = 1
    self.levelConfigData = nil
    self.allMonsterSpawnerMgr = {}
    self.currentWaveDatas = nil

    self.isPauseTimeGoing = false

    self.shop = nil

    self.coinAndTreasureBoxManager = require("Character.Player.Coin.CoinAndTreasureBoxManager")()

    self.levelUpState = nil

    self.treasureBoxState = nil

    self.battleMainUI = nil

end

local Gameing = Class(GameBase, ctor)

function Gameing:OnEnter(levelConfig)
    print("Gameing:OnEnter")

    self.levelID = nil
    self.gameState = nil --"Playing"
    self.isEndless = levelConfig["isEndless"]
    self.endlessStartLevel = levelConfig["endlessStartLevel"]
    self.musthasWeaponAndLinkNode = levelConfig["musthasWeaponAndLinkNode"]
    if self.musthasWeaponAndLinkNode == nil then
        self.musthasWeaponAndLinkNode = true
    end

    if levelConfig["TierChanceOverrideData"] then
        ShopUtil.OverrideTierChanceData(levelConfig["TierChanceOverrideData"])
    else
        ShopUtil.RestTierChanceData()
    end

    self.battleMainUI = Main.uiMgr:OpenUI("UI.BattleMain.UI_BattleMain");
    self.battleMainUI:Reset()

    Main.gameAchievement:ResetAll()

    --self.levelConfigData = require("LuaGameConfig.YaoGuaiForest")
    self.levelConfigData = levelConfig
    self:EnterLevel(levelConfig and levelConfig["id"] or 1)

    self:SetPlayerByConfigId(self.gameManager.selectedHeroID)
    Main.gameEventManager:FireEvent("OnLevelStart")

    --这个必须要在这里初始化，因为要用到玩家的一些数据了。
    if self.levelUpState == nil then
        self.levelUpState = LevelUpState()
    end

    if self.treasureBoxState == nil then
        self.treasureBoxState = TreasureBoxState()
    end

end

function Gameing:SetPlayerByConfigId(configID)
    if self.player ~= nil then
        UnityGameObjectLoader:Destroy_BindingLuaGameObject(self.player)
        self.player = nil
    end

    local characterData = PlayerCharacterConfig[configID]

    self.player = UnityGameObjectLoader:LoadGameObjectAndBindLuaObj(characterData['prefabPath'], require("Character.Player.Player"), characterData)
    self.player.onDied = LuaDelegate(self, function (self)
        self:EndGame(false)
    end)

    self.player.onHealthChanged = LuaDelegate(self, self.OnPlayerHealthChanged)
    self:OnPlayerHealthChanged(self.player:GetCurrentHealth(), self.player:GetMaxHealth())

    self.player.onGoldNumChanged:Add(self, self.OnPlayerGoldNumChanged) --LuaDelegate(self, self.OnPlayerGoldNumChanged)
    self:OnPlayerGoldNumChanged(self.player.goldNum, 0)
end

function Gameing:Update()
    if self.gameState == "Playing" then
        self:SpawnMonster()
    elseif self.gameState == "Shop" then
        --pass
    elseif self.gameState == "LevelUp"  then
        -- pass
    elseif self.gameState == "TreasureBox" then
        --pass
    elseif self.gameState == "GameEnd" then
        --pass
    end
    --if CS.UnityEngine.Input.GetKeyDown(CS.UnityEngine.KeyCode.C) then
    --    self:EnterShop()
    --    --pause Game
    --end

    self:RefreshLevelTimeText()
end

function Gameing:EnterPlaying()
    print("Gameing:EnterPlayingGameing:EnterPlaying")
    self.gameState = "Playing"
    self.currentTime = 0
    self:SetCurrentWave(self.currentWave + 1)
    self:ResetPlayer()
    Main.IsGamePause = false
    Main.gameEventManager:FireEvent("OnLevelStart")
end

function Gameing:ResetPlayer()
    if self.player:IsDied() then
        return
    end

    self.player:HealAllHealth()
    self.player.buffManager:RemoveAllBuff()
    --self.coinAndTreasureBoxManager:DestroyAllCoin()
    self.coinAndTreasureBoxManager:CollectAllCoinToPlayer()
    self.coinAndTreasureBoxManager:ClearAllBox()
    self.coinAndTreasureBoxManager:ClearAllHealItem()
end

function Gameing:OnPlayerHealthChanged(currentHealth, maxHealth)
    self.battleMainUI:SetHealth(currentHealth, maxHealth)
end

function Gameing:OnPlayerGoldNumChanged(currentGoldNum, changedVal)
    self.battleMainUI:SetCoin(currentGoldNum)
end

function Gameing:SpawnMonster()
    --直接暂停时间的流逝呢。。。
    if not self.isPauseTimeGoing then
        self.currentTime = self.currentTime + CS.UnityEngine.Time.deltaTime
    end
    
    
    if self:IsCurrentWaveEnd() then
        self:ResetPlayer()
        if self:IsGameOver() then
            self:EndGame(true)
            return
        end
        Main.gameEventManager:FireEvent("OnLevelEnd")
        Main.IsGamePause = true

        --把怪物清理一下
        Main.timerManager:AddTimer(nil, function()
            if ExplosionEffectPool then
                ExplosionEffectPool:ClearAll()
            end
            UnityGameObjectLoader:ClearPool()
        end, 0.3)

        self:EnterLevelUp()
        --self:EnterShop()
        return
    end

    --if self.monsterSpawner.monsterCount >= 200 then
    --    return
    --end

    for i, v in ipairs(self.allMonsterSpawnerMgr) do
        v:Update()
    end

end

function Gameing:IsCurrentWaveEnd()
    local levelTime = self.currentWaveDatas[self:GetCurrentConfigWave()]["LevelTime"]
    if levelTime == -1 then
        return false
    end

    return self.currentTime >= self.currentWaveDatas[self:GetCurrentConfigWave()]["LevelTime"]
end

function Gameing:EnterLevel(levelID)
    self.levelID = levelID
    self.levelConfigData = levelConfig[levelID]
    CS.GameSceneLoader.LoadScene(self.levelConfigData["resPath"])

    local waveData = require("LuaGameConfig." .. self.levelConfigData["waveConfigName"])
    self.currentWaveDatas = waveData
    --初始化所有的怪物生成器
    self:SetCurrentWave(1)
    self.gameState = "Playing"

end

--可以记录一下，思路就是 index %（length - startIndex + 1） 然后右移 startIndex个数
local CalCulateEndlessCurrentLevel = function(index, length, startIndex)
	local index = index
	local length = length
	local startIndex = startIndex

	if index > length then
		index = index - length
		index = ((index) % (length - startIndex + 1))
		if index == 0 then
			index = length
		else
			index = index + startIndex - 1
		end
	end
    --print(index)
	return index
end

function Gameing:SetCurrentWave(waveIndex)
    self.currentWave = waveIndex
    if self:IsLevelEnd() then
        print("通关！！！")
        self:EndGame(true)
        return
    end
    self:RefreshLevelTimeText()
    self.battleMainUI:SetWave(waveIndex)

    local configWave = waveIndex
    if self.isEndless then
        configWave = CalCulateEndlessCurrentLevel(waveIndex, #self.currentWaveDatas, self.endlessStartLevel)
    end

    self:InitMonsterSpawners(configWave)
end

function Gameing:EndGame(isWin)
    self.gameState = "GameEnd"
    --因为场景卸载的时候玩家也被干掉了，所以这边延迟进入GameEnd。
    local function GameEnd()
        self.gameManager:ChangeGameMode("GameEnd", self.player, isWin, self:IsEndlessing())
        --清掉所有的金币！！！
        self.coinAndTreasureBoxManager:DestroyAllCoin()
        self.coinAndTreasureBoxManager:ClearAllBox()
        self.coinAndTreasureBoxManager:ClearAllHealItem()
    end
    if isWin or self:IsEndlessing() then
        --解锁下一关
        local currentPassedLevel = self.levelConfigData["id"] + 1
        local passedLevelData = CS.UnityEngine.PlayerPrefs.GetInt("passedLevel")
        if currentPassedLevel >= passedLevelData then
            CS.UnityEngine.PlayerPrefs.SetInt("passedLevel", self.levelConfigData["id"] + 1)
        end
    end

    self:ResetPlayer()

    Main.timerManager:AddTimer(self, GameEnd, 0.5)
end

function Gameing:GetCurrentConfigWave()
    local configWave = self.currentWave
    if self.isEndless then
        configWave = CalCulateEndlessCurrentLevel(configWave, #self.currentWaveDatas, self.endlessStartLevel)
    end
    return configWave
end

function Gameing:IsEndlessFristLevel()
    return self.currentWave == #self.currentWaveDatas + 1
end

function Gameing:IsEndlessing()
    return self.isEndless and self.currentWave > #self.currentWaveDatas
end

function Gameing:RefreshLevelTimeText()
    self.battleMainUI:SetTime(self.currentWaveDatas[self:GetCurrentConfigWave()]["LevelTime"] - self.currentTime)
end

function Gameing:IsLevelEnd()
    if self.isEndless then
        return false
    end
    return self.currentWave > #self.currentWaveDatas
end

function Gameing:IsGameOver()
    if self.isEndless then
        return false
    end
    return self.currentWave + 1 > #self.currentWaveDatas
end

function Gameing:GetCurrentLevelDifficultyModifierValue()
    --无尽阶段: 每超出一波伤害倍率 +0.08 (原来是 +1.0, 几波后就不可玩了)
    return self.currentWaveDatas[self:GetCurrentConfigWave()]["DifficultyModifyValue"] + 0.08 * math.max(0, self.currentWave - #self.currentWaveDatas)
end

function Gameing:GetCurrentLevelHealthModifier()
    --无尽阶段: 每超出一波血量倍率 +0.10
    return self.currentWaveDatas[self:GetCurrentConfigWave()]["HealthModifier"] + 0.10 * math.max(0, self.currentWave - #self.currentWaveDatas)
end

function Gameing:MustHasWeaponAndLinkNode()
    return self.musthasWeaponAndLinkNode
end

function Gameing:InitMonsterSpawners(waveIndex)
    if self.currentWaveDatas == nil then
        --print("[Gameing:InitMonsterSpawners] self.currentWaveDatas is nil !!!!")
        error("[Gameing:InitMonsterSpawners] self.currentWaveDatas is nil !!!!")
    end

    self:ClearAllMonsterSpawnerMgr()
    --local tableUtility = require("Tools.TableUtility")
    --print(tableUtility:ToString(self.currentWaveDatas[waveIndex]))

    local currentWaveMonsterGroup = self.currentWaveDatas[waveIndex]["MonsterGroup"]

    for i, v in ipairs(currentWaveMonsterGroup) do
        local monsterGroupData = MonsterGroup[v]
        for i, v in ipairs(monsterGroupData) do
            local monsterSpawnerMgr = MonsterSpawnerMgr(self.monsterSpawner, v)
            table.insert(self.allMonsterSpawnerMgr, monsterSpawnerMgr)
        end
    end

end

function Gameing:ClearAllMonsterSpawnerMgr()
    self.allMonsterSpawnerMgr = {}
end

function Gameing:GetShop()
    if self.shop == nil then
        self.shop = Shop()
    end
    return self.shop
end

function Gameing:EnterShop()
    self:GetShop()
    self.shop:OpenShop()
    self.shop.onClosed = LuaDelegate(self, self.OnCloseShop)
    --CS.UnityEngine.Time.timeScale = 0
    self.gameState = "Shop"
end

function Gameing:EnterLevelUp()
    self.gameState = "LevelUp"
    self.monsterSpawner:ClearAllMonster()
    --等等再进入，先看一下玩家吃金币。
    Main.timerManager:AddTimer(nil, function ()
        self:DelayEnterLevelUp()
    end, 1)
end

function Gameing:DelayEnterLevelUp()
    if self:IsEndlessing() then
        if self:IsEndlessFristLevel() then
            Main.IsGamePause = false
            ShowTips("恭喜过关！！！")
            Main.timerManager:AddTimer(nil, function ()
                ShowTips("即将进入无尽阶段！！！")
            end, 1)

            Main.timerManager:AddTimer(nil, function ()
                ShowTips("3")
            end, 2)

            Main.timerManager:AddTimer(nil, function ()
                ShowTips("2")
            end, 3)

            Main.timerManager:AddTimer(nil, function ()
                ShowTips("1")
            end, 4)

            Main.timerManager:AddTimer(self, self.EnterPlaying, 5)
        else
            self:EnterPlaying()
        end
        return
    end
    if not self.levelUpState:IsLevelUp() then
        --self:EnterShop()
        self:EnterTresureBox()
        return
    end

    self.levelUpState:EnterLevelUp()
    self.levelUpState.onLevelUpEnd = LuaDelegate(self, self.EnterTresureBox)
end

function Gameing:EnterTresureBox()
    if not self.treasureBoxState:HasTreasureBox() then
        self:EnterShop()
        return
    end
    self.treasureBoxState:EnterState()
    self.treasureBoxState.onEnd = LuaDelegate(self, self.EnterShop)
    self.gameState = "TreasureBox"
end

--function Gameing:OnExitLevelUp()
--    self:EnterShop()
--end

function Gameing:OnCloseShop()
    --continue Game
    --CS.UnityEngine.Time.timeScale = 1
    self:EnterPlaying()
end

--override
function Gameing:OnExit()
    Main.gameEventManager:FireEvent("OnExitGameing")

    self.currentTime = 0
    self.monsterSpawner:ClearAllMonster()
    self.monsterSpawner:ClearAllMonsterWarning()
    CS.GameSceneLoader.ExitScene(self.levelConfigData["resPath"])

    self.coinAndTreasureBoxManager:DestroyAllCoin()
    self.coinAndTreasureBoxManager:ClearAllBox()
    self.coinAndTreasureBoxManager:ClearAllHealItem()

    self.levelUpState:Reset()
    --删掉当前玩家
    if not self.player.isDestroyed then
        UnityGameObjectLoader:Destroy_BindingLuaGameObject(self.player)
    end
    --self.player = nil
    if self.shop ~= nil then
        self.shop:Dispose()
        self.shop = nil
    end

    --因为每次删除东西的时候都会延迟0.1秒，所以造成怪物清不掉，所以这里也延迟清理！
    Main.timerManager:AddTimer(nil, function()
        if ExplosionEffectPool then
            ExplosionEffectPool:ClearAll()
        end
        UnityGameObjectLoader:ClearPool()
    end, 3)
    
    
end

return Gameing
