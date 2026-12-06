using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEditor;

public class ModelChanger
{
    [MenuItem("ModelChanger/ChangeAllMatToCartoon")]
    private static void ChangeAllMatToCartoon() {
        Renderer skinnedMeshRenderer = Selection.activeGameObject.GetComponentInChildren<Renderer>();
        string outPutPath = AssetDatabase.GetAssetPath(Selection.activeGameObject);
        outPutPath = GetFolderPathFromFilePath(outPutPath);

        List<Material> cartoonMats = new List<Material>();
        Material cartoonTemplate = AssetDatabase.LoadAssetAtPath<Material>("Assets/Editor/ModelTools/CartoonTemplate.mat");
        foreach (Material mat in skinnedMeshRenderer.sharedMaterials)
        {
            Material newCartoonMat = Object.Instantiate(cartoonTemplate);
            cartoonMats.Add(newCartoonMat);
            newCartoonMat.mainTexture = mat.mainTexture;
            AssetDatabase.CreateAsset(newCartoonMat, outPutPath + "/" + mat.name + "toCartoon.mat");
        }
        skinnedMeshRenderer.materials = cartoonMats.ToArray();
        AssetDatabase.SaveAssets();
    }

    private static string GetFolderPathFromFilePath(string filePath) {
        int removeStartIndex = filePath.LastIndexOf('/');
        return filePath.Remove(removeStartIndex);
    }
}
