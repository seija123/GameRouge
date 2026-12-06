local WeaponBaseClass = require("Character.Player.Weapon.WeaponBase")

local ctor = function(self, player, weaponData)
    self._base._ctor(self, player, weaponData)
end

local Weapon_Magwand = Class(WeaponBaseClass, ctor)

--override
function Weapon_Magwand:SpawnBullet()
    for i = 1, self.bulletCount do
        local pos = self.weaponModel.transform.position + CS.UnityEngine.Vector3(math.random(-1, 1) + math.random(), math.random(1, 2) + math.random(), math.random(-1, 1) + math.random())
        local bullet = self.bulletFactory:SpawnBulletByConfigId(self.bulletID, pos, 0, self)
        bullet.damage = self.damage
        bullet.attackConfigData = self.damageRatios
        bullet.weapon = self
    end

end

return Weapon_Magwand