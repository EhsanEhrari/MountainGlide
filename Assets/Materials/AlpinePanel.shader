Shader "Mountain Glide/Alpine UI"
{
    Properties
    {
        [PerRendererData] _MainTex ("Illustration", 2D) = "white" {}
        [Enum(Button,0,Poster,1,Backdrop,2,Title,3,Panel,4,Roster,5)] _Treatment ("Surface", Float) = 0
    }
    SubShader
    {
        Tags { "Queue"="Transparent" "IgnoreProjector"="True" "RenderType"="Transparent" "RenderPipeline"="UniversalPipeline" }
        Cull Off ZWrite Off ZTest Always
        Blend SrcAlpha OneMinusSrcAlpha
        Pass
        {
            HLSLPROGRAM
            #pragma target 3.0
            #pragma vertex vert
            #pragma fragment frag
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            TEXTURE2D(_MainTex);
            SAMPLER(sampler_MainTex);
            float4 _MainTex_TexelSize;
            CBUFFER_START(UnityPerMaterial)
                float _Treatment;
            CBUFFER_END

            struct MeshIn { float4 positionOS : POSITION; float4 color : COLOR; float2 uv : TEXCOORD0; };
            struct ToPixel { float4 positionCS : SV_POSITION; float4 color : COLOR; float2 uv : TEXCOORD0; };
            ToPixel vert(MeshIn v)
            {
                ToPixel o;
                o.positionCS = TransformObjectToHClip(v.positionOS.xyz);
                o.uv = v.uv;
                o.color = v.color;
                return o;
            }
            // Fit a full illustration to the Image while preserving its proportions.
            float4 frag(ToPixel i) : SV_Target
            {
                float2 uv = i.uv;
                float2 sizePx = rcp(max(fwidth(uv), float2(.00001, .00001)));
                float ratio = sizePx.x * _MainTex_TexelSize.w / max(1.0, sizePx.y * _MainTex_TexelSize.z);
                float2 artUV = (uv - .5) * min(float2(ratio, rcp(max(ratio,.001))), 1.0) + .5;
                float3 ink = float3(.003,.011,.034);
                float3 rgb = i.color.rgb;
                float a = i.color.a;
                if ((_Treatment > .5 && _Treatment < 3.5) || _Treatment > 4.5)
                {
                    float3 art = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, artUV).rgb;
                    if (_Treatment > 1.5)
                    {
                        float light = smoothstep(.01,.56,uv.y);
                        if (_Treatment < 2.5) light *= .16;
                        else if (_Treatment < 3.5)
                            light = .12 + .88 * smoothstep(.16,.55,uv.x);
                        else
                            light = (.045 + .64 * smoothstep(.34,.77,uv.x)) * light;
                        return float4(lerp(ink, art, light) * rgb, a);
                    }
                    rgb *= lerp(ink, art, smoothstep(.26,.65,uv.y));
                    rgb *= 1.0 - .28 * smoothstep(.8, 1.0, uv.y);
                }
                else
                {
                    rgb *= .84 + .27 * uv.y;
                    rgb += float3(.005,.011,.018) * saturate(uv.y - .33 * uv.x);
                }
                // A thin highlight and clipped corners echo a ski pass.
                float2 p = (uv - .5) * sizePx;
                float2 edge = sizePx * .5 - abs(p);
                float px = clamp(min(sizePx.x,sizePx.y) / 90, .9, 2.6);
                float cut = min(.24 * min(sizePx.x,sizePx.y), 13 * px);
                float d = min(min(edge.x,edge.y), (.5 * (sizePx.x + sizePx.y) - abs(p.x-p.y) - cut) * .7071);
                float rim = 1.0 - smoothstep(.55*px,1.45*px,d);
                rgb = lerp(rgb,float3(.62,.83,1),rim * (.10 + .30 * uv.y));
                return float4(rgb,a * saturate(d + .35));
            }
            ENDHLSL
        }
    }
}
