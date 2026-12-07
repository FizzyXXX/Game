// Shader "Custom/URP/StylizedBoundaryFog_SAFE"
// {
//     Properties
//     {
//         _Color ("Color", Color) = (0.55, 0.75, 1.0, 1)
//         _Opacity ("Opacity", Range(0,1)) = 0.25
//         _FresnelPower ("Fresnel Power", Range(1,8)) = 4
//         _FresnelIntensity ("Fresnel Intensity", Range(0,5)) = 1.5
//         _HeightFade ("Height Fade", Range(0.1,50)) = 2
//         _NoiseStrength ("Noise Strength", Range(0,1)) = 0.12
//         _NoiseScale ("Noise Scale", Range(1,20)) = 6
//         _NoiseSpeed ("Noise Speed", Range(0,5)) = 0.4
//         _BaseVisibility ("Base Visibility", Range(0,1)) = 0.25
//     }

//     SubShader
//     {
//         Tags
//         {
//             "RenderType"="Transparent"
//             "Queue"="Transparent"
//         }

//         Blend SrcAlpha OneMinusSrcAlpha
//         ZWrite Off
//         Cull Off

//         Pass
//         {
//             HLSLPROGRAM

//             #pragma vertex vert
//             #pragma fragment frag

//             #include "UnityCG.cginc"

//             struct appdata
//             {
//                 float4 vertex : POSITION;
//                 float3 normal : NORMAL;
//             };

//             struct v2f
//             {
//                 float4 pos : SV_POSITION;
//                 float3 worldPos : TEXCOORD0;
//                 float3 worldNormal : TEXCOORD1;
//             };

//             float4 _Color;
//             float _Opacity;
//             float _FresnelPower;
//             float _FresnelIntensity;
//             float _HeightFade;
//             float _NoiseStrength;
//             float _NoiseScale;
//             float _NoiseSpeed;
//             float _BaseVisibility;

//             float noise(float3 p)
//             {
//                 p = frac(p * 0.3183099 + 0.1);
//                 p *= 17.0;
//                 return frac(p.x * p.y * p.z * (p.x + p.y + p.z));
//             }

//             v2f vert (appdata v)
//             {
//                 v2f o;
//                 o.pos = UnityObjectToClipPos(v.vertex);
//                 o.worldPos = mul(unity_ObjectToWorld, v.vertex).xyz;
//                 o.worldNormal = UnityObjectToWorldNormal(v.normal);
//                 return o;
//             }

//             half4 frag (v2f i) : SV_Target
//             {
//                 float3 viewDir = normalize(_WorldSpaceCameraPos - i.worldPos);
//                 float3 normal = normalize(i.worldNormal);

//                 // SAFE Fresnel (never zero)
//                 float fresnelRaw = pow(1.0 - saturate(dot(viewDir, normal)), _FresnelPower);
//                 float fresnel = _BaseVisibility + fresnelRaw * _FresnelIntensity;

//                 // Vertical fade
//                 float heightFade = saturate(1.0 - (i.worldPos.y / _HeightFade));

//                 // Noise
//                 float n = noise(i.worldPos * _NoiseScale + _Time.y * _NoiseSpeed);
//                 float noiseEffect = (n - 0.5) * _NoiseStrength;

//                 // Final alpha (SAFE)
//                 float alpha = _Opacity;
//                 alpha *= fresnel;
//                 alpha *= heightFade;
//                 alpha += _BaseVisibility * 0.15;
//                 alpha += noiseEffect;

//                 alpha = saturate(alpha);

//                 return half4(_Color.rgb, alpha);
//             }

//             ENDHLSL
//         }
//     }
// }



Shader "Custom/URP/StylizedBoundaryFog_SAFE"
{
    Properties
    {
        _Color ("Color", Color) = (0.55, 0.75, 1.0, 1)
        _Opacity ("Opacity", Range(0,1)) = 0.25
        _FresnelPower ("Fresnel Power", Range(1,8)) = 4
        _FresnelIntensity ("Fresnel Intensity", Range(0,5)) = 1.5
        _HeightFade ("Height Fade", Range(0.1,50)) = 2
        _NoiseStrength ("Noise Strength", Range(0,1)) = 0.12
        _NoiseScale ("Noise Scale", Range(1,20)) = 6
        _NoiseSpeed ("Noise Speed", Range(0,5)) = 0.4
        _BaseVisibility ("Base Visibility", Range(0,1)) = 0.25
    }

    SubShader
    {
        Tags
        {
            "RenderPipeline" = "UniversalPipeline"
            "RenderType" = "Transparent"
            "Queue" = "Transparent"
        }

        Blend SrcAlpha OneMinusSrcAlpha
        ZWrite Off
        Cull Off

        Pass
        {
            Tags { "LightMode" = "SRPDefaultUnlit" }

            HLSLPROGRAM

            #pragma vertex vert
            #pragma fragment frag

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            CBUFFER_START(UnityPerMaterial)
                float4 _Color;
                float _Opacity;
                float _FresnelPower;
                float _FresnelIntensity;
                float _HeightFade;
                float _NoiseStrength;
                float _NoiseScale;
                float _NoiseSpeed;
                float _BaseVisibility;
            CBUFFER_END

            struct appdata
            {
                float4 vertex : POSITION;
                float3 normal : NORMAL;
            };

            struct v2f
            {
                float4 pos : SV_POSITION;
                float3 worldPos : TEXCOORD0;
                float3 worldNormal : TEXCOORD1;
            };

            float noise(float3 p)
            {
                p = frac(p * 0.3183099 + 0.1);
                p *= 17.0;

                return frac(
                    p.x * p.y * p.z *
                    (p.x + p.y + p.z)
                );
            }

            v2f vert(appdata v)
            {
                v2f o;

                o.pos = TransformObjectToHClip(v.vertex.xyz);
                o.worldPos = TransformObjectToWorld(v.vertex.xyz);
                o.worldNormal = TransformObjectToWorldNormal(v.normal);

                return o;
            }

            half4 frag(v2f i) : SV_Target
            {
                float3 viewDir = normalize(
                    GetCameraPositionWS() - i.worldPos
                );

                float3 normal = normalize(i.worldNormal);

                // Fresnel
                float fresnelRaw = pow(
                    1.0 - saturate(dot(viewDir, normal)),
                    _FresnelPower
                );

                float fresnel =
                    _BaseVisibility +
                    fresnelRaw * _FresnelIntensity;

                // Vertical fade
                float heightFade = saturate(
                    1.0 - (i.worldPos.y / _HeightFade)
                );

                // Noise
                float n = noise(
                    i.worldPos * _NoiseScale +
                    _Time.y * _NoiseSpeed
                );

                float noiseEffect =
                    (n - 0.5) * _NoiseStrength;

                // Final alpha
                float alpha = _Opacity;

                alpha *= fresnel;
                alpha *= heightFade;
                alpha += _BaseVisibility * 0.15;
                alpha += noiseEffect;

                alpha = saturate(alpha);

                return half4(_Color.rgb, alpha);
            }

            ENDHLSL
        }
    }
}
