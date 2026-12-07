local CameraController = require("Character.Player.CameraController")
local PlayerAttribute = require("Character.Player.PlayerAttribute")
local UnityGameObjectLoader = require("Tools.UnityGameObjectLoader")
local Character = require("Character.Character")
local WeaponBase = require("Character.Player.Weapon.WeaponBase")
local WeaponConfigData = require("LuaGameConfig.weapon_data")
local LinkActionNodeManager = require("Character.Player.LinkActionSystem.LinkActionNodeManager")
local PlayerRegeneration = require("Character.Player.PlayerRegeneration")
local PlayerVampire = require("Character.Player.PlayerVampire")
local PlayerItemManager = require("Character.Player.PlayerItem.PlayerItemManager")
local CharacterAnimationController = require("Character.Animation.CharacterAnimationController")
local PlayerBuffManager = require("Character.Player.PlayerBuffSystem.PlayerBuffManager")

local LevelUpConfig = require("LuaGameConfig.LevelUpExpConfig")

local Enums = require("Tools.Enums")

local LuaEvent = require("Tools.LuaEvent")

local function ctor(self)
    self.updateEventId = nil
    self.cameraController = nil
    self.moveDir = CS.UnityEngine.Vector3.zero

    self.attribute = PlayerAttribute()
    self.attribute.onAttributeChanged:Add(self, self.OnAttributeChanged)
    self.health = self.attribute:GetAttrValWithModifiers("maxHealth")
    self.regeneration = PlayerRegeneration(self)
    self.vampire = PlayerVampire(self)
    self.playerItemsManager = PlayerItemManager(self)

    self.buffManager = PlayerBuffManager(self)

    self.tag = CharacterTag.player

    self.isInvicible = false
    self.enableForward = true  --玩家朝向是否更新

    self.goldNum = 0
    self.exp = 0
    self.level = 1

    self.pickedUpTreasureBoxCount = 0

    self.onGoldNumChanged = LuaEvent()

    self.linkActionNodeManager = LinkActionNodeManager(self)

    self.characterAnimationController = nil

    self.onDied = nil  --LuaDelegate
    self.onHealthChanged = nil  --LuaDelegate
    self.onAttacked = LuaEvent() 

    self.playerArrow = nil

    self.testTimerId = nil

    self.currentTargetMonster = nil

    self.weapon = nil
    self.onWeaponChanged = LuaEvent()

    --全局变量好访问！
    G_Player = self
    --test LinkAction
    --self.linkActionNodeManager:AddNodeByConfigId(1, 9.1)
    --self.linkActionNodeManager:AddNodeByConfigId(2, 5.4)
    --self.linkActionNodeManager:AddNodeByConfigId(3, 1.4)
    --
    self.oldColors = {}
    self.colorModifiers = {}  --{id = colorModifier}  colorModifier = CS.UnityEngine.Color()
    self.currentColorModifierId = 0
end

local Player = Class(Character, ctor)

function Player:OnInitData(initData)
    self.playerCharacterData = initData
    self.attribute:SetAttrVal("maxHealth", initData["maxHealth"])
    self.health = self.attribute:GetAttrValWithModifiers("maxHealth")

    self.attribute:SetAttrVal("defense", initData["defense"])
    self.attribute:SetAttrVal("regeneration", initData["regeneration"])
    self.attribute:SetAttrVal("MoveSpeed", initData["MoveSpeed"])
    self.attribute:SetAttrVal("dodgeChance", initData["dodgeChance"])
    self.attribute:SetAttrVal("vampire", initData["vampire"])
    self.attribute:SetAttrVal("luck", initData["luck"])
end

function Player:AfterGameObjectInstantiated(unityGameObject)
    self._base.AfterGameObjectInstantiated(self, unityGameObject)
    self.characterAnimationController = CharacterAnimationController(self.bind)

    self.cameraController = CameraController(self)
    --self.isInvicible = true

    self:SetWeaponByConfigId(self.playerCharacterData["WeaponID"])

    self.tickTimerId = Main.timerManager:AddRepeatTimer(self, self.Tick, 0.1)

    self.playerArrowLoader = CS.ResManager.Instance:LoadAsset("Assets/GameRes/Character/Common/playerArrow.prefab")
    self.playerArrow = CS.UnityEngine.GameObject.Instantiate(self.playerArrowLoader.Asset)
    self.playerArrow.transform:SetParent(self.bind.transform)

    --Armature
    --WeaponBindPoint_1
    --self.weapon = WeaponBase(self, "Assets/GameRes/Character/Weapon/LouGuanSword/Prefab/louguan_sword.prefab", "WeaponBindPoint_1", "Assets/GameRes/Character/Weapon/LouGuanSword/OverrideAnimationController/LouGuanSword.overrideController")
    --self.testTimerId = Main.timerManager:AddTimer(self, self.SpawnBullet, 0.1)
