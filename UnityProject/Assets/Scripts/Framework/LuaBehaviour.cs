using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using UnityEditor;
using UnityEngine;
using UnityEngine.UI;
using XLua;

enum LuaEventEnum
{
    Awake = 0,
    Start,
    Update,
    FixedUpdate,
    LateUpdate,
    OnEnable,
    OnDisable,
    OnDestroy,
    OnMouseDown,
    OnMouseDrag,
    OnMouseEnter,
    OnMouseExit,
    OnMouseOver,
    OnMouseUp,
    OnMouseUpAsButton,
    //  OnGUI,
    OnMouseClick,
}

public partial class LuaBehaviour : MonoBehaviour
{
    static Dictionary<int, string> s_luaEventEnums = ((LuaEventEnum[])Enum.GetValues(typeof(LuaEventEnum))).ToDictionary(lee => (int)lee, lee => lee.ToString());
    public bool m_active = true;

    public string LuaScriptPath;

    public delegate void LuaEventDel(params object[] arm);

    #region unity lifeEvent
    Dictionary<int, LuaEventDel> m_luaEventDic = new Dictionary<int, LuaEventDel>();
    #endregion

    protected LuaEventDel tempLuaEventDel;

    protected LuaTable m_scriptEnv;

    protected bool m_isInit = false;

    protected bool m_eventBinded = false;

    protected bool m_awakeIsDo = false;

    bool m_mouseIsDown = false;

    bool m_mouseIsInside = true;

    public LuaTable m_luaTable;

    /// <summary>
    /// 给一个对象绑定一个Lua脚本
    /// </summary>
    /// <param name="gameObject"></param>
    /// <param name="luaScriptPath"></param>-ii
    /// <returns>lua对象</returns>
    public static LuaTable BindingLua(GameObject gameObject, string luaScriptPath)
    {
        return BindingLuaScript(gameObject, luaScriptPath).m_scriptEnv;
    }

    /// <summary>
    /// 给一个对象绑定一个Lua脚本
    /// </summary>
    /// <param name="gameObject"></param>
    /// <param name="luaScriptPath"></param>-ii
    /// <returns> luascript 对象</returns>
    public static LuaBehaviour BindingLuaScript(GameObject gameObject, string luaScriptPath)
    {
        LuaBehaviour reslt = gameObject.GetComponent<LuaBehaviour>();
        if (reslt == null)
            reslt = gameObject.AddComponent<LuaBehaviour>();

        reslt.Initialize(luaScriptPath);

        return reslt;
    }

    protected void Initialize(string luaScriptPath)
    {
        LuaScriptPath = luaScriptPath;
        Initialize();
        //StartCoroutine("WaitLuaMgrToInit");
    }

    private IEnumerator WaitLuaMgrToInit() { 
        while (!LuaMgr.Instance.IsInited)
        {
            yield return null;
        }
        m_luaTable = LuaMgr.Instance.BindLuaScriptWithLuaTableEnv(this, LuaScriptPath);
        BindLuaEvent();
        if (!m_awakeIsDo)
        {
            m_awakeIsDo = DoLuaEvent(LuaEventEnum.Awake);
        }
    }

    public virtual void Destroy()
    {
        Destroy(gameObject);
    }
    public virtual void Destroy(float time)
    {
        if (gameObject != null)
        {
            if (time > 0)
                Destroy(gameObject, time);
            else
                Destroy(gameObject);
        }
    }
    protected virtual void Initialize()
    {
        if (string.IsNullOrEmpty(LuaScriptPath))
            return;
        StartCoroutine("WaitLuaMgrToInit");
    }

    protected virtual void BindLuaEvent()
    {
        foreach (var item in s_luaEventEnums)
        {
            var luaFunc = m_luaTable.Get<LuaEventDel>(item.Value);
            m_luaEventDic.Add(item.Key, luaFunc);
        }
    }

