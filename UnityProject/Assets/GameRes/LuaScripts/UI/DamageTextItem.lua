local function ctor(self, textWidget, camera)
    self.textWidget = textWidget
    self.camera = camera

    self.worldPosition = CS.UnityEngine.Vector3.zero

    --self.updateEventId = Main.updateEvent:Add(self, self.Update)
end

local DamageTextItem = Class(ctor)

function DamageTextItem:Update()
    CS.UnityEngine.Profiling.Profiler.BeginSample("DamageTextItem:Update");
    self.textWidget.transform.position = self.camera:WorldToScreenPoint(self.worldPosition)
    self:TextAnim()
    CS.UnityEngine.Profiling.Profiler.EndSample();
end

function DamageTextItem:TextAnim()
    local pos = self.textWidget.transform.position
    self.relativePos = CS.UnityEngine.Vector3(0, self.relativePos.y + CS.UnityEngine.Time.deltaTime * 500, 0)
    --self.textWidget.transform.position = self.camera:WorldToScreenPoint(self.relativePos + self.worldPosition)
    
    self.textWidget.transform.position = CS.UnityEngine.Vector3(pos.x, pos.y , pos.z) + self.relativePos
end

function DamageTextItem:SetText(content, worldPosition, color, fontSize)
    local textWidget = self.textWidget
    textWidget.enabled = true
    textWidget.gameObject:SetActive(true)

    textWidget.text = content

    if color ~= nil then
        textWidget.color = color
    else
        textWidget.color = CS.UnityEngine.Color(1, 1, 1)
    end

    if fontSize ~= nil then
        textWidget.fontSize = fontSize
    else
        textWidget.fontSize = 48
    end

    --local distanceToCamera = CS.UnityEngine.Vector3.Distance(worldPosition, self.camera.transform.position)
    --textWidget.fontSize = fontSize + 1/math.abs(distanceToCamera)

    self.textWidget.transform.position = self.camera:WorldToScreenPoint(worldPosition)
    self.worldPosition = worldPosition + CS.UnityEngine.Vector3(math.random() * 0.5, 1 + math.random(), math.random() * 0.5)
    self.relativePos = CS.UnityEngine.Vector3.zero

    local UpAnim = self.textWidget:GetComponent("UpAnim")
    UpAnim.worldPos = worldPosition;
    UpAnim:Reset()
end

function DamageTextItem:SetVisible(isVisible)
    self.textWidget.gameObject:SetActive(isVisible)
end

function DamageTextItem:Destroy()
    --Main.updateEvent:Remove(self.updateEventId)
    if self.textWidget and self.textWidget.gameObject and not CS.LuaUtils.IsNull(self.textWidget.gameObject) then
        CS.UnityEngine.GameObject.Destroy(self.textWidget.gameObject)
    end
    
end

return DamageTextItem