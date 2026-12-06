local ctor = function(self, monster)
    self.monster = monster
    self.vertexAnimationComponent = self.monster.bind:GetComponent("GpuSkinningInstance")
    if self.vertexAnimationComponent == nil then
        CS.UnityEngine.Debug.LogWarning(monster.bind.name .. " vertexAnimationComponent is empty!!!")
    end
end

local MonsterAnimtion = Class(ctor)

function MonsterAnimtion:SetAnim(animName)
    if self.vertexAnimationComponent == nil then
        return
    end

    self.vertexAnimationComponent:SetCurrentAnimation(animName)
end

function MonsterAnimtion:AddEvent(frameIndex, luaDelegate)
    self.vertexAnimationComponent:AddAnimEvent(frameIndex, function ()
        if not luaDelegate then
            return
        end
        luaDelegate:Invoke()
    end)
end

return MonsterAnimtion