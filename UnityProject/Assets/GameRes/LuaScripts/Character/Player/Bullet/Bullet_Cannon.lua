local BulletClass = require("Character.Player.Bullet.Bullet")
local UnityGameObjectLoader = require("Tools.UnityGameObjectLoader")
local DamageUtils = require("Tools.DamageUtils")
local CachePool = require("Tools.CachePool")

ExplosionEffectPool = CachePool(30)

local function ctor(self)
    self._base._ctor(self)
    self.speed = 10

    self.radius = 2.5

    self.isExploded = false

    self.state = "idel" -- idel attacking
    self.currentTime = 0
end

local Bullet_Cannon = Class(BulletClass, ctor)


function Bullet_Cannon:OnInitData(initData)
    self._base.OnInitData(self, initData)
    self.position = initData.position
    self.yaw = initData.yaw

    local bulletConfig = initData["bulletConfig"]
    if initData then
        self.damage = bulletConfig["damage"]
        self.radius = bulletConfig["radius"]

        self.life = bulletConfig["life"]

        self.explosionEffectPrefabPath = bulletConfig["explosionEffectPrefabPath"]

        self.hitBuffIDList = bulletConfig["hitBuffIdList"] or {}

        self.speed = bulletConfig["speed"] or 15
    end
    
end

function Bullet_Cannon:AfterGameObjectInstantiated(unityGameObject)
    self._base.AfterGameObjectInstantiated(self, unityGameObject)
    --选一个最多怪的位置发射！
    --self.targetPos = self:SerchEnemyTarget()
    --随机一个角度好看点
    self.bind.transform.eulerAngles = CS.UnityEngine.Vector3(math.random(0, 360), math.random(0, 360), math.random(0, 360))
end

function Bullet_Cannon:SerchEnemyTarget()
    local monsters = GetGamingMode().monsterSpawner:GetAllMonstersInRange(self.bind.transform.position, 10)
    --没有怪物就随便找个地方爆炸
    if #monsters == 0 then
        return CS.UnityEngine.Vector3(math.random(-5, 5), 0, math.random(-5, 5))
    end

    local maxMonsterCountPos = nil
    local maxMonsterCount = 0
    for i, v in ipairs(monsters) do
        if maxMonsterCountPos == nil then
            maxMonsterCountPos = v.bind.transform.position
        end
        local monsterCount = #GetGamingMode().monsterSpawner:GetAllMonstersInRange(v.bind.transform.position, self.radius) 
        if maxMonsterCount < monsterCount then
            maxMonsterCount = monsterCount
            maxMonsterCountPos = v.bind.transform.position
        end
    end

    return maxMonsterCountPos

end

function Bullet_Cannon:Update()
    if self.state == "idel" then
        self:Idel()
    elseif self.state == "attacking" then
        self:Attacking()
    end
end

function Bullet_Cannon:Idel()
    self.currentTime = self.currentTime + CS.UnityEngine.Time.deltaTime
    if self.currentTime <= 1 then
        return
    end
    self.state = "attacking"
    --选一个最多怪的位置发射！
    self.targetPos = self:SerchEnemyTarget()
end

function Bullet_Cannon:Attacking()
    if self.isDestroyed == true or self.isExploded == true then
        return
    end
    local dir = self.targetPos - self.bind.transform.position
    local newPos = self.bind.transform.position + CS.UnityEngine.Time.deltaTime * self.speed * dir
    self.bind.transform.position = newPos

    --到达目标点会爆炸
    if CS.UnityEngine.Vector3.Distance(self.bind.transform.position, self.targetPos) <= 0.1 then
        self:Explosion()
    end
end

--触发器碰到怪物也会爆炸
function Bullet_Cannon:OnTriggerEnter(collision)
    local target = self:GetCollisionBindLuaObj(collision)

    if target == nil then
        return
    end

    if target.tag == nil or target.tag ~= CharacterTag.monster then
        return
    end

    self:Explosion()
end

function Bullet_Cannon:Explosion()
    if self.isExploded then
        return
    end

    self.isExploded = true
    --播放爆炸特效
    
    --特效实例和加载它的 loader 一起进出对象池
    local explosionEffect, explosionLoader = ExplosionEffectPool:GetObj(self.explosionEffectPrefabPath)
    
    if explosionEffect ~= nil and not CS.LuaUtils.IsNull(explosionEffect) then
        explosionEffect:SetActive(true)
    else
        explosionLoader = CS.ResManager.Instance:LoadAsset(self.explosionEffectPrefabPath)
        explosionEffect = CS.UnityEngine.GameObject.Instantiate(explosionLoader.Asset)
    end
    
    explosionEffect.transform.position = self.bind.transform.position

    Main.gameSound:PlaySound("Assets/GameRes/Character/Sound/baozha.mp3")
    
    --对怪物造成伤害什么的
    local monsters = GetGamingMode().monsterSpawner:GetAllMonstersInRange(self.bind.transform.position, self.radius)
    for k, v in pairs(monsters) do
        self:AttackToMonster(v)
    end

    Main.timerManager:AddTimer(self, self.Destroy, 0.1)
    --销毁特效
    Main.timerManager:AddTimer(self, function()
        if CS.LuaUtils.IsNull(explosionEffect) then
            if explosionLoader ~= nil then
                explosionLoader:Release()
            end
            return
        end
        --CS.UnityEngine.GameObject.Destroy(explosionEffect)
        explosionEffect:SetActive(false)
        ExplosionEffectPool:RecycleObj(self.explosionEffectPrefabPath, explosionEffect, explosionLoader)
    end, 1)
end

function Bullet_Cannon:Destroy()
    UnityGameObjectLoader:Destroy_BindingLuaGameObject(self)
end

return Bullet_Cannon