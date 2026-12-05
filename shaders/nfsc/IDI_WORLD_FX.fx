// Effect: IDI_WORLD_FX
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
shared float4x4 cmWorldView : REG_cmWorldView;
shared float4x4 cmWorldMat : REG_cmWorldMat;
shared float4x4 cmWorldMatTranspose : REG_cmWorldMatTranspose;
float4 cvTextureOffset : REG_cvTextureOffset;
shared float4 cvDiffuseColour : REG_cvDiffuseColour;
shared float3 cvLocalEyePos : REG_cvLocalEyePos;
shared float cfMipMapBias : REG_cfMipMapBias;
texture DIFFUSEMAP_TEXTURE;

sampler DIFFUSEMAP_SAMPLER = sampler_state
{
    Texture = <DIFFUSEMAP_TEXTURE>;
    AddressU = Wrap;
    AddressV = Wrap;
    MipFilter = (BaseMipTextureFilter);
    MinFilter = (BaseMinTextureFilter);
    MagFilter = (BaseMagTextureFilter);
    MaxAnisotropy = (BaseTextureFilterParam);
};

texture MISCMAP1_TEXTURE;

sampler MISCMAP1_SAMPLER = sampler_state
{
    Texture = <MISCMAP1_TEXTURE>;
    AddressU = Wrap;
    AddressV = Wrap;
    MipFilter = (BaseMipTextureFilter);
    MinFilter = (BaseMinTextureFilter);
    MagFilter = (BaseMagTextureFilter);
    MaxAnisotropy = (BaseTextureFilterParam);
};

texture MISCMAP2_TEXTURE;

sampler MISCMAP2_SAMPLER = sampler_state
{
    Texture = <MISCMAP2_TEXTURE>;
    AddressU = Wrap;
    AddressV = Wrap;
    MipFilter = (BaseMipTextureFilter);
    MinFilter = (BaseMinTextureFilter);
    MagFilter = (BaseMagTextureFilter);
    MaxAnisotropy = (BaseTextureFilterParam);
};

shared float4 cvHeadlight1Colour;
shared float4 cvHeadlight2Colour;
shared float4 cavWorldHeadlightDirection[2] : REG_cavWorldHeadlightDirection;
shared float4 cavWorldHeadlightUpDirection[2] : REG_cavWorldHeadlightUpDirection;
shared float4 cavWorldHeadlightPosition[2] : REG_cavWorldHeadlightPosition;
shared texture HEADLIGHT_TEXTURE;
shared texture HEADLIGHT_CLIP_TEXTURE;
float4x4 cmHeadlight1WVP : REG_cmHeadlight1WVP;

sampler HEADLIGHT_SAMPLER = sampler_state
{
    Texture = <HEADLIGHT_TEXTURE>;
    AddressU = Clamp;
    AddressV = Clamp;
    MipFilter = None;
    MinFilter = Linear;
    MagFilter = Linear;
};

texture HEADLIGHT_TEXTURE_OLD;

sampler HEADLIGHT_SAMPLER_OLD = sampler_state
{
    Texture = <HEADLIGHT_TEXTURE_OLD>;
    MagFilter = Linear;
    MipFilter = None;
    MinFilter = Linear;
    AddressU = Clamp;
    AddressV = Clamp;
};

sampler HEADLIGHT_CLIP_SAMPLER = sampler_state
{
    Texture = <HEADLIGHT_CLIP_TEXTURE>;
    AddressU = Clamp;
    AddressV = Clamp;
    MipFilter = None;
    MinFilter = Linear;
    MagFilter = Linear;
};

float headlight_colour_scale = 0.5;

struct vs_world_p0_VS_IN
{
    float4 position : POSITION;
    float4 color : COLOR;
    float4 texcoord : TEXCOORD;
    float4 normal : NORMAL;
};

struct vs_world_p0_VS_OUT
{
    float4 position : POSITION;
    float4 color : COLOR;
    float4 texcoord : TEXCOORD;
    float3 texcoord1 : TEXCOORD1;
    float4 texcoord2 : TEXCOORD2;
    float fog : FOG;
};

// Techniques: world (vs_2_0, vs_3_0)
vs_world_p0_VS_OUT vs_world_p0(vs_world_p0_VS_IN i)
{
    vs_world_p0_VS_OUT o;

    float4 t0 = mul(i.position, WorldViewProj);
    o.position = t0;
    o.color = float4(pow(i.color.xyz, cvVertexPowerBrightness.x) * cvVertexPowerBrightness.yyy, i.color.w);
    o.texcoord = float4(i.texcoord.xyz + cvTextureOffset.xyz, cfMipMapBias);
    o.texcoord1 = i.normal.xyz;
    o.texcoord2 = mul(i.position, cmWorldMat);
    o.fog = pow(1 - saturate((cvFogValue.x - t0.z) * cvFogValue.y), cvFogValue.w) * cvFogValue.z * -cfFogEnable + 1;

    return o;
}

struct ps_world_p0_PS_IN
{
    half4 color : COLOR;
    half4 texcoord : TEXCOORD;
    half3 texcoord1 : TEXCOORD1;
    float3 texcoord2 : TEXCOORD2;
    half fog : FOG;
};

