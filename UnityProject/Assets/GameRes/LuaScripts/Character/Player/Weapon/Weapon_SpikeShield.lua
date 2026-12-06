local WeaponBase = require("Character.Player.Weapon.WeaponBase")
local DamageUtils = require("Tools.DamageUtils")

local ctor = function(self, player, weaponData)
    self._base._ctor(self, player, weaponData)
    self.onPlayerAttackedListenerId = player.onAttacked:Add(self, self.OnPlayerAttacked)
    self.lastSpawnBulletTime = 0.0
end

local Weapon_SpikeShield = Class(WeaponBase, ctor)

function Weapon_SpikeShield:OnPlayerAttacked(damage, instigator)
    local currentGameTime = CS.UnityEngine.Time.time
    if currentGameTime <= self:GetCD() + self.lastSpawnBulletTime then
        return
    end
    self.lastSpawnBulletTime = currentGameTime

    --if instigator == nil then
    --    print("Weapon_SpikeShield:OnPlayerAttacked 玩家受到不明伤害攻击，所以无法执行反击！！！")
    --    return
    --end
    --直接反击伤害太弱了！所以这边直接生成一个子弹，。。。爆炸什么的！（刀光可以！新做一个特效就好了！）
    --DamageUtils.PlayerAttackMonster(self.player, self.damage + damage, self.damageRatios, instigator)
    if self.configData["attackSoundPath"] then
        Main.gameSound:PlaySound(self.configData["attackSoundPath"])
    end
    self:SpawnBullet(damage)
end

--override
function Weapon_SpikeShield:SpawnBullet(damage)
    local perDegress = 15
    local degress = perDegress * (self.bulletCount - 1)
    local playerYaw = self.player.bind.transform.eulerAngles.y
    for i = 1, self.bulletCount do
        local yaw = perDegress * (i - 1) - degress / 2.0
        local yaw = playerYaw + yaw

        local bullet = self.bulletFactory:SpawnBulletByConfigId(self.bulletID, self.weaponModel.transform.position, yaw, self)
        bullet.damage = self.damage + damage
        bullet.attackConfigData = self.damageRatios
        --bullet.
        bullet.weapon = self
    end
end

--直接每次受到伤害就反击太imba了，所以加个cd好点的。先写死0.3s吧！
function Weapon_SpikeShield:GetCD()
    local cd = 0.4
    cd = cd / (1 + self.player.attribute:GetAttrValWithModifiers("AtkSpeed"))
    --限定到每帧一个攻击 很厉害了！
    cd = math.max(0.0005, cd)
    return cd
end

--override
function Weapon_SpikeShield:Dispose()
    self._base.Dispose(self)
    self.player.onAttacked:Remove(self.onPlayerAttackedListenerId)
end

--什么也不做！！！把基础的攻击逻辑重写！！！
--override 
function Weapon_SpikeShield:OnPlayerAnimationEvent(eventName)

end

return Weapon_SpikeShield