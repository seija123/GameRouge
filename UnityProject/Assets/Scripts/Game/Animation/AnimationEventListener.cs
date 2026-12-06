using System;
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.Assertions.Must;
using XLua;

public class AnimationEventListener : MonoBehaviour
{
    LuaTable luaObjCaller;
    LuaFunction luaFunc;

    public void SetAnimationEventCallBack(LuaTable luaTable, LuaFunction action)
    {
        luaObjCaller = luaTable;
        luaFunc = action;
    }

    public void Dispose()
    {
        luaObjCaller = null;
        luaFunc = null;
    }

    //ר�Ž��ն����¼�
    public void AnimationEvent(string eventName)
    {
        luaFunc?.Call(luaObjCaller, eventName);
    }

    public void PlaySoundByPath(string path)
    {
        AudioClip ac = ResManager.Instance.LoadAsset<AudioClip>(path);
        AudioSource audioSource = GetComponent<AudioSource>();
        if (audioSource == null)
        {
            audioSource = gameObject.AddComponent<AudioSource>();
        }
        audioSource.clip = ac;
        audioSource.Play();
    }

    public void PlaySoundClip(UnityEngine.Object obj)
    {
        AudioClip ac = obj as AudioClip;
        if (ac == null)
        {
            Debug.LogWarning("[AnimationEventListener][PlaySoundClip] obj is not sound!!!");
            return;
        }

        AudioSource audioSource = GetComponent<AudioSource>();
        if (audioSource == null)
        {
            audioSource = gameObject.AddComponent<AudioSource>();
        }
        audioSource.clip = ac;
        audioSource.Play();
    }

    //默认给个一秒给特效删了吧！
    public void PlayEffect(UnityEngine.Object obj)
    {
        GameObject gObj = obj as GameObject;
        if (gObj == null)
        {
            Debug.LogWarning("[AnimationEventListener][PlayEffect] obj is not Prefab!!!");
            return;
        }
        var gObjInstance = Instantiate(gObj);
        gObjInstance.transform.position = transform.position;
        GameObject.Destroy(gObjInstance, 1);
    }

    public void PlayEffectByString(string effectData)
    {
        // "path;x,y,z;time"
        string[] strs = effectData.Split(';');
        string path = strs[0];
        string posStr = strs[1];
        string[] posStrs = posStr.Split(',');
        Vector3 pos = new Vector3(float.Parse(posStrs[0]), float.Parse(posStrs[1]), float.Parse(posStrs[2]));
        float time = float.Parse(strs[2]);
        var prefab = ResManager.Instance.LoadAsset<GameObject>(path);
        if (prefab == null)
        {
            Debug.LogWarning("[AnimationEventListener][PlayEffectByString] obj is not Prefab!!! effectData: " + effectData);
            return;
        }
        var gObjInstance = Instantiate(prefab);
        gObjInstance.transform.position = transform.position + pos;
        GameObject.Destroy(gObjInstance, time);
    }
}