half4 ps_world_p0(ps_world_p0_PS_IN i) : COLOR
{
    half t0 = 2 * pow(saturate(i.texcoord1.z), 14) + 1;
    float3 t1 = cavWorldHeadlightPosition[0].xyz - i.texcoord2;
    float t2 = length(t1);
    half t3 = saturate(-0.00425531901 * (half)t2 + 1);
    float3 t4 = t1 / t2;
    float t5 = 1 - abs(dot(cavWorldHeadlightUpDirection[0].xyz, t4));
    float3 t6 = cavWorldHeadlightPosition[1].xyz - i.texcoord2;
    float t7 = length(t6);
    half t8 = saturate(-0.00425531901 * (half)t7 + 1);
    float3 t9 = t6 / t7;
    float t10 = 1 - abs(dot(cavWorldHeadlightUpDirection[1].xyz, t9));
    half4 t11 = tex2Dbias(DIFFUSEMAP_SAMPLER, i.texcoord);
    half3 t12 = (half3)transpose(cmWorldMatTranspose)[0].xyz * i.texcoord1.x + (half3)transpose(cmWorldMatTranspose)[1].xyz * i.texcoord1.y + (half3)transpose(cmWorldMatTranspose)[2].xyz * i.texcoord1.z;
    half t13 = 2.47000003 * (half)saturate(t10 * (t10 * t10) - 0.400000006);
    half t14 = min((3.5 * (t8 * t8)) * (half)pow(saturate(dot(t9, -cavWorldHeadlightDirection[1].xyz)), 3.70000005), 2.70000005);
    half t15 = 2.47000003 * (half)saturate(t5 * (t5 * t5) - 0.400000006);
    half t16 = min((3.5 * (t3 * t3)) * (half)pow(saturate(dot(t4, -cavWorldHeadlightDirection[0].xyz)), 3.70000005), 2.70000005);
    half3 t17 = t12;
    half t18 = t14 * (saturate(abs(dot(t9, t17))) * t0) * t13;
    half t19 = min((half)(t0 * saturate(abs(dot(t4, t17))) * t16 * t15 + t18), 2);
    return float4(i.fog * (half3)(((half)cfFogEnable * t19 + i.color.xyz) * t11.xyz - cvFogColour.xyz) + (half3)cvFogColour.xyz, t11.w * i.color.w);
}

struct vs_lowlod_p0_VS_IN
{
    float4 position : POSITION;
    float4 color : COLOR;
    float4 texcoord : TEXCOORD;
};

struct vs_lowlod_p0_VS_OUT
{
    float4 color : COLOR;
    float4 position : POSITION;
    float2 texcoord : TEXCOORD;
};

// Techniques: lowlod (vs_1_1)
vs_lowlod_p0_VS_OUT vs_lowlod_p0(vs_lowlod_p0_VS_IN i)
{
    vs_lowlod_p0_VS_OUT o;

    o.color = float4(lit(i.color.x, i.color.x, cvVertexPowerBrightness.x).zzz * cvVertexPowerBrightness.yyy, i.color.w);
    o.position = mul(i.position, WorldViewProj);
    o.texcoord = i.texcoord.xy + cvTextureOffset.xy;

    return o;
}

struct ps_lowlod_p0_PS_IN
{
    float4 color : COLOR;
    half2 texcoord : TEXCOORD;
};

half4 ps_lowlod_p0(ps_lowlod_p0_PS_IN i) : COLOR
{
    half4 t0 = tex2D(DIFFUSEMAP_SAMPLER, i.texcoord);
    return (half4)(t0 * i.color);
}

struct vs_world_p0_VS_IN
{
    float4 position : POSITION;
    float4 color : COLOR;
    float4 texcoord : TEXCOORD;
    float4 normal : NORMAL;
};

struct vs_world_p0_VS_OUT
{
    float4 color : COLOR;
    float fog : FOG;
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
    float3 texcoord1 : TEXCOORD1;
    float4 texcoord2 : TEXCOORD2;
};

// Techniques: world (vs_2_0, vs_3_0)
vs_world_p0_VS_OUT vs_world_p0(vs_world_p0_VS_IN i)
{
    vs_world_p0_VS_OUT o;

    float4 t0 = mul(i.position, WorldViewProj);
    float2 t2 = 1 - (saturate((cvFogValue.x - t0.z) * cvFogValue.y));
    o.color = float4(lit(i.color.x, i.color.x, cvVertexPowerBrightness.x).zzz * cvVertexPowerBrightness.yyy, i.color.w);
    o.fog = (lit(t2.x, t2.y, cvFogValue.w).z * cvFogValue.z) * -cfFogEnable + 1;
    o.position = t0;
    o.texcoord = float4(i.texcoord.xyz + cvTextureOffset.xyz, cfMipMapBias);
    o.texcoord1 = i.normal.xyz;
    o.texcoord2 = mul(i.position, cmWorldMat);

    return o;
}

