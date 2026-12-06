local BehaviourStateBase = require("Character.Monster.MonsterBehaviour.BigEyeHumanBehaviour.BigEyeHumanBehaviour_BaseState")
local BehaviourState = require("Character.Monster.MonsterBehaviour.BigEyeHumanBehaviour.BigEyeBehaviourState")
local MonsterBulletClass = require("Character.Monster.MonsterBullet.MonsterBullet")
local UnityGameObjectLoader = require("Tools.UnityGameObjectLoader")
local LuaDelegate = require("Tools.LuaDelegate")
local BigEyeBehaviourState = require("Character.Monster.MonsterBehaviour.BigEyeHumanBehaviour.BigEyeBehaviourState")

local ctor = function (self, monsterBehaviour)
    self.monsterBehaviour = monsterBehaviour
    self.currentTime = 0
end

local BigEyeBehaviour_ShotToPlayer = Class(BehaviourStateBase, ctor)


--override
function BigEyeBehaviour_ShotToPlayer:OnEnter(...)
    self.monsterBehaviour:SetAnim("sk|summon")
    self.monsterBehaviour:AddAnimEventListener("summon", LuaDelegate(self, self.Shot))
    self.monsterBehaviour:LookAtTarget(GetPlayer())
end

function BigEyeBehaviour_ShotToPlayer:Shot()
    for i = 1, 3 do
        local pos = self.monsterBehaviour.monster.bind.transform.position;
        pos = CS.UnityEngine.Vector3(0, 1, 0) + pos

        local initData = {
            yaw = self.monsterBehaviour.monster.bind.transform.eulerAngles.y + (i - 2) * 20,
            position = pos,
            instigator = self.monster
        } 
        local monsterBullet = UnityGameObjectLoader:LoadGameObjectAndBindLuaObj("Assets/GameRes/Character/Monster/Bullet/monsterBullet.prefab", MonsterBulletClass, initData)
        monsterBullet.damage = self.monsterBehaviour.monster.damage
        monsterBullet.speed = 8
    end
    self.monsterBehaviour:SetCurrentState(BigEyeBehaviourState.idel)
end

--override
function BigEyeBehaviour_ShotToPlayer:OnTick(intervalTime)

end

--override
function BigEyeBehaviour_ShotToPlayer:OnExit()
    self.currentTime = 0
    self.monsterBehaviour:AddAnimEventListener("summon", nil)
end

return BigEyeBehaviour_ShotToPlayer