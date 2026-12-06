local UnityGameObjectLoader = require("Tools.UnityGameObjectLoader")

local ctor = function(self)
    self.delayDestroyTimerId = nil
    self.position = CS.UnityEngine.Vector3.zero
    self.instigator = nil
    self.debuffId = nil
end

local MonsterGas = Class(ctor)

function MonsterGas:OnInitData(initData)
    self.position = initData["position"]
    self.instigator = initData.instigator
end

function MonsterGas:AfterGameObjectInstantiated(gameObject)
    self.bind = gameObject
    self.bind.transform.position = self.position
    self.delayDestroyTimerId = Main.timerManager:AddTimer(self, self.DelayDestroy, 3)
end

function MonsterGas:GetCollisionBindLuaObj(collision)
    local bindLuaObjComp = collision.gameObject:GetComponent(typeof(CS.BindLuaObj))
    if bindLuaObjComp == nil or CS.LuaUtils.IsNull(bindLuaObjComp) then
        return nil
    end

    return bindLuaObjComp:GetBindLuaObj()
end

function MonsterGas:OnTriggerEnter(collision)
    local target = self:GetCollisionBindLuaObj(collision)

    if target == nil then
        return
    end

    if target.tag == nil or target.tag ~= CharacterTag.player then
        return
    end
    local debuffId = self.debuffId or 1
    target.buffManager:AddBuffByConfigID(debuffId, self.instigator)
end

function MonsterGas:DelayDestroy()
    UnityGameObjectLoader:Destroy_BindingLuaGameObject(self)
end

function MonsterGas:OnDestroyed()
    Main.timerManager:CancelTimer(self.delayDestroyTimerId)
end

return MonsterGas