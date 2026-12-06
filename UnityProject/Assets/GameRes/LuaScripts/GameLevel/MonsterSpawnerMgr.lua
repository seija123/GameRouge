local LuaDelegate = require("Tools.LuaDelegate")


local function ctor(self, monsterSpawner, data)
    self.monsterSpawner = monsterSpawner
    self.spawnMonsterData = data

    self.config = data
    self.monsterID = data["monsterId"]
    self.startSpawnTime = data["spawnTime"]
    self.spawnInterval = data["spawnInterval"]
    self.spawnCount = data["spawnCount"]
    self.maxCount = data["maxCount"]
    self.isKeepSpawn = data["isKeepSpawn"]
    self.isBoss = data["isBoss"]        --是boss的话会添加一个血条上去！
    self.spawnPosType = data["spawnPosType"]  --影响randDistanceToPlayer的效果，类型1的话就根据玩家生成，类型2的话就根据地图生成！
    self.randDistanceToPlayer = data["randDistanceToPlayer"] or {2, 20}
    self.endTime = data["endTime"]  --什么时候不会生成了。

    self.isSpawnFrist = false

    self.currentTime = 0
    self.currentIntervalTime = 0

    self.count = 0
end

local MonsterSpawnerMgr = Class(ctor)

function MonsterSpawnerMgr:SpawnBossUpdate()
    if self.isSpawnFrist then
        return    
    end
    --print("MonsterSpawnerMgr:SpawnBossUpdate !!!")

    --生成boss的话要根据关卡时间来算
    local deltaTime = GetGamingMode().currentTime --CS.UnityEngine.Time.deltaTime
    --print(GetGamingMode().currentTime)
    --self.currentTime = self.currentTime + deltaTime

    if GetGamingMode().currentTime < self.startSpawnTime then
        return
    end

    for i = 1, self.spawnCount do
       self:SpawnBoss()
    end
    --GetGamingMode().isPauseTimeGoing = true
    self.isSpawnFrist = true
end

function MonsterSpawnerMgr:IsEnd()
    return GetGamingMode().currentTime >= self.endTime
end

function MonsterSpawnerMgr:SpawnBoss()
    self.monsterSpawner:CreateMonsterByConfigID(self.monsterID, self:GetRandomSpawnPos(), LuaDelegate(self, self.OnBossSpawned))
    self.count = self.count + 1
end

function MonsterSpawnerMgr:OnBossSpawned(monster)
    if monster == nil then
        print("[MonsterSpawnerMgr:OnBossSpawned] monster == nil !!!")
        return
    end
    monster.onDied:Add(self, self.OnBossDied)

    --给boss加个血条！
    local healthSlider = Main.uiMgr:OpenUI("UI/BattleMain/UI_HealthSliderMgr"):GenerateNewHealthSlider(monster, 3)
    monster.onAttacked:Add(nil, function(self, monster, damage)
        healthSlider:SetValue(monster.health / monster.maxHealth)
    end)
    monster.onDied:Add(nil, function()
        Main.uiMgr:OpenUI("UI/BattleMain/UI_HealthSliderMgr"):DestroySlider(healthSlider)
    end)
end

function MonsterSpawnerMgr:OnBossDied()
    self.count = self.count - 1
    if self.count <= 0 then
        --GetGamingMode().isPauseTimeGoing = false
        return
    end
end

function MonsterSpawnerMgr:Update()
    if self:IsEnd() then
        return
    end

    if self.isBoss then
        self:SpawnBossUpdate()
    else
        self:SpawnMonsterUpdate()
    end
end

function MonsterSpawnerMgr:SpawnMonsterUpdate()
    local deltaTime = CS.UnityEngine.Time.deltaTime
    self.currentTime = self.currentTime + deltaTime

    if self.currentTime < self.startSpawnTime then
        return
    end

    if not self.isSpawnFrist then
        self.isSpawnFrist = true
        for i = 1, self.spawnCount do
            self:SpawnMonster()
        end
    end

    self.currentIntervalTime = self.currentIntervalTime + deltaTime
    if self.currentIntervalTime < self.spawnInterval then
        return
    end

    if not self.isKeepSpawn then
        return
    end

    self.currentIntervalTime = 0
    for i = 1, self.spawnCount do
       self:SpawnMonster()
    end
end

function MonsterSpawnerMgr:SpawnMonster()
    if self.isBoss then
        return
    end

    if self.count >= self.maxCount then
        return
    end

    --print("MonsterSpawnerMgr:SpawnMonster " .. tostring(self.monsterID))
    self.monsterSpawner:CreateMonsterByConfigID(self.monsterID, self:GetRandomSpawnPos(), LuaDelegate(self, self.OnMonsterSpawned))
    self.count = self.count + 1
