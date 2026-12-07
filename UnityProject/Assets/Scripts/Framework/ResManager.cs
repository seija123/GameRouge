using System;
using System.Collections;
using System.Collections.Generic;
using System.IO;
using UnityEngine;
using UnityEngine.U2D;
using XLua;
#if UNITY_EDITOR
using UnityEditor;
#endif

/// <summary>
/// 资源管理器。所有加载接口都返回一个 AssetLoader，用完必须 Release()。
///
///   - Editor 下默认走 AssetDatabase（SimulateAssetBundleInEditor 打开后走 StreamingAssets 里的 bundle）。
///   - 打包后走 AssetBundle：abMapTable 把资源路径映射到 bundle 路径，bundle 由 AssetBundleManager
///     做引用计数，引用归零一段时间后自动卸载。
///
/// 同步接口（LoadAsset / LoadSprite ...）返回时资源已经可用；
/// 异步接口（LoadAssetAsync）在之后的 Update 里按每帧 MaxInvokePerFrame 个派发回调。
///
/// 关于资源打包的问题，后续打算上架steam，具体更新流程未可知，现在暂时都先用 StreamingAssets 进行打包。
/// </summary>
[LuaCallCSharp]
public class ResManager : UnitySingleton<ResManager>
{
    /// <summary>每帧最多派发多少个异步加载回调，防止一帧内回调过多卡顿。</summary>
    public static int MaxInvokePerFrame = 30;

    const string SimulateAssetBundleKey = "ResManager.SimulateAssetBundleInEditor";

    /// <summary>
    /// Editor 下是否也走 AssetBundle（需要先 ABTools 打包并拷贝到 StreamingAssets）。
    /// 打包后恒为 false。成员在所有平台都存在，避免 xLua 生成的 Wrap 在打包时引用不到。
    /// </summary>
    public static bool SimulateAssetBundleInEditor
    {
        get
        {
#if UNITY_EDITOR
            return EditorPrefs.GetBool(SimulateAssetBundleKey, false);
#else
            return false;
#endif
        }
        set
        {
#if UNITY_EDITOR
            EditorPrefs.SetBool(SimulateAssetBundleKey, value);
#endif
        }
    }

    /// <summary>打包后恒为 true；Editor 下由 SimulateAssetBundleInEditor 决定。</summary>
    public static bool UseAssetBundle
    {
        get
        {
#if UNITY_EDITOR
            return SimulateAssetBundleInEditor;
#else
            return true;
#endif
        }
    }

    /// <summary>ResManager 是否还活着（退出 / 销毁后为 false，此时 Release 不再访问单例）。</summary>
    public static bool IsAlive { get; private set; }

    bool inited;

    const string ManifestBundleName = "AssetBundle";
    const string ABMapBundlePath = "assets/editor/assetbundletools/config/abmaptable.txt.assetbundle";
    const string ABMapAssetPath = "Assets/Editor/AssetBundleTools/Config/abMapTable.txt";

    AssetBundleManifest manifest;
    AssetBundle manifestBundle;
    AssetBundle abMapBundle;

    readonly Dictionary<string, string> assetNameToBundleNameMap = new Dictionary<string, string>();

    readonly AssetBundleManager bundleManager = new AssetBundleManager();

    struct PendingInvoke
    {
        public AssetLoader Loader;
        public int Generation;
    }

    readonly List<PendingInvoke> invokeQueue = new List<PendingInvoke>();

    string absolutePath = Application.streamingAssetsPath;

    public AssetBundleManager BundleManager { get { return bundleManager; } }

    #region 初始化

    public override void Awake()
    {
        base.Awake();
        IsAlive = true;
    }

    public IEnumerator InitCoroutine()
    {
        EnsureInit();
        yield return null;
    }

    /// <summary>
    /// 同步初始化（manifest + 资源映射表）。只会执行一次。
    /// 加载接口内部也会调用它，所以即使有脚本在 InitCoroutine 之前就开始加载（比如 LuaMgr.Awake）也没问题。
    /// </summary>
    public void EnsureInit()
    {
        if (inited)
        {
            return;
        }
        inited = true;

        if (!UseAssetBundle)
        {
            return;
        }

        Debug.Log("[ResManager] init with AssetBundle, root: " + absolutePath);
        LoadABManifest();
        LoadABMap();
        bundleManager.Init(manifest, absolutePath);
        Debug.Log("[ResManager] init done, assets: " + assetNameToBundleNameMap.Count);
    }

