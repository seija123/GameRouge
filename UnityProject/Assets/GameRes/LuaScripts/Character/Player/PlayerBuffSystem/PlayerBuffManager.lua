local PlayerDebuffConfig = require("LuaGameConfig.PlayerDebuff")
local PlayerBuffBaseClass = require("Character.Player.PlayerBuffSystem.PlayerBuffBase")

local MonsterDebuffConfig = require("LuaGameConfig.MonsterDebuff_data")

local function ctor(self, player)
    self.player = player
    self.allBuffs = {}

    self.tagCurrentId = 0
    self.tags = {}
end

local PlayerBuffManager = Class(ctor)

function PlayerBuffManager:Update()
    for k, buff in pairs(self.allBuffs) do
        if buff:IsEnd() then
            self:RemoveBuff(k)
            break
        end
        buff:Update()
    end
end

function PlayerBuffManager:AddBuffByConfigID(configID)
    local debuffConfig = PlayerDebuffConfig[configID]

    if self.allBuffs[configID] ~= nil then
        self.allBuffs[configID]:OnExtend(debuffConfig)
        return
    end

    local playerBuff = PlayerBuffBaseClass(self.player)
    playerBuff:OnInitData(debuffConfig)

    self.allBuffs[configID] = playerBuff
    playerBuff:OnAdd(self.player)
    return playerBuff
end

--这个给怪物也用！
function PlayerBuffManager:AddMonsterBuffByConfigID(configID)
    local debuffConfig = MonsterDebuffConfig[configID]

    if self.allBuffs[configID] ~= nil then
        self.allBuffs[configID]:OnExtend(debuffConfig)
        return
    end

    local MonsterBuff = PlayerBuffBaseClass(self.player)
    MonsterBuff:OnInitDataForMonster(debuffConfig)

    self.allBuffs[configID] = MonsterBuff
    MonsterBuff:OnAdd(self.player)
end

function PlayerBuffManager:RemoveBuff(id)
    local buff = self.allBuffs[id]
    buff:OnRemove(self.player)
    self.allBuffs[id] = nil
end

function PlayerBuffManager:RemoveAllBuff()
    for key, value in pairs(self.allBuffs) do
        value:OnRemove(self.player)
    end
    self.allBuffs = {}
end

--用到什么tag就在这个注释记一下吧！
--Vulnerable  易伤

function PlayerBuffManager:HasTag(tag)
    for k, v in pairs(self.tags) do
        if tag == v then
            return true
        end
    end
    return false
end

function PlayerBuffManager:AddTag(tag)
    self.tagCurrentId = self.tagCurrentId + 1
    self.tags[self.tagCurrentId] = tag
    return self.tagCurrentId
end

function PlayerBuffManager:RemoveTag(tagId)
    self.tags[tagId] = nil
end

return PlayerBuffManager