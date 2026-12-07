local UnityGameObjectLoader = require("Tools.UnityGameObjectLoader")
local LuaDelegate = require("Tools.LuaDelegate")
local MonsterConfig = require("LuaGameConfig.Monster")
local LuaEvent = require("Tools.LuaEvent")
local CachePool = require("Tools.CachePool")

local ctor = function(self)
    self.allMonster = {}  
    self.currentId = 0  

    self.monsterWarningEffectPool = CachePool(200)

    --self.allCreateMonsterTimerId = {}

    self.monsterCount = 0

    self.onMonsterDiedDelegate = nil --LuaDelegate
end

local MonsterSpawner = Class(ctor)

function MonsterSpawner:CreateMonster(data, position, onMonsterSpawned)
    self:PlayMonsterWarningEffect(position)

    local timerId
    timerId = Main.timerManager:AddTimer(self, function()
        local monster = self:CreateMonsterWithoutWarning(data, position)
        if onMonsterSpawned then
            onMonsterSpawned:Invoke(monster)
        end
    end, 1)
end

function MonsterSpawner:PlayMonsterWarningEffect(position)
    --local monsterWarningPrefab = CS.ResManager.Instance:SyncLoadAssetForXLua("Assets/GameRes/Character/Common/MonsterWarning.prefab")
    --local monsterWarning = CS.UnityEngine.GameObject.Instantiate(monsterWarningPrefab)
    --特效实例和加载它的 loader 一起进出对象池
    local monsterWarning, warningLoader = self.monsterWarningEffectPool:GetObj("Assets/GameRes/Character/Common/MonsterWarning.prefab")

    if monsterWarning == nil or CS.LuaUtils.IsNull(monsterWarning) then
        warningLoader = CS.ResManager.Instance:LoadAsset("Assets/GameRes/Character/Common/MonsterWarning.prefab")
        monsterWarning = CS.UnityEngine.GameObject.Instantiate(warningLoader.Asset)
    else
        monsterWarning:SetActive(true)
    end

    if CS.LuaUtils.IsNull(monsterWarning) then
        return
    end

    monsterWarning.transform.position = position
    monsterWarning.transform.eulerAngles = CS.UnityEngine.Vector3(90, math.random(0, 360), 0)

    Main.timerManager:AddTimer(nil, function()
        --CS.UnityEngine.GameObject.Destroy(monsterWarning);
        if CS.LuaUtils.IsNull(monsterWarning) then
            if warningLoader ~= nil then
                warningLoader:Release()
            end
            return
        end
        monsterWarning:SetActive(false)
        self.monsterWarningEffectPool:RecycleObj("Assets/GameRes/Character/Common/MonsterWarning.prefab", monsterWarning, warningLoader)
    end, 1.3)
    
end

function MonsterSpawner:CreateMonsterWithoutWarning(data, position)
    if GetGamingMode().gameState ~= "Playing" then
        return
    end

    local monsterAssetPath = data["modelPath"] or "Assets/GameRes/Character/Monster/SmallMonster.prefab"
    local monsterClass = require(data["monsterClass"] or "Character.Monster.Monster")

    local initData = {
        position = position,
    }
    local monster = UnityGameObjectLoader:LoadGameObjectAndBindLuaObj(monsterAssetPath, monsterClass, initData)
    monster:SetData(data)

    monster.bind.transform.eulerAngles = CS.UnityEngine.Vector3(0, math.random(0, 360), 0)
    monster.bind.transform.position = position

    local monsterAnimCtrl
    if data["animType"] == "vertexAnim" then
        local monsterAnimCtrlClass = require("Character.Monster.MonsterAnim.MonsterAnimtion")
        monsterAnimCtrl = monsterAnimCtrlClass(monster)
    elseif data["animType"] == "animator" then
        local monsterAnimCtrlClass = require("Character.Monster.MonsterAnim.MonsterAnimatorWarp")
        monsterAnimCtrl = monsterAnimCtrlClass(monster)
    else
        local monsterAnimCtrlClass = require("Character.Monster.MonsterAnim.MonsterAnimtion")
        monsterAnimCtrl = monsterAnimCtrlClass(monster)
    end
    
    monster:SetAnimCtrl(monsterAnimCtrl)

    monster.onDied:Add(self, self.OnMonsterDied) --LuaDelegate(self, self.OnMonsterDied)
    monster.id = self.currentId
    self.allMonster[monster.id] = monster
    self.currentId = self.currentId + 1

    self.monsterCount = self.monsterCount + 1

    local behaviourLuaClassPath = data["behaviorClass"] or "Character.Monster.MonsterBehaviourMachine"
    local monsterBehaviourMachineClass = require(behaviourLuaClassPath)
    local monsterBehaviour = monsterBehaviourMachineClass(monster)
    monsterBehaviour:SetData(data["behaviorAttrs"])
    monster:SetBehaviourMachine(monsterBehaviour)

    return monster
end

function MonsterSpawner:CreateMonsterByConfigID(configID, position, onMonsterSpawned)
    local monsterData = MonsterConfig[configID]
    return self:CreateMonster(monsterData, position, onMonsterSpawned)
end

function MonsterSpawner:OnMonsterDied(monster)
    self.allMonster[monster.id] = nil
    self.monsterCount = self.monsterCount - 1

    Main.gameAchievement:SetAchievementValue("killedMonsterCount", Main.gameAchievement.killedMonsterCount + 1)
    if self.onMonsterDiedDelegate ~= nil then
        self.onMonsterDiedDelegate:Invoke()
    end
end

function MonsterSpawner:GetMonsterInRange(pos, radius)
    for k, v in pairs(self.allMonster) do
        if CS.UnityEngine.Vector3.Distance(pos, v.bind.transform.position) <= radius then
            return v
        end
    end
end

--获取最近的怪物
function MonsterSpawner:GetNearestMonster(pos, maxCount)
    local nearestMonster = nil
    local nearestDistance = 100
    --最多遍历10次吧？
    local maxCount = maxCount or 10
    local currentCount = 1
    for key, value in pairs(self.allMonster) do
        currentCount = currentCount + 1
        if currentCount > maxCount then
            break
        end
        if CS.UnityEngine.Vector3.Distance(pos, value.bind.transform.position) <= nearestDistance then
            nearestMonster = value
        end
    end

    return nearestMonster
end

function MonsterSpawner:GetAllMonstersInRange(pos, radius)
    local results = {}
    for k, v in pairs(self.allMonster) do
        if CS.UnityEngine.Vector3.Distance(pos, v.bind.transform.position) <= radius then
            table.insert(results, v)
        end
    end
    return results
end

function MonsterSpawner:GetNearestMonsterInRange(pos, range)
    local nearestMonster = nil
    local nearestDistance = range
    for key, value in pairs(self.allMonster) do
        if CS.UnityEngine.Vector3.Distance(pos, value.bind.transform.position) <= nearestDistance then
            nearestMonster = value
        end
    end

    return nearestMonster
end

function MonsterSpawner:ClearAllMonster()
    for k, v in pairs(self.allMonster) do
        if not v:IsDied() then
            v:OnDied()
        end
    end
    self.allMonster = {}
end

function MonsterSpawner:ClearAllMonsterWarning()
    self.monsterWarningEffectPool:ClearAll()
end

return MonsterSpawner