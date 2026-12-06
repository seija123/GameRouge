local BehaviourState = require("Character.Monster.MonsterBehaviour.ThreeChickenBehaviour.BehaviourStateEnum")
local BehaviourStateBase = require("Character.Monster.MonsterBehaviour.ThreeChickenBehaviour.StateBase")
local LuaDelegate = require("Tools.LuaDelegate")
local UnityGameObjectLoader = require("Tools.UnityGameObjectLoader")
local MonsterBulletClass = require("Character.Monster.MonsterBullet.MonsterBullet")


local ctor = function (self, monsterBehaviour)
    self.monsterBehaviour = monsterBehaviour
    self.currentTime = 0
    self.rotationTime = 0
    self.state = "RotationReady" -- RotationReady, Attacking
    self.shotSockets = nil

    self.updateEventId = nil
end

local RotationAttackState = Class(BehaviourStateBase, ctor)


function RotationAttackState:OnEnter(...)
    local data = {...}
    self.state = "RotationReady"
    self.monsterBehaviour:SetAnim("Armature|Attack_RotationReady")
    self.monsterBehaviour:AddAnimEventListener("RotationReady", LuaDelegate(self, self.OnRotationReady))
    --print("RotationAttackState:OnEnter")
    self.updateEventId = Main.updateEvent:Add(self, self.Update)
end

function RotationAttackState:OnRotationReady()
    self.state = "Attacking"
    --self.monsterBehaviour:SetAnim("Armature|Attack_Rotation")
end

function RotationAttackState:OnTick(intervalTime)
    if self.state ~= "Attacking" then
        return
    end

    --自旋转，动画的旋转好像不是很均匀太难躲了！！！这种一抖一抖的效果还可以！！！看起来好卡啊。这边监听刷帧的事件好了！
    --local monsterTrans = self.monsterBehaviour.monster.bind.transform
    --monsterTrans.eulerAngles = CS.UnityEngine.Vector3(0, monsterTrans.eulerAngles.y + intervalTime * 100, 0)

    self.currentTime = self.currentTime + intervalTime
    if self.currentTime <= 0.3 then
        return
    end
    self.currentTime = 0

    local monsterTrans = self.monsterBehaviour.monster.bind.transform
    for i, v in ipairs(self:GetShotSockets()) do
        local dir = (v.transform.position - monsterTrans.position).normalized
        dir = CS.UnityEngine.Vector3(dir.x, 1, dir.z)
        local initData = {
            yaw = CS.UnityEngine.Quaternion.FromToRotation(CS.UnityEngine.Vector3(0, 0, 1), CS.UnityEngine.Vector3(dir.x, 0, dir.z)).eulerAngles.y,
            position = monsterTrans.position + dir,
            instigator = self.monsterBehaviour.monster,
        } 
        local monsterBullet = UnityGameObjectLoader:LoadGameObjectAndBindLuaObj("Assets/GameRes/Character/Monster/Bullet/monsterBullet.prefab", MonsterBulletClass, initData)
        monsterBullet.damage = self.monsterBehaviour.monster.damage
    end

    self.rotationTime = self.rotationTime + intervalTime
    if self.rotationTime >= 3.5 then
        self.monsterBehaviour:SetCurrentState(BehaviourState.idel)
        return
    end

end

function RotationAttackState:Update()
    local monsterTrans = self.monsterBehaviour.monster.bind.transform
    monsterTrans.eulerAngles = CS.UnityEngine.Vector3(0, monsterTrans.eulerAngles.y + CS.UnityEngine.Time.deltaTime * 100, 0)
end

function RotationAttackState:GetShotSockets()
    if self.shotSockets == nil then
        self.shotSockets = {self.monsterBehaviour.monster.bind.transform:Find("Armature/Bone/Bone.001/Bone.002/Bone.003/Bone.004/ShotSocket1"), 
            self.monsterBehaviour.monster.bind.transform:Find("Armature/Bone/Bone.005/Bone.006/Bone.007/Bone.012/ShotSocket2"), 
            self.monsterBehaviour.monster.bind.transform:Find("Armature/Bone/Bone.008/Bone.009/Bone.010/Bone.011/ShotSocket3")} 
    end
    return self.shotSockets
end

function RotationAttackState:OnExit()
    self.currentTime = 0
    self.idelTime = 0
    self.rotationTime = 0
    Main.updateEvent:Remove(self.updateEventId)
end

return RotationAttackState
