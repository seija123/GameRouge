using System.Collections;
using System.Collections.Generic;
using UnityEngine;

[CreateAssetMenu(menuName = "ABConfig/ABFoldersConfig")]
public class ABFoldersConfig : ScriptableObject
{
    public List<Object> folders = new List<Object>();

    public Object assetBundleMapFile = null;
}
