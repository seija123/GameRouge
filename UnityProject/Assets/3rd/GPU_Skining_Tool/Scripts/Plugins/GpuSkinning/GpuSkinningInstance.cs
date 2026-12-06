using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using System.IO;
using Framework.GpuSkinning;
using System;


public class GpuSkinningInstance : MonoBehaviour {

    public GpuSkinningAnimData textAsset;
    public bool enableShowAllAnimation = false;
    
    private GpuSkinningAnimClip currentAnimClip = null;

    private Material _material;
	public Material AnimMaterial
	{
		get { return _material; }
		set { 
				if (_material != value)
				{
					_material = value; 
					refreshInstance();
				}
			}
	}

	private GpuSkinningAnimData anim_data;

    #region AnimEvent Code

    private Dictionary<int, Action> animEvents = new Dictionary<int, Action>();

    public void AddAnimEvent(int frameIndex, Action callBack)
    {
        if (!animEvents.ContainsKey(frameIndex))
        { 
            animEvents.Add(frameIndex, callBack);
        }
        animEvents[frameIndex] = callBack;
    }

    private void ExcuteAnimEvent(int frameIndex)
    {
        if (!animEvents.ContainsKey(frameIndex)) {
            return;
        }
        animEvents[frameIndex].Invoke();
    }
    #endregion

	void Awake() 
	{
        _material = GetComponent<MeshRenderer>().material;//GetComponent<MeshRenderer>().sharedMaterial;
       //GetComponent<CharacterController>()

    }

	// Use this for initialization
	void Start () 
	{
		refreshInstance();
	}

	void refreshInstance()
    {
        if (textAsset == null)
        {
            return;
        }

        anim_data = textAsset;

        //Texture2D anim_tex = new Texture2D(anim_data.texWidth, anim_data.texHeight, TextureFormat.RGBA32, false, false);
        //anim_tex.filterMode = FilterMode.Point;
        //anim_tex.LoadRawTextureData(anim_data.texBytes);
        //anim_tex.Apply(false);

        _material.SetInt("_BoneNum", anim_data.totalBoneNum);
        //_material.SetTexture("_AnimationTex", anim_tex);
	}

    // Update is called once per frame
    int testFrame = 0;
    float testDuration = 0.03f;
    float testTimer = 0;
    float speed = 0.05f;
	void Update ()
	{
        ShowAllAnimation();
        UpdateCurrentAnim();
    }

    private void ShowAllAnimation() {
        if (!enableShowAllAnimation)
        {
            return;
        }

        if (_material != null)
        {
            testTimer += Time.deltaTime;
            if (testTimer >= testDuration / speed)
            {
                testFrame++;
                if (testFrame >= anim_data.totalFrame - 1)
                {
                    testFrame = 0;
                }
                testTimer -= testDuration;

                _material.SetInt("_FrameIndex", testFrame);
            }
        }

    }

    public void SetCurrentAnimation(string animName) {
        var animDict = textAsset.getAnimationClipsDict();
        if (!animDict.ContainsKey(animName))
        {
            Debug.LogWarning(animName + " is empty!!!");
            return;
        }
        currentAnimClip = animDict[animName];
        testFrame = currentAnimClip.startFrame;
    }

    private void UpdateCurrentAnim() {
        if (currentAnimClip == null) {
            return;
        }

        testTimer += Time.deltaTime;
        if (testTimer >= testDuration / speed)
        {
            testFrame++;
            if (testFrame >= currentAnimClip.endFrame - 1)
            {
                testFrame = currentAnimClip.startFrame - 1;
            }
            testTimer -= testDuration;

            _material.SetInt("_FrameIndex", testFrame);
            ExcuteAnimEvent(testFrame);
        }
        _material.SetInt("_FrameIndex", testFrame);
    }
}