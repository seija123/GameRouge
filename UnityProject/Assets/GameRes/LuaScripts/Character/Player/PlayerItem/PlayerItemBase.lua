local AttributeModifier = require("Character.Player.PlayerBuffSystem.PlayerAttributeModifier")
local itemAttrModifierConfig = require("LuaGameConfig.itemAttributes_data")

local function ctor(self, player, configData)
    self.player = player
    self.configData = configData
    self:OnInitData()

    self.extendCount = 0

    self.allModifier = {}
end

local PlayerItemBase = Class(ctor)

--virtual
function PlayerItemBase:OnInitData()
    
end

function PlayerItemBase:OnAdd()
    self:AddAttrModifierToPlayer()
end

function PlayerItemBase:AddAttrModifierToPlayer()
    local itemAttrModifierId = self.configData["attributeId"]
    if itemAttrModifierId == nil then
        return
    end

    local modifierConfigs = itemAttrModifierConfig[itemAttrModifierId]
    for i, v in ipairs(modifierConfigs) do
        local m = AttributeModifier(v.attrName, v.operator, v.val)
        self.player.attribute.modifierManager:AddModifier(v.attrName, m)
        table.insert(self.allModifier, #self.allModifier + 1)
    end
end

function PlayerItemBase:OnExtend()
    self.extendCount = self.extendCount + 1
    self:AddAttrModifierToPlayer()
end


function PlayerItemBase:OnRemove()
    for i, v in ipairs(self.allModifier) do
        self.player.attribute.modifierManager:RemoveModifier(v.attributeName ,v)
    end
end

function PlayerItemBase:GetDesc()
    return nil
end

function PlayerItemBase.GetDesc_Static()
    return nil
end

return PlayerItemBase