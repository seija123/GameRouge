local UnityGameObjectLoader = require("Tools.UnityGameObjectLoader")
local DamageUtils = require("Tools.DamageUtils")

local ctor = function(self)
    self.bind = nil

    self.position = nil

    self.delayDestroyTimerId = nil

    self.instigator = nil

    self.damage = 10

    self.speed = 4

end

local MonsterBullet = Class(ctor)

function MonsterBullet:OnInitData(initData)
    self.position = initData.position
    self.yaw = initData.yaw
    self.instigator = initData.instigator
end

function MonsterBullet:AfterGameObjectInstantiated(gameObject)
    self.bind = gameObject
    self.bind.transform.position = self.position
    --self.bind.transform.forward = self.dir
    self.bind.transform.eulerAngles = CS.UnityEngine.Vector3(0, self.yaw, 0)
    self.delayDestroyTimerId = Main.timerManager:AddTimer(self, self.DelayDestroy, 5)
end

function MonsterBullet:DelayDestroy()
    UnityGameObjectLoader:Destroy_BindingLuaGameObject(self)
end

function MonsterBullet:Update()
    local newPos = self.bind.transform.position + CS.UnityEngine.Time.deltaTime * self.speed * self.bind.transform.forward
    self.bind.transform.position = newPos
end

function MonsterBullet:GetCollisionBindLuaObj(collision)
    local bindLuaObjComp = collision.gameObject:GetComponent(typeof(CS.BindLuaObj))
    if bindLuaObjComp == nil then
        return nil
    end

    return bindLuaObjComp:GetBindLuaObj()
end

function MonsterBullet:OnTriggerEnter(collision)
    local target = self:GetCollisionBindLuaObj(collision)
    
    if target == nil then
        return
    end

    if target.tag == nil or target.tag ~= CharacterTag.player then
        return
    end

    target:Attacked(self.damage)
    UnityGameObjectLoader:Destroy_BindingLuaGameObject(self)
end

function MonsterBullet:OnDestroyed()
    Main.timerManager:CancelTimer(self.delayDestroyTimerId)
end

return MonsterBullet