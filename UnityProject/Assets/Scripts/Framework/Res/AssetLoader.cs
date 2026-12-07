using System;
using UnityEngine;
using XLua;

/// <summary>
/// 一次资源加载的句柄（对应参考项目里的 ResourceRequest）。
///
/// 用法：
///   var loader = ResManager.Instance.LoadAsset&lt;GameObject&gt;(path);          // 同步，返回时 Asset 已可用
///   var loader = ResManager.Instance.LoadAssetAsync&lt;GameObject&gt;(path, l => { ... });  // 异步
///   ...
///   loader.Release();   // 不再使用这个资源时释放，bundle 引用 -1
///
/// 一个 loader 对它所在的 bundle 持有一个引用。持有 loader 期间资源（以及由它实例化出来的对象所依赖的
/// mesh / material / texture）都保证可用；Release 之后不要再使用 Asset。
///
/// Lua 侧：CS.ResManager.Instance:LoadAsset(path) 返回的也是这个对象，通过 loader.Asset 取资源，
/// loader:Release() 释放。
/// </summary>
[LuaCallCSharp]
public class AssetLoader : IDisposable
{
    [CSharpCallLua]
    public delegate void OnCompleted(AssetLoader loader);

    public string AssetPath { get; internal set; }

    /// <summary>要加载的资源类型，默认 UnityEngine.Object。</summary>
    public Type AssetType { get; internal set; }

    public UnityEngine.Object Asset { get { return _asset; } }

    /// <summary>加载结束（成功或失败）。</summary>
    public bool IsDone { get { return _isDone; } }

    /// <summary>已经 Start 且尚未结束。</summary>
    public bool IsWorking { get { return _started && !_isDone; } }

    public bool IsFailed { get { return _error != null; } }

    public string Error { get { return _error; } }

    /// <summary>所在的 bundle，Editor 模式（AssetDatabase）下为 null。</summary>
    public AssetBundleInfo BundleInfo { get { return _bundleInfo; } }

    /// <summary>加载完成回调，同步加载时在 Start 返回前触发，异步加载时在之后某一帧的 Update 中触发。</summary>
    public OnCompleted CompleteCallback;

    protected UnityEngine.Object _asset;
    string _error;
    bool _started;
    bool _isDone;
    AssetBundleInfo _bundleInfo;

    /// <summary>每次 Start / Release 递增，用来丢弃已经过期的异步结果。</summary>
    internal int Generation;

    public AssetLoader()
    {
        AssetType = typeof(UnityEngine.Object);
    }

    public AssetLoader(Type assetType)
    {
        AssetType = assetType ?? typeof(UnityEngine.Object);
    }

    #region 加载

    /// <summary>同步加载。</summary>
    public void Start(string path)
    {
        Start(path, false, null);
    }

    /// <summary>异步加载。</summary>
    public void Start(string path, OnCompleted onCompleted)
    {
        Start(path, true, onCompleted);
    }

    public void Start(string path, bool async, OnCompleted onCompleted)
    {
        // 重复 Start 时先把上一次的引用释放掉。
        Release();
        AssetPath = path;
        CompleteCallback = onCompleted;
        _started = true;
        ResManager.Instance.StartLoad(this, async);
    }

    /// <summary>
    /// 释放：bundle 引用 -1、清空资源和回调。未完成的异步加载结果会被丢弃（不会再回调）。
    /// 可以重复调用。
    /// </summary>
    public void Release()
    {
        Generation++;
        if (_bundleInfo != null)
        {
            AssetBundleInfo info = _bundleInfo;
            _bundleInfo = null;
            // 退出 / 场景销毁阶段 ResManager 可能已经没了，这时不要再去碰单例（会重新创建对象）。
            if (ResManager.IsAlive)
            {
                ResManager.Instance.ReleaseBundle(info);
            }
        }
        _asset = null;
        _error = null;
        _started = false;
        _isDone = false;
        CompleteCallback = null;
    }

    public void Dispose()
    {
        Release();
    }

    #endregion

    #region ResManager 内部使用

    internal void AttachBundle(AssetBundleInfo info)
    {
        _bundleInfo = info;
    }

    internal void SetResult(UnityEngine.Object asset, string error)
    {
        _asset = asset;
        _error = error;
        _isDone = true;
    }

    internal void InvokeCallback()
    {
        OnCompleted callback = CompleteCallback;
        if (callback != null)
        {
            try
            {
                callback(this);
            }
            catch (Exception e)
            {
                Debug.LogException(e);
            }
        }
    }

    #endregion

    public override string ToString()
    {
        return string.Format("[AssetLoader {0} done={1} failed={2}]", AssetPath, _isDone, IsFailed);
    }
}

/// <summary>带类型的 loader，TAsset 直接拿到目标类型。</summary>
public class AssetLoader<T> : AssetLoader where T : UnityEngine.Object
{
    public AssetLoader() : base(typeof(T))
    {
    }

    public T TAsset { get { return _asset as T; } }
}
