local ctor = function(self, gameManager)
    print("GameModeBase ctor")
    self.gameManager = gameManager
end

local GameModeBase = Class(ctor)

function GameModeBase:OnEnter(...)
    
end

function GameModeBase:Update()
    
end

function GameModeBase:OnExit()
    
end

return GameModeBase