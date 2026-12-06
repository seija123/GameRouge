using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using XLua;

public class BindLuaObj : MonoBehaviour
{
    private LuaTable bindLuaObj;
    private LuaFunction bindLuaUpdate;
    private LuaFunction bindLuaOnTriggerEnter;
    private LuaFunction bindLuaOnTriggerExit;
    private LuaFunction bindLuaOnCollisionEnter;

    public void SetBindLuaObj(LuaTable luaTab)
    {
        ClearBindLuaFunction();

        if (luaTab == null)
            return;

        bindLuaObj = luaTab;
        bindLuaUpdate = luaTab.Get<LuaFunction>("Update");
        bindLuaOnTriggerEnter = luaTab.Get<LuaFunction>("OnTriggerEnter");
        bindLuaOnTriggerExit = luaTab.Get<LuaFunction>("OnTriggerExit");
        bindLuaOnCollisionEnter = luaTab.Get<LuaFunction>("OnCollisionEnter");
    }

    public LuaTable GetBindLuaObj() { 
        return bindLuaObj;
    }
    
    // Update is called once per frame
    void Update()
    {
        bindLuaUpdate?.Call(bindLuaObj);
    }

    public void OnTriggerEnter(Collider other)
    {
        bindLuaOnTriggerEnter?.Call(bindLuaObj, other);
    }

    public void OnTriggerExit(Collider other)
    {
        bindLuaOnTriggerExit?.Call(bindLuaObj, other);
    }

    public void OnCollisionEnter(Collision collision)
    {
        bindLuaOnCollisionEnter?.Call(bindLuaObj, collision);
    }

    public void ClearBindLuaFunction()
    {
        bindLuaUpdate = null;
        bindLuaOnTriggerEnter = null;
        bindLuaOnTriggerExit = null;
    }
}
