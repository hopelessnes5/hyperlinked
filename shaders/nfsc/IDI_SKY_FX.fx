// Effect: IDI_SKY_FX
// Decompiled from the RCData resources of NFSC.exe (SHA-256 5079564ca702a0556c5da78981d938a790d16d551f4936b8c3241d6cfd8088fc)
// with HlslDecompiler, then normalized mechanically (single-use temporaries
// inlined, shader functions renamed, technique annotations added).
// This is reconstructed HLSL, not the original source.

shared float4x4 WorldViewProj;
shared float4x4 cmWorldViewProj : REG_cmWorldViewProj;
shared int ColorWriteMode;
shared int Cull_Mode;
shared int BaseMinTextureFilter;
shared int BaseMagTextureFilter;
shared int BaseMipTextureFilter;
shared int BaseTextureFilterParam;
shared int BaseAddressU;
shared int BaseAddressV;
shared float FocalRange;
shared float4 cvFogColour;
shared int FogColor;
shared float4 cvFogValue;
float4x4 LocalWorld;
float cfFogEnable : REG_cfFogEnable;
shared float4 cvVertexPowerBrightness : REG_cvVertexPowerBrightness;
shared float4 cvLocalLightVec : REG_cvLocalLightVec;
shared float4 cvDiffuseColour : REG_cvDiffuseColour;
shared float4 cvCloudIntensity : REG_cvCloudIntensity;
shared float3 cvLocalEyePos : REG_cvLocalEyePos;
shared float cfTimeTicker : REG_cfTimeTicker;
shared float cfMipMapBias : REG_cfMipMapBias;
shared float cfSkyAlphaTag : REG_cfSkyAlphaTag;
shared float4 cfSkyFogFalloff : REG_cfSkyFogFalloff;
texture DIFFUSEMAP_TEXTURE;

sampler DIFFUSEMAP_SAMPLER = sampler_state
{
    Texture = <DIFFUSEMAP_TEXTURE>;
    AddressU = Wrap;
    AddressV = Wrap;
    MipFilter = Point;
    MinFilter = Linear;
    MagFilter = Linear;
};

texture MISCMAP1_TEXTURE;

sampler MISCMAP1_SAMPLER = sampler_state
{
    Texture = <MISCMAP1_TEXTURE>;
    AddressU = Clamp;
    AddressV = Clamp;
    MipFilter = Point;
    MinFilter = Linear;
    MagFilter = Linear;
};

struct vs_sky_p0_vs_3_0_VS_IN
{
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
};

struct vs_sky_p0_vs_3_0_VS_OUT
{
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
    float4 texcoord1 : TEXCOORD1;
    float fog : FOG;
};

// Techniques: sky (vs_1_1, vs_3_0)
// Techniques: sky (vs_3_0)
vs_sky_p0_vs_3_0_VS_OUT vs_sky_p0_vs_3_0(vs_sky_p0_vs_3_0_VS_IN i)
{
    vs_sky_p0_vs_3_0_VS_OUT o;

    o.position = mul(i.position, WorldViewProj);
    o.texcoord = float4(i.texcoord.xyz, cfMipMapBias);
    o.texcoord1 = i.position;
    o.fog = saturate((i.position.z - cfSkyFogFalloff.y) * cfSkyFogFalloff.x);

    return o;
}

struct ps_sky_p0_ps_3_0_PS_IN
{
    half2 texcoord : TEXCOORD;
    float3 texcoord1 : TEXCOORD1;
    half fog : FOG;
};

