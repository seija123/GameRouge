using System;
using System.Collections.Generic;
using System.IO;
using UnityEngine;

/// <summary>
/// AssetBundle 的加载 / 引用计数 / 卸载。
///
/// 引用规则：
///   - 每个 AssetLoader 在开始加载时对目标 bundle Retain 一次，Release() 时 Release 一次。
///   - bundle 自身加载成功后对它的所有依赖 Retain 一次，卸载时 Release 一次。
///   - 引用归零的 bundle 进入待卸载列表，超过 UnloadDelay 秒仍无人使用、且没有进行中的异步操作时，
///     调用 AssetBundle.Unload(UnloadAllLoadedObjects) 真正卸载。
///
/// 同步 / 异步可以混用：同一个 bundle 正在异步加载时又被同步请求，会直接访问 CreateRequest.assetBundle
/// 强制完成，不会触发 Unity 的重复加载报错。
/// </summary>
public class AssetBundleManager
{
    /// <summary>引用归零后保留多少秒再卸载，避免反复加载同一个 bundle。</summary>
    public static float UnloadDelay = 5f;

    /// <summary>卸载 bundle 时是否连同已加载出来的资源一起销毁（AssetBundle.Unload 的参数）。</summary>
    public static bool UnloadAllLoadedObjects = true;

    /// <summary>多久检查一次待卸载列表。</summary>
    public static float UnloadCheckInterval = 0.5f;

    public static bool LogEnabled = false;

    AssetBundleManifest _manifest;
    string _rootPath;

    readonly Dictionary<string, AssetBundleInfo> _bundles = new Dictionary<string, AssetBundleInfo>();
    readonly List<AssetBundleInfo> _loading = new List<AssetBundleInfo>();
    readonly List<AssetBundleInfo> _waitingReady = new List<AssetBundleInfo>();
    readonly List<AssetBundleInfo> _zeroRef = new List<AssetBundleInfo>();
    readonly List<AssetBundleInfo> _readyCache = new List<AssetBundleInfo>();

    float _nextUnloadCheckTime;

    static readonly string[] EmptyDependencies = new string[0];

    public bool IsInited { get { return _manifest != null; } }

    public IEnumerable<AssetBundleInfo> AllBundles { get { return _bundles.Values; } }

    public void Init(AssetBundleManifest manifest, string rootPath)
    {
        _manifest = manifest;
        _rootPath = rootPath;
    }

    #region 查询

    public AssetBundleInfo GetOrCreate(string bundlePath)
    {
        AssetBundleInfo info;
        if (_bundles.TryGetValue(bundlePath, out info))
        {
            return info;
        }

        info = new AssetBundleInfo(bundlePath);
        _bundles[bundlePath] = info;

        string[] dependencies = _manifest != null ? _manifest.GetAllDependencies(bundlePath) : EmptyDependencies;
        for (int i = 0; i < dependencies.Length; i++)
        {
            if (dependencies[i] == bundlePath)
            {
                continue;
            }
            info.Dependencies.Add(GetOrCreate(dependencies[i]));
        }
        return info;
    }

    public AssetBundleInfo Get(string bundlePath)
    {
        AssetBundleInfo info;
        _bundles.TryGetValue(bundlePath, out info);
        return info;
    }

    #endregion

    #region 加载

    /// <summary>同步加载 bundle 及其依赖。失败时返回的 info.Bundle 为 null。</summary>
    public AssetBundleInfo LoadSync(string bundlePath)
    {
        AssetBundleInfo info = GetOrCreate(bundlePath);
        for (int i = 0; i < info.Dependencies.Count; i++)
        {
            EnsureLoadedSync(info.Dependencies[i]);
        }
        EnsureLoadedSync(info);
        return info;
    }

    /// <summary>
    /// 异步加载 bundle 及其依赖，全部就绪后回调（失败也会回调，通过 info.Bundle 判断）。
    /// 如果已经就绪会立即回调。
    /// </summary>
    public AssetBundleInfo LoadAsync(string bundlePath, Action<AssetBundleInfo> onReady)
    {
        AssetBundleInfo info = GetOrCreate(bundlePath);
        if (info.IsReady)
        {
            if (onReady != null)
            {
                onReady(info);
            }
            return info;
        }

        if (onReady != null)
        {
            info.OnReady += onReady;
        }
        if (!_waitingReady.Contains(info))
        {
            _waitingReady.Add(info);
        }

        for (int i = 0; i < info.Dependencies.Count; i++)
        {
            StartCreateRequest(info.Dependencies[i]);
        }
        StartCreateRequest(info);
        return info;
    }

    void EnsureLoadedSync(AssetBundleInfo info)
    {
        if (info.IsLoaded)
        {
            return;
        }

        AssetBundle bundle;
        if (info.CreateRequest != null)
        {
            // 正在异步加载，访问 assetBundle 会阻塞直到完成。
            bundle = info.CreateRequest.assetBundle;
        }
        else
        {
            string fullPath = Path.Combine(_rootPath, info.BundlePath);
            bundle = AssetBundle.LoadFromFile(fullPath);
        }
        OnBundleCreated(info, bundle);
    }

    void StartCreateRequest(AssetBundleInfo info)
    {
        if (info.IsLoaded || info.IsLoading)
        {
            return;
        }
        info.LoadFailed = false;
        string fullPath = Path.Combine(_rootPath, info.BundlePath);
        info.CreateRequest = AssetBundle.LoadFromFileAsync(fullPath);
        if (info.CreateRequest == null)
        {
            OnBundleCreated(info, null);
            return;
        }
        _loading.Add(info);
        if (LogEnabled)
        {
            Debug.Log("[AssetBundleManager] start load " + info.BundlePath);
        }
    }

