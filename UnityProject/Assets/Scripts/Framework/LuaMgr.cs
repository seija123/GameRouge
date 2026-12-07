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

    private byte[] CustonLoader(ref string filePath) {
        //��Ϊunity�Ľӿ��޷���ȡ��׺Ϊ.lua���ļ���Ϊ�˿������㣬�༭�����������ļ�������ȡlua�ű���
        //������������Ͱ����е�lua�ļ��������.txt
#if UNITY_EDITOR
        filePath = filePath.Replace('.', '/');

        string luaPath = luaScriptsFolder + filePath + ".lua";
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

    //�����Ŀ�����ĸ�ÿ��lua�ű����Ӷ����ı���������Щ�ط����Ǻ��˽⡣�������ɡ�
    public LuaTable CreatLuaTableEnv() {
        LuaTable scriptEnv = luaEnv.NewTable();
        // Ϊÿ���ű�����һ�������Ļ�������һ���̶��Ϸ�ֹ�ű���ȫ�ֱ�����������ͻ
        LuaTable meta = luaEnv.NewTable();
        meta.Set("__index", luaEnv.Global);
        scriptEnv.SetMetaTable(meta);
        //��Ҳ��֪��ΪɶҪ������Dispose���ԭ���ģ�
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

        //lua��������gc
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
