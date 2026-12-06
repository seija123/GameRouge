local LinkActionBase = require("Character.Player.LinkActionSystem.LinkActionBase")
local BulletFactory = require("Character.Player.Bullet.BulletFactory")

--override
local ctor = function(self, linkActionIndex, data)
    self._base._ctor(self, linkActionIndex, data)
    self.bulletFactory = BulletFactory()
end

local LinkAction_SpareBullet = Class(LinkActionBase, ctor)

function LinkAction_SpareBullet:OnInitData(data)
    self._base.OnInitData(self, data)
    self.count = data["params"]["count"]
    self.bulletId = data["params"]["bulletId"] or 1
end

local Vector3 = CS.UnityEngine.Vector3
--override
function LinkAction_SpareBullet:Cast(caster, target, damageData)
    local position = target.bind.transform.position + Vector3(0, 1, 0)
    local forwardYaw = caster.bind.transform.eulerAngles.y

    local degress = 360
    local perDegress = degress / self.count
    for i = 1, self.count do
        local yaw = perDegress * i - degress / 2

        local bullet = self.bulletFactory:SpawnBulletByConfigId(self.bulletId, position, yaw)
        bullet.damage = self.damage
        bullet.attackConfigData = self.damageRatios
        bullet.linkActionTrigger.linkIndex = self.linkIndex + 1
    end
end

return LinkAction_SpareBullet