local GameModeBaseClass = require("GameMode.GameModeBase")
local LuaDelegate = require("Tools.LuaDelegate")

local ctor = function(self, gameModeManager)
    self._base._ctor(self, gameModeManager)

    self.uiMain = nil
end

local GameStart = Class(GameModeBaseClass, ctor)

function GameStart:OnEnter()
    print("GameStart:OnEnter")
    self.uiMain = Main.uiMgr:OpenUI("UI.UI_Main")
    self.uiMain.onClickEnterSelectHero = LuaDelegate(self, self.OnClickEnterSelectHero) 
end

function GameStart:OnClickEnterSelectHero()
    print("GameStart:OnClickEnterSelectHero !!!")
    self.gameManager:ChangeGameMode("GameSelectHero")
end

function GameStart:OnExit()
    Main.uiMgr:CloseUI("UI.UI_Main")
end

return GameStart
