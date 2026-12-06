local GameModeBase = require("GameMode.GameModeBase")

local ctor = function(self, gameManager)
    print("GameEnd ctor")
    self.gameManager = gameManager

    self.UI_GameEnd = nil

    self.player = nil --游戏结束的时候暂时存储player对象

    self.isWin = true

    self.lastLevelConfig = nil
end

local GameEnd = Class(GameModeBase, ctor)

--override
function GameEnd:OnEnter(player, isWin, isEndless)
    self.player = player
    self.isWin = isWin
    self.UI_GameEnd = Main.uiMgr:OpenUI("UI/GameEnd/UI_GameEnd")

    --if self.player == nil then
    --    print("GameEnd:OnEnter self.player == nil!!!!!!!!!!")
    --    return
    --end
    self.UI_GameEnd:SetPlayerWeapon(self.player.weapon, self.player.linkActionNodeManager)
    self.UI_GameEnd:SetWin(self.isWin, isEndless)
end

--override
function GameEnd:Update()
    
end

--override
function GameEnd:OnExit()
    self.UI_GameEnd:Dispose()
    self.UI_GameEnd:ShowUI(false)
end

return GameEnd