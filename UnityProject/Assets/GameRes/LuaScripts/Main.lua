require("Tools.EasyDebug")
require("Tools.Utils")
require("class")
require("Tools.StringUtils")
local LuaEvent = require("Tools.LuaEvent")
local Test = require("Test")
local TimerManager = require("Tools.TimerManager")
local UI_Setting   = require("UI.Setting.UI_Setting")

local TableUtil = require("Tools.TableUtility")
local GameSound = require("Tools.GameSound")
local GameAchievement = require("Character.PlayerAchievement.PlayerAchievement")
local LocalizationManager = require("Localization.LocalizationManager")

--print = function (...)
--    
--end

Main = Main or {
    uiMgr = require("UI.UIMgr"),
    gameModeManger = nil,
    updateEvent = require("Tools.LuaEvent")(),
    timerManager = TimerManager(),
    gameEventManager = require("Tools.GameEventManager")(),
    IsGamePause = false,
    gameSound = nil,
    gameAchievement = GameAchievement(),
    ui_Setting = nil,
    localizationMgr = LocalizationManager,
    GloalGameObjectManager = require("GlobalGameObjectManager")
}

function Main:Start()
    print("Game Start!!!")
    self.gameSound = GameSound()
    self.localizationMgr:Init()
    self.GloalGameObjectManager:Init();
    self.uiMgr:Init()
    self.gameModeManger = require("GameMode.GameModeManager")()
    self.gameModeManger:ChangeGameMode("GameStart")

    self.ui_Setting = self.uiMgr:OpenUI("UI/Setting/UI_Setting")
    self.ui_Setting:ShowUI(false)

    self.gameSound:PlayBGM("Assets/GameRes/Character/Sound/Cute Jump.wav")

    --local d = require("Tools.LuaDelegate")(self, function(self)
    --    error("Test!!!!!!!")
    --end)
    --d:Invoke()

    --CS.UnityEngine.Screen.SetResolution(1920, 1080, false);
end

local function UpdateErrorFunction(err)
    CS.UnityEngine.Debug.LogError(err)
    CS.UnityEngine.Debug.LogError(debug.traceback())
end 

function Main:Update()
    xpcall(self.RealUpdate, UpdateErrorFunction, self)
    --self:RealUpdate()
end

function Main:RealUpdate()
    if CS.UnityEngine.Input.GetKeyDown(CS.UnityEngine.KeyCode.Space) then
        --self.characterAnimationController:PlayAttack()
        --self.characterAnimationController:ChangeAnimatorController("Assets/GameRes/Character/Weapon/BaGuaLu/animation/bagualu.overrideController")
        --TestSpawnMonster()
        --Main.IsGamePause = not Main.IsGamePause
        --TestShowTips()
    end

    --error("!!!!!!!!!")
    --有好多表现的都用了这个。。。
    CS.UnityEngine.Profiling.Profiler.BeginSample("self.updateEvent:Invoke()");
    self.updateEvent:Invoke()
    CS.UnityEngine.Profiling.Profiler.EndSample();
    
    CS.UnityEngine.Profiling.Profiler.BeginSample("self.timerManager:Update()");
    self.timerManager:Update()
    CS.UnityEngine.Profiling.Profiler.EndSample();
    if self.IsGamePause then
        return
    end
    CS.UnityEngine.Profiling.Profiler.BeginSample("self.gameModeManger:Update()");
    self.gameModeManger:Update()
    CS.UnityEngine.Profiling.Profiler.EndSample();
end

function Main:LateUpdate()
    if self.IsGamePause then
        return
    end
end

function Main:FixedUpdate()
    if self.IsGamePause then
        return
    end
end

function Main:OnApplicationQuit()
    print("Game End!!!")
end

return Main