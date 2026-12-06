local BehaviourStateBase = require("Character.Monster.MonsterBehaviour.BigEyeHumanBehaviour.BigEyeBehaviour_AttackToPlayerState")
local LuaDelegate        = require("Tools.LuaDelegate")
local BigEyeBehaviourState = require("Character.Monster.MonsterBehaviour.BigEyeHumanBehaviour.BigEyeBehaviourState")

local ctor = function (self, monsterBehaviour)
    self.monsterBehaviour = monsterBehaviour
    self.maxCount = 6
    self.currentCount = 0
end

local BigEyeBehaviour_Summon = Class(BehaviourStateBase, ctor)


function BigEyeBehaviour_Summon:OnEnter(...)
    if self.currentCount > 0 then
        self.monsterBehaviour:SetCurrentState(BigEyeBehaviourState.idel, 0)
        return
    end

    self.monsterBehaviour:SetAnim("sk|summon")
    self.monsterBehaviour:AddAnimEventListener("summon", LuaDelegate(self, self.Summon))
end

function BigEyeBehaviour_Summon:Summon()
    for i = 1, self.maxCount do
        local distance = math.random(2, 6)
        local pos = GetPlayer().bind.transform.position + CS.UnityEngine.Vector3(math.sin(i * 45), 0, math.cos(i * 45)) * distance
        GetGamingMode().monsterSpawner:CreateMonsterByConfigID(self.monsterBehaviour.summonId, pos, LuaDelegate(self, function (self, monster)
            if monster == nil then
                return
            end
            monster.onDied:Add(self, self.OnMonsterDied)
        end))
        
    end
    self.monsterBehaviour:SetCurrentState(BigEyeBehaviourState.idel)
    self.currentCount = 6
end

function BigEyeBehaviour_Summon:OnMonsterDied()
    self.currentCount = self.currentCount - 1
end

function BigEyeBehaviour_Summon:OnTick(intervalTime)

end


function BigEyeBehaviour_Summon:OnExit()
    self.monsterBehaviour:AddAnimEventListener("summon", nil)
end

return BigEyeBehaviour_Summon
