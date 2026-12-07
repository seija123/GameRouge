--[[
    AnimState 
    "Idel"
    "Run"

    IsAttack
--]]
local LuaEvent = require("Tools.LuaEvent")


local ctor = function(self, unityCharacter)
    self.animator = unityCharacter:GetComponent(typeof(CS.UnityEngine.Animator));

    if self.animator == nil then
        error("[CharacterAnimationController] [ctor] unityCharacter need Unity Animator Component")
    end

    self.animationEventListener = unityCharacter:GetComponent("AnimationEventListener");
    if self.animationEventListener == nil then
        error("[CharacterAnimationController] [ctor] unityCharacter need Unity AnimationEventListener Component")
    end

    self.animationEventListener:SetAnimationEventCallBack(self, self.OnAnimationEvent);

    self.currentState = nil --"Idel", "Run"

    self.onInvokeAnimationEvent = LuaEvent() --LuaDelegate
    
end

local CharacterAnimationController = Class(ctor)

function CharacterAnimationController:ChangeState(animState)
    if self.currentState == animState then
        return
    end

    self.currentState = animState
    self.animator:CrossFade(animState, 0.2);
    --self.animator:SetInteger("AnimState", 1)
end

function CharacterAnimationController:OnAnimationEvent(eventName)
    --print(eventName)    
    self.onInvokeAnimationEvent:Invoke(eventName)
end

function CharacterAnimationController:PlayAttack()
    --self.animator:SetBool("IsAttack", true);
    self.animator:CrossFade("Attack", 0.02, 1);
    --self.animator:Play("Attack", 1);
end

function CharacterAnimationController:EndAttack()
    --self.animator:SetBool("IsAttack", false);
    --渐变时间设置的太多可能导致动画事件不触发。。。无敌了，。。
    self.animator:CrossFade("DoNothing", 0.02, 1);
    --攻击过后的保底机制。。。
    self.onInvokeAnimationEvent:Invoke("DoNothing");
    --self.animator:Play("DoNothing", 1);
end

function CharacterAnimationController:ChangeAnimatorController(path)
    local loader = CS.ResManager.Instance:LoadAsset(path)
    self.animator.runtimeAnimatorController = loader.Asset
    --旧的 controller 不再使用了，释放掉
    if self.animatorControllerLoader ~= nil then
        self.animatorControllerLoader:Release()
    end
    self.animatorControllerLoader = loader
end

function CharacterAnimationController:Dispose()
    self.onInvokeAnimationEvent = nil
    if self.animatorControllerLoader ~= nil then
        self.animatorControllerLoader:Release()
        self.animatorControllerLoader = nil
    end
end

return CharacterAnimationController

