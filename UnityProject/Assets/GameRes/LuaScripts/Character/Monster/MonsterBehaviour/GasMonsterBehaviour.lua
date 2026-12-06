local MonsterBehaviourBase = require("Character.Monster.MonsterBehaviour.MonsterBehaviourBase")
local UnityGameObjectLoader = require("Tools.UnityGameObjectLoader")
local MonsterGas = require("Character.Monster.MonsterBullet.MonsterGas")

local ctor = function(self, monster)
    self.monster = monster
    self.currentTime = 0

    self.state = "fristSpawnGas" -- "fristSpawnGas", "normal"
    self.debuffId = nil
end

local GasMonsterBehaviour = Class(MonsterBehaviourBase, ctor)

--override
function GasMonsterBehaviour:SetData(data)
    self._base.SetData(self, data)
    self.data = data
    self.shotInterval = data["shotInterval"] or 5
    self.attackSound = data["attackSound"]
    self.debuffId = data["debuffId"] or 1
    self.gasPrefabPath = data["gasPrefabPath"] or "Assets/GameRes/Character/Effect/somke/gas.prefab"
end

--override
function GasMonsterBehaviour:OnEnable()
    --self:SpawnGas()
end

--override
function GasMonsterBehaviour:Update()
    if self.state == "fristSpawnGas" then
        self.currentTime = self.currentTime + self.updateTimeInterval
        if self.currentTime <= 2 then
            return
        end
        self.currentTime = 0
        self:SpawnGas()
        self.state = "normal"
    else
        self:Normal()
    end

end

function GasMonsterBehaviour:Normal()
    self.currentTime = self.currentTime + self.updateTimeInterval
    if self.currentTime <= self.shotInterval then
        return
    end
    self.currentTime = 0
    self:SpawnGas()
end

function GasMonsterBehaviour:SpawnGas()
    --print("self.attackSound" .. tostring(self.attackSound))
    if self.attackSound then
        Main.gameSound:PlaySound(self.attackSound)
    end

    local initData = {
        yaw = self.monster.bind.transform.eulerAngles.y,
        position = self.monster.bind.transform.position,
        instigator = self.monster,
    } 

    local gas = UnityGameObjectLoader:LoadGameObjectAndBindLuaObj(self.gasPrefabPath, MonsterGas, initData)
    gas.damage = self.monster.damage
    gas.debuffId = self.debuffId
end

--override
function GasMonsterBehaviour:SetState(state)

end

--override
function GasMonsterBehaviour:OnEnd()
    
end

return GasMonsterBehaviour
