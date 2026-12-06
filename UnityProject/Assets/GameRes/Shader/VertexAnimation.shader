Shader "Unlit/VertexAnim_Improved1"
{
	Properties
	{
		_MainTex ("Texture", 2D) = "white" {}
		_AnimTex ("Animation", 2D) = "black" {}
		_VertexCount("Vertex Count", int) = 50
		_FrameCount("Frame Count", int) = 50
		_Interval("Interval", Range(0.001, 1)) = 0.03333
	}
	SubShader
	{
		Tags { "RenderType"="Opaque" }
		Pass
		{
			CGPROGRAM
			#pragma vertex vert
			#pragma fragment frag
			#pragma multi_compile_instancing
			
            #include "UnityCG.cginc"

            struct appdata
            {
                float4 vertex : POSITION;
                float2 uv : TEXCOORD0;
            				UNITY_VERTEX_INPUT_INSTANCE_ID
            };

            struct v2f
            {
                float2 uv : TEXCOORD0;
                float4 vertex : SV_POSITION;
            				UNITY_VERTEX_INPUT_INSTANCE_ID
            };

            sampler2D _MainTex;
            float4 _MainTex_ST;
            sampler2D _AnimTex;
            float4 _AnimTex_TexelSize;
            int _VertexCount, _FrameCount;
            float _Interval;
			
            v2f vert(appdata v, uint vid : SV_VertexID)
            {
                UNITY_SETUP_INSTANCE_ID(v);
                v2f o;
                o.uv = TRANSFORM_TEX(v.uv, _MainTex);
                float y = _Time.y / _Interval;
                y = floor(y - floor(y / _FrameCount) * _FrameCount);
                float x = vid;
            
                float total = y * _VertexCount + x;
                float new_y = total / _AnimTex_TexelSize.z;
                float new_x = floor(fmod(new_y, 1.0) * _AnimTex_TexelSize.z);
                new_y = floor(new_y);
            
                float2 animUv = float2((new_x + 0.5) * _AnimTex_TexelSize.x, (new_y + 0.5) * _AnimTex_TexelSize.y);
                float4 modelPos = tex2Dlod(_AnimTex, float4(animUv, 0, 0));
                                            // ���㵽�ռ��ԭ��
                modelPos.xyz -= 0.5;
                modelPos.xyz *= 10;

                //float4 modelPos = v.vertex;
                //modelPos.z = modelPos.z + sin(_Time.y + modelPos.z);
                o.vertex = UnityObjectToClipPos(modelPos);
                
                return o;
            }
			
            fixed4 frag(v2f i) : SV_Target
            {
                //fixed4(i.x / _VertexCount, i.x / _VertexCount, i.x / _VertexCount, 1);//
                fixed4 col = tex2D(_MainTex, i.uv);
                return col;
            }
			ENDCG
		}
	}
}