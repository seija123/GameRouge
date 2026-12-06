local BindUnityGameObjectLuaClass = require("Tools.BindUnityGameObjectLuaClass")
local UnityGameObjectLoader = require("Tools.UnityGameObjectLoader")

--用UnityGameObjectLoader加载的对象的接口吧，怕以后忘记了，其实根据lua的特性完全不用继承这个东西的。
local ctor = function(self)
    self._base._ctor(self)
    self.bind = nil
    self.isDestroyed = false
    self.pos = CS.UnityEngine.Vector3.zero
    
    self.id = nil
    self.count = 1

    self.state = "idel" -- idel gotoPlayer
    self.tickTimerId = nil

    self.spawner = nil
end

local Coin = Class(BindUnityGameObjectLuaClass, ctor)

--在创建时会先调用这个传一些初始化数据进来。在Unity对象创建完成之前执行的。
function Coin:OnInitData(initData)
    self.pos = initData["pos"]
    self.spawner = initData["spawner"]
end

--在Unity对象创建完成之后执行的。
function Coin:AfterGameObjectInstantiated(gameObject)
    self.bind = gameObject
    self.bind.transform.position = self.pos

    self.target = nil
    self.speed = 0.07

    self.tickTimerId = Main.timerManager:AddRepeatTimer(self, self.Tick, 0.15)
end

function Coin:Tick()
    if self.state ~= "idel" then
        return
    end

    local player = GetPlayer()

    if player == nil or player:IsDied() then
        return
    end

    --这里设置为1的时候死活都捡不到。。。
    if CS.UnityEngine.Vector3.Distance(self.bind.transform.position, player.bind.transform.position) > player.attribute:GetAttrValWithModifiers("PickUpRange") + 1.7 then
        return
    end
    self:MoveToPlayer()
end

function Coin:Update()
    if self.state ~= "gotoPlayer" then
        return
    end

    self:Moving()
end

function Coin:Moving()
    if self.target == nil or self.target:IsDied() then
        return
    end
    local dir = self.target.bind.transform.position - self.bind.transform.position 
    self.bind.transform.position = self.bind.transform.position + dir.normalized * self.speed

    self:CheckDistanceToPlayerAndAwardToPlayer()
end

function Coin:CheckDistanceToPlayerAndAwardToPlayer()
    if CS.UnityEngine.Vector3.Distance(self.bind.transform.position, self.target.bind.transform.position) > 1 then
        return
    end
    if GetGamingMode().gameState == "Playing" then
        self.target:ModifyGoldNum(self.count)
    else
        self.target:ModifyGoldNum(1 * (0.5 + GetPlayer().attribute:GetAttrValWithModifiers("Harvest") / 100.0) + 1)
    end
    
    self.spawner:DestroyCoin(self)
end

function Coin:MoveToPlayer()
    self.state = "gotoPlayer"                         
    self.target = GetPlayer()
end

function Coin:OnDestroyed()
    Main.timerManager:CancelTimer(self.tickTimerId)
end

return Coin