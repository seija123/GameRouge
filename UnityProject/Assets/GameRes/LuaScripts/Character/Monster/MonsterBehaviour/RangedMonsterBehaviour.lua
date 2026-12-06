local MonsterBehaviour = require("Character.Monster.MonsterBehaviour.MonsterBehaviour")
local UnityGameObjectLoader = require("Tools.UnityGameObjectLoader")
local MonsterBulletClass = require("Character.Monster.MonsterBullet.MonsterBullet")

local ctor = function(self, monster)
    self._base._ctor(self, monster)
    self.monster = monster
    self.state = "idel"

    self.currentTime = 0
end

local RangedMonsterBehaviour = Class(MonsterBehaviour, ctor)

--override
function RangedMonsterBehaviour:CastAttack()
    local pos = self.monster.bind.transform.position;
    pos = CS.UnityEngine.Vector3(0 , 1, 0) + pos

    local initData = {
        yaw = self.monster.bind.transform.eulerAngles.y,
        position = pos,
        instigator = self.monster
    } 
    local monsterBullet = UnityGameObjectLoader:LoadGameObjectAndBindLuaObj("Assets/GameRes/Character/Monster/Bullet/monsterBullet.prefab", MonsterBulletClass, initData)
    monsterBullet.damage = self.monster.damage

    if self.attackSound then
        Main.gameSound:PlaySound(self.attackSound)
    end

end

return RangedMonsterBehaviour