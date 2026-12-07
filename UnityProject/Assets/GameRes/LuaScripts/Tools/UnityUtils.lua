local UnityUtils = {}

function UnityUtils.CreateOrGetComponent(gameObject, compType)
    local comp = gameObject:GetComponent(compType)
    if comp ~= nil then
        return comp
    end
    return gameObject:AddComponent(compType);
end

return UnityUtils