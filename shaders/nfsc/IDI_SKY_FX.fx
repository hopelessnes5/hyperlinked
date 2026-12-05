// Effect: IDI_SKY_FX
// Decompiled from the RCData resources of NFSC.exe (SHA-256 5079564ca702a0556c5da78981d938a790d16d551f4936b8c3241d6cfd8088fc)
// with HlslDecompiler, then normalized mechanically (single-use temporaries
// inlined, shader functions renamed, technique annotations added).
// This is reconstructed HLSL, not the original source.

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
    half2 t0 = tex2D(DIFFUSEMAP_SAMPLER, 2.76999998 * i.texcoord + float2(-0.140000001, -0.280000001) * (half)cfTimeTicker).xw;
    half3 t1 = normalize(i.texcoord1 - cvLocalEyePos);
    float t2 = saturate(0.0000680272133 * length(float3(-i.texcoord1.xy, 7000 - i.texcoord1.z)));
    float t3 = t2 * t2;
    half t4 = t3 * -t3 + 1;
    half t5 = t0.y * t4;
    half t7 = t0.y * -t4 + 1;
    float3 t8 = float3(-50000, 60000, 30000) - i.texcoord1;
    float3 t9 = normalize(t8);
    half3 t11 = normalize((float3(0.995037198 * t9.y - 0.0995037183 * t9.z, -0.995037198 * t9.x, 0.0995037183 * t9.x)).zyx);
    float3 t14 = (dot(t8, t9) - dot(t1, t9)) * t1 + i.texcoord1 + float3(50000, -60000, -30000);
    half t15 = min((half)(1 / pow(0.000476999994 * length(t14), 0.569999993)), 0.915000021);
    half t16 = 1 - t15;
    half t17 = t16 * t16;
    half t19 = saturate(0.357142866 * t15);
    half3 t21 = normalize((cross(t9, t11.zyx)));
    return float4((half3)lerp((half3)cvFogColour.xyz, (half3)((0.340000004 * (t5 * (t0.x * t0.x))) * (t17 * t17) + (half3)((half3)(((tex2D(MISCMAP1_SAMPLER, 0.000156249997 * (half2(1.21000004 * (half)(t11.z * t14.x + t11.y * t14.y + t11.x * t14.z), (half)(t21.x * t14.x + t21.y * t14.y + t21.z * t14.z)) + 3200)).y) * pow(t15, 1.70000005)) * float3(0.990000010, 1, 0.920000017) + float3(0.0199999996, 0.0399999991, 0.0700000003) * (-0.000142857141 * i.texcoord1.z + 1)) * t7 + (((-2 * t19 + 3) * (t19 * t19)) * (200 * pow(t5 * t7, 3.06999993))))), i.fog) * (0.5 * (half)cvVertexPowerBrightness.y), 1);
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
