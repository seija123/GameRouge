--资源持有者：把一组资源的 loader 收集到一起，统一释放。
--
--用法：
--  self.res = ResHolder()
--  local sprite = self.res:LoadSprite(path)          -- 同一个 key 只会加载一次，重复调用直接复用
--  local prefab = self.res:LoadAsset(path)
--  ...
--  self.res:ReleaseAll()                              -- UI 关闭 / 对象销毁时释放，bundle 引用 -1
--
--UIBase 自带一个 self.res，UI 关闭时由 UIMgr 释放；UI 里的子 widget 把 UI 的 res 传进去即可。
local ctor = function(self)
    self.loaders = {}  -- key -> AssetLoader
end

local ResHolder = Class(ctor)

local function CheckLoaded(loader, path)
    if loader.IsFailed then
        PrintWarring("[ResHolder] load failed: " .. tostring(path) .. " " .. tostring(loader.Error))
    end
end

--返回 UnityEngine.Object（prefab -> GameObject，png -> Texture2D，wav -> AudioClip）
function ResHolder:LoadAsset(path)
    local loader = self.loaders[path]
    if loader == nil then
        loader = CS.ResManager.Instance:LoadAsset(path)
        CheckLoaded(loader, path)
        self.loaders[path] = loader
    end
    return loader.Asset
end

--返回 Sprite
function ResHolder:LoadSprite(path)
    local key = "sprite:" .. path
    local loader = self.loaders[key]
    if loader == nil then
        loader = CS.ResManager.Instance:LoadSprite(path)
        CheckLoaded(loader, path)
        self.loaders[key] = loader
    end
    return loader.Asset
end

--从图集里取 Sprite
function ResHolder:LoadSpriteFromAtlas(atlasPath, spriteName)
    local key = "atlas:" .. atlasPath
    local loader = self.loaders[key]
    if loader == nil then
        loader = CS.ResManager.Instance:LoadSpriteAtlas(atlasPath)
        CheckLoaded(loader, atlasPath)
        self.loaders[key] = loader
    end
    if CS.LuaUtils.IsNull(loader.Asset) then
        return nil
    end
    return loader.Asset:GetSprite(spriteName)
end

--直接拿 loader（需要异步或者自己管理时用）
function ResHolder:GetLoader(key)
    return self.loaders[key]
end

--把外部创建的 loader 交给 holder 托管
function ResHolder:Add(key, loader)
    local old = self.loaders[key]
    if old ~= nil and old ~= loader then
        old:Release()
    end
    self.loaders[key] = loader
end

function ResHolder:Release(key)
    local loader = self.loaders[key]
    if loader == nil then
        return
    end
    loader:Release()
    self.loaders[key] = nil
end

function ResHolder:ReleaseAll()
    for _, loader in pairs(self.loaders) do
        loader:Release()
    end
    self.loaders = {}
end

return ResHolder
