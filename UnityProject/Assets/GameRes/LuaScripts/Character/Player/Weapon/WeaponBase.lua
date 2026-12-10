local UnityGameObjectLoader = require("Tools.UnityGameObjectLoader")
local BulletFactoryClass = require("Character.Player.Bullet.BulletFactory")
local LuaDelegate = require("Tools.LuaDelegate")
local WeaponModel_data_Config = require("LuaGameConfig.weaponModel_data")

local Vector3 = CS.UnityEngine.Vector3

local function ctor(self, player, weaponData)
    self.player = player

    self:InitData(weaponData)

    self.bulletFactory = BulletFactoryClass()

    --攻击节奏由计时器驱动(见 WeaponBase:Update)，不再依赖动画事件 AttackCheck/AttackEnd。
    self.isAttacking = false   --处于一次攻击动作中(出手前摇 + 后摇)
    self.hitDone = false       --本次攻击是否已经出手(生成子弹)
    self.attackTimer = 0.0     --距离本次攻击开始经过的时间；也是冷却计时
    self.autoAttack = true     --是否由 Update 自动循环攻击(荆棘盾这类被动触发的武器置 false)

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
    --攻击节奏(攻速=1 时): 一次攻击的完整周期 / 出手判定时刻，单位秒。配置在 weaponModel_data 里，对应攻击动画的长度。
    self.baseAttackCycle = weaponModelData["attackCycle"] or 0.6
    self.baseAttackHitDelay = weaponModelData["attackHitDelay"] or (self.baseAttackCycle * 0.5)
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
    self.player.characterAnimationController:ChangeAnimatorController(self.overrideAnimatorControllerPath)
end

--当前攻速倍率 = 武器攻速 * 玩家攻速属性
function WeaponBase:GetAttackSpeedMultiplier()
    local weaponSpeed = (self.configData and self.configData["AttackSpeed"]) or 1
    local speed = weaponSpeed * self.player.attribute:GetAttrValWithModifiers("AtkSpeed")
    return math.max(speed, 0.01)
end

--一次攻击的完整周期(秒)，也就是两次出手之间的间隔
function WeaponBase:GetAttackCycle()
    return self.baseAttackCycle / self:GetAttackSpeedMultiplier()
end

--攻击开始后多少秒出手(生成子弹)
function WeaponBase:GetAttackHitDelay()
    return self.baseAttackHitDelay / self:GetAttackSpeedMultiplier()
end

--由 Player:Update 每帧调用(游戏暂停时不会调用)。攻击节奏完全由计时器驱动，动画只做表现。
function WeaponBase:Update(deltaTime)
    if not self.autoAttack then
        return
    end
    self.attackTimer = self.attackTimer + deltaTime

    if self.isAttacking then
        if not self.hitDone and self.attackTimer >= self:GetAttackHitDelay() then
            self.hitDone = true
            self:AttackCheck()
        end
        if self.attackTimer >= self:GetAttackCycle() then
            --配置里出手时刻大于周期时兜底，保证每次攻击至少出手一次
            if not self.hitDone then
                self.hitDone = true
                self:AttackCheck()
            end
            self:AttackEnd()
        end
        return
    end

    if self.enableAttack and self.attackTimer >= self:GetAttackCycle() then
        self:Attack()
    end
end

--开始一次攻击：重置计时并播放攻击动画(动画播放速度由 SetAttackSpeed 设置，和周期保持一致)
function WeaponBase:Attack()
    if not self.enableAttack or self.isAttacking then
        return
    end
    self.isAttacking = true
    self.hitDone = false
    self.attackTimer = 0.0
    self.player.characterAnimationController:PlayAttack()
end

--出手时刻：生成子弹
function WeaponBase:AttackCheck()
    self:SpawnBullet()
end

--一次攻击结束：回到待机动作，播放音效。下一次 Attack 由 Update 在冷却到点后发起。
function WeaponBase:AttackEnd()
    self.isAttacking = false
    self.player.characterAnimationController:EndAttack()
    if self.configData["attackSoundPath"] then
        Main.gameSound:PlaySound(self.configData["attackSoundPath"])
    end
end

--只影响攻击动画的播放速度；真正的攻击节奏见 GetAttackCycle / GetAttackHitDelay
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
end

return WeaponBase