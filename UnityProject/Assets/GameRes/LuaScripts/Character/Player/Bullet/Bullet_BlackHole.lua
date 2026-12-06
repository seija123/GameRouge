local BulletClass = require("Character.Player.Bullet.Bullet")
local BlackHole_Attracter = require("Character.Player.Bullet.BlackHole_Attracter")

local ctor = function(self)
    self._base._ctor(self)
    self.speed = 0

    self.radius = 2.5
    self.attractTimerId = nil

    self.attractInterval = 0.6
end

local Bullet_BlackHole = Class(BulletClass, ctor)

function Bullet_BlackHole:OnInitData(initData)
    self._base.OnInitData(self, initData)
    self.position = initData.position
    self.yaw = initData.yaw

    local bulletConfig = initData["bulletConfig"]
    if initData then
        self.damage = bulletConfig["damage"]
        self.piercing = bulletConfig["piercing"]
        self.bounce = bulletConfig["bounce"] or 0

        self.life = bulletConfig["life"] or 1

        self.radius = bulletConfig["radius"] or 2.5

        self.hitBuffIDList = bulletConfig["hitBuffIdList"] or {}

        self.speed = bulletConfig["speed"] or 15
    end
    
end

function Bullet_BlackHole:AfterGameObjectInstantiated(unityGameObject)
    self._base.AfterGameObjectInstantiated(self, unityGameObject)

    self:SetEffectScale()

    self.attractTimerId = Main.timerManager:AddRepeatTimer(self, self.Attract, self.attractInterval)
    --直接调用伤害的话有些属性并没有初始化。。。所以直接给个一点点延迟吧！
    --self:Attract()
    Main.timerManager:AddTimer(self, self.Attract, 0.05)
end

function Bullet_BlackHole:Update()
    --pass
end

function Bullet_BlackHole:Attract()
    local monsters = GetMonsterSpawner():GetAllMonstersInRange(self.bind.transform.position, self.radius)
    for i, v in ipairs(monsters) do
        self:AttackToMonster(v)
        BlackHole_Attracter(v, self.bind.transform.position)
    end
end

function Bullet_BlackHole:SetEffectScale()
    for i = 0, self.bind.transform.childCount - 1 do
        local childTrans = self.bind.transform:GetChild(i);
        childTrans.localScale = CS.UnityEngine.Vector3(self.radius / 5, self.radius / 5, self.radius / 5)
    end
end

function Bullet_BlackHole:OnDestroyed()
    self._base.OnDestroyed(self)
    Main.timerManager:CancelTimer(self.attractTimerId)
end

return Bullet_BlackHole