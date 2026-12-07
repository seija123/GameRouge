local UntiyGameObjectCachePool = require("Tools.CachePool")
local cachePool = UntiyGameObjectCachePool(500)
local UntiyGameObjectLoader = {}

--加载 prefab 并实例化，把 lua 对象绑到实例上。
--每个实例自己持有一个 prefab 的 AssetLoader（luaObj.resLoader），销毁时随对象进池 / 释放。
function UntiyGameObjectLoader:LoadGameObjectAndBindLuaObj(assetPath, class, initData)
    local luaObj = class()
    luaObj.assetPath = assetPath
    if luaObj.OnInitData then
        luaObj:OnInitData(initData)
    end

    local OnUIResLoaded = function(gameObject)
        local bindLuaObjComp = gameObject:GetComponent(typeof(CS.BindLuaObj))
        if bindLuaObjComp == nil then
            bindLuaObjComp = gameObject:AddComponent(typeof(CS.BindLuaObj))
        end
        bindLuaObjComp:SetBindLuaObj(luaObj)

        if luaObj.AfterGameObjectInstantiated ~= nil then
            luaObj:AfterGameObjectInstantiated(gameObject)
        end
    end

    local uObj, loader = cachePool:GetObj(assetPath)
    if uObj == nil then
        loader = CS.ResManager.Instance:LoadAsset(assetPath)
        if CS.LuaUtils.IsNull(loader.Asset) then
            loader:Release()
            error("[UntiyGameObjectLoader] load prefab failed: " .. tostring(assetPath))
            return luaObj
        end
        uObj = CS.UnityEngine.GameObject.Instantiate(loader.Asset)
    else
        uObj:SetActive(true)
    end
    luaObj.resLoader = loader
    OnUIResLoaded(uObj)

    return luaObj
end

function UntiyGameObjectLoader:Destroy_BindingLuaGameObject(luaGameObject)

    if luaGameObject.isDestroyed or luaGameObject.bind == nil then
        print("luaGameObject.isDestroyed !!!")
        return
    end

    luaGameObject.bind:SetActive(false)
    --luaGameObject.bind.transform.position = CS.UnityEngine.Vector3(0, 10, 0)
    luaGameObject.bind:GetComponent(typeof(CS.BindLuaObj)):SetBindLuaObj(nil)
    luaGameObject.isDestroyed = true

    local function DelayDestroy()
        if luaGameObject.OnDestroyed ~= nil then
            luaGameObject:OnDestroyed()
        end
        --print("UntiyGameObjectLoader:Destroy_BindingLuaGameObject: " .. luaGameObject.bind.name)
        --loader 跟着对象一起进池，池满 / 清池时由池子释放
        cachePool:RecycleObj(luaGameObject.assetPath, luaGameObject.bind, luaGameObject.resLoader)
        luaGameObject.resLoader = nil
        --CS.UnityEngine.GameObject.Destroy(luaGameObject.bind)
    end

    --晚一帧销毁。
    Main.timerManager:AddTimer(self, DelayDestroy, 0.01)
end

function UntiyGameObjectLoader:ClearPool()
    cachePool:ClearAll()
end

function UntiyGameObjectLoader:PrintPool()
    PrintTable(cachePool.poolDict)
end

return UntiyGameObjectLoader