end

--modifierData = {r = 1.0, g = 1.0, b = 1.0}
function Player:AddColorModifier(modifierData)
    if #self.oldColors == 0 then
        local meshRenders = self.bind:GetComponentsInChildren(typeof(CS.UnityEngine.SkinnedMeshRenderer))
        for i = 0, meshRenders.Length - 1 do
            --b.GetValue(1);
            local materials = meshRenders[i].materials
            for j = 0, materials.Length - 1 do
                table.insert(self.oldColors, materials[j]:GetColor("_BaseColor")) 
            end
        end
    end

    local colorModifier = CS.UnityEngine.Color(modifierData.r, modifierData.g, modifierData.b)
    local id = self.currentColorModifierId
    self.colorModifiers[id] = colorModifier
    self:SetColorTint(colorModifier)
    self.currentColorModifierId = self.currentColorModifierId + 1
    return id
end

function Player:SetColorTint(colorTint)
    local meshRenders = self.bind:GetComponentsInChildren(typeof(CS.UnityEngine.SkinnedMeshRenderer))
    for i = 0, meshRenders.Length - 1 do
        --b.GetValue(1);
        local materials = meshRenders[i].materials
        for j = 0, materials.Length - 1 do
            materials[j]:SetColor("_BaseColor", colorTint)
        end
    end
end

function Player:RemoveColorModifer(colorModifierId)
    self.colorModifiers[colorModifierId] = nil
    local color = nil
    for k, v in pairs(self.colorModifiers) do
        color = v
        break
    end
    if color == nil then
        self:ResetPlayerColorTint()
    else
        self:SetColorTint(color)
    end
end

function Player:ResetPlayerColorTint()
    local meshRenders = self.bind:GetComponentsInChildren(typeof(CS.UnityEngine.SkinnedMeshRenderer))
    local indexForOldColor = 1
    for i = 0, meshRenders.Length - 1 do
        --b.GetValue(1);
        local materials = meshRenders[i].materials
        for j = 0, materials.Length - 1 do
            local color = self.oldColors[indexForOldColor]
            indexForOldColor = indexForOldColor + 1
            if color == nil then
                color = CS.UnityEngine.Color(1.0, 1.0, 1.0)
            end
            materials[j]:SetColor("_BaseColor", color)
        end
    end

    self.colorModifiers = {}
    self.currentColorModifierId = 0
end

function Player:SetWeaponByConfigId(weaponConfigId)
    local mainId, subId = table.unpack(Split(tostring(weaponConfigId), "."))
    local weaponConfig = WeaponConfigData[tonumber(mainId)][tonumber(subId)]
    self:SetWeapon(weaponConfig)
end

function Player:SetWeapon(weaponData)
    if self.weapon ~= nil then
        self.weapon:Dispose()
    end
    local weaponClassPath = weaponData['luaClassPath'] or "Character.Player.Weapon.WeaponBase"
    self.weapon = require(weaponClassPath)(self, weaponData)

    self.onWeaponChanged:Invoke(self.weapon)
end

function Player:SellWeapon()
    if self.weapon == nil then
        return
    end
    local weaponConfig = self.weapon.configData
    self:ModifyGoldNum(weaponConfig["cost"] * 0.6)

    self.weapon:Dispose()
    self.weapon = nil
    self.onWeaponChanged:Invoke(self.weapon)
    self.characterAnimationController:ChangeAnimatorController("Assets/GameRes/Character/Common/PlayerBaseAnimatorController/PlayerAnimtionNoWeaponController.controller")
end

function Player:WeaponAttack()
    --这个好像没啥用了，因为动画控制器里面攻击开始什么都不做一直互相跳转，没有任何变量控制他所以这个里面是无效的。。。
    --后面再好好改改！
    if self.weapon == nil then
        return
    end
    self.weapon:Attack()
