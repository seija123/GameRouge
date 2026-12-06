local function ctor(self, buff)
    self.buff = buff
end

local PlayerBuffActionBase = Class(ctor)

--virtual
function PlayerBuffActionBase:OnInitData(data)
    
end

--virtual  是否可以将这个buff加上去
function PlayerBuffActionBase:IsCanAdd(player)
    return true
end


--virtual
function PlayerBuffActionBase:OnAdd(player)
    
end

--virtual
function PlayerBuffActionBase:OnExcute(player)
    
end

--virtual
function PlayerBuffActionBase:OnExtend(player)
    
end

--virtual
function PlayerBuffActionBase:OnRemove(player)
    
end

return PlayerBuffActionBase