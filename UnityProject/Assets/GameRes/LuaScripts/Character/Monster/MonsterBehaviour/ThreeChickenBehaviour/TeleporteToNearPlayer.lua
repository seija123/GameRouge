local BehaviourState = require("Character.Monster.MonsterBehaviour.ThreeChickenBehaviour.BehaviourStateEnum")
local BehaviourStateBase = require("Character.Monster.MonsterBehaviour.ThreeChickenBehaviour.StateBase")
local LuaDelegate        = require("Tools.LuaDelegate")

local ctor = function (self, monsterBehaviour)
    self.monsterBehaviour = monsterBehaviour
    self.currentTime = 0
    self.idelTime = 0
end

local TeleporteToNearPlayer = Class(BehaviourStateBase, ctor)


function TeleporteToNearPlayer:OnEnter(...)
    local data = {...}

    self.monsterBehaviour:SetAnim("Armature|Portal_Start")
    self.monsterBehaviour:AddAnimEventListener("StartPortal", LuaDelegate(self, self.OnStartPortal))
end

function TeleporteToNearPlayer:OnStartPortal()
    local targetPos = GetPlayer().bind.transform.position + 
                        CS.UnityEngine.Vector3(math.random(-1, 1), 0, math.random(-1, 1)) * 
                                                (math.random(math.floor(self.monsterBehaviour.attackRange * 0.5), 
                                                                math.floor(self.monsterBehaviour.attackRange * 0.8)) + 
                                                    math.random())
    targetPos = SetPositionInSceneRange(targetPos)
    self.monsterBehaviour.monster.bind.transform.position = targetPos;
    self.monsterBehaviour:SetAnim("Armature|Portal_End")
    self.monsterBehaviour:AddAnimEventListener("PortalEnd", LuaDelegate(self, self.OnPortalEnd))
end

function TeleporteToNearPlayer:OnPortalEnd()
    if math.random() < 0.15 then
        self.monsterBehaviour:SetCurrentState(BehaviourState.rotationAttack)
    else
        self.monsterBehaviour:SetCurrentState(BehaviourState.idel)
    end
end

function TeleporteToNearPlayer:OnTick(intervalTime)
    --self.currentTime = self.currentTime + intervalTime
    --if self.idelTime > self.currentTime then
    --    return
    --end

end

function TeleporteToNearPlayer:OnExit()
    self.currentTime = 0
    self.monsterBehaviour:AddAnimEventListener("StartPortal", nil)
    self.monsterBehaviour:AddAnimEventListener("PortalEnd", nil)
end

return TeleporteToNearPlayer
