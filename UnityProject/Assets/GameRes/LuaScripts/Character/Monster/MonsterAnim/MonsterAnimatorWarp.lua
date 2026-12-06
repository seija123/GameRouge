local ctor = function (self, monster)
    self.animatorComp = monster.bind:GetComponent("Animator")
    self.animationEventListener = monster.bind:GetComponent("AnimationEventListener");
    self.animationEventListener:SetAnimationEventCallBack(self, self.OnAnimationEvent);

    self.allAnimationEvents = {} --{"eventName": luaDelegate}
end

local MonsterAnimatorWarp = Class(ctor)

function MonsterAnimatorWarp:SetAnim(animName)
    if self.animatorComp == nil then
        return
    end
    self.animatorComp:CrossFade(animName, 0.02);
end

function MonsterAnimatorWarp:OnAnimationEvent(eventName)
    if self.allAnimationEvents[eventName] == nil then
        PrintWarring("[MonsterAnimatorWarp:OnAnimationEvent] eventName " .. tostring(eventName) .. "is nil !!!!")
        return
    end
    self.allAnimationEvents[eventName]:Invoke()
end

function MonsterAnimatorWarp:AddEvent(eventName, luaDelegate)
    self.allAnimationEvents[eventName] = luaDelegate
end

return MonsterAnimatorWarp