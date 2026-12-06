Shader "MyShader/FxAddtive1"
{
    Properties
    {
        [HDR]_ColorTint ("ColorTint", Color) = (1, 1, 1, 1)
        _MainTex ("Texture", 2D) = "white" {}
        _MainTexUMoveSpeed ("MainTexUMoveSpeed", Float) = 0
        _MainTexVMoveSpeed ("MainTexVMoveSpeed", Float) = 0

        _SubTex ("Texture", 2D) = "white" {}
        _SubTexUMoveSpeed ("SubTexUMoveSpeed", Float) = 0
        _SubTexVMoveSpeed ("SubTexVMoveSpeed", Float) = 0

        _AlphaTex ("AlphaTexture", 2D) = "white" {}

        _SoftParticle ("SoftParticl", Range(0, 100)) = 0
    }
    SubShader
    {
        Tags { 
            "RenderType"="Transparent"
            "Queue"="Transparent"
        }
        LOD 100
        ZWrite Off
        //混合模式完全不懂，好像就既可以支持Addtive还可以支持
        Blend SrcAlpha One, One One

        Pass
        {
            
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            #include "UnityCG.cginc"

            struct appdata
            {
                float4 vertex : POSITION;
                float2 uv : TEXCOORD0;
            };

            struct v2f
            {
                float2 uv : TEXCOORD0;
                float4 vertex : SV_POSITION;
                float4 screen_space : TEXCOORD1;
            };

            fixed4 _ColorTint;

            sampler2D _MainTex;
            float4 _MainTex_ST;
            float _MainTexUMoveSpeed;
            float _MainTexVMoveSpeed;

            sampler2D _SubTex;
            float4 _SubTex_ST;
            float _SubTexUMoveSpeed;
            float _SubTexVMoveSpeed;

            sampler2D _AlphaTex;
            float4 _AlphaTex_ST;

            //获取摄像机深度贴图吗
            sampler2D _CameraDepthTexture;

            float _SoftParticle;

            v2f vert (appdata v)
            {
                v2f o;
                o.vertex = UnityObjectToClipPos(v.vertex);
                //由于忘记了，这里不知道为啥要变换一下Tex，记得看看原理。。。
                o.uv = TRANSFORM_TEX(v.uv, _MainTex);
                //计算屏幕坐标
                o.screen_space = ComputeScreenPos(o.vertex);
                //计算深度
                COMPUTE_EYEDEPTH(o.screen_space.z);
                return o;
            }

            fixed4 frag (v2f i) : SV_Target
            {
                fixed2 uv1 = i.uv + fixed2(_Time.y * _MainTexUMoveSpeed, _Time.y * _MainTexVMoveSpeed);
                // sample the texture
                fixed4 col = tex2D(_MainTex, uv1);
                col = col * _ColorTint;

                fixed2 uv2 = i.uv + fixed2(_Time.y * _SubTexUMoveSpeed, _Time.y * _SubTexVMoveSpeed);
                fixed4 subColor = tex2D(_SubTex, uv2);
                col = col * subColor;

                fixed4 alpha = tex2D(_AlphaTex, i.uv);
                
                // lsc 去掉齐次因子(只能在片元着色器里去掉,保证线性插值)
                // 为啥除了w就是线性的插值呀，看来片原就是对每个像素进行着色了。
                float2 screen_pos = i.screen_space.xy / i.screen_space.w;

                // lsc 取出深度纹理
                float depth01 = SAMPLE_DEPTH_TEXTURE(_CameraDepthTexture, screen_pos.xy);
                // lsc 取出线性视深度,即摄影机空间的z坐标
                float linearDepthZ = LinearEyeDepth(depth01);

                float finalAlpha = alpha.a;
                // lsc 根据深度差值,计算附加的透明度alpha_scale
                float dep_diff = linearDepthZ - i.screen_space.z;

                //网上抄的软粒子，效果不正确，下面改了一下，限制到0到1
                if(dep_diff <= 1){
                    //finalAlpha = finalAlpha * dep_diff / _SoftParticle;
                }
                finalAlpha = finalAlpha * dep_diff * 1 / _SoftParticle * _ColorTint.a;
                finalAlpha = max(0, finalAlpha);
                finalAlpha = min(1, finalAlpha);

                return fixed4(col.rgb, finalAlpha);
            }
            ENDCG
        }
    }
}
