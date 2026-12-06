local Character = require("Character.Character")
local UnityGameObjectLoader = require("Tools.UnityGameObjectLoader")
local Coin = require("Character.Player.Coin.Coin")
local TreasureBox = require("Character.Player.Coin.TreasureBox")
local BuffManager = require("Character.Player.PlayerBuffSystem.PlayerBuffManager")
local LuaEvent = require("Tools.LuaEvent")

local ctor = function(self)
    self._base._ctor(self)
    self.configData = nil

    self.behaviourMachine = nil 
    self.animCtrl = nil 

    self.moveComponent = nil

    self.maxHealth = 100
    self.health = self.maxHealth

    self.speed = 5

    self.damage = 10

    self.isCanCtrled = true

    self.tag = CharacterTag.monster

    self.buffManager = BuffManager(self)

    self.onAttacked = LuaEvent()
    self.onDied = LuaEvent()  --LuaDelegate

    self.colorTintSetters = {}
    self.colorTintId = 0

    self.tickTimerId = nil
    self.tickInterval = 0.1

    --防止 OnDied 被重复调用（例如升级/通关/切场景触发的 ClearAllMonster 与正常击杀同时发生时）
    self.isDying = false
end

local Monster = Class(Character, ctor)

function Monster:AfterGameObjectInstantiated(unityGameObject)
    self._base.AfterGameObjectInstantiated(self, unityGameObject)
    self.tickTimerId = Main.timerManager:AddRepeatTimer(self, self.Tick, self.tickInterval)
    self.moveComponent = self.bind:GetComponent(typeof(CS.MonsterMove))
    if self.moveComponent == nil then
        self.moveComponent = self.bind:AddComponent(typeof(CS.MonsterMove))
    end
    self.moveComponent.speed = self.speed
end

function Monster:SetAnimCtrl(animCtrl)
    self.animCtrl = animCtrl
end

function Monster:SetBehaviourMachine(behaviourMachine)
    if self.behaviourMachine ~= nil then
        self.behaviourMachine:OnEnd()
    end
    self.behaviourMachine = behaviourMachine
    self.behaviourMachine.updateTimeInterval = self.tickInterval
    self.behaviourMachine:OnEnable()
end

function Monster:SetData(configData)
    self.configData = configData
    self:SetSpeed(configData["moveSpeed"])
    self.damage = configData["damage"] + configData["attackLevelModifier"] * (GetGamingMode().currentWave - 1)
    self.maxHealth = configData["health"] + configData["healthLevelModifier"] * (GetGamingMode().currentWave - 1)
    self.isCanCtrled = configData["isCanCtrled"]

    local levelDiffculityModifierVal = GetGamingMode():GetCurrentLevelDifficultyModifierValue()
    self.damage = self.damage + self.damage * levelDiffculityModifierVal
    self.maxHealth = self.maxHealth + self.maxHealth * GetGamingMode():GetCurrentLevelHealthModifier()

    self.health = self.maxHealth
end

function Monster:SetSpeed(speed)
    self.speed = speed
    self.moveComponent.speed = speed
end

function Monster:Update()
    if Main.IsGamePause then
        return
    end

    if self:IsDied() then
        return
    end
    CS.UnityEngine.Profiling.Profiler.BeginSample("buffManager:Update()");
    self.buffManager:Update()
    CS.UnityEngine.Profiling.Profiler.EndSample();
end


function Monster:Tick()
    if Main.IsGamePause then
        return
    end

    if self.behaviourMachine == nil then
        return
    end

    if self:IsDied() then
        return
    end

    CS.UnityEngine.Profiling.Profiler.BeginSample("Monster.behaviourMachine:Update()");
    self.behaviourMachine:Update()
    CS.UnityEngine.Profiling.Profiler.EndSample();
end

function Monster:GetMeshRanderer()
    local hasComp, meshRenderer = self.bind:TryGetComponent(typeof(CS.UnityEngine.MeshRenderer))
    if not hasComp then
        meshRenderer = self.bind:GetComponentInChildren(typeof(CS.UnityEngine.MeshRenderer))
        hasComp = true
    end
    return meshRenderer
end

function Monster:SetColorTintEffect(color)
    self.colorTintId = self.colorTintId + 1
    self.colorTintSetters[self.colorTintId] = color
    --GetComponent<MeshRenderer>().material.SetColor("", new Color(0, 1, 1));

    local meshRenderer = self:GetMeshRanderer()
    if meshRenderer then
        meshRenderer.material:SetColor("_Color", color);
        meshRenderer.material:SetColor("_BaseColor", color)
    end
    return self.colorTintId
end