    void OnBundleCreated(AssetBundleInfo info, AssetBundle bundle)
    {
        info.CreateRequest = null;
        _loading.Remove(info);

        if (bundle == null)
        {
            info.LoadFailed = true;
            Debug.LogError("[AssetBundleManager] load bundle failed: " + Path.Combine(_rootPath, info.BundlePath));
            return;
        }

        info.LoadFailed = false;
        info.Bundle = bundle;
        // bundle 持有它的依赖。
        for (int i = 0; i < info.Dependencies.Count; i++)
        {
            Retain(info.Dependencies[i]);
        }
        if (LogEnabled)
        {
            Debug.Log("[AssetBundleManager] loaded " + info.BundlePath);
        }
    }

    #endregion

    #region 引用计数

    public void Retain(AssetBundleInfo info)
    {
        if (info == null)
        {
            return;
        }
        info.RefCount++;
    }

    public void Release(AssetBundleInfo info)
    {
        if (info == null)
        {
            return;
        }
        info.RefCount--;
        if (info.RefCount < 0)
        {
            Debug.LogError("[AssetBundleManager] ref count < 0: " + info.BundlePath);
            info.RefCount = 0;
        }
        if (info.RefCount == 0)
        {
            info.ZeroRefTime = Time.realtimeSinceStartup;
            if (!_zeroRef.Contains(info))
            {
                _zeroRef.Add(info);
            }
        }
    }

    #endregion

    #region 卸载

    bool CanUnload(AssetBundleInfo info)
    {
        if (info.RefCount > 0)
        {
            return false;
        }
        if (info.IsLoading)
        {
            return false;
        }
        if (info.HasPendingOps())
        {
            return false;
        }
        return true;
    }

    /// <summary>
    /// 卸载所有引用为 0 的 bundle。force 为 true 时忽略 UnloadDelay。
    /// 返回卸载的数量。
    /// </summary>
    public int UnloadUnused(bool force)
    {
        int total = 0;
        float now = Time.realtimeSinceStartup;
        bool unloadedAny;
        do
        {
            unloadedAny = false;
            for (int i = _zeroRef.Count - 1; i >= 0; i--)
            {
                AssetBundleInfo info = _zeroRef[i];
                if (info.RefCount > 0)
                {
                    _zeroRef.RemoveAt(i);
                    continue;
                }
                if (!force && now - info.ZeroRefTime < UnloadDelay)
                {
                    continue;
                }
                if (!CanUnload(info))
                {
                    continue;
                }
                _zeroRef.RemoveAt(i);
                DoUnload(info);
                unloadedAny = true;
                total++;
            }
            // 卸载 bundle 会释放依赖，依赖可能也归零了；force 时一次清干净。
        } while (force && unloadedAny);
        return total;
    }

    void DoUnload(AssetBundleInfo info)
    {
        if (info.Bundle != null)
        {
            if (LogEnabled)
            {
                Debug.Log("[AssetBundleManager] unload " + info.BundlePath);
            }
            info.Bundle.Unload(UnloadAllLoadedObjects);
            info.Bundle = null;
            for (int i = 0; i < info.Dependencies.Count; i++)
            {
                Release(info.Dependencies[i]);
            }
        }
        info.LoadFailed = false;
        info.PendingOps = null;
        info.OnReady = null;
        _waitingReady.Remove(info);
    }

    #endregion

    public void Update()
    {
        // 1. 轮询异步加载请求
        for (int i = _loading.Count - 1; i >= 0; i--)
        {
            AssetBundleInfo info = _loading[i];
            if (info.CreateRequest == null)
            {
                _loading.RemoveAt(i);
                continue;
            }
            if (info.CreateRequest.isDone)
            {
                OnBundleCreated(info, info.CreateRequest.assetBundle);
            }
        }

        // 2. 自身和依赖都就绪的，派发回调
        if (_waitingReady.Count > 0)
        {
            _readyCache.Clear();
            for (int i = _waitingReady.Count - 1; i >= 0; i--)
            {
                AssetBundleInfo info = _waitingReady[i];
                if (info.IsReady)
                {
                    _waitingReady.RemoveAt(i);
                    _readyCache.Add(info);
                }
            }
            for (int i = 0; i < _readyCache.Count; i++)
            {
                AssetBundleInfo info = _readyCache[i];
                Action<AssetBundleInfo> callback = info.OnReady;
                info.OnReady = null;
                if (callback != null)
                {
                    callback(info);
                }
            }
            _readyCache.Clear();
        }

        // 3. 定期清理引用归零的 bundle
        if (_zeroRef.Count > 0 && Time.realtimeSinceStartup >= _nextUnloadCheckTime)
        {
            _nextUnloadCheckTime = Time.realtimeSinceStartup + UnloadCheckInterval;
            UnloadUnused(false);
        }
    }

    public string DumpState()
    {
        System.Text.StringBuilder sb = new System.Text.StringBuilder();
        sb.AppendLine("AssetBundles:");
        foreach (KeyValuePair<string, AssetBundleInfo> pair in _bundles)
        {
            sb.AppendLine("  " + pair.Value.ToString());
        }
        return sb.ToString();
    }
}
