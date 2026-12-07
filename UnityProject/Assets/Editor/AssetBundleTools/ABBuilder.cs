using UnityEditor;
using System.Text;
using System.IO;
using System;
using UnityEngine;

//���ڰ汾���Ȱ����е�ab�����س�����Ȼ���¼�����ʲ���ab��ӳ�����ÿ��ֱ�ӻ�ȡ��Ӧ��ab�����м��ؾͺ��ˡ�
//��������Ϸ�ڵ�ab�����أ�����е�㸴�ӡ��������߼��ű����ʲ���ȫ�����źõģ�һ��Ҳ��ÿ���ؿ���Ҫ�õ��ļ��ض�Ӧ��ab����
//�е㸴�ӻ�����ֱ����resourcesѽ�������ˣ�����

public class ABBuilder : EditorWindow
{
    public static string outPutPath = "AssetBundle";

    //[MenuItem("ABTools/ABBuilder")]
    public static void OpenABBuilder()
    {
        CreateWindow<ABBuilder>();
    }

    private static void GenerateABName() {
        ABFoldersConfig folderConfig = AssetDatabase.LoadAssetAtPath<ABFoldersConfig>("Assets/Editor/AssetBundleTools/Config/AB Folders Config.asset");
        int count = folderConfig.folders.Count;

        for (int i = 0; i < count; i++)
        {
            EditorUtility.DisplayProgressBar("����AB����", "", (float)1/count * i);

            string assetPath = AssetDatabase.GetAssetPath(folderConfig.folders[i]);
            var ai = AssetImporter.GetAtPath(assetPath);
            ai.assetBundleName = assetPath + ".assetbundle";
            ai.SaveAndReimport();
        }

        string abMapAssetPath = AssetDatabase.GetAssetPath(folderConfig.assetBundleMapFile);

        if (abMapAssetPath == null) {
            throw new Exception("assetBundleMapFile is null");
        }
            
        var a = AssetImporter.GetAtPath(abMapAssetPath);
        a.assetBundleName = abMapAssetPath + ".assetbundle";
        a.SaveAndReimport();

        AssetDatabase.Refresh();
        EditorUtility.ClearProgressBar();

    }

    private static void GetAllAssetName(StringBuilder sb, string folderPath, string bundlePath)
    {
        foreach (var item in Directory.GetFiles(folderPath))
        {
            if (item.Contains(".meta"))
            {
                continue;
            }
            //ͳһasset·���ĸ�ʽ��
            string assetName = item.Replace("\\", "/");
            //bundlePath.ToLower() ���ð�׿��ȡab��ʱֻ��Сд��ȡ��������Ȼ�ᱨ������ȡ������Windows�༭��ģʽ���ƺ�û��������ơ�
            sb.AppendLine(assetName + "￥" + bundlePath.ToLower() + ".assetbundle");
        }

        foreach (var item in Directory.GetDirectories(folderPath))
        {
            GetAllAssetName(sb, item, bundlePath);
        }

    }

    private static string GenerateAssetMapData(ABFoldersConfig folderConfig) {
        //ABFoldersConfig folderConfig = AssetDatabase.LoadAssetAtPath<ABFoldersConfig>("Assets/Editor/AssetBundleTools/Config/AB Folders Config.asset");

        int count = folderConfig.folders.Count;

        StringBuilder sb = new StringBuilder();

        for (int i = 0; i < count; i++)
        {
            EditorUtility.DisplayProgressBar("����AB����", "", (float)1 / count);

            string bundlePath = AssetDatabase.GetAssetPath(folderConfig.folders[i]);
            GetAllAssetName(sb, bundlePath, bundlePath);
        }

        
        EditorUtility.ClearProgressBar();
        return sb.ToString();
    }

    [MenuItem("ABTools/BuildAssetBundle")]
    public static void BuildAssetBundle() {

        CheckAndCorrectOutPutFolder();

        GenerateABName();

        BuildPipeline.BuildAssetBundles(outPutPath, BuildAssetBundleOptions.None, EditorUserBuildSettings.activeBuildTarget);
    }

    [MenuItem("ABTools/GenerateABMap")]
    public static void GenerateABMap() {
        ABFoldersConfig folderConfig = AssetDatabase.LoadAssetAtPath<ABFoldersConfig>("Assets/Editor/AssetBundleTools/Config/AB Folders Config.asset");

        string assetMapData = GenerateAssetMapData(folderConfig);
        SaveDataToFile("Assets/Editor/AssetBundleTools/Config/abMapTable.txt", assetMapData);

        AssetDatabase.Refresh();
    }

    private static void SaveDataToFile(string path, string data) { 
        StreamWriter writer = new StreamWriter(path);
        writer.Write(data);
        writer.Flush();
        writer.Close();
    }

    private static void CheckAndCorrectOutPutFolder() {
        if (!Directory.Exists(outPutPath))
        {
            Directory.CreateDirectory(outPutPath);
        }
    }

    const string SimulateMenu = "ABTools/Simulate AssetBundle In Editor";

    //勾上后 Editor 里 ResManager 也走 StreamingAssets 下的 bundle（需要先 Build + CopyToStreamingAsset）。
    [MenuItem(SimulateMenu)]
    private static void ToggleSimulateAssetBundle()
    {
        ResManager.SimulateAssetBundleInEditor = !ResManager.SimulateAssetBundleInEditor;
    }

    [MenuItem(SimulateMenu, true)]
    private static bool ToggleSimulateAssetBundleValidate()
    {
        Menu.SetChecked(SimulateMenu, ResManager.SimulateAssetBundleInEditor);
        return true;
    }

    [MenuItem("ABTools/CopyToStreamingAsset")]
    private static void CopyToStreamingAsset()
    {
        Debug.Log("Copy!!!!");
        //Path.Combine�ڶ��������һ��/����·������ֱ�ӷ����˵ڶ���������
        string streamingAssetPath = Application.streamingAssetsPath;//Path.Combine(Application.streamingAssetsPath, "assets");
        Debug.Log(streamingAssetPath);
        if (Directory.Exists(streamingAssetPath)) { 
            Directory.Delete(streamingAssetPath, true);
        }
        //Directory.CreateDirectory(streamingAssetPath);
        Directory.Move(outPutPath, streamingAssetPath);
        AssetDatabase.Refresh();
    }

}