// Techniques: sky (ps_3_0)
half4 ps_sky_p0_ps_3_0(ps_sky_p0_ps_3_0_PS_IN i) : COLOR
{
    // Scrolling cloud layer: a single UV scale (2.77x) plus a time drift.
    half2 cloudSample = tex2D(DIFFUSEMAP_SAMPLER, 2.76999998 * i.texcoord + float2(-0.140000001, -0.280000001) * (half)cfTimeTicker).xw;
    // View ray from the eye to the sky vertex.
    half3 viewDir = normalize(i.texcoord1 - cvLocalEyePos);
    // Distance to the horizon (flattened z), used to fade the cloud dome.
    float horizonDistance = saturate(0.0000680272133 * length(float3(-i.texcoord1.xy, 7000 - i.texcoord1.z)));
    float horizonDistanceSq = horizonDistance * horizonDistance;
    half distanceFade = horizonDistanceSq * -horizonDistanceSq + 1;
    // Cloud brightness and the complementary "clear sky" term.
    half cloudLit = cloudSample.y * distanceFade;
    half cloudClear = cloudSample.y * -distanceFade + 1;
    // Sun direction and an orthonormal tangent frame around it.
    float3 sunVector = float3(-50000, 60000, 30000) - i.texcoord1;
    float3 sunDir = normalize(sunVector);
    half3 tangent = normalize((float3(0.995037198 * sunDir.y - 0.0995037183 * sunDir.z, -0.995037198 * sunDir.x, 0.0995037183 * sunDir.x)).zyx);
    // Ray/cloud-plane intersection point.
    float3 rayPoint = (dot(sunVector, sunDir) - dot(viewDir, sunDir)) * viewDir + i.texcoord1 + float3(50000, -60000, -30000);
    // Haze density from the distance to that point, capped for a soft edge.
    half hazeAmount = min((half)(1 / pow(0.000476999994 * length(rayPoint), 0.569999993)), 0.915000021);
    half hazeRemainder = 1 - hazeAmount;
    half hazeRemainderSq = hazeRemainder * hazeRemainder;
    half hazeWeight = saturate(0.357142866 * hazeAmount);
    half3 bitangent = normalize((cross(sunDir, tangent.zyx)));
    // Square the haze remainder for the cloud falloff, and the haze weight for
    // the horizon glow curve.
    half hazeFalloff = hazeRemainderSq * hazeRemainderSq;
    half hazeWeightSq = hazeWeight * hazeWeight;
    // Combine the sun glow, the horizon tint, and the cloud dome, then fog.
    return float4((half3)lerp((half3)cvFogColour.xyz, (half3)((0.340000004 * (cloudLit * (cloudSample.x * cloudSample.x))) * hazeFalloff
    + (half3)((half3)(((tex2D(MISCMAP1_SAMPLER, 0.000156249997 * (half2(1.21000004 * (half)(tangent.z * rayPoint.x + tangent.y * rayPoint.y + tangent.x * rayPoint.z), (half)(bitangent.x * rayPoint.x + bitangent.y * rayPoint.y + bitangent.z * rayPoint.z)) + 3200)).y) * pow(hazeAmount, 1.70000005)) * float3(0.990000010, 1, 0.920000017) + float3(0.0199999996, 0.0399999991, 0.0700000003) * (-0.000142857141 * i.texcoord1.z + 1)) * cloudClear
        + (((-2 * hazeWeight + 3) * hazeWeightSq) * (200 * pow(cloudLit * cloudClear, 3.06999993))))), i.fog) * (0.5 * (half)cvVertexPowerBrightness.y), 1);
}

struct vs_sky_p0_vs_1_1_VS_IN
{
    float4 position : POSITION;
    float4 color : COLOR;
    float4 texcoord : TEXCOORD;
};

struct vs_sky_p0_vs_1_1_VS_OUT
{
    float4 color : COLOR;
    float fog : FOG;
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
};

// Techniques: sky (vs_1_1, vs_3_0)
// Techniques: sky (vs_1_1)
vs_sky_p0_vs_1_1_VS_OUT vs_sky_p0_vs_1_1(vs_sky_p0_vs_1_1_VS_IN i)
{
    vs_sky_p0_vs_1_1_VS_OUT o;

    o.color = float4(i.color.xyz, 0.5);
    o.fog = saturate((i.position.z - cfSkyFogFalloff.y) * cfSkyFogFalloff.x);
    o.position = mul(i.position, WorldViewProj);
    o.texcoord = i.texcoord;

    return o;
}

struct ps_sky_p0_ps_1_1_PS_IN
{
    float2 texcoord : TEXCOORD;
    float4 color : COLOR;
};

// Techniques: sky (ps_1_1)
// Low-end sky: modulate the sky texture by the vertex colour.
float4 ps_sky_p0_ps_1_1(ps_sky_p0_ps_1_1_PS_IN i) : COLOR
{
    return (tex2D(DIFFUSEMAP_SAMPLER, i.texcoord)) * i.color;
}

technique sky <int shader = 3;>
{
    pass p0
    {
        ZWriteEnable = FALSE;
        CullMode = CW;
        AlphaBlendEnable = TRUE;
        SrcBlend = SrcAlpha;
        DestBlend = InvSrcAlpha;
        VertexShader = compile vs_3_0 vs_sky_p0_vs_3_0();
        PixelShader = compile ps_3_0 ps_sky_p0_ps_3_0();
    }
}

technique sky <int shader = 1;>
{
    pass p0
    {
        ZWriteEnable = FALSE;
        CullMode = CW;
        FogEnable = TRUE;
        FogColor = (FogColor);
        VertexShader = compile vs_1_1 vs_sky_p0_vs_1_1();
        PixelShader = compile ps_1_1 ps_sky_p0_ps_1_1();
    }
}
