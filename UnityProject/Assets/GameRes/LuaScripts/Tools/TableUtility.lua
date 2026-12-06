local TableUtility = {}

local function GetRetraction(count)
    local r = "  "
    for i=1, count do
        r = r .. "  "
    end
    return r
end 


--循环引用会导致死循环的。。。
--所以给个默认的最大深度好了
local function ToStringRecursion(key, var, retractionCount, currentDepth, maxDepth)
    local key = tostring(key)
    if maxDepth == nil then
        maxDepth = 3
    end
    if currentDepth == nil then
        currentDepth = 1
    end
    
    if currentDepth >= maxDepth then
        return GetRetraction(retractionCount) .. key .. " : " .. tostring(var)
    end

    currentDepth = currentDepth + 1

    if type(var) ~= "table" then
        if type(var) == "string" then
            return GetRetraction(retractionCount) .. key .. " : '" .. tostring(var) .. "'"
        end

        return GetRetraction(retractionCount) .. key .. " : " .. tostring(var)
    end

    local result = GetRetraction(retractionCount) .. key .. " : {"
    retractionCount = retractionCount + 1

    for k, v in pairs(var) do
        result = result .. "\n" .. ToStringRecursion(k, v, retractionCount, currentDepth, maxDepth)
    end
    result = result .. GetRetraction(retractionCount) .. "\n}"

    return result
end


-- tabT = require("Tools.TableUtility")
-- print(tabT:ToString(Main.timerManager.allTimer))
function TableUtility:ToString(table, name)
    if name == nil then
        name = ""
    end

    if type(table) ~= "table" then
        return tostring(table)
    end
    return ToStringRecursion(name, table, 0)
end

return TableUtility