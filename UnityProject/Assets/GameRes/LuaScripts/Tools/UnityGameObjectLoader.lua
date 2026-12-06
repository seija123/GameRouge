local UntiyGameObjectCachePool = require("Tools.CachePool")
local cachePool = UntiyGameObjectCachePool(500)
local UntiyGameObjectLoader = {}

function UntiyGameObjectLoader:LoadGameObjectAndBindLuaObj(assetPath, class, initData)
    local luaObj = class()
    luaObj.assetPath = assetPath
    if luaObj.OnInitData then
        luaObj:OnInitData(initData)
    end
    
    local OnUIResLoaded = function(gameObject)
        --gameObject = CS.UnityEngine.GameObject.Instantiate(gameObject)

        local bindLuaObjComp = gameObject:GetComponent(typeof(CS.BindLuaObj))
        if bindLuaObjComp == nil then
            bindLuaObjComp = gameObject:AddComponent(typeof(CS.BindLuaObj))
        end
        bindLuaObjComp:SetBindLuaObj(luaObj)

        if luaObj.AfterGameObjectInstantiated ~= nil then
            luaObj:AfterGameObjectInstantiated(gameObject)
        end
    end

    local uObj = cachePool:GetObj(assetPath)
    if uObj == nil then
        uObj = CS.ResManager.Instance:LoadAssetForXLua(assetPath, OnUIResLoaded)
    else
        uObj:SetActive(true)
        OnUIResLoaded(uObj)
    end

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
        cachePool:RecycleObj(luaGameObject.assetPath, luaGameObject.bind)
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