using System;
using System.Collections;
using System.Collections.Generic;
using UnityEngine;

public class BasePanel : MonoBehaviour
{
    public string path;

    public GameObject skin;

    public PanelManager.Layer layer = PanelManager.Layer.Panel;

    public Action<BasePanel> onUILoaded = null;

    protected Dictionary<string, GameObject> uiNodes = new Dictionary<string, GameObject>();

    //UI prefab 的 loader，面板销毁时释放。
    private AssetLoader<GameObject> uiLoader;

    public void Init(params object[] param)
    {
        if (uiLoader != null)
        {
            uiLoader.Release();
        }
        uiLoader = ResManager.Instance.LoadAssetAsync<GameObject>(path, (loader) => { OnUILoaded(loader.Asset, param); });
    }

    private void OnUILoaded(UnityEngine.Object uiObJ, params object[] param) {
        if (uiObJ == null)
        {
            Debug.LogError("[BasePanel] load ui failed: " + path);
            return;
        }
        skin = Instantiate(uiObJ as GameObject);
        GetAllUINodes(skin, "");
        OnShow(param);
        onUILoaded?.Invoke(this);
    }

    private void GetAllUINodes(GameObject node, string nodeName) {

        if (node != skin) {
            nodeName = string.IsNullOrEmpty(nodeName) ? node.name : nodeName + "/" + node.name;
            uiNodes.Add(nodeName, node);
            //Debug.Log(nodeName);
        }


        for (int i = 0; i < node.transform.childCount; i++)
        {
            GetAllUINodes(node.transform.GetChild(i).gameObject, nodeName);
        }


    }

    public void Close(){
        string uiName = this.GetType().ToString();
        PanelManager.Close(uiName);
    }

    private void OnDestroy()
    {
        if (uiLoader != null)
        {
            uiLoader.Release();
            uiLoader = null;
        }
    }

    public virtual void OnInit()
    {

    }

    public virtual void OnShow(params object[] param)
    {

    }

    public virtual void OnClose(){

    }
}
