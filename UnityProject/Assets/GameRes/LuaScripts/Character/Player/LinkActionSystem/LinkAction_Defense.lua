local LinkActionBase = require("Character.Player.LinkActionSystem.LinkActionBase")
local AttrModifier = require("Character.Player.PlayerBuffSystem.PlayerAttributeModifier")

local ctor = function(self, linkActionIndex, data)
    self._base._ctor(self, linkActionIndex, data)
    self.allModifiers = {}
    self.maxCount = 20
    self.shieldEffect = nil
    self.timerId = nil
end

local LinkAction_Defense = Class(LinkActionBase, ctor)

function LinkAction_Defense:OnInitData(data)
    self._base.OnInitData(self, data)
    self.defense = data["params"]["defense"]

    self.onLevelEndListenerId = Main.gameEventManager:AddListener("OnLevelEnd", self, self.OnLevelEnd)
end

--override
function LinkAction_Defense:CanTrigger(caster, target, damageData)
    if #self.allModifiers >= self.maxCount then
        return false
    end
    return self._base.CanTrigger(self, caster, target, damageData)
end

--override
function LinkAction_Defense:Cast(caster, target, damageData)
    if #self.allModifiers >= self.maxCount then
        return
    end

    local attrModifier = AttrModifier("defense", "add", self.defense)
    GetPlayer().attribute.modifierManager:AddModifier("defense", attrModifier)
    table.insert(self.allModifiers, attrModifier)
    local shieldEffect = self:GetShiledEffect()
    shieldEffect:SetActive(false)
    shieldEffect:SetActive(true)
    if self.timerId ~= nil then
        Main.timerManager:CancelTimer(self.timerId)
    end
    self.timerId = Main.timerManager:AddTimer(self, function(self)
        if CS.LuaUtils.IsNull(shieldEffect) or GetPlayer():IsDied() then
            return
        end
        shieldEffect:SetActive(false)
        self.timerId = nil
    end, 0.6)
end

function LinkAction_Defense:OnLevelEnd()
    print("LinkAction_Defense:OnLevelEndLinkAction_Defense:OnLevelEndLinkAction_Defense:OnLevelEnd!!!!")
    for index, value in ipairs(self.allModifiers) do
        GetPlayer().attribute.modifierManager:RemoveModifier("defense", value)
    end
    self.allModifiers = {}
end

function LinkAction_Defense:GetShiledEffect()
    if self.shieldEffect ~= nil then
        return self.shieldEffect
    end
    self.shieldEffectLoader = CS.ResManager.Instance:LoadAsset("Assets/GameRes/Character/Effect/shield/shield 1.prefab")
    self.shieldEffect = CS.UnityEngine.GameObject.Instantiate(self.shieldEffectLoader.Asset)
    self.shieldEffect.transform:SetParent(GetPlayer().bind.transform)
    self.shieldEffect.transform.localPosition = CS.UnityEngine.Vector3(0, 1, 0)
    self.shieldEffect:SetActive(false)
    return self.shieldEffect
end

function LinkAction_Defense:Dispose()
    self._base.Dispose(self)
    Main.gameEventManager:RemoveListener("OnLevelEnd", self.onLevelEndListenerId)
    if self.shieldEffect and not CS.LuaUtils.IsNull(self.shieldEffect) then
        CS.UnityEngine.GameObject.Destroy(self.shieldEffect)
    end
    if self.shieldEffectLoader ~= nil then
        self.shieldEffectLoader:Release()
        self.shieldEffectLoader = nil
    end
    
end

return LinkAction_Defense