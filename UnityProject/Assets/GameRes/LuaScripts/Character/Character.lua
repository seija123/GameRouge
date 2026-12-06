local ctor = function(self)
    self.bind = nil
    self.updateEventId = nil
    self.moveComponent = nil

    self.position = nil

    self.tag = nil -- player, monster 

end

local Character = Class(ctor)

function Character:AfterGameObjectInstantiated(unityGameObject)
    self.bind = unityGameObject
    --这个不知道为啥半径太高了，有可能导致怪物跑到别人头上了，不能太宽，也不知道为啥了。
    self.moveComponent = self.bind:GetComponent("CharacterController")
    --CS.UnityEngine.Time.timeScale = 0

    if self.position ~= nil then
        self.bind.transform.position = self.position
    end
    --self.updateEventId = Main.updateEvent:Add(self, self.Update)
end

function Character:OnInitData(initData)
    if initData == nil then
        return
    end
    self.position = initData.position
end

function Character:Update()
    
end

function Character:Attacked(damage)
    
end

function Character:OnDied()
    
end

function Character:IsDied()
    return true
end

function Character:OnDestroyed()
    --Main.updateEvent:Remove(self.updateEventId)
end

return Character