end

function Player:Tick()
    if Main.IsGamePause then
        return
    end
    self:WeaponAttack()
    self:UpdateTargetMonster()
end

function Player:UpdateTargetMonster()
    if self.weapon == nil then
        return
    end
    self.currentTargetMonster = GetMonsterSpawner():GetNearestMonsterInRange(self.bind.transform.position, self.weapon.searchRange)--GetMonsterSpawner():GetMonsterInRange(self.bind.transform.position, self.weapon.searchRange)
end

function Player:Update()
    if Main.IsGamePause then
        return
    end
    self:UpdateMove()
    self:UpdateDirectionToTargetMonster()
    self.buffManager:Update()
end

function Player:UpdateMove()
    local dirZ = 0
    local dirX = 0

    if CS.UnityEngine.Input.GetKey(CS.UnityEngine.KeyCode.W) then
        dirZ = 1
    elseif CS.UnityEngine.Input.GetKey(CS.UnityEngine.KeyCode.S) then
        dirZ = -1
    end

    if CS.UnityEngine.Input.GetKey(CS.UnityEngine.KeyCode.A) then
        dirX = -1
    elseif CS.UnityEngine.Input.GetKey(CS.UnityEngine.KeyCode.D) then
        dirX = 1
    end

    local deltaTime = CS.UnityEngine.Time.deltaTime
    local dir = CS.UnityEngine.Vector3(dirX, 0, dirZ).normalized
    local speed = self.attribute:GetAttrValWithModifiers("MoveSpeed")
    self.moveComponent:Move(dir * deltaTime * speed)
    --有时候可能被碰撞挤上去。
    self.bind.transform.position = CS.UnityEngine.Vector3(self.bind.transform.position.x, 0.02, self.bind.transform.position.z)

    if dirX == 0 and dirZ == 0 then
        --pass
    else
        self:SetPlayerForward(dir)
    end

    if dir.sqrMagnitude > 0 then
        self.characterAnimationController:ChangeState("Run")
    else
        self.characterAnimationController:ChangeState("Idel")
    end
    --TestTestTest!!!!!!!!
    if CS.UnityEngine.Input.GetKeyDown(CS.UnityEngine.KeyCode.Space) then
        --self.characterAnimationController:PlayAttack()
        --self.characterAnimationController:ChangeAnimatorController("Assets/GameRes/Character/Weapon/BaGuaLu/animation/bagualu.overrideController")
        --TestSpawnMonster()
        --Main.IsGamePause = not Main.IsGamePause
    end
    -----------------
end

function Player:UpdateDirectionToTargetMonster()
    if self.currentTargetMonster == nil or self.currentTargetMonster:IsDied() then
        return
    end

    if self.weapon == nil then
        return
    end

    -- out of range
    if CS.UnityEngine.Vector3.Distance(self.bind.transform.position, self.currentTargetMonster.bind.transform.position) > self.weapon.searchRange then
        return
    end

    --print("UpdateDirectionToTargetMonster UpdateDirectionToTargetMonster")
    self:SetPlayerForward(self.currentTargetMonster.bind.transform.position - self.bind.transform.position)
end

function Player:SetPlayerForward(dir)
    if not self.enableForward then
        return
    end
    self.bind.transform.forward = dir
end

function Player:GetCurrentHealth()
    return self.health
end

function Player:GetMaxHealth()
    return self.attribute:GetAttrValWithModifiers("maxHealth")
end

function Player:ModifyGoldNum(val)
    val = math.floor(val)
    if val >= 1 then
        Main.gameSound:PlaySound("Assets/GameRes/Character/Sound/yinbi.mp3")
    end
    self.goldNum = self.goldNum + val
    self.onGoldNumChanged:Invoke(self.goldNum, val)
    Main.gameAchievement:SetAchievementValue("allGotCoin", Main.gameAchievement.allGotCoin + val)
end

function Player:ModifyExp(exp)
    self.exp = self.exp + exp * self.attribute:GetAttrValWithModifiers('XPBonus')
    local needExp = LevelUpConfig[self.level] and LevelUpConfig[self.level]["level_exp"]
    if needExp == nil then
        needExp = 500
    end
    if self.exp >= needExp then
        self.exp = self.exp - needExp
        self.level = self.level + 1
    end

    Main.gameEventManager:FireEvent("OnExpChanged", self.exp, needExp, self.level)
