local BulletClass = require("Character.Player.Bullet.Bullet")
local UnityGameObjectLoader = require("Tools.UnityGameObjectLoader")
local DamageUtils = require("Tools.DamageUtils")

local function ctor(self)
    self._base._ctor(self)
    self.speed = 0

    self.radius = 2.5

    self.attachToTransform = nil
end

local Bullet_Blade = Class(BulletClass, ctor)

function Bullet_Blade:AfterGameObjectInstantiated(unityGameObject)
    self._base.AfterGameObjectInstantiated(self, unityGameObject)

    --self.bind.transform:GetChild(0).localScale = CS.UnityEngine.Vector3(self.radius / 2.5, self.radius / 2.5, self.radius / 2.5)
    self:SetEffectScale()
    --Main.gameSound:PlaySound("Assets/GameRes/Character/Sound/单次挥刀_爱给网_aigei_com.mp3")
    Main.timerManager:AddTimer(self, self.Attack, 0.01)
end

function Bullet_Blade:SetEffectScale()
    for i = 0, self.bind.transform.childCount - 1 do
        local childTrans = self.bind.transform:GetChild(i);
        childTrans.localScale = CS.UnityEngine.Vector3(self.radius / 2.5, self.radius / 2.5, self.radius / 2.5)
    end
end

function Bullet_Blade:Attack()
    local attackedMonsters = GetMonsterSpawner():GetAllMonstersInRange(self.bind.transform.position, self.radius)
    local range = self.config["extendedParamsData"] and self.config["extendedParamsData"]["range"] or 360
    for k, v in pairs(attackedMonsters) do
        if CS.UnityEngine.Vector3.Angle(self.bind.transform.forward, v.bind.transform.position - self.bind.transform.position) < range then
            --v:Attacked(self.damage)
            --local damageData = DamageUtils.PlayerAttackMonster(GetPlayer(), self.damage, self.attackConfigData, v)
            --self.linkActionTrigger:OnTrigger(self, v, damageData)
            self:AttackToMonster(v)
        end
    end

    --Main.timerManager:AddTimer(self, self.Destroy, 0.25)
end

function Bullet_Blade:Destroy()
    --UnityGameObjectLoader:Destroy_BindingLuaGameObject(self)
end

return Bullet_Blade