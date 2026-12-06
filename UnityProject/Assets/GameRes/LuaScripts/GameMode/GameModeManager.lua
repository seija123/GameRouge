local ctor = function(self)
    self.allGameMode = {
        ["GameNone"] = require("GameMode.GameModeBase")(self),
        ["GameStart"] = require("GameMode.GameStart")(self),
        ["GameSelectHero"] = require("GameMode.GameSelectHero")(self),
        ["Gameing"] = require("GameMode.Gameing")(self),
        ["GameEnd"] = require("GameMode.GameEnd")(self),
    }

    self.currentGameMode = nil

    self.selectedHeroID = 1
end

local GameModeManager = Class(ctor)

function GameModeManager:ChangeGameMode(gameModeType, ...)
    local gameMode = self.allGameMode[gameModeType]
    if gameMode == nil then
        print("Game Mode "..gameModeType.." is not exited!!!")
        return
    end

    if self.currentGameMode then
        self.currentGameMode:OnExit()
    end
    self.currentGameMode = gameMode
    self.currentGameMode:OnEnter(...)

end

function GameModeManager:Update()
    if self.currentGameMode == nil then
        return
    end
    self.currentGameMode:Update()
end

return GameModeManager