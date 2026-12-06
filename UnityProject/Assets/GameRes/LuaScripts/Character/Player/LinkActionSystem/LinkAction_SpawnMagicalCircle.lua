local LinkActionBase = require("Character.Player.LinkActionSystem.LinkActionBase")
local UnityGameObjectLoader = require("Tools.UnityGameObjectLoader")
local MagicalCircle_Healing = require("Character.Player.MagicalCircle.MagicalCircle_Healing")

local ctor = function(self, linkActionIndex, data)
    self._base._ctor(self, linkActionIndex, data)
end

local LinkAction_SpawnMagicalCircle = Class(LinkActionBase, ctor)

--virtual
function LinkAction_SpawnMagicalCircle:Cast(caster, target, damageData)
    local initData = {
        position = target.bind.transform.position,
        radius = self.configData.params["radius"],
        healingRatio = self.configData.params["healingRatio"],
    }
    UnityGameObjectLoader:LoadGameObjectAndBindLuaObj("Assets/GameRes/Character/Effect/Healing/Healing.prefab", MagicalCircle_Healing, initData)
end

return LinkAction_SpawnMagicalCircle