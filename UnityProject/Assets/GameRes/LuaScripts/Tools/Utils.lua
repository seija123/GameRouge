function GetPlayer()
    return Main.gameModeManger.allGameMode["Gameing"].player or G_Player or nil
end

function GetMonsterSpawner()
    return Main.gameModeManger.allGameMode["Gameing"].monsterSpawner
end

function GetGamingMode()
    return Main.gameModeManger.allGameMode["Gameing"]
end

function GetCoinAndTreasureBoxManager()
    return GetGamingMode().coinAndTreasureBoxManager
end

--调试用的。。。
function IsTesting()
    return true
end

--正在无尽模式的时候不能生成金币，宝箱，经验，升级也不行。
function IsEndlessing()
    return GetGamingMode():IsEndlessing()
end

function PrintTable(tab)
    local TabUtility = require("Tools.TableUtility")
    local tabStr = TabUtility:ToString(tab)
    print(tabStr)
    return tabStr
end

function PrintCurrentWeapon()
    PrintTable(GetPlayer().weapon.configData)
end

--深拷贝
function clone(object)
    local lookup_table = {}
    local function _copy(object)
        if type(object) ~= "table" then 
            return object 
        elseif lookup_table[object] then
            return lookup_table[object]
        end
        local new_table = {}
        lookup_table[object] = new_table
        for key, value in pairs(object) do
            new_table[_copy(key)] = _copy(value)
        end
        return setmetatable(new_table, getmetatable(object))
    end
    return _copy(object)
end

function GetConfigDataIdAndTier(configData)
    local id, tier = table.unpack(Split(tostring(configData.id), "."))
    id = tonumber(id)
    tier = tonumber(tier)
    return id, tier
end

function GetAttributeLocalizationName(attrName)
    return GetPlayer().attribute:GetAttrLocalizationName(attrName)
end

local size = {x = 30, z = 24}
function GetMapSize()
    return size
end

function SetPositionInSceneRange(pos)
    local x = pos.x
    if x > GetMapSize().x / 2 then
        x = GetMapSize().x / 2 - 0.5
    elseif x < -GetMapSize().x / 2 then
        x = -GetMapSize().x / 2 + 0.5
    end
    local z = pos.z
    if z > GetMapSize().z / 2 then
        z = GetMapSize().z / 2 - 0.5
    elseif z < -GetMapSize().z / 2  then
        z = -GetMapSize().z / 2 + 0.5
    end 
    return CS.UnityEngine.Vector3(x, pos.y, z)
end

function GetWorldYawFromWordVector3(vec)
    return math.deg(math.atan(vec.x, vec.z))
end

function ShowTips(content)
    Main.uiMgr:OpenUI("UI.UI_QuickTips.UI_QuickTips"):ShowTips(content)
end

AllAtlasPath = {
    LinkNode = "Assets/GameRes/UI/Common/Atlas/SkillAtlas.spriteatlas"
}

UnityUtils = require("Tools.UnityUtils");