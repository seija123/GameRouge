local UnityUtils = {}

-- 注意：Editor 下 GetComponent 找不到组件时返回的是 Unity 的"假 null"对象，
-- xLua 会把它当作 userdata 推给 Lua，用 `~= nil` 判断不出来。
-- TryGetComponent 的 bool 返回值在 Editor 和 Player 下都可靠。
function UnityUtils.CreateOrGetComponent(gameObject, compType)
    local has, comp = gameObject:TryGetComponent(compType)
    if has then
        return comp
    end
    return gameObject:AddComponent(compType)
end

return UnityUtils
