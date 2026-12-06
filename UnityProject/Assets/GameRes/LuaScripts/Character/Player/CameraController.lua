
local ctor = function(self, player)
    self.mainCamera = CS.UnityEngine.Camera.main
    self.updateEventId = Main.updateEvent:Add(self, self.Update)

    self.player = player
    self.distanceToPlayer = 9
    self.yaw = 0
    self.pitch = 65

    self.mainCamera.transform.position = self:CalculateCameraPositionToPlayer()
    self:LookAtToPlayer()
end

local CameraController = Class(ctor)

function CameraController:Update()
    if self.player == nil then
        return
    end
    local targetPos = self:CalculateCameraPositionToPlayer()
    self.mainCamera.transform.position = CS.UnityEngine.Vector3.Lerp(self.mainCamera.transform.position, targetPos, CS.UnityEngine.Time.deltaTime * 10);
    
end

function CameraController:CalculateCameraPositionToPlayer()
    if self.player == nil then
        return self.mainCamera.transform.position
    end

    local playerPos = self.player.bind.transform.position
    local quaternion1 = CS.UnityEngine.Quaternion.AngleAxis(self.yaw, CS.UnityEngine.Vector3.up) * 
                            CS.UnityEngine.Quaternion.AngleAxis(self.pitch, CS.UnityEngine.Vector3.right)

    local dir = quaternion1 * CS.UnityEngine.Vector3(0, 0, -self.distanceToPlayer)

    local pos = playerPos + dir ;

    return pos;
end

function CameraController:LookAtToPlayer()
    local pos = self.player.bind.transform.position
    self.mainCamera.transform:LookAt(pos)
end

function CameraController:SetPlayer(player)
    self.player = player
end

function CameraController:Dispose()
    Main.updateEvent:Remove(self.updateEventId)
end

return CameraController