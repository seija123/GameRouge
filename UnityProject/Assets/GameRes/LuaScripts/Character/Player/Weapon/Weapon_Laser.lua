local WeaponBaseClass = require("Character.Player.Weapon.WeaponBase")

local ctor = function(self, player, weaponData)
    self._base._ctor(self, player, weaponData)
end

local Weapon_Laser = Class(WeaponBaseClass, ctor)

function Weapon_Laser:SpawnBullet()
    local perDegress = 15
    local degress = perDegress * (self.bulletCount - 1)
    local playerYaw = self.player.bind.transform.eulerAngles.y
    for i = 1, self.bulletCount do
        local yaw = perDegress * (i - 1) - degress / 2.0
        local yaw = playerYaw + yaw
        --local initData = {
        --    position = self.weaponModel.transform.position, -- + CS.UnityEngine.Vector3(0, 0, 0),
        --    yaw = self.player.bind.transform.eulerAngles.y
        --}
        --self.weaponModel.transform.position
        local bullet = self.bulletFactory:SpawnBulletByConfigId(self.bulletID, self.weaponModel.transform.position, yaw, self)
        bullet.damage = self.damage
        bullet.attackConfigData = self.damageRatios
        bullet.weapon = self
        bullet.bind.transform:SetParent(GetPlayer().bind.transform)

        self.enableAttack = false
        GetPlayer().enableForward = false
        Main.timerManager:AddTimer(self, function(self)
            self.enableAttack = true
            GetPlayer().enableForward = true
        end, bullet.life)
    end
end

return Weapon_Laser