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


    public void Init(params object[] param)
    {
        ResManager.Instance.LoadAsset<GameObject>(path, (uiObj) => { OnUILoaded(uiObj, param); });
    }

    private void OnUILoaded(UnityEngine.Object uiObJ, params object[] param) {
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

    public virtual void OnInit()
    {

    }

    public virtual void OnShow(params object[] param)
    {

    }

    public virtual void OnClose(){

    }
}
