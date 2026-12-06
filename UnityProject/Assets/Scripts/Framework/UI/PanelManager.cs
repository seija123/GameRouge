using System.Collections;
using System.Collections.Generic;
using UnityEngine;

public static class PanelManager
{
    public enum Layer{
        Panel,
        Tip,
    };

    private static Dictionary<Layer, Transform> Layers = new Dictionary<Layer, Transform>();

    private static Dictionary<string, BasePanel> panels = new Dictionary<string, BasePanel>();

    private static Transform uiRoot;

    public static void Init(){
        uiRoot = Object.Instantiate(Resources.Load<GameObject>("UIRoot")).transform;
        Transform Panel = uiRoot.Find("Panel");
        Transform Tip = uiRoot.Find("Tip");

        Layers.Add(Layer.Panel, Panel);
        Layers.Add(Layer.Tip, Tip);
    }

    public static T Open<T>(params object[] param) where T: BasePanel 
    {
        string name = typeof(T).ToString();
        if(panels.ContainsKey(name))
        {
            Debug.Log(string.Format("UI {0} already opened", name));
            return null;
        }

        T panel = uiRoot.gameObject.AddComponent<T>();
        panel.OnInit();
        panel.Init(param);

        panel.onUILoaded = OnUILoaded;
        panels.Add(name, panel);
        return panel;
    }

    public static void OnUILoaded(BasePanel panel) {
        Transform layer = Layers[panel.layer];
        panel.skin.transform.SetParent(layer);
    }

    public static void Close(string name){

        if(!panels.ContainsKey(name)){
            Debug.Log(string.Format("UI {0} is not opened", name));
            return;
        }

        BasePanel panel = panels[name];
        panel.OnClose();
        panels.Remove(name);

        GameObject.Destroy(panel.skin);
        GameObject.Destroy(panel);

    }

    


}
