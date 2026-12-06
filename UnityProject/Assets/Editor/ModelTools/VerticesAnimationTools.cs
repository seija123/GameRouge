using UnityEngine;
using UnityEditor;
using System.IO;
using UnityEditor.Animations;
using UnityEngine.Rendering;

public class AnimClip2Tex : EditorWindow
{

    const string OutPutDir = "Assets/RoleAssets/clip";

    public static bool UseMsg = true;

    [MenuItem("Tools/动画渲染到纹理")]
    private static void OpenWindow()
    {
        GetWindow<AnimClip2Tex>().Show();
        if (!Directory.Exists(OutPutDir))
            Directory.CreateDirectory(OutPutDir);
    }

    private static void Msg(string info)
    {
        if (!UseMsg) return;
        EditorUtility.DisplayDialog("动画渲染到纹理", info, "确定");
    }

    //[Title("欲渲染之蒙皮模型")]
    public SkinnedMeshRenderer skinnedRenderer;
    //[Title("播放动画之组件")]
    public Animation animation;
    //[Title("欲渲染之动画")]
    public AnimationClip clip;
    //[Title("欲渲染之尺寸")]
    //[Range(64, 4096)]
    public int width;
    //[Title("最大空间长度")]
    //[Range(0.1f, 10f)]
    public float maxSpaceSize;
    //[Title("信息")]
    //[ReadOnly]
    public int vertexCount;
    //[ReadOnly]
    public int animFrameCount;
    //[ReadOnly]
    public int height;

    public Texture2D tex;

    private static string GetAnimationClipName(string str) {
        string[] strs = str.Split('|');
        return strs[strs.Length - 1];
    }

    //[Button("采样")]
    private void Build()
    {
        if (!CreateAnimTex(animation, skinnedRenderer, clip, width, vertexCount, animFrameCount, maxSpaceSize, out tex))
        {
            Msg("无法渲染，请检查！");
            return;
        }
        var bytes = tex.EncodeToPNG();
        //clip.name
        Debug.Log(clip.name);
        var name = string.Format("{0}/{1}_{2}.png", OutPutDir, animation.gameObject.name, GetAnimationClipName(clip.name));
        Debug.Log(name);
        File.WriteAllBytes(name, bytes);
        Msg(string.Format("已保存到{0}", name));
        AssetDatabase.Refresh();
        // 修改下导入设置
        TextureImporter timporter = TextureImporter.GetAtPath(name) as TextureImporter;
        if (timporter)
        {
            timporter.filterMode = FilterMode.Point;
            timporter.wrapMode = TextureWrapMode.Clamp;
            timporter.mipmapEnabled = false;
            timporter.textureCompression = TextureImporterCompression.Uncompressed;
            timporter.npotScale = TextureImporterNPOTScale.None;
            timporter.sRGBTexture = true;
        }
        AssetDatabase.Refresh();
    }

    private void BuildSubMeshVertexAnimation(Mesh mesh) {
        if (!CreateAnimTex(animation, skinnedRenderer, clip, width, vertexCount, animFrameCount, maxSpaceSize, out tex))
        {
            Msg("无法渲染，请检查！");
            return;
        }
        var bytes = tex.EncodeToPNG();
        //clip.name
        Debug.Log(clip.name);
        var name = string.Format("{0}/{1}_{2}.png", OutPutDir, animation.gameObject.name, GetAnimationClipName(clip.name));
        Debug.Log(name);
        File.WriteAllBytes(name, bytes);
        Msg(string.Format("已保存到{0}", name));
        AssetDatabase.Refresh();
        // 修改下导入设置
        TextureImporter timporter = TextureImporter.GetAtPath(name) as TextureImporter;
        if (timporter)
        {
            timporter.filterMode = FilterMode.Point;
            timporter.wrapMode = TextureWrapMode.Clamp;
            timporter.mipmapEnabled = false;
            timporter.textureCompression = TextureImporterCompression.Uncompressed;
            timporter.npotScale = TextureImporterNPOTScale.None;
            timporter.sRGBTexture = true;
        }
        AssetDatabase.Refresh();
    }

    static int testCount = 0;

