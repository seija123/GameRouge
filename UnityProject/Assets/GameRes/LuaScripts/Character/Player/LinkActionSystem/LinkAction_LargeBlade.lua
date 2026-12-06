local LinkActionBase = require("Character.Player.LinkActionSystem.LinkActionBase")
local BulletFactory = require("Character.Player.Bullet.BulletFactory")

--override
local ctor = function(self, linkActionIndex, data)
    self._base._ctor(self, linkActionIndex, data)
    self.bulletFactory = BulletFactory()
end

local LinkAction_LargeBlade = Class(LinkActionBase, ctor)

local Vector3 = CS.UnityEngine.Vector3

function LinkAction_LargeBlade:OnInitData(data)
    self._base.OnInitData(self, data)
    self.radius = data["params"]["radius"]
end

--override
function LinkAction_LargeBlade:Cast(caster, target, damageData)
    local position = target.bind.transform.position + Vector3(0, 1, 0) -- + caster.bind.transform.forward * 2  
    local forwardYaw = caster.bind.transform.eulerAngles.y

    local bullet = self.bulletFactory:SpawnBulletByConfigId(19, position, forwardYaw)
    bullet.damage = self.damage
    bullet.attackConfigData = self.damageRatios
    bullet.linkActionTrigger.linkIndex = self.linkIndex + 1
    bullet.radius = self.radius
    bullet.bind.transform:GetChild(0).localScale = CS.UnityEngine.Vector3(self.radius, self.radius, self.radius)
end

return LinkAction_LargeBlade