using System.Collections.Generic;
using UnityEngine;

/// <summary>
/// 一个 AssetBundle 的运行时记录：bundle 实例、引用计数、依赖、异步加载状态。
/// 由 AssetBundleManager 创建和维护，外部只读。
/// </summary>
public class AssetBundleInfo
{
    public string BundlePath { get; private set; }

    public AssetBundle Bundle { get; internal set; }

    /// <summary>引用计数：每个持有该 bundle 的 AssetLoader +1，每个依赖它的已加载 bundle +1。</summary>
    public int RefCount { get; internal set; }

    /// <summary>manifest 里的全部依赖（已拍平到叶子）。</summary>
    public List<AssetBundleInfo> Dependencies { get; private set; } = new List<AssetBundleInfo>();

    /// <summary>异步加载中的请求，加载完成后置空。</summary>
    internal AssetBundleCreateRequest CreateRequest;

    /// <summary>上一次加载失败（文件不存在等）。再次请求加载时会重试。</summary>
    internal bool LoadFailed;

    /// <summary>引用归零的时间（Time.realtimeSinceStartup），用于延迟卸载。</summary>
    internal float ZeroRefTime;

    /// <summary>从该 bundle 发起、尚未完成的 LoadAssetAsync，全部完成前不能卸载。</summary>
    internal List<AsyncOperation> PendingOps;

    /// <summary>等待 bundle（含依赖）就绪的回调。</summary>
    internal System.Action<AssetBundleInfo> OnReady;

    public bool IsLoaded { get { return Bundle != null; } }

    public bool IsLoading { get { return CreateRequest != null; } }

    /// <summary>自身加载结束（成功或失败）。</summary>
    public bool IsDone { get { return Bundle != null || LoadFailed; } }

    /// <summary>自身和所有依赖都加载结束，可以从中取资源。</summary>
    public bool IsReady
    {
        get
        {
            if (!IsDone)
            {
                return false;
            }
            for (int i = 0; i < Dependencies.Count; i++)
            {
                if (!Dependencies[i].IsDone)
                {
                    return false;
                }
            }
            return true;
        }
    }

    public AssetBundleInfo(string bundlePath)
    {
        BundlePath = bundlePath;
    }

    internal void AddPendingOp(AsyncOperation op)
    {
        if (op == null)
        {
            return;
        }
        if (PendingOps == null)
        {
            PendingOps = new List<AsyncOperation>();
        }
        PendingOps.Add(op);
    }

    internal bool HasPendingOps()
    {
        if (PendingOps == null)
        {
            return false;
        }
        for (int i = PendingOps.Count - 1; i >= 0; i--)
        {
            if (PendingOps[i].isDone)
            {
                PendingOps.RemoveAt(i);
            }
        }
        return PendingOps.Count > 0;
    }

    public override string ToString()
    {
        return string.Format("[AB {0} ref={1} loaded={2}]", BundlePath, RefCount, IsLoaded);
    }
}
