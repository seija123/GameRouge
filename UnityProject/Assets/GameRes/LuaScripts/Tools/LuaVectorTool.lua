--一百个怪物测试移动，还挺慢的，这里用纯lua算向量试试性能了。
--用了这些好像反而变慢了。。。
local VectorTool = {}

function VectorTool.Add3D(vec1, vec2)
    local vec3 = { x = vec1.x + vec2.x, y = vec1.y + vec2.y, z = vec1.z + vec2.z}
    return vec3
end

function VectorTool.Subtract3D(vec1, vec2)
    local vec3 = {x = vec1.x - vec2.x, y = vec1.y - vec2.y, z = vec1.z - vec2.z}
    return vec3
end

function VectorTool.ToUnityVector3(luaVec)
    return CS.UnityEngine.Vector3(luaVec.x, luaVec.y, luaVec.z)
end

function VectorTool.ToLuaVector(vector3)
    return {x = vector3.x, y = vector3.y, z = vector3.z}
end

function VectorTool.MulNumber(luaVec, num)
    luaVec.x = luaVec.x * num
    luaVec.y = luaVec.y * num
    luaVec.z = luaVec.z * num
    return luaVec
end

return VectorTool