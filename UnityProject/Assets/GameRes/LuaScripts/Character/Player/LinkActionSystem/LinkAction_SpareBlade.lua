local LinkActionBase = require("Character.Player.LinkActionSystem.LinkActionBase")
local BulletFactory = require("Character.Player.Bullet.BulletFactory")

--override
local ctor = function(self, linkActionIndex, data)
    self._base._ctor(self, linkActionIndex, data)
    self.bulletFactory = BulletFactory()
end

local LinkAction_SpareBlade = Class(LinkActionBase, ctor)

function LinkAction_SpareBlade:OnInitData(data)
    self._base.OnInitData(self, data)
    self.count = data["params"]["count"]
end

local Vector3 = CS.UnityEngine.Vector3
--override
function LinkAction_SpareBlade:Cast(caster, target, damageData)
    local position = target.bind.transform.position + Vector3(0, 1, 0)
    local forwardYaw = caster.bind.transform.eulerAngles.y

    local perDegress = 30
    local degress = perDegress * self.count
    for i = 1, self.count do
        local yaw = perDegress * i - degress / 2
        local position2 = position + CS.UnityEngine.Quaternion.AngleAxis(yaw, CS.UnityEngine.Vector3.up) * caster.bind.transform.forward * 2

        local bullet = self.bulletFactory:SpawnBulletByConfigId(2, position2, yaw)
        bullet.damage = self.damage
        bullet.attackConfigData = self.damageRatios
        bullet.linkActionTrigger.linkIndex = self.linkIndex + 1
    end
end

return LinkAction_SpareBlade