    bool DoLuaEvent(LuaEventEnum item)
    {
        if (m_luaEventDic.TryGetValue((int)item, out tempLuaEventDel))
        {
            UnityEngine.Profiling.Profiler.BeginSample(string.Format("LuaScriptPath:{0} DoLuaEvent LuaEventEnum:{1}", LuaScriptPath, item.ToString()));
            tempLuaEventDel?.Invoke();
            tempLuaEventDel = null;
            UnityEngine.Profiling.Profiler.EndSample();
            return true;
        }
        return false;
    }

    bool DoLuaEvent(LuaEventEnum item, Vector3 pos)
    {
        if (m_luaEventDic.TryGetValue((int)item, out tempLuaEventDel))
        {
            UnityEngine.Profiling.Profiler.BeginSample(string.Format("LuaScriptPath:{0} DoLuaEvent LuaEventEnum:{1}", LuaScriptPath, item.ToString()));
            tempLuaEventDel?.Invoke(pos);
            tempLuaEventDel = null;
            UnityEngine.Profiling.Profiler.EndSample();
            return true;
        }
        return false;
    }


    bool DoLuaEvent(LuaEventEnum item, params object[] arm)
    {
        if (m_luaEventDic.TryGetValue((int)item, out tempLuaEventDel))
        {
            UnityEngine.Profiling.Profiler.BeginSample(string.Format("LuaScriptPath:{0} DoLuaEvent LuaEventEnum:{1}", LuaScriptPath, item.ToString()));
            tempLuaEventDel?.Invoke(arm);
            tempLuaEventDel = null;
            UnityEngine.Profiling.Profiler.EndSample();
            return true;
        }
        return false;
    }

    // protected virtual void OnGUI()
    // {
    //     DoLuaEvent(LuaEventEnum.OnGUI);
    // }

    protected virtual void Awake()
    {
        Initialize();
    }

    protected virtual void OnEnable()
    {
        DoLuaEvent(LuaEventEnum.OnEnable);
    }

    protected virtual void OnDisable()
    {
        //SpriteAtlasManager.atlasRequested -= OnAtlasRequested;
        DoLuaEvent(LuaEventEnum.OnDisable);
    }

    protected virtual void Start()
    {
        DoLuaEvent(LuaEventEnum.Start);
    }

    protected virtual void Update()
    {
        DoLuaEvent(LuaEventEnum.Update);
    }

    protected virtual void FixedUpdate()
    {
        DoLuaEvent(LuaEventEnum.FixedUpdate);

    }

    protected virtual void LateUpdate()
    {
        DoLuaEvent(LuaEventEnum.LateUpdate);
    }

    protected virtual void OnDestroy()
    {
        //         UnityEngine.Debug.Log("OnDestroy"+LuaScriptPath +"   "+transform.name);
        DoLuaEvent(LuaEventEnum.OnDestroy);


    }

    protected virtual void OnMouseDown()
    {
        m_mouseIsDown = true;
        m_mouseIsInside = true;
        DoLuaEvent(LuaEventEnum.OnMouseDown, Input.mousePosition);
    }

    protected virtual void OnMouseDrag()
    {
        DoLuaEvent(LuaEventEnum.OnMouseDrag, Input.mousePosition);
    }

    protected virtual void OnMouseEnter()
    {
        m_mouseIsInside = true;
        DoLuaEvent(LuaEventEnum.OnMouseEnter, Input.mousePosition);
    }

    protected virtual void OnMouseExit()
    {
        m_mouseIsInside = false;
        DoLuaEvent(LuaEventEnum.OnMouseExit, Input.mousePosition);
    }

    protected virtual void OnMouseOver()
    {
        DoLuaEvent(LuaEventEnum.OnMouseOver, Input.mousePosition);
    }

    protected virtual void OnMouseUp()
    {
        OnMouseClick();
        DoLuaEvent(LuaEventEnum.OnMouseUp, Input.mousePosition);
        m_mouseIsDown = false;
    }

    protected virtual void OnMouseClick()
    {
        if (m_mouseIsDown && m_mouseIsInside)
            DoLuaEvent(LuaEventEnum.OnMouseClick, Input.mousePosition);
    }

    protected virtual void OnMouseUpAsButton()
    {
        DoLuaEvent(LuaEventEnum.OnMouseUpAsButton, Input.mousePosition);
    }

}