end

function MonsterSpawnerMgr:OnMonsterSpawned(monster)
    if monster == nil then
        print("[MonsterSpawnerMgr:OnMonsterSpawned] monster == nil !!!")
        return
    end
    monster.onDied:Add(self, self.OnMonsterDied)
end

function MonsterSpawnerMgr:OnMonsterDied()
    self.count = self.count - 1
end

function MonsterSpawnerMgr:GetRandomSpawnPos()
    if self.spawnPosType == 1 then
        return self:GetRandomSpawnPosTypeOne()
    elseif self.spawnPosType == 2 then
        return self:GetRandomSpawnPosTypeTwo()
    end
end

function MonsterSpawnerMgr:GetRandomSpawnPosTypeOne()
    local player = GetPlayer()
    if player == nil or player:IsDied() then
        return CS.UnityEngine.Vector3.zero
    end

    local playerPos = player.bind.transform.position
    local sceneSize = GetMapSize()

    local randDistanceToPlayer = math.random(self.randDistanceToPlayer[1], self.randDistanceToPlayer[2])
    local randomDiractionX = 0--math.random(-1, 1)

    if math.random() > 0.5 then
        randomDiractionX = math.random() + 0.1
    else
        randomDiractionX = -math.random() - 0.1
    end

    --if math.abs(randomDiractionX) <= 0.1 then
    --    randomDiractionX = randomDiractionX * 10 + math.random(2 , 5)
    --end
--
    local randomDiractionY = 0 --math.random(-1, 1)
    if math.random() > 0.5 then
        randomDiractionY = math.random() + 0.1
    else
        randomDiractionY = -math.random() - 0.1
    end
    --if math.abs(randomDiractionY) <= 0.1 then
    --    randomDiractionY = randomDiractionY * 10 + math.random(2 , 5)
    --end

    local randomDiraction = CS.UnityEngine.Vector3(randomDiractionX, 0 , randomDiractionY).normalized
    local spawnPos = playerPos + randomDiraction * randDistanceToPlayer

    if spawnPos.x < -sceneSize.x / 2 then
    spawnPos.x = -sceneSize.x / 2 + math.random(1, 3)
    end

    if spawnPos.x > sceneSize.x / 2 then
        spawnPos.x = sceneSize.x / 2 - math.random(1, 3)
    end

    if spawnPos.z < -sceneSize.z / 2 then
        spawnPos.z = -sceneSize.z / 2 + math.random(1, 3)
    end

    if spawnPos.z > sceneSize.z / 2 then
        spawnPos.z = sceneSize.z / 2 - math.random(1, 3)
    end

    return spawnPos
end

function MonsterSpawnerMgr:GetRandomSpawnPosTypeTwo()
    local player = GetPlayer()
    if player == nil or player:IsDied() then
        return CS.UnityEngine.Vector3.zero
    end
    --改成场景原点其他的都不变就好了！
    local playerPos = CS.UnityEngine.Vector3.zero--player.bind.transform.position
    local sceneSize = GetMapSize()

    local randDistanceToPlayer = math.random(self.randDistanceToPlayer[1], self.randDistanceToPlayer[2])
    local randomDiractionX = 0--math.random(-1, 1)

    if math.random() > 0.5 then
        randomDiractionX = math.random() + 0.1
    else
        randomDiractionX = -math.random() - 0.1
    end

    --if math.abs(randomDiractionX) <= 0.1 then
    --    randomDiractionX = randomDiractionX * 10 + math.random(2 , 5)
    --end
--
    local randomDiractionY = 0 --math.random(-1, 1)
    if math.random() > 0.5 then
        randomDiractionY = math.random() + 0.1
    else
        randomDiractionY = -math.random() - 0.1
    end
    --if math.abs(randomDiractionY) <= 0.1 then
    --    randomDiractionY = randomDiractionY * 10 + math.random(2 , 5)
    --end

    local randomDiraction = CS.UnityEngine.Vector3(randomDiractionX, 0 , randomDiractionY).normalized
    local spawnPos = playerPos + randomDiraction * randDistanceToPlayer

    if spawnPos.x < -sceneSize.x / 2 then
    spawnPos.x = -sceneSize.x / 2 + math.random(1, 3)
    end

    if spawnPos.x > sceneSize.x / 2 then
        spawnPos.x = sceneSize.x / 2 - math.random(1, 3)
    end

    if spawnPos.z < -sceneSize.z / 2 then
        spawnPos.z = -sceneSize.z / 2 + math.random(1, 3)
    end

    if spawnPos.z > sceneSize.z / 2 then
        spawnPos.z = sceneSize.z / 2 - math.random(1, 3)
    end

    return spawnPos
end

return MonsterSpawnerMgr