function Monster:RemoveColorTintEffect(colorTintId)
    self.colorTintSetters[colorTintId] = nil
    local color = CS.UnityEngine.Color(1, 1, 1)
    for key, value in pairs(self.colorTintSetters) do
        color = value
        break
    end
    local meshRenderer = self:GetMeshRanderer()
    if meshRenderer then
        meshRenderer.material:SetColor("_Color", color);
        meshRenderer.material:SetColor("_BaseColor", color)
    end
end

function Monster:IsMonster()
    return true
end

function Monster:IsDied()
    return self.health <= 0 or self.isDestroyed or CS.LuaUtils.IsNull(self.bind)
end

function Monster:Attacked(damage)
    if self:IsDied() then
        return
    end

    local damage = math.max(1, math.floor(damage))
    self.health = self.health - damage

    local damageText = Main.uiMgr:OpenUI("UI/DamageText")
    local position = self.bind.transform.position
    --position = CS.UnityEngine.Vector3(position[0] + math.random(-1, 1), position[1] + math.random(-1, 1), position[2])
    damageText:ShowText("-" .. tostring(damage), position, CS.UnityEngine.Color(1, 0.2, 0.2), 42)

    self.onAttacked:Invoke(self, damage)
    --玩家成就记录一下
    Main.gameAchievement:SetAchievementValue("playerMaxDamage", damage)

    if self.health <= 0 then
        self:SpawnCoin()
        self:SpawnTreasureChest()
        self:SpawnHealItem()
        GetPlayer():ModifyExp(self.configData["exp"])
        self:OnDied()
    end
end 

function Monster:SpawnCoin()
    --local luck = GetPlayer().attribute:GetAttrValWithModifiers("luck")

    --默认有个百分之15的概率爆金币
    --if luck / 100 + 0.15 < math.random() then
    --    return
    --end
    if IsEndlessing() then
        return
    end

    if GetPlayer() == nil or GetPlayer():IsDied() then
        return
    end

    if self.configData["dropCoinCount"] <=0 then
        return
    end

    GetCoinAndTreasureBoxManager():SpawnCoin(self.bind.transform.position, self.configData["dropCoinCount"])
end

function Monster:SpawnTreasureChest()
    if IsEndlessing() or GetGamingMode().gameState ~= "Playing" then
        return
    end

    if GetPlayer() == nil or GetPlayer():IsDied() then
        return
    end

    if self.configData["dropTreasureBoxRate"] <= 0 then
        return
    end

    if self.configData["dropTreasureBoxRate"] + GetPlayer().attribute:GetAttrValWithModifiers('luck') / 3000 < math.random() then
        return
    end
    --local initData = {
    --    pos = self.bind.transform.position
    --}
    --UnityGameObjectLoader:LoadGameObjectAndBindLuaObj("Assets/GameRes/Character/Model/TreasureBox/TreasureBox.prefab", TreasureBox, initData);
    GetCoinAndTreasureBoxManager():SpawnBox(self.bind.transform.position)
end

function Monster:SpawnHealItem()
    if GetPlayer() == nil or GetPlayer():IsDied() then
        return
    end

    if self.configData["dropHealItemRate"] <= 0 then
        return
    end

    if self.configData["dropHealItemRate"] + GetPlayer().attribute:GetAttrValWithModifiers('luck') / 2000 < math.random() then
        return
    end
    GetCoinAndTreasureBoxManager():SpawnHealItem(self.bind.transform.position + CS.UnityEngine.Vector3(0, 1.2, 0))
end

function Monster:OnDied()
    --防止重复调用导致卡死：第二次进来时 behaviourMachine 已经是 nil，
    --直接 OnEnd() 会抛 "attempt to call method 'OnEnd' (a nil value)"，
    --而这个错误发生在伤害/击杀的调用链里，会直接打爆帧循环。
    if self.isDying then
        return
    end
    self.isDying = true

    --print("Monster:OnDied")
    --bug！！！因为用上了对象池，怪物在移动的时候被setactive(false)时，再次启用调整位置没有效果！
    if self.moveComponent and not CS.LuaUtils.IsNull(self.moveComponent) then
        CS.UnityEngine.GameObject.Destroy(self.moveComponent)
    end

    if self.behaviourMachine ~= nil then
        self.behaviourMachine:OnEnd()
        self.behaviourMachine = nil
    end
    --有可能进对象池的。所以这里回归一下应该刚好的
    local meshRenderer = self:GetMeshRanderer()
    if meshRenderer then
        meshRenderer.material:SetColor("_Color", CS.UnityEngine.Color(1,1,1));
        meshRenderer.material:SetColor("_BaseColor", CS.UnityEngine.Color(1,1,1))
    end
    --self.isDestroyed = true
    UnityGameObjectLoader:Destroy_BindingLuaGameObject(self)
    if self.onDied ~= nil then
        self.onDied:Invoke(self)
    end
    Main.timerManager:CancelTimer(self.tickTimerId)
end

function Monster:OnDestroyed()
    
end

return Monster