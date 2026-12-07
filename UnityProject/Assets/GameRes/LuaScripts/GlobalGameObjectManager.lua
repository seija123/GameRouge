local GloalGameObjectManager = {
    MainCamera = nil,
    UICamera = nil,
}

function GloalGameObjectManager:Init()
    self.MainCamera = CS.UnityEngine.GameObject.Find("Main Camera");
    self.UICamera = CS.UnityEngine.GameObject.Find("UICamera");
end

return GloalGameObjectManager;