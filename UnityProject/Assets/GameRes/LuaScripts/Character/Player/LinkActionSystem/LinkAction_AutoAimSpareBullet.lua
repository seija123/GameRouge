local LinkActionBase = require("Character.Player.LinkActionSystem.LinkActionBase")
local BulletFactory = require("Character.Player.Bullet.BulletFactory")

--override
local ctor = function(self, linkActionIndex, data)
    self._base._ctor(self, linkActionIndex, data)
    self.bulletFactory = BulletFactory()
end

local LinkAction_AutoAimSpareBullet = Class(LinkActionBase, ctor)

function LinkAction_AutoAimSpareBullet:OnInitData(data)
    self._base.OnInitData(self, data)
    self.count = data["params"]["count"]
    self.bulletId = data["params"]["bulletId"] or 1
end

local Vector3 = CS.UnityEngine.Vector3
--override
function LinkAction_AutoAimSpareBullet:Cast(caster, target, damageData)
    local position = target.bind.transform.position + Vector3(0, 1, 0)

    local bulletCount = self.count
    local allMonsterInRadius = GetGamingMode().monsterSpawner:GetAllMonstersInRange(position, 10)
    for i, v in ipairs(allMonsterInRadius) do
        if bulletCount <= 0 then
            break
        end
        local yaw = GetWorldYawFromWordVector3(v.bind.transform.position - position) 
        self:SpawnBullet(position, yaw)
        bulletCount = bulletCount - 1
    end

    --找不到怪物随便给个角度！
    for i = 1, bulletCount do
        self:SpawnBullet(position, math.random(0, 360))
    end

end

function LinkAction_AutoAimSpareBullet:SpawnBullet(position, yaw)
    local bullet = self.bulletFactory:SpawnBulletByConfigId(self.bulletId, position, yaw)
    bullet.damage = self.damage
    bullet.attackConfigData = self.damageRatios
    bullet.linkActionTrigger.linkIndex = self.linkIndex + 1
end

return LinkAction_AutoAimSpareBullet