end

function Player:Attacked(damage, instigator)
    if GetGamingMode().gameState ~= "Playing" then
        return
    end

    --print("[Player][Attacked] Get damage " .. tostring(damage))
    if self.isInvicible then
        local damageText = Main.uiMgr:OpenUI("UI/DamageText")
        damageText:ShowText("无敌", self.bind.transform.position)
        self.onAttacked:Invoke(damage, instigator)
        return
    end

    local dodgeChance = 100 / (self.attribute:GetAttrValWithModifiers("dodgeChance") + 100)
    if dodgeChance <= math.random() then
        local damageText = Main.uiMgr:OpenUI("UI/DamageText")
        damageText:ShowText("Miss", self.bind.transform.position)
        return
    end

    local defense = self.attribute:GetAttrValWithModifiers("defense")
    local defenseReductionPercent = 10.0 / (10.0 + (math.abs(defense) / 1.5))
    --护甲小于0的情况
    if defense < 0 then
        defenseReductionPercent = (1.0 - defenseReductionPercent) + 0.5
    end
    damage = math.max(1, math.floor(damage * defenseReductionPercent))

    if self.buffManager:HasTag("Vulnerable") then
        damage = damage * 1.5
    end

    --self.attribute:SetAttrVal("health", self:GetCurrentHealth() - damage)
    self:ModifyHp(-damage)
    self.onAttacked:Invoke(damage, instigator)
end

function Player:ModifyHp(val)
    val = math.floor(val)
    local damageText = Main.uiMgr:OpenUI("UI/DamageText")
    local textColor = CS.UnityEngine.Color(0, 1, 0)
    if val < 0 then
        textColor = CS.UnityEngine.Color.red
    end

    damageText:ShowText(val, self.bind.transform.position, textColor)
    local maxHealth = self.attribute:GetAttrValWithModifiers("maxHealth")
    self.health = self.health + val
    self.health = math.min(math.max(0, self.health), maxHealth)

    if self.onHealthChanged ~= nil then
        self.onHealthChanged:Invoke(self.health, maxHealth)
    end

    if self:GetCurrentHealth() <= 0 then
        self:OnDied()
    end
end

function Player:OnAttributeChanged(attrName, result)
    if attrName == "maxHealth" then
        if self.onHealthChanged ~= nil then
            self.onHealthChanged:Invoke(self.health, self.attribute:GetAttrValWithModifiers("maxHealth"))
        end
    elseif attrName == "AtkSpeed" then
        local weaponSpeed = self.weapon.configData["AttackSpeed"]
        local attackSpeed = weaponSpeed * self.attribute:GetAttrValWithModifiers("AtkSpeed")
        self.weapon:SetAttackSpeed(attackSpeed)
    end
end

function Player:HealAllHealth()
    self:ModifyHp(self:GetMaxHealth())
end

function Player:OnDied()
    if self.onDied ~= nil then
        self.onDied:Invoke()
    end

    UnityGameObjectLoader:Destroy_BindingLuaGameObject(self)
end

function Player:IsDied()
    return self:GetCurrentHealth() <= 0 or self.isDestroyed or CS.LuaUtils.IsNull(self.bind)
end

function Player:OnDestroyed()
    --print("Player:OnDestroyedPlayer:OnDestroyedPlayer:OnDestroyed!!!!!")
    self._base.OnDestroyed(self)
    --因为武器有监听characterAnimationController里面的事件所以需要提前释放
    if self.weapon ~= nil then
        self.weapon:Dispose()
    end
    self:ResetPlayerColorTint()
    self.cameraController:Dispose()
    self.characterAnimationController:Dispose()
    self.regeneration:Dispose()
    Main.timerManager:CancelTimer(self.tickTimerId)

    if self.playerArrow ~= nil and not CS.LuaUtils.IsNull(self.playerArrow) then
        CS.UnityEngine.GameObject.Destroy(self.playerArrow)
    end
    if self.playerArrowLoader ~= nil then
        self.playerArrowLoader:Release()
        self.playerArrowLoader = nil
    end

end

return Player
