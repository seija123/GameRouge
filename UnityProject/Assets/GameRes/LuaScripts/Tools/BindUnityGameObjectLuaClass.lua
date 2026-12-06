--用UnityGameObjectLoader加载的对象的接口吧，怕以后忘记了，其实根据lua的特性完全不用继承这个东西的。
local ctor = function(self)
    self.bind = nil
    self.assetPath = nil  --对象池用的
    self.isDestroyed = false
end

local BindUnityGameObjectLuaClass = Class(ctor)

--在创建时会先调用这个传一些初始化数据进来。在Unity对象创建完成之前执行的。
function BindUnityGameObjectLuaClass:OnInitData(initData)
    
end

--在Unity对象创建完成之后执行的。
function BindUnityGameObjectLuaClass:AfterGameObjectInstantiated(gameObject)
    self.bind = gameObject
end

function BindUnityGameObjectLuaClass:GetCollisionBindLuaObj(collision)
    local bindLuaObjComp = collision.gameObject:GetComponent(typeof(CS.BindLuaObj))
    if bindLuaObjComp == nil then
        return nil
    end

    return bindLuaObjComp:GetBindLuaObj()
end

function BindUnityGameObjectLuaClass:OnDestroyed()
    
end

return BindUnityGameObjectLuaClass