    private void LoadABManifest()
    {
        manifestBundle = AssetBundle.LoadFromFile(Path.Combine(absolutePath, ManifestBundleName));
        if (manifestBundle != null)
        {
            manifest = manifestBundle.LoadAsset<AssetBundleManifest>("assetbundlemanifest");
        }
        else
        {
            Debug.LogError("[ResManager] load manifest failed: " + Path.Combine(absolutePath, ManifestBundleName));
        }
    }

    private void LoadABMap()
    {
        abMapBundle = AssetBundle.LoadFromFile(Path.Combine(absolutePath, ABMapBundlePath));
        if (abMapBundle != null)
        {
            TextAsset ta = abMapBundle.LoadAsset<TextAsset>(ABMapAssetPath);
            string[] allLine = ta.text.Split('\n');
            assetNameToBundleNameMap.Clear();
            for (int i = 0; i < allLine.Length; i++)
            {
                string line = allLine[i].Replace("\r", "");
                if (string.IsNullOrEmpty(line))
                {
                    continue;
                }
                string[] allStr = line.Split('￥');
                if (allStr.Length < 2)
                {
                    continue;
                }
                assetNameToBundleNameMap[allStr[0]] = allStr[1];
            }
            // 映射表读完就没用了，bundle 本身可以卸掉。
            abMapBundle.Unload(true);
            abMapBundle = null;
        }
        else
        {
            Debug.LogError("[ResManager] load abMapTable failed: " + Path.Combine(absolutePath, ABMapBundlePath));
        }
    }

    #endregion

    #region 对外接口（C#）

    /// <summary>同步加载，返回时 loader.TAsset 已可用（失败为 null）。</summary>
    public AssetLoader<T> LoadAsset<T>(string path) where T : UnityEngine.Object
    {
        AssetLoader<T> loader = new AssetLoader<T>();
        loader.Start(path, false, null);
        return loader;
    }

    /// <summary>异步加载，完成后回调。</summary>
    public AssetLoader<T> LoadAssetAsync<T>(string path, AssetLoader.OnCompleted onCompleted) where T : UnityEngine.Object
    {
        AssetLoader<T> loader = new AssetLoader<T>();
        loader.Start(path, true, onCompleted);
        return loader;
    }

    #endregion

    #region 对外接口（Lua 也会用的非泛型版本）

    /// <summary>同步加载，类型为 UnityEngine.Object（prefab 得到 GameObject，png 得到 Texture2D，wav 得到 AudioClip）。</summary>
    public AssetLoader LoadAsset(string path)
    {
        AssetLoader loader = new AssetLoader();
        loader.Start(path, false, null);
        return loader;
    }

    /// <summary>异步加载，类型为 UnityEngine.Object。</summary>
    public AssetLoader LoadAssetAsync(string path, AssetLoader.OnCompleted onCompleted)
    {
        AssetLoader loader = new AssetLoader();
        loader.Start(path, true, onCompleted);
        return loader;
    }

    /// <summary>同步加载 Sprite（png 必须指定 Sprite 类型，否则拿到的是 Texture2D）。</summary>
    public AssetLoader<Sprite> LoadSprite(string path)
    {
        return LoadAsset<Sprite>(path);
    }

    /// <summary>同步加载图集，之后用 loader.Asset:GetSprite(name) 取图。</summary>
    public AssetLoader<SpriteAtlas> LoadSpriteAtlas(string path)
    {
        return LoadAsset<SpriteAtlas>(path);
    }

    /// <summary>同步加载 TextAsset。</summary>
    public AssetLoader<TextAsset> LoadText(string path)
    {
        return LoadAsset<TextAsset>(path);
    }

    /// <summary>立刻卸载所有引用为 0 的 bundle（不等 UnloadDelay）。</summary>
    public int UnloadUnusedBundles()
    {
        return bundleManager.UnloadUnused(true);
    }

    /// <summary>卸载没人引用的资源（Resources.UnloadUnusedAssets），切场景 / 切游戏模式时可以调一次。</summary>
    public void UnloadUnusedAssets()
    {
        bundleManager.UnloadUnused(true);
        Resources.UnloadUnusedAssets();
    }

    public bool HasAsset(string path)
    {
        if (!UseAssetBundle)
        {
#if UNITY_EDITOR
            return !string.IsNullOrEmpty(AssetDatabase.AssetPathToGUID(path));
#else
            return false;
#endif
        }
        EnsureInit();
        return assetNameToBundleNameMap.ContainsKey(path);
    }