struct ps_world_p0_PS_IN
{
    float4 color : COLOR;
    half4 texcoord : TEXCOORD;
    half3 texcoord1 : TEXCOORD1;
    float3 texcoord2 : TEXCOORD2;
};

half4 ps_world_p0(ps_world_p0_PS_IN i) : COLOR
{
    float3 t0 = cavWorldHeadlightPosition[0].xyz - i.texcoord2;
    float t1 = length(t0);
    half t2 = saturate(-0.00425531901 * (half)t1 + 1);
    float3 t3 = t0 / t1;
    float t4 = 1 - abs(dot(cavWorldHeadlightUpDirection[0].xyz, t3));
    half4 t5 = tex2Dbias(DIFFUSEMAP_SAMPLER, i.texcoord);
    half3 t6 = (half3)transpose(cmWorldMatTranspose)[0].xyz * i.texcoord1.x + (half3)transpose(cmWorldMatTranspose)[1].xyz * i.texcoord1.y + (half3)transpose(cmWorldMatTranspose)[2].xyz * i.texcoord1.z;
    half t7 = 2.47000003 * (half)saturate(t4 * (t4 * t4) - 0.400000006);
    half t8 = 2 * pow(saturate(i.texcoord1.z), 14) + 1;
    half t9 = min((3.5 * (t2 * t2)) * (half)pow(saturate(dot(t3, -cavWorldHeadlightDirection[0].xyz)), 3.70000005), 2.70000005);
    half t10 = min((half)(t9 * (saturate(abs(dot(t3, t6))) * t8) * t7), 2);
    return (half4)(t5 * float4((half3)(cfFogEnable * t10 + i.color.xyz), i.color.w));
}

struct vs_world_1_1_p0_VS_IN
{
    float4 position : POSITION;
    float4 color : COLOR;
    float4 texcoord : TEXCOORD;
};

struct vs_world_1_1_p0_VS_OUT
{
    float4 color : COLOR;
    float fog : FOG;
    float4 position : POSITION;
    float2 texcoord : TEXCOORD;
    float4 texcoord1 : TEXCOORD1;
    float4 texcoord2 : TEXCOORD2;
};

// Techniques: world_1_1 (vs_1_1)
vs_world_1_1_p0_VS_OUT vs_world_1_1_p0(vs_world_1_1_p0_VS_IN i)
{
    vs_world_1_1_p0_VS_OUT o;

    float4 t0 = mul(i.position, WorldViewProj);
    float4 t2 = mul(i.position, cmHeadlight1WVP);
    float2 t3 = 1 - (saturate((cvFogValue.x - t0.z) * cvFogValue.y));
    o.color = float4(lit(i.color.x, i.color.x, cvVertexPowerBrightness.x).zzz * cvVertexPowerBrightness.yyy, i.color.w);
    o.fog = (lit(t3.x, t3.y, cvFogValue.w).z * cvFogValue.z) * -cfFogEnable + 1;
    o.position = t0;
    o.texcoord = i.texcoord.xy + cvTextureOffset.xy;
    o.texcoord1 = t2;
    o.texcoord2 = float4(0.00499999989 * t2.w + 0.5, 0, 1, 1);

    return o;
}

struct ps_world_1_1_p0_PS_IN
{
    float2 texcoord : TEXCOORD;
    float2 texcoord1 : TEXCOORD1;
    float2 texcoord2 : TEXCOORD2;
    float4 color : COLOR;
};

float4 ps_world_1_1_p0(ps_world_1_1_p0_PS_IN i) : COLOR
{
    float4 t0 = tex2D(DIFFUSEMAP_SAMPLER, i.texcoord);
    float3 t1 = tex2D(HEADLIGHT_CLIP_SAMPLER, i.texcoord2).xyz;
    float3 t2 = tex2D(HEADLIGHT_SAMPLER_OLD, i.texcoord1).xyz;
    return float4(t1 * (t2 * headlight_colour_scale) + t0.xyz * i.color.xyz, t0.w * i.color.w);
}

technique world <int shader = 3;>
{
    pass p0
    {
        VertexShader = compile vs_3_0 vs_world_p0();
        PixelShader = compile ps_3_0 ps_world_p0();
    }
}

technique lowlod <int shader = 2;>
{
    pass p0
    {
        VertexShader = compile vs_1_1 vs_lowlod_p0();
        PixelShader = compile ps_2_0 ps_lowlod_p0();
    }
}

technique world <int shader = 2;>
{
    pass p0
    {
        FogEnable = (cfFogEnable);
        FogColor = (FogColor);
        VertexShader = compile vs_2_0 vs_world_p0();
        PixelShader = compile ps_2_0 ps_world_p0();
    }
}

technique world_1_1 <int shader = 1;>
{
    pass p0
    {
        FogEnable = TRUE;
        FogColor = (FogColor);
        ColorWriteEnable = (ColorWriteMode);
        ZFunc = LessEqual;
        CullMode = (Cull_Mode);
        TextureTransformFlags[1] = 256;
        VertexShader = compile vs_1_1 vs_world_1_1_p0();
        PixelShader = compile ps_1_1 ps_world_1_1_p0();
    }
}
