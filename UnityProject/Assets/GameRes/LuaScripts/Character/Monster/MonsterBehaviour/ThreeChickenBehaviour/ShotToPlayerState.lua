local BehaviourState = require("Character.Monster.MonsterBehaviour.ThreeChickenBehaviour.BehaviourStateEnum")
local BehaviourStateBase = require("Character.Monster.MonsterBehaviour.ThreeChickenBehaviour.StateBase")
local LuaDelegate = require("Tools.LuaDelegate")
local UnityGameObjectLoader = require("Tools.UnityGameObjectLoader")
local MonsterBulletClass = require("Character.Monster.MonsterBullet.MonsterBullet")


local ctor = function (self, monsterBehaviour)
    self.monsterBehaviour = monsterBehaviour
    self.currentTime = 0

    self.shotSockets = nil
end

local ShotToPlayerState = Class(BehaviourStateBase, ctor)


function ShotToPlayerState:OnEnter(...)
    local data = {...}
    self.monsterBehaviour:AddAnimEventListener("AttackCheck", nil)
    self.monsterBehaviour:AddAnimEventListener("AttackEnd", LuaDelegate(self, self.OnShotEnd))
    self.monsterBehaviour:LookAtTarget(GetPlayer())

    local randIndex = math.random(1, 3)
    if randIndex == 1 then
        self:RedShot()
    elseif randIndex == 2 then
        self:BlueShot()
    elseif randIndex == 3 then
        self:BlackShot()
    end
end

function ShotToPlayerState:RedShot()
    self.monsterBehaviour:SetAnim("Armature|Attack_Red")
    self.monsterBehaviour:AddAnimEventListener("AttackCheck", LuaDelegate(self, self.RedShotSpawnBullet))
end

function ShotToPlayerState:RedShotSpawnBullet()
    local shotSocket = self:GetShotSockets()[2].position
    local monsterTrans = self.monsterBehaviour.monster.bind.transform
    local yaw = monsterTrans.eulerAngles.y

    local SpawnBullet = function()
        local initData = {
            yaw = yaw,
            position = shotSocket,
            instigator = self.monsterBehaviour.monster,
        }
        local monsterBullet = UnityGameObjectLoader:LoadGameObjectAndBindLuaObj("Assets/GameRes/Character/Monster/Bullet/monsterBullet.prefab", MonsterBulletClass, initData)
        monsterBullet.damage = self.monsterBehaviour.monster.damage
        monsterBullet.speed = 6
    end

    for i = 1, 3 do
        Main.timerManager:AddTimer(nil, SpawnBullet, (i - 1) * 0.3)
    end
end

function ShotToPlayerState:BlueShot()
    self.monsterBehaviour:SetAnim("Armature|Attack_Blue")
    self.monsterBehaviour:AddAnimEventListener("AttackCheck", LuaDelegate(self, self.BlueShotSpawnBullet))
end

function ShotToPlayerState:BlueShotSpawnBullet()
    local shotSocket = self:GetShotSockets()[3].position
    local monsterTrans = self.monsterBehaviour.monster.bind.transform
    local yaw = monsterTrans.eulerAngles.y

    for i = 1, 3 do
        local initData = {
            yaw = yaw + (i - 2) * 30,
            position = shotSocket,
            instigator = self.monsterBehaviour.monster,
        }
        local monsterBullet = UnityGameObjectLoader:LoadGameObjectAndBindLuaObj("Assets/GameRes/Character/Monster/Bullet/monsterBullet.prefab", MonsterBulletClass, initData)
        monsterBullet.damage = self.monsterBehaviour.monster.damage
        monsterBullet.speed = 6
    end
    
end

function ShotToPlayerState:BlackShot()
    self.monsterBehaviour:SetAnim("Armature|Attack_Black")
    self.monsterBehaviour:AddAnimEventListener("AttackCheck", LuaDelegate(self, self.BlackShotSpawnBullet))
end

function ShotToPlayerState:BlackShotSpawnBullet()
    local shotSocket = self:GetShotSockets()[1].position
    local monsterTrans = self.monsterBehaviour.monster.bind.transform
    local yaw = monsterTrans.eulerAngles.y

    local initData = {
        yaw = yaw,
        position = shotSocket + CS.UnityEngine.Vector3(0, 0.3, 0.5),
        instigator = self.monsterBehaviour.monster,
    }
    local monsterBullet = UnityGameObjectLoader:LoadGameObjectAndBindLuaObj("Assets/GameRes/Character/Monster/Bullet/monsterBulletBigBlack.prefab", MonsterBulletClass, initData)
    monsterBullet.damage = self.monsterBehaviour.monster.damage * 10
    monsterBullet.speed = 3
end

function ShotToPlayerState:OnShotEnd()
    self.monsterBehaviour:SetCurrentState(BehaviourState.idel)
end

function ShotToPlayerState:OnTick(intervalTime)

end

function ShotToPlayerState:GetShotSockets()
    if self.shotSockets == nil then
        self.shotSockets = {self.monsterBehaviour.monster.bind.transform:Find("Armature/Bone/Bone.001/Bone.002/Bone.003/Bone.004/ShotSocket1"), 
            self.monsterBehaviour.monster.bind.transform:Find("Armature/Bone/Bone.005/Bone.006/Bone.007/Bone.012/ShotSocket2"), 
            self.monsterBehaviour.monster.bind.transform:Find("Armature/Bone/Bone.008/Bone.009/Bone.010/Bone.011/ShotSocket3")} 
    end
    return self.shotSockets
end

function ShotToPlayerState:OnExit()
    self.currentTime = 0
    self.monsterBehaviour:AddAnimEventListener("AttackCheck", nil)
end

return ShotToPlayerState
