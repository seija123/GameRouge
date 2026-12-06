local PlayerBuffActionBase = require("Character.Player.PlayerBuffSystem.PlayerBuffAction.PlayerBuffActionBase")

local function ctor(self, buff)
    self.tagId = nil
    self.tag = nil
end

local PlayerBuffAction_AddBuffTag = Class(PlayerBuffActionBase, ctor)

--override
function PlayerBuffAction_AddBuffTag:OnInitData(data)
    self.tag = data.tag 
end

--override
function PlayerBuffAction_AddBuffTag:OnAdd(player)
    self.tagId = player.buffManager:AddTag(self.tag) --"Vulnerable"
end

--override
function PlayerBuffAction_AddBuffTag:OnExcute(player)

end

--override
function PlayerBuffAction_AddBuffTag:OnRemove(player)
    player.buffManager:RemoveTag(self.tagId)
end

return PlayerBuffAction_AddBuffTag