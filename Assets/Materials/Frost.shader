Shader "Mountain Glide/Frost motes"
{
    SubShader
    {
        Tags { "Queue"="Transparent" "RenderType"="Transparent" "RenderPipeline"="UniversalPipeline" }
        Blend SrcAlpha OneMinusSrcAlpha
        Cull Off ZWrite Off
        Pass
        {
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            struct App { float4 positionOS : POSITION; half4 color : COLOR; float2 uv : TEXCOORD0; };
            struct Vary { float4 positionCS : SV_POSITION; half4 color : COLOR; float2 uv : TEXCOORD0; };
            Vary vert(App i)
            {
                Vary o;
                o.positionCS = TransformObjectToHClip(i.positionOS.xyz);
                o.color = i.color;
                o.uv = i.uv * 2.0 - 1.0;
                return o;
            }
            half4 frag(Vary i) : SV_Target
            {
                return half4(i.color.rgb, i.color.a * (1.0 - smoothstep(0.09, 1.0, dot(i.uv,i.uv))));
            }
            ENDHLSL
        }
    }
}
