using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using XLua;

public class GameMain : GameMainBase
{

    [HideInInspector]
    public LuaMgr luaMgr;

    protected override IEnumerator OnGameInit()
    {
        Debug.Log("Init Lua manager!!!");
        luaMgr = LuaMgr.Instance;
        Debug.Log("luaMgr!!!!!");
        yield return null;
    }

    protected override void OnGameUpdate()
    {
        
    }
}
