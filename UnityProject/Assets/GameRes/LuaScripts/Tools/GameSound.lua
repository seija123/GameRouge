local ctor = function (self)
    self.BGMGameObj = CS.UnityEngine.GameObject.Find("BGM"):GetComponent("AudioSource")
    self.soundGameObj = CS.UnityEngine.GameObject("GameSound")
    self.allSoundComp = {}
    self.maxSound = 16

    self.soundVolume = 0.5

    for i = 1, self.maxSound do
        local audioSource =  self.soundGameObj:AddComponent(typeof(CS.UnityEngine.AudioSource))
        table.insert(self.allSoundComp, audioSource)
    end
    self.index = 1
    self.allSoundComponents = {}
    --音效常驻：按路径缓存 loader，GameSound 跟随整个游戏生命周期
    self.soundLoaders = {}

    self:InitData()
    self:LoadData()
end

local GameSound = Class(ctor)

function GameSound:GetClip(soundPath)
    local loader = self.soundLoaders[soundPath]
    if loader == nil then
        loader = CS.ResManager.Instance:LoadAsset(soundPath)
        self.soundLoaders[soundPath] = loader
    end
    return loader.Asset
end

function GameSound:ReleaseAllClips()
    for _, loader in pairs(self.soundLoaders) do
        loader:Release()
    end
    self.soundLoaders = {}
end

function GameSound:PlaySound(soundPath)
    local soundClip = self:GetClip(soundPath);
    self.allSoundComp[self.index].clip = soundClip;
    self.allSoundComp[self.index]:Play()
    self.allSoundComp[self.index].volume = self.soundVolume
    self.index = self.index + 1
    if self.index > self.maxSound then
        self.index = 1
    end
end

function GameSound:PlayBGM(soundPath)
    self.BGMGameObj.clip = self:GetClip(soundPath);
    self.BGMGameObj:Play()
end

function GameSound:SetBGMVolume(volume)
    self.BGMGameObj.volume = volume
    self:SaveData()
end

function GameSound:GetBGMVolume()
    return self.BGMGameObj.volume
end

function GameSound:GetSoundVolume()
    return self.soundVolume
end

function GameSound:SetSoundVolume(volume)
    self.soundVolume = volume
    self:SaveData()
end

function GameSound:LoadData()
    self.BGMGameObj.volume = CS.UnityEngine.PlayerPrefs.GetFloat("BGMVolume")
    self.soundVolume = CS.UnityEngine.PlayerPrefs.GetFloat("soundVolume")
end

function GameSound:SaveData()
    CS.UnityEngine.PlayerPrefs.SetFloat("soundVolume", self.soundVolume)
    CS.UnityEngine.PlayerPrefs.SetFloat("BGMVolume", self.BGMGameObj.volume)
end

function GameSound:InitData()
    if CS.UnityEngine.PlayerPrefs.GetInt("SoundInited") ~= 0 then
        return
    end
    CS.UnityEngine.PlayerPrefs.SetInt("SoundInited", 1)
    self.soundVolume = 0.35
    self.BGMGameObj.volume = 0.5
    self:SaveData()
end

return GameSound