    protected void OnGUI()
    {
        //GUILayout.HorizontalSlider(30.0f, 0.0f, 600.0f);
        //width = Mathf.CeilToInt();
        if (GUILayout.Button("构建")) {
            GameObject obj = Selection.activeGameObject;
            if (obj == null)
            {
                return;
            }
            skinnedRenderer = obj.GetComponentInChildren<SkinnedMeshRenderer>();
            vertexCount = skinnedRenderer.sharedMesh.vertexCount;
            Debug.Log("vertexCount is " + vertexCount.ToString());

            animation = obj.GetComponent<Animation>();
            AnimationClip ac = animation.clip;
            animFrameCount = (int)(ac.length * ac.frameRate);
            Debug.Log("animFrameCount is " + animFrameCount.ToString());

            width = animFrameCount;
            height = vertexCount; //Mathf.CeilToInt((float)vertexCount * animFrameCount / width);

            clip = ac;
            maxSpaceSize = 30;
            tex = new Texture2D(100, 200);

            Debug.Log("构建构建构建构建");
            Build();
        }

        if (GUILayout.Button("显示模型数据")) {
            GameObject obj = Selection.activeGameObject;
            if (obj == null)
            {
                return;
            }
            SkinnedMeshRenderer smr = obj.GetComponentInChildren<SkinnedMeshRenderer>();
            Debug.Log("vertexCount is " + smr.sharedMesh.vertexCount);
            Debug.Log("subMesh Count is " + smr.sharedMesh.subMeshCount);
            //Debug.Log("subMesh 1 Vertex Count is " + smr.sharedMesh.m);


            Animation animationComp = obj.GetComponent<Animation>();
            AnimationClip ac = animationComp.clip;
            animFrameCount = (int)(ac.length * ac.frameRate);
            Debug.Log("animFrameCount is " + animFrameCount.ToString());
        }

        if (GUILayout.Button("测试动画sample"))
        {
            GameObject obj = Selection.activeGameObject;
            if (obj == null)
            {
                return;
            }

            Animation animationComp = obj.GetComponent<Animation>();
            int frameCount = (int)(animationComp.clip.length * animationComp.clip.frameRate);
            testCount += 1;
            testCount = testCount % frameCount;
            float currentTime = testCount * animationComp.clip.length / animationComp.clip.frameRate;
            Debug.Log(currentTime.ToString());
            animationComp[animationComp.clip.name].normalizedTime = currentTime;
            animationComp.Sample();
            Debug.Log("Sample!!!!");

            Mesh mesh = new Mesh();
            obj.GetComponentInChildren<SkinnedMeshRenderer>().BakeMesh(mesh);

            GameObject obj2 = Selection.objects[0] as GameObject;
            obj2.GetComponent<MeshFilter>().mesh = mesh;

        }

        if (GUILayout.Button("试试"))
        {
            GameObject obj = Selection.activeGameObject;
            if (obj == null)
            {
                return;
            }
            Animation animationComp = obj.GetComponent<Animation>();
            SkinnedMeshRenderer skinnedMeshRenderer = obj.GetComponentInChildren <SkinnedMeshRenderer>();

            CreateSubMeshAnimTex(animationComp, skinnedMeshRenderer);
        }
    }

    public static bool CreateAnimTex(Animation animation, SkinnedMeshRenderer skinnedMeshRenderer, AnimationClip clip,
        int width, int vertexCount, int animFrameCount, float maxSize, out Texture2D animTex)
    {
        if (vertexCount == 0 || animFrameCount == 0)
        {
            animTex = null;
            return false;
        }
        //if (animation.GetClip(clip.name) != null)
        //    animation.RemoveClip(clip.name);
        //animation.AddClip(clip, clip.name);
        //"Armature|Armature|mixamo.com|Layer0"
        animation.Play();
        // 开始采样
        int lines = Mathf.CeilToInt((float)vertexCount * animFrameCount / width);
        Debug.Log(lines.ToString());
        Texture2D result = new Texture2D(width, lines, TextureFormat.RGBAHalf, false);
        result.filterMode = FilterMode.Point;
        result.wrapMode = TextureWrapMode.Clamp;
        Color[] colors = new Color[width * lines];
        for (int i = 0; i < animFrameCount; i++)
        {
            float time = (float)i / (animFrameCount - 1);
            animation[animation.clip.name].normalizedTime = time;
            animation.Sample();
            Mesh mesh = new Mesh();
            skinnedMeshRenderer.BakeMesh(mesh);
            var vertices = mesh.vertices;
            for (int j = 0; j < vertexCount; j++)
            {
                Color color = new Color();
                var v = vertices[j];
                color.r = v.x / maxSize * 0.5f + 0.5f;
                color.g = v.y / maxSize * 0.5f + 0.5f;
                color.b = v.z / maxSize * 0.5f + 0.5f;
                color.a = 1;
                colors[i * vertexCount + j] = color;
            }
        }
        result.SetPixels(colors);
        result.Apply();
        animTex = result;
        return true;
    }

