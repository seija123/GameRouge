AllAddedMonster = {}

local ctor = function(self, monster, orignalPos)
    if AllAddedMonster[monster] ~= nil then
        return
    end

    if not monster.isCanCtrled then
        return
    end

    self.target = monster
    self.orignalPos = orignalPos
    self.attractSpeed = 20
    self.updateId = Main.updateEvent:Add(self, self.Update)
    self.moveComponent = self.target.bind:GetComponent("CharacterController")

    AllAddedMonster[monster] = self
    if not monster:IsDied() then
        monster.behaviourMachine.isFreezed = true
    end

    self.delayDestroyTimeId = Main.timerManager:AddTimer(self, function()
        Main.updateEvent:Remove(self.updateId)
        AllAddedMonster[monster] = nil

        if not monster:IsDied() then
            monster.behaviourMachine.isFreezed = false
        end
    end, 0.25)
end

local BlackHole_Attracter = Class(ctor)

function BlackHole_Attracter:Update()
    if self.target == nil or self.target:IsDied() then
        return
    end
    if CS.LuaUtils.IsNull(self.moveComponent) then
        return
    end

    local dir = (self.orignalPos - self.target.bind.transform.position).normalized
    dir = CS.UnityEngine.Vector3(dir.x, 0, dir.z)
    --self.target.bind.transform.position = self.target.bind.transform.position + dir * self.attractSpeed * CS.UnityEngine.Time.deltaTime
    self.moveComponent:Move(dir * CS.UnityEngine.Time.deltaTime * self.attractSpeed)
end

return BlackHole_Attracter