local BindUnityGameObjectLuaClass = require("Tools.BindUnityGameObjectLuaClass")
local UnityGameObjectLoader = require("Tools.UnityGameObjectLoader")

--用UnityGameObjectLoader加载的对象的接口吧，怕以后忘记了，其实根据lua的特性完全不用继承这个东西的。
local ctor = function(self)
    self._base._ctor(self)
    self.bind = nil
    self.isDestroyed = false
    self.pos = CS.UnityEngine.Vector3.zero

    self.tickTimerId = nil
end

local HealItem = Class(BindUnityGameObjectLuaClass, ctor)

--在创建时会先调用这个传一些初始化数据进来。在Unity对象创建完成之前执行的。
function HealItem:OnInitData(initData)
    self.pos = initData["pos"]
    self.spawner = initData["spawner"]
end

--在Unity对象创建完成之后执行的。
function HealItem:AfterGameObjectInstantiated(gameObject)
    self.bind = gameObject
    self.bind.transform.position = self.pos

    self.tickTimerId = Main.timerManager:AddRepeatTimer(self, self.Tick, 0.1)
end

function HealItem:Tick()
    local player = GetPlayer()

    if player == nil or player:IsDied() then
        return
    end

    if CS.UnityEngine.Vector3.Distance(self.bind.transform.position, player.bind.transform.position) > player.attribute:GetAttrValWithModifiers("PickUpRange") + 1.8 then
        return
    end

    Main.gameSound:PlaySound("Assets/GameRes/Character/Sound/eatHealItem.mp3")
    player:ModifyHp(math.max(player:GetMaxHealth() * 0.2, 1))
    self.spawner:DestroyBox(self)
    --UnityGameObjectLoader:Destroy_BindingLuaGameObject(self)
end

function HealItem:OnDestroyed()
    Main.timerManager:CancelTimer(self.tickTimerId)
end

return HealItem