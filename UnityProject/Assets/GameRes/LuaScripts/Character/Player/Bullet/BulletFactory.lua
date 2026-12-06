local BulletConfig = require("LuaGameConfig.bullet_data")
local UnityGameObjectLoader = require("Tools.UnityGameObjectLoader")

local function ctor(self)
    
end

local BulletFactory = Class(ctor)

function BulletFactory:SpawnBulletByConfigId(configId, position, yaw, weapon)
    local bulletData = BulletConfig[configId]
    return self:SpawnBullet(bulletData, position, yaw, weapon)
end

function BulletFactory:SpawnBullet(bulletData, position, yaw, weapon)
    local bulletClassPath = bulletData['luaClassPath']  -- 继承于Bullet类的类路径。
    local bulletClass = require(bulletClassPath)

    local assetPath = bulletData['prefabPath']

    local initData = {
        position = position,
        yaw = yaw,
        bulletConfig = bulletData,
        weapon = weapon,
    }

    return UnityGameObjectLoader:LoadGameObjectAndBindLuaObj(assetPath, bulletClass, initData)
end

return BulletFactory