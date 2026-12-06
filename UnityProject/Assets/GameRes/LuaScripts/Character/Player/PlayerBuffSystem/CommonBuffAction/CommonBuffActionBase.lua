local function ctor(self, buff)

end

local CommonBuffActionBase = Class(ctor)

--virtual
function CommonBuffActionBase:OnInitData(data)
    
end

--virtual  是否可以将这个buff加上去
function CommonBuffActionBase:IsCanAdd(character)
    return true
end

--virtual
function CommonBuffActionBase:OnAdd(character)
    
end

--virtual
function CommonBuffActionBase:OnExcute(character)
    
end

--virtual
function CommonBuffActionBase:OnExtend(character)
    
end

--virtual
function CommonBuffActionBase:OnRemove(character)
    
end

return CommonBuffActionBase