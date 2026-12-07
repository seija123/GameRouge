
--GameObject 对象池。每个对象带着它的 AssetLoader 一起进出池子：
--对象在池子里时 loader 继续持有 bundle 引用，保证复用时 mesh / material 还在；
--对象被真正销毁（池满 / ClearAll）时 loader 一起释放。
local ctor = function (self, maxCount)
    self.maxCount = maxCount
    self.currentCount = 0
    self.poolDict = {}  -- {assetPath1 = {{obj = obj, loader = loader}, ...}, assetPath2 = {...}}
end

local UnityGameObjCachePool = Class(ctor)

local function ReleaseLoader(loader)
    if loader ~= nil then
        loader:Release()
    end
end

--obj: UnityEngine.GameObject, loader: 加载这个对象所用 prefab 的 AssetLoader（可以为 nil）
function UnityGameObjCachePool:RecycleObj(assetPath, obj, loader)
    if obj == nil then
        ReleaseLoader(loader)
        error("UnityGameObjCachePool:RecycleObj obj is nil !!!!!!!!")
    end

    if CS.LuaUtils.IsNull(obj) then
        ReleaseLoader(loader)
        return
    end

    if self.currentCount >= self.maxCount then
        CS.UnityEngine.GameObject.Destroy(obj)
        ReleaseLoader(loader)
        return
    end
    if self.poolDict[assetPath] == nil then
        self.poolDict[assetPath] = {}
    end

    table.insert(self.poolDict[assetPath], {obj = obj, loader = loader})
    self.currentCount = self.currentCount + 1
end

--返回 obj, loader；池子里没有时返回 nil
function UnityGameObjCachePool:GetObj(assetPath)
    local assetPool = self.poolDict[assetPath]
    if assetPool == nil or #assetPool <= 0 then
        return nil
    end
    local entry = table.remove(assetPool, #assetPool)
    self.currentCount = self.currentCount - 1

    if CS.LuaUtils.IsNull(entry.obj) then
        --对象已经被别处销毁了，引用也不用留着
        ReleaseLoader(entry.loader)
        return nil
    end

    return entry.obj, entry.loader
end

function UnityGameObjCachePool:ClearAll()
    print("UnityGameObjCachePool:ClearAll")
    for k, v in pairs(self.poolDict) do
        for index, entry in pairs(v) do
            if not CS.LuaUtils.IsNull(entry.obj) then
                CS.UnityEngine.GameObject.Destroy(entry.obj)
            end
            ReleaseLoader(entry.loader)
        end
    end
    self.poolDict = {}
    self.currentCount = 0
end

return UnityGameObjCachePool
