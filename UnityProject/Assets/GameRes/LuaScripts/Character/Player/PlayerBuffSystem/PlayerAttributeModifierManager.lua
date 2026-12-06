local LuaEvent = require("Tools.LuaEvent")

local function ctor(self, player)
    self.player = player
    self.allModifiers = {} --[[{"attrName":{modifier1, modifier2}}--]]
    self.onModifierChanged = LuaEvent()
end

local PlayerAttributeModifierManager = Class(ctor)

function PlayerAttributeModifierManager:AddModifier(attrName, modifier)
    local attrModifiers = self.allModifiers[attrName]
    if attrModifiers == nil then
        attrModifiers = {}
        self.allModifiers[attrName] = attrModifiers
    end
    table.insert(attrModifiers, modifier)
    self.onModifierChanged:Invoke(attrName, attrModifiers)
end

function PlayerAttributeModifierManager:RemoveModifier(attrName, modifier)
    local attrModifierList = self.allModifiers[attrName]
    if attrModifierList == nil then
        print(attrName .. "modifier is not exist!!!")
        return
    end

    for i, v in ipairs(attrModifierList) do
        if v == modifier then
            table.remove(attrModifierList, i)
            break
        end
    end
    self.onModifierChanged:Invoke(attrName, attrModifierList)
end

function PlayerAttributeModifierManager:RemoveAllModifier()
    for k,v in pairs(self.allModifiers) do
        self.allModifiers[k] = {}
        self.onModifierChanged:Invoke(k, self.allModifiers[k])
    end
end

return PlayerAttributeModifierManager