    public static bool CreateSubMeshAnimTex(Animation animation, SkinnedMeshRenderer skinnedMeshRenderer)
    {
        Debug.Log("skinnedMeshRenderer.sharedMesh.subMeshCount: " + skinnedMeshRenderer.sharedMesh.subMeshCount);

        float maxSize = 10;
        int animFrameCount = (int)(animation.clip.length * animation.clip.frameRate);

        Mesh skinnedMesh = skinnedMeshRenderer.sharedMesh;
        for (int i = 0; i < skinnedMeshRenderer.sharedMesh.subMeshCount; i++)
        {
            animation.Play();

            SubMeshDescriptor subMeshDesc = skinnedMesh.GetSubMesh(i);
            int subAnimTexWidth = animFrameCount;
            // 开始采样
            int lines = subMeshDesc.vertexCount;

            Texture2D result1 = new Texture2D(subAnimTexWidth, subMeshDesc.vertexCount, TextureFormat.RGBAHalf, false);
            result1.filterMode = FilterMode.Point;
            result1.wrapMode = TextureWrapMode.Clamp;

            Color[] colors1 = new Color[subAnimTexWidth * lines];

            for (int animFrameIndex = 0; animFrameIndex < animFrameCount; animFrameIndex++)
            {
                float time = (float)animFrameIndex / (animFrameCount - 1);
                animation[animation.clip.name].normalizedTime = time;
                animation.Sample();

                Mesh mesh = new Mesh();
                skinnedMeshRenderer.BakeMesh(mesh);
                var vertices = mesh.vertices;

                Debug.Log("subMeshDesc.firstVertex : " + subMeshDesc.firstVertex);
                Debug.Log("subMeshDesc.vertexCount : " + subMeshDesc.vertexCount);

                for (int subMeshVertexIndex = subMeshDesc.firstVertex; subMeshVertexIndex < subMeshDesc.firstVertex + subMeshDesc.vertexCount; subMeshVertexIndex++)
                {
                    Color color = new Color();
                    var v = vertices[subMeshVertexIndex];
                    color.r = v.x / maxSize * 0.5f + 0.5f;
                    color.g = v.y / maxSize * 0.5f + 0.5f;
                    color.b = v.z / maxSize * 0.5f + 0.5f;
                    color.a = 1;
                    colors1[animFrameIndex * subMeshDesc.vertexCount + subMeshVertexIndex - subMeshDesc.firstVertex] = color;
                }
            }
            result1.SetPixels(colors1);
            CreateTexturePNGFile(result1, skinnedMeshRenderer.gameObject.name + i.ToString(), animation.clip.name);
            Debug.Log("subMeshDesc.vertexCount: " + subMeshDesc.vertexCount.ToString()); // 1074 36 60 36
            Debug.Log("animFrameCount: " + animFrameCount);
        }
        return true;
    }

    private static void CreateTexturePNGFile(Texture2D tex, string texName, string clipName) {

        var bytes = tex.EncodeToPNG();
        var name = string.Format("{0}/{1}_{2}.png", OutPutDir, texName, GetAnimationClipName(clipName));
        File.WriteAllBytes(name, bytes);
        Msg(string.Format("已保存到{0}", name));
        AssetDatabase.Refresh();
        // 修改下导入设置
        TextureImporter timporter = TextureImporter.GetAtPath(name) as TextureImporter;
        if (timporter)
        {
            timporter.filterMode = FilterMode.Point;
            timporter.wrapMode = TextureWrapMode.Clamp;
            timporter.mipmapEnabled = false;
            timporter.textureCompression = TextureImporterCompression.Uncompressed;
            timporter.npotScale = TextureImporterNPOTScale.None;
            timporter.sRGBTexture = true;
        }
        AssetDatabase.Refresh();

    }
}