local BulletClass = require("Character.Player.Bullet.Bullet")

local ctor = function(self)
    self._base._ctor(self)
    self.tickTimer = nil
    self.enterMonsters = {} -- monster : 1
end

local Bullet_Laser = Class(BulletClass, ctor)

--override
function Bullet_Laser:AfterGameObjectInstantiated(bind)
    self._base.AfterGameObjectInstantiated(self, bind)
    self.tickTimer = Main.timerManager:AddRepeatTimer(self, self.AttackMonsters, 0.2) --激光持续期间每 0.2s 跳一次伤害(配合 bullet_data 里缩短后的 life)
    self.bind.transform:SetParent(nil)
end

function Bullet_Laser:AttackMonsters()
    for key, value in pairs(self.enterMonsters) do
        if not key:IsDied() then
            self:AttackToMonster(key)
        else
            self.enterMonsters[key] = nil
        end
    end
end

--override
function Bullet_Laser:OnTriggerEnter(collision)
    local target = self:GetCollisionBindLuaObj(collision)

    if target == nil then
        return
    end

    if target.tag == nil or target.tag ~= CharacterTag.monster then
        return
    end

    self:AttackToMonster(target)
    self.enterMonsters[target] = 1
end

function Bullet_Laser:OnTriggerExit(collision)
    local target = self:GetCollisionBindLuaObj(collision)

    if target == nil then
        return
    end

    if target.tag == nil or target.tag ~= CharacterTag.monster then
        return
    end
    self.enterMonsters[target] = nil
end

function Bullet_Laser:OnDestroyed()
    Main.timerManager:CancelTimer(self.tickTimer)
end


return Bullet_Laser