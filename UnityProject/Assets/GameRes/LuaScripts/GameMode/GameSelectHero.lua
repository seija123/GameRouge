--选英雄还有选关卡放在一块吧！不然代码太少了我看的不爽！
local LuaDelegate = require("Tools.LuaDelegate");
local GameBase = require("GameMode.GameModeBase")

local ctor = function(self, gameModeManager)
    self._base._ctor(self, gameModeManager)

    self.selectHeroUI = nil
    self.selectLevelUI = nil
end

local GameSelectHero = Class(GameBase, ctor)

function GameSelectHero:OnEnter()
    self.selectHeroUI = Main.uiMgr:OpenUI("UI.UI_SelectHero")
    self.selectHeroUI.onClickEnterGame = LuaDelegate(self, function(self, heroID)
        self.gameManager.selectedHeroID = heroID
        --self.gameManager:ChangeGameMode("Gameing");
        self:EnterSelectLevel()
    end)
    
    self.selectHeroUI.onClickBack = LuaDelegate(self, function(self)
        self.gameManager:ChangeGameMode("GameStart");
    end)

    self.selectLevelUI = Main.uiMgr:OpenUI("UI.UI_SelectLevel")
    self.selectLevelUI.onSelectedBack = LuaDelegate(self, function (self)
        self.selectLevelUI:ShowUI(false)
        self.selectHeroUI:ShowUI(true)
    end)
    self.selectLevelUI.onSelectedLevel = LuaDelegate(self, function (self, levelConfig)
        self.gameManager:ChangeGameMode("Gameing", levelConfig);
    end)
    self.selectLevelUI:ShowUI(false)
    self.selectLevelUI:InitSelectLevel(require("LuaGameConfig.LevelData"))
end

function GameSelectHero:EnterSelectLevel()
    self.selectLevelUI:ShowUI(true)
    self.selectHeroUI:ShowUI(false)
end

function GameSelectHero:OnExit()
    Main.uiMgr:CloseUI("UI.UI_SelectHero")
    if self.selectLevelUI then
        Main.uiMgr:CloseUI("UI.UI_SelectLevel")
    end
end

return GameSelectHero
