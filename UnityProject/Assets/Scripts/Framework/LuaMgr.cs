//#undef UNITY_EDITOR
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using XLua;
using System.IO;
using System;
using UnityEditor;

public class LuaMgr : UnitySingleton<LuaMgr>
{
    public const string luaScriptsFolder = "Assets/GameRes/LuaScripts/";

    public LuaEnv luaEnv;

    private bool IsLoadedLuaMain = false;

    //打包模式下加载过的 lua 脚本资源，常驻到 LuaMgr 销毁。
    private readonly List<AssetLoader> luaScriptLoaders = new List<AssetLoader>();

    public bool IsInited { 
        get { return IsLoadedLuaMain; }
    }

    public override void Awake()
    {
        base.Awake();
        Init();
        LoadLuaMain();
    }

    public void Init() { 

          
        luaEnv = new LuaEnv();
        luaEnv.AddLoader(CustonLoader);
#if UNITY_EDITOR
        StartEmmyDebugger();
#endif

        GameConsole.Instance.onInput += OnConsoleInput;
    }

    private void OnConsoleInput(string inputText) {
        ExcuteLuaLanguage(inputText);
    }

    public void LoadLuaMain()
    {
        LoadLuaScript("Main");
        IsLoadedLuaMain = true;
    }

    private void Start()
    {
        Debug.Log("Main:Start()");
        ExcuteLuaLanguage("Main:Start()");
    }

#if UNITY_EDITOR
    //EmmyLua 调试端口，与 .vscode/launch.json 里 "EmmyLua Debug" 的 port 一致。
    private const int EmmyDebugPort = 9966;
    //true：Lua 启动时阻塞等待 VS Code 连接，用于断 Main.lua 加载阶段的代码。
    private const bool EmmyWaitIDE = false;

    //编辑器下自动挂载 EmmyLua 调试器：扫描 VS Code 扩展目录找 emmy_core.dll，找不到则静默跳过。
    private void StartEmmyDebugger()
    {
        string extRoot = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.UserProfile), ".vscode", "extensions");
        if (!Directory.Exists(extRoot)) return;

        string dllDir = null;
        foreach (var dir in Directory.GetDirectories(extRoot, "tangzx.emmylua-*"))
        {
            string candidate = Path.Combine(dir, "debugger", "emmy", "windows", "x64");
            if (File.Exists(Path.Combine(candidate, "emmy_core.dll")))
            {
                dllDir = candidate; //多个版本时取排序靠后的
            }
        }
        if (dllDir == null)
        {
            Debug.Log("EmmyLua debugger not found, skip. (install VS Code extension tangzx.emmylua)");
            return;
        }

        dllDir = dllDir.Replace('\\', '/');
        string lua = string.Format(@"
package.cpath = package.cpath .. ';{0}/?.dll'
local ok, dbg = pcall(require, 'emmy_core')
if ok then
    dbg.tcpListen('localhost', {1})
    if {2} then dbg.waitIDE() end
    print('[EmmyLua] debugger listening on {1}')
else
    print('[EmmyLua] load emmy_core failed: ' .. tostring(dbg))
end", dllDir, EmmyDebugPort, EmmyWaitIDE ? "true" : "false");

        try { luaEnv.DoString(lua, "EmmyDebugger"); }
        catch (Exception e) { Debug.LogWarning("EmmyLua debugger start failed: " + e.Message); }
    }
#endif

    private byte[] CustonLoader(ref string filePath) {
#if UNITY_EDITOR
        filePath = filePath.Replace('.', '/');

        string luaPath = luaScriptsFolder + filePath + ".lua";
        //chunk 名用真实文件路径，调试器（EmmyLua）才能把断点对应到磁盘文件。
        filePath = luaPath;
        Debug.Log("load lua file " + luaPath);
        FileStream fileStream = File.OpenRead(luaPath);
        byte[] bytes = new byte[fileStream.Length];
        fileStream.Read(bytes, 0, (int)fileStream.Length);
        fileStream.Dispose();
        fileStream.Close();
        return bytes;
#else
        filePath = filePath.Replace('.', '/');
        string luaPath = luaScriptsFolder + filePath + ".lua.txt";
        Debug.Log("load lua file " + luaPath);

        //lua 脚本常驻：loader 一直持有，LuaMgr 销毁时统一释放，避免脚本 bundle 被反复加载卸载。
        var loader = ResManager.Instance.LoadAsset<TextAsset>(luaPath);
        if (loader.TAsset == null)
        {
            loader.Release();
            Debug.LogError("load lua file failed: " + luaPath);
            return null;
        }
        luaScriptLoaders.Add(loader);
        return loader.TAsset.bytes;
#endif

    }

    public void LoadLuaScript(string luaFilePath) {
        luaEnv.DoString(string.Format("require '{0}'", luaFilePath));
    }

    public LuaTable CreatLuaTableEnv() {
        LuaTable scriptEnv = luaEnv.NewTable();
        LuaTable meta = luaEnv.NewTable();
        meta.Set("__index", luaEnv.Global);
        scriptEnv.SetMetaTable(meta);
        meta.Dispose();

        return scriptEnv;
    }

    public LuaTable BindLuaScriptWithLuaTableEnv<T>(T csharpObj, string luaFilePath) where T : LuaBehaviour {
        LuaTable luaTable = CreatLuaTableEnv();
        luaTable.Set("unityObj", csharpObj);
        luaTable.Set("filePath", luaFilePath);
        luaEnv.DoString(string.Format("require '{0}'", luaFilePath), luaFilePath, luaTable);
        return luaTable;
    }

    public void ExcuteLuaLanguage(string luaStr) {
        if (luaEnv is null)
        {
            return;
        }

        luaEnv.DoString(luaStr);
    }

    public void ReloadLuaPackage(string luaFilePath) {
        luaEnv.DoString(string.Format("packages.loaded['{0}'] = nil", luaFilePath)) ;
        LoadLuaScript(luaFilePath);
    }

    private void Update()
    {
        if (!IsLoadedLuaMain)
            return;

        luaEnv.Tick();
        if (Time.frameCount % 100 == 0) { 
            luaEnv.FullGc();
        }
        //

        ExcuteLuaLanguage("Main:Update()");
    }

    private void LateUpdate()
    {
        if (!IsLoadedLuaMain)
            return;

        ExcuteLuaLanguage("Main:LateUpdate()");
    }

    private void FixedUpdate()
    {
        if (IsLoadedLuaMain)
        {
            ExcuteLuaLanguage("Main:FixedUpdate()");
        }
        
    }

    private void OnDestroy()
    {
        for (int i = 0; i < luaScriptLoaders.Count; i++)
        {
            luaScriptLoaders[i].Release();
        }
        luaScriptLoaders.Clear();
    }

    private void OnApplicationQuit()
    {
        Debug.Log("OnApplicationQuit!!!!");

        if (!IsLoadedLuaMain)
            return;

        ExcuteLuaLanguage("Main:OnApplicationQuit()");
    }
}
