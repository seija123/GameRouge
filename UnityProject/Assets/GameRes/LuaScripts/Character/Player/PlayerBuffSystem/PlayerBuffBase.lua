local PlayerDebuffActionConfig = require("LuaGameConfig.PlayerDebuffAction")
local MonsterBuffActionConfig = require("LuaGameConfig.MonsterDebuffAction")

local function ctor(self, player)
    self.id = nil
    self.configData = nil
    self.duration = 0

    self.player = player
    self.buffActions = {}

    self.currentTime = 0
end

local PlayerBuffBase = Class(ctor)

function PlayerBuffBase:OnInitData(configData)
    self.id = configData["id"]
    self.duration = configData["duration"]
    local buffActionIDList = configData["debuffActionID"]
    self:InitAllBuffActions(buffActionIDList)
end

function PlayerBuffBase:InitAllBuffActions(buffActionIDList)
    for i, v in ipairs(buffActionIDList) do
        local buffActionConfig = PlayerDebuffActionConfig[v]
        local buffActionClass = require(buffActionConfig["debuffActionClassPath"])
        local buffAction = buffActionClass(self)
        buffAction:OnInitData(buffActionConfig["params"])

        if buffAction:IsCanAdd(self.player) then
            table.insert(self.buffActions, buffAction)
        end
    end
end

function PlayerBuffBase:OnInitDataForMonster(configData)
    self.id = configData["id"]
    self.duration = configData["duration"]
    local buffActionIDList = configData["debuffActionID"]
    self:InitAllBuffActionsForMonster(buffActionIDList)
end

function PlayerBuffBase:InitAllBuffActionsForMonster(buffActionIDList)
    for i, v in ipairs(buffActionIDList) do
        local buffActionConfig = MonsterBuffActionConfig[v]
        local buffActionClass = require(buffActionConfig["debuffActionClassPath"])
        local buffAction = buffActionClass(self)
        buffAction:OnInitData(buffActionConfig["params"])

        if buffAction:IsCanAdd(self.player) then
            table.insert(self.buffActions, buffAction)
        end
    end
end

function PlayerBuffBase:OnAdd(player)
    self.player = player
    for i, v in ipairs(self.buffActions) do
        v:OnAdd(self.player)
    end
end

function PlayerBuffBase:Update()
    self.currentTime = self.currentTime + CS.UnityEngine.Time.deltaTime
    for i, v in ipairs(self.buffActions) do
        v:OnExcute(self.player)
    end
end

function PlayerBuffBase:IsEnd()
    return self.currentTime >= self.duration
end

function PlayerBuffBase:OnRemove()
    for i, v in ipairs(self.buffActions) do
        v:OnRemove(self.player)
    end
end

function PlayerBuffBase:OnExtend()
    for i, v in ipairs(self.buffActions) do
        v:OnExtend(self.player)
    end
end

function PlayerBuffBase:RemoveFromCharacter()
    self.player.buffManager:RemoveBuff(self.id)
end

return PlayerBuffBase