    public string GetBundlePath(string assetPath)
    {
        EnsureInit();
        string bundlePath;
        assetNameToBundleNameMap.TryGetValue(assetPath, out bundlePath);
        return bundlePath;
    }

    public string DumpBundleState()
    {
        return bundleManager.DumpState();
    }

    #endregion

    #region AssetLoader 调用

    internal void StartLoad(AssetLoader loader, bool async)
    {
        int generation = loader.Generation;
        string path = loader.AssetPath;

        if (string.IsNullOrEmpty(path))
        {
            Fail(loader, generation, async, "asset path is empty");
            return;
        }

        if (!UseAssetBundle)
        {
#if UNITY_EDITOR
            UnityEngine.Object obj = AssetDatabase.LoadAssetAtPath(path, loader.AssetType);
            if (obj == null)
            {
                Fail(loader, generation, async, "asset not found in AssetDatabase: " + path);
            }
            else
            {
                Succeed(loader, generation, async, obj);
            }
#else
            Fail(loader, generation, async, "UseAssetBundle is false outside editor");
#endif
            return;
        }

        EnsureInit();

        string bundlePath;
        if (!assetNameToBundleNameMap.TryGetValue(path, out bundlePath))
        {
            Fail(loader, generation, async, "asset is not in abMapTable: " + path);
            return;
        }

        // 先持有引用，避免加载过程中 bundle 被卸掉。
        AssetBundleInfo info = bundleManager.GetOrCreate(bundlePath);
        bundleManager.Retain(info);
        loader.AttachBundle(info);

        if (!async)
        {
            bundleManager.LoadSync(bundlePath);
            if (info.Bundle == null)
            {
                Fail(loader, generation, false, "load bundle failed: " + bundlePath);
                return;
            }
            UnityEngine.Object obj = info.Bundle.LoadAsset(path, loader.AssetType);
            if (obj == null)
            {
                Fail(loader, generation, false, "asset not found in bundle " + bundlePath + ": " + path);
            }
            else
            {
                Succeed(loader, generation, false, obj);
            }
            return;
        }

        bundleManager.LoadAsync(bundlePath, readyInfo =>
        {
            if (loader.Generation != generation)
            {
                // 已经 Release 了。
                return;
            }
            if (readyInfo.Bundle == null)
            {
                Fail(loader, generation, true, "load bundle failed: " + bundlePath);
                return;
            }
            AssetBundleRequest request = readyInfo.Bundle.LoadAssetAsync(path, loader.AssetType);
            readyInfo.AddPendingOp(request);
            request.completed += op =>
            {
                if (loader.Generation != generation)
                {
                    return;
                }
                if (request.asset == null)
                {
                    Fail(loader, generation, true, "asset not found in bundle " + bundlePath + ": " + path);
                }
                else
                {
                    Succeed(loader, generation, true, request.asset);
                }
            };
        });
    }

    internal void ReleaseBundle(AssetBundleInfo info)
    {
        bundleManager.Release(info);
    }

    void Succeed(AssetLoader loader, int generation, bool async, UnityEngine.Object obj)
    {
        loader.SetResult(obj, null);
        Finish(loader, generation, async);
    }

    void Fail(AssetLoader loader, int generation, bool async, string error)
    {
        Debug.LogError("[ResManager] " + error);
        loader.SetResult(null, error);
        Finish(loader, generation, async);
    }

    void Finish(AssetLoader loader, int generation, bool async)
    {
        if (async)
        {
            invokeQueue.Add(new PendingInvoke { Loader = loader, Generation = generation });
        }
        else
        {
            loader.InvokeCallback();
        }
    }

    #endregion

    void OnDestroy()
    {
        IsAlive = false;
    }

    void OnApplicationQuit()
    {
        IsAlive = false;
    }

    void Update()
    {
        bundleManager.Update();

        if (invokeQueue.Count == 0)
        {
            return;
        }

        int count = Mathf.Min(MaxInvokePerFrame, invokeQueue.Count);
        for (int i = 0; i < count; i++)
        {
            PendingInvoke pending = invokeQueue[i];
            if (pending.Loader.Generation != pending.Generation)
            {
                // 回调前被 Release 了，丢弃。
                continue;
            }
            pending.Loader.InvokeCallback();
        }
        invokeQueue.RemoveRange(0, count);
    }
}
