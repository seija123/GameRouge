using System;
using System.Collections.Generic;
using XLua;

public class LuaObjDelegate
{
    public LuaTable caller;
    public LuaFunction func;
    public void Invoke(params object[] param) { 
        func.Call(caller, param);
    }
}
