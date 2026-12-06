using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEditor;
using System.IO;

public class LuaFileTailSetter
{
    static string luaFolderPath = "Assets/GameRes/LuaScripts/";

    [MenuItem("ABTools/ChangeLuaFileTailToTXT")]
    public static void ChangeLuaFileTailToTXT() {

        string[] filePaths = Directory.GetFiles(luaFolderPath);
        foreach (string path in filePaths) {
            if (Path.GetExtension(path) == ".lua")
            {
                File.Move(path, path + ".txt");
            }
        }
        string[] directoryPaths = Directory.GetDirectories(luaFolderPath);
        foreach (string path in directoryPaths)
        {
            ChangeNames(path);
        }
        AssetDatabase.Refresh();
    }

    private static void ChangeNames(string directoryName) {
        string[] filePaths = Directory.GetFiles(directoryName);
        foreach (string path in filePaths)
        {
            if (Path.GetExtension(path) == ".lua")
            {
                File.Move(path, path + ".txt");
            }
        }

        string[] directoryPaths = Directory.GetDirectories(directoryName);
        foreach (string path in directoryPaths)
        {
            ChangeNames(path);
        }
    }

    [MenuItem("ABTools/ClearTXTExtension")]
    public static void ClearLuaFileTXTExtension()
    {
        string[] filePaths = Directory.GetFiles(luaFolderPath);
        foreach (string path in filePaths)
        {
            if (Path.GetExtension(path) == ".txt")
            {
                //Debug.Log(path);
                //Debug.Log(Path.GetFileNameWithoutExtension(path));
                File.Move(path, luaFolderPath + Path.GetFileNameWithoutExtension(path));
            }
        }
        string[] directoryPaths = Directory.GetDirectories(luaFolderPath);
        foreach (string path in directoryPaths)
        {
            ClearTXTExtension(path);
        }
        AssetDatabase.Refresh();
    }

    private static void ClearTXTExtension(string directoryName)
    {
        string[] filePaths = Directory.GetFiles(directoryName);
        foreach (string path in filePaths)
        {
            string targetPath = directoryName + "/" + Path.GetFileNameWithoutExtension(path);
            if (Path.GetExtension(path) == ".txt")
            {
                if (File.Exists(targetPath))
                {
                    File.Delete(path);
                }
                else
                {
                    Debug.Log(path);
                    //Debug.Log( Path.GetFileNameWithoutExtension(path));
                    File.Move(path, targetPath);
                }
            }
        }

        string[] directoryPaths = Directory.GetDirectories(directoryName);
        foreach (string path in directoryPaths)
        {
            ClearTXTExtension(path);
        }
    }
}
