local BindUnityGameObjectLuaClass = require("Tools.BindUnityGameObjectLuaClass")

local ctor = function(self)
    self.bind = nil
    self.isDestroyed = false

    self.radius = 2.5
    self.healingRatio = 0.02
    self.life = 2
    self.tickTimerId = nil

    self.position = nil
end

local MagicalCircle_Healing = Class(BindUnityGameObjectLuaClass, ctor)

function MagicalCircle_Healing:OnInitData(initData)
    self.position = initData.position
    self.radius = initData.radius
    self.healingRatio = initData.healingRatio
end

function MagicalCircle_Healing:AfterGameObjectInstantiated(gameObject)
    self.bind = gameObject
    self.bind.transform.position = self.position

    self.tickTimerId = Main.timerManager:AddRepeatTimer(self, self.Tick, 1)
    Main.timerManager:AddTimer(self, self.DestroySelf, self.life)
end

function MagicalCircle_Healing:SetEffectScale()
    for i = 0, self.bind.transform.childCount - 1 do
        local childTrans = self.bind.transform:GetChild(i);
        childTrans.localScale = CS.UnityEngine.Vector3(self.radius / 2.5, self.radius / 2.5, self.radius / 2.5)
    end
end

function MagicalCircle_Healing:Tick()
    local player = GetPlayer()
    if player == nil or player:IsDied() then
        return
    end
    
    if CS.UnityEngine.Vector3.Distance(self.bind.transform.position, player.bind.transform.position) <= self.radius then
        player:ModifyHp(math.max(player:GetMaxHealth() * self.healingRatio, 1))
    end
end

function MagicalCircle_Healing:OnDestroyed()
    Main.timerManager:CancelTimer(self.tickTimerId)
end

function MagicalCircle_Healing:DestroySelf()
    local UnityGameObjLoader = require("Tools.UnityGameObjectLoader")
    UnityGameObjLoader:Destroy_BindingLuaGameObject(self)
end

return MagicalCircle_Healing

