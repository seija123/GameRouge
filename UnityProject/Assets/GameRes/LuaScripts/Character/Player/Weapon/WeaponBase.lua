local UnityGameObjectLoader = require("Tools.UnityGameObjectLoader")
local BulletFactoryClass = require("Character.Player.Bullet.BulletFactory")
local LuaDelegate = require("Tools.LuaDelegate")
local WeaponModel_data_Config = require("LuaGameConfig.weaponModel_data")

local Vector3 = CS.UnityEngine.Vector3

local function ctor(self, player, weaponData)
    self.player = player

    self:InitData(weaponData)

    self.bulletFactory = BulletFactoryClass()

    --正在攻击动作的话，就不在攻击了。。。万一这个动画被强行打断怎么办。。。不会走AttackEnd的话，不是一直不会攻击了吗。。
    --后面肯定会有类似功能的了。。。
    --要不也广播一个事件，如果切动画的话强行将isAttacking设置为false可以现就这样的。
    self.isAttacking = false 

    self.enableAttack = true
    
end

local WeaponBase = Class(ctor)

function WeaponBase:InitData(weaponData)
    -----------武器模型---------
    local weaponModelData = WeaponModel_data_Config[weaponData["weaponModelId"]]
    local modelPrefabPath = weaponModelData['prefabPath'] or ""
    local bindPoint = weaponModelData["bindPoint"]
    local positionOffset = weaponModelData["positionOffset"]
    if positionOffset ~= nil then
        positionOffset = CS.UnityEngine.Vector3(positionOffset.x, positionOffset.y, positionOffset.z)
    end
    local rotationOffset = weaponModelData["rotationOffset"]
    if rotationOffset ~= nil then
        rotationOffset = CS.UnityEngine.Vector3(rotationOffset.x, rotationOffset.y, rotationOffset.z)
    end

    self.weaponPrefabPath = modelPrefabPath
    self.weaponModel = nil

    self.bindingPlayerNodeName = bindPoint
    self.offsetPos = positionOffset or Vector3.zero
    self.offsetRotation = rotationOffset or Vector3.zero
    self.scale = weaponModelData["scale"] or 0.3
    self:LoadAndInstantiateWeaponPrefab()
    ----------------------------------------

    -----------武器对应的动画--------------
    local animationControllerPath = weaponModelData["animationControllerPath"]
    self.overrideAnimatorControllerPath = animationControllerPath
    self:InitWeaponAnimatorController()
    ------------------------------

    ------------武器子弹----------
    self.bulletID = weaponData["BulletID"]
    -------------------------------

    self.shotPosition = weaponData["shotPosition"]

    ----------攻速----------
    self:SetAttackSpeed(weaponData["AttackSpeed"] * self.player.attribute:GetAttrValWithModifiers("AtkSpeed"))
    -----------------------

    -------弹幕数量
    self.bulletCount = weaponData["bulletCount"]
    -------伤害
    self.damage = weaponData["BaseDamage"]
    self.damageRatios = weaponData["damageRatios"]

    -------范围
    print("!!!!!!!!!!!!!!!" .. tostring(weaponData["searchRange"]))
    self.searchRange = weaponData["searchRange"]

    ----------Id
    self.id, self.tier = table.unpack(Split(tostring(weaponData["id"]), "."))
    self.id = tonumber(self.id)
    self.tier = tonumber(self.tier)
    ----------------
    self.configData = weaponData

end

local function GetPlayerBindNodeRecursion(node, nodeName)
    local nodeTrans = node.transform

    local resultNode = nil

    for i = 0, nodeTrans.childCount - 1, 1 do
        local node = nodeTrans:GetChild(i)
        if node.name == nodeName then
            resultNode = node
            break
        else
            resultNode = GetPlayerBindNodeRecursion(node, nodeName) or nil
            if resultNode ~= nil then
                break
            end
        end
    end

    return resultNode
end

local function GetPlayerBindNode(player, nodeName)
    if player.bind == nil then
        error("[Weapon] The player gameObject is nil !!!!")
        return
    end

    local node = GetPlayerBindNodeRecursion(player.bind, nodeName)
    if node == nil then
        print("node is nil !!!!!!!!!!!!!!!!!!!!!!!!!!sssssssssssssssss")
        return player.bind
    end

    return node
end 

