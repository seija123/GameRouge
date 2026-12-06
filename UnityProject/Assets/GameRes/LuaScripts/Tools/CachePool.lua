
local ctor = function (self, maxCount)
    self.maxCount = maxCount
    self.currentCount = 0
    self.poolDict = {}  -- {assetPath1 = {obj, obj, }, assetPath2 = {obj, obj, }}
end

local UnityGameObjCachePool = Class(ctor)

--obj class:BindUnityGameObjectLuaClass
function UnityGameObjCachePool:RecycleObj(assetPath, obj)
    if obj == nil then
        error("UnityGameObjCachePool:RecycleObj obj is nil !!!!!!!!")
    end

    if self.currentCount >= self.maxCount and not CS.LuaUtils.IsNull(obj) then
        CS.UnityEngine.GameObject.Destroy(obj)
        return
    end
    if self.poolDict[assetPath] == nil then
        self.poolDict[assetPath] = {}
    end

    --if obj.OnChached == nil then
    --    PrintWarring(obj.bind.name .. " function OnRecycled is nil !!!")
    --else
    --    obj:OnRecycled()
    --end

    table.insert(self.poolDict[assetPath], obj)
    self.currentCount = self.currentCount + 1
end

function UnityGameObjCachePool:GetObj(assetPath)
    local assetPool = self.poolDict[assetPath]
    if assetPool == nil or #assetPool <= 0 then
        return nil
    end
    local obj = table.remove(assetPool, #assetPool)

    if CS.LuaUtils.IsNull(obj) then
        return nil
    end

    --if obj.OnReused == nil then
    --    PrintWarring(obj.bind.name .. " function OnReused is nil !!!")
    --else
    --    obj:OnReused()
    --end

    self.currentCount = self.currentCount - 1
    return obj
end

function UnityGameObjCachePool:ClearAll()
    print("UnityGameObjCachePool:ClearAll")
    for k, v in pairs(self.poolDict) do
        for index, value in pairs(v) do
            --print(value.name)
            CS.UnityEngine.GameObject.Destroy(value)
        end
    end
    self.poolDict = {}
    self.currentCount = 0
end

return UnityGameObjCachePool