function WeaponBase:LoadAndInstantiateWeaponPrefab()
    if self.weaponPrefabPath == nil then
        print("[WeaponBase][LoadAndInstantiateWeaponPrefab] weaponPrefabPath is nil !!!!!!!!!!!!!!!")
        return
    end
    --加载武器模型。
    if self.weaponModelLoader ~= nil then
        self.weaponModelLoader:Release()
    end
    self.weaponModelLoader = CS.ResManager.Instance:LoadAsset(self.weaponPrefabPath)
    self.weaponModel = CS.UnityEngine.GameObject.Instantiate(self.weaponModelLoader.Asset)
    --设置相应挂点。
    local weaponBindNode = GetPlayerBindNode(self.player, self.bindingPlayerNodeName)
    self.weaponModel.transform.parent = weaponBindNode.transform
    self.weaponModel.transform.localPosition = self.offsetPos
    self.weaponModel.transform.localEulerAngles = self.offsetRotation
    self.weaponModel.transform.localScale = CS.UnityEngine.Vector3(self.scale, self.scale, self.scale)

end

function WeaponBase:InitWeaponAnimatorController()
    if self.player.characterAnimationController == nil then
        return
    end
    --"Assets/GameRes/Character/Weapon/LouGuanSword/OverrideAnimationController/LouGuanSword.overrideController"
    self.player.characterAnimationController:ChangeAnimatorController(self.overrideAnimatorControllerPath)
    --local LuaDelegate = LuaDelegate(self, self.OnPlayerAnimationEvent)
    self.animationEventID = self.player.characterAnimationController.onInvokeAnimationEvent:Add(self, self.OnPlayerAnimationEvent)
end

--默认几个武器相关的事件。
function WeaponBase:OnPlayerAnimationEvent(eventName)
    if eventName == "AttackCheck" then
        self:AttackCheck()
    elseif eventName == "AttackEnd" then
        self:AttackEnd()
    elseif eventName == "DoNothing" then
        self.isAttacking = false
    end
end

function WeaponBase:Attack()
    if not self.enableAttack then
        return
    end

    --进入攻击状态。
    self.isAttacking = true
    --播放攻击动画
    self.player.characterAnimationController:PlayAttack()
end

function WeaponBase:AttackCheck()
    --print("AttackCheck!!!!")
    self:SpawnBullet()
end

--不知道为啥老是容易不触发。。。改了速度以后。。。
function WeaponBase:AttackEnd()
    --print("AttackEnd!!!!")
    self.isAttacking = false
    self.player.characterAnimationController:EndAttack()
    if self.configData["attackSoundPath"] then
        Main.gameSound:PlaySound(self.configData["attackSoundPath"])
    end
end


--关于攻速过快，有些crossfade转换动画的话，会导致某些动画事件不触发导致武器无法攻击的状态。
--直接改成Play的话会导致animator无法切换动画。。。整个攻击都会造成影响。。。
--要不就不通过动画事件来处理这行吗。。。
--诶为啥随便改了下动画就好了？
--改了下速度又不好了。。。反正好像异步一样的，好烦呀。。。咋回事。。。
--10这个数字很奇怪只能说。。。
function WeaponBase:SetAttackSpeed(speedModifier)
    self.player.characterAnimationController.animator:SetFloat("AttackSpeed", speedModifier);
end

function WeaponBase:SpawnBullet()
    local perDegress = 15
    local degress = perDegress * (self.bulletCount - 1)
    local playerYaw = self.player.bind.transform.eulerAngles.y
    for i = 1, self.bulletCount do
        local yaw = perDegress * (i - 1) - degress / 2.0
        local yaw = playerYaw + yaw
        --local initData = {
        --    position = self.weaponModel.transform.position, -- + CS.UnityEngine.Vector3(0, 0, 0),
        --    yaw = self.player.bind.transform.eulerAngles.y
        --}
        --self.weaponModel.transform.position
        local bullet = self.bulletFactory:SpawnBulletByConfigId(self.bulletID, self.weaponModel.transform.position, yaw, self)
        bullet.damage = self.damage
        bullet.attackConfigData = self.damageRatios
        bullet.weapon = self
    end
end

function WeaponBase:Dispose()
    if self.weaponModel and not CS.LuaUtils.IsNull(self.weaponModel) then
        CS.UnityEngine.GameObject.Destroy(self.weaponModel)
    end
    self.weaponModel = nil
    if self.weaponModelLoader ~= nil then
        self.weaponModelLoader:Release()
        self.weaponModelLoader = nil
    end
    self.player.characterAnimationController.onInvokeAnimationEvent:Remove(self.animationEventID)
end

return WeaponBase