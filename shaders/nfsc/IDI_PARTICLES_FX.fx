// Effect: IDI_PARTICLES_FX
// Decompiled from the RCData resources of NFSC.exe (SHA-256 5079564ca702a0556c5da78981d938a790d16d551f4936b8c3241d6cfd8088fc)
// with HlslDecompiler, then normalized mechanically (single-use temporaries
// inlined, shader functions renamed, technique annotations added).
// This is reconstructed HLSL, not the original source.

// Effect: IDI_PARTICLES_FX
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
shared float4x4 cmWorldMat : REG_cmWorldMat;
shared float4x4 cmPrevWorldViewProj : REG_cmPrevWorldViewProj;
shared float4 cvBaseAlphaRef : REG_cvBaseAlphaRef;
float4 cvTextureOffset : REG_cvTextureOffset;
float3 cvLocalEyePos;
float magnitude_debug = 1;
shared float4x4 cmWorldView : REG_cmWorldView;
float4 cavLightColours[10] : REG_cavLightColours;
float4 cavLightPositions[10] : REG_cavLightPositions;
float4 cavLightDirections[10] : REG_cavLightDirections;
float3 ambient_colour = float3(0.8, 0.8, 0.8);
texture NORMALMAP_TEXTURE;
texture DIFFUSEMAP_TEXTURE;

sampler DIFFUSEMAP_SAMPLER = sampler_state
{
    Texture = <DIFFUSEMAP_TEXTURE>;
    AddressU = Wrap;
    AddressV = Wrap;
    MipFilter = Linear;
    MinFilter = Linear;
    MagFilter = Linear;
};

sampler NORMALMAP_SAMPLER = sampler_state
{
    Texture = <NORMALMAP_TEXTURE>;
    AddressU = Clamp;
    AddressV = Clamp;
    MipFilter = None;
    MinFilter = Point;
    MagFilter = Point;
};

texture HEIGHTMAP_TEXTURE;

sampler HEIGHTMAP_SAMPLER = sampler_state
{
    Texture = <HEIGHTMAP_TEXTURE>;
    AddressU = Wrap;
    AddressV = Wrap;
    MipFilter = None;
    MinFilter = Linear;
    MagFilter = Linear;
};

struct vs_fuzzz_p0_VS_IN
{
    float4 position : POSITION;
    float4 color : COLOR;
    float4 texcoord : TEXCOORD;
    float4 texcoord1 : TEXCOORD1;
    float4 texcoord2 : TEXCOORD2;
};

struct vs_fuzzz_p0_VS_OUT
{
    float4 color : COLOR;
    float3 color1 : COLOR1;
    float4 position : POSITION;
    float2 texcoord : TEXCOORD;
    float4 texcoord1 : TEXCOORD1;
    float3 texcoord2 : TEXCOORD2;
    float3 texcoord4 : TEXCOORD4;
};

// Techniques: fuzzz (vs_1_1), no_fuzzz (vs_1_1)
// Techniques: fuzzz (vs_1_1), no_fuzzz (vs_1_1)
vs_fuzzz_p0_VS_OUT vs_fuzzz_p0(vs_fuzzz_p0_VS_IN i)
{
    vs_fuzzz_p0_VS_OUT o;

    float3 t0 = mul(i.position, (float4x3)cmWorldMat);
    float3 t2 = normalize((cvLocalEyePos - t0));
    float3 t4 = normalize((cavLightPositions[i.texcoord2.x].xyz - t0));
    float3 t6 = float3(mul(i.position, (float4x2)WorldViewProj), dot(transpose(WorldViewProj)[3], i.position));
    float2 t7 = 6.28318548 * frac(0.159154937 * i.texcoord1.z + float2(0.25, 0.5)) - 3.14159274;
    float2 t8 = t7 * t7;
    float2 t9 = t8 * (t8 * (t8 * (t8 * (-0.000000252398507 * t8 + 0.0000247609005) - 0.00138883968) + 0.0416666418) - 0.5) + 1;
    float t11 = dot(transpose(WorldViewProj)[2], i.position);
    float3 t12 = normalize(transpose(cmWorldView)[2].xyz);
    float3 t13 = (1 - t9.y) * t12;
    float3 t14 = t13 * t12 + t9.y;
    float3 t15 = t13.yzx * t12 - t9.x * t12.zxy;
    float t16 = dot(float2(t13.z, t9.x), t12.xy);
    float t17 = dot(float2(t13.x, t9.x), t12.yz);
    float t18 = dot(float2(t9.x, t13.y), t12.xz);
    float t20 = (0 < i.texcoord1.z) ? 1 : 0;
    float3 t21 = lerp(transpose(cmWorldView)[0].xyz, float3(dot(transpose(cmWorldView)[0].xyz, float3(t14.x, t15.x, t16)), dot(transpose(cmWorldView)[0].xyz, float3(t17, t14.y, t15.y)), dot(transpose(cmWorldView)[0].xyz, float3(t15.z, t18, t14.z))), t20);
    float3 t22 = lerp(transpose(cmWorldView)[1].xyz, float3(dot(transpose(cmWorldView)[1].xyz, float3(t14.x, t15.x, t16)), dot(transpose(cmWorldView)[1].xyz, float3(t17, t14.y, t15.y)), dot(transpose(cmWorldView)[1].xyz, float3(t15.z, t18, t14.z))), t20);
    float3 t23 = (t21 * i.texcoord1.x + t22 * i.texcoord1.y) + i.position.xyz;
    float3 t24 = float3(mul(float4(t23, i.position.w), (float4x2)WorldViewProj), dot(transpose(WorldViewProj)[3], float4(t23, i.position.w)));
    float t25 = length(t24.yx / t24.z - t6.yx / t6.z);
    float t26 = min(t25, 0.649999976) / t25;
    float t27 = dot(transpose(WorldViewProj)[2], float4(t23, i.position.w));
    float3 t30 = float3((t4.x * t21.x + t4.y * t21.y) + t4.z * t21.z, (t4.x * t22.x + t4.y * t22.y) + t4.z * t22.z, dot(t4, (-transpose(cmWorldView)[2].xyz)));
    o.color = saturate(2 * i.color);
    o.color1 = (saturate(dot(t4, -cavLightDirections[i.texcoord2.x].xyz))) * cavLightColours[i.texcoord2.x].xyz;
    o.position = float4(lerp(t6.xy, t24.xy, t26), lerp(t11, t27, t26), lerp(t6.z, t24.z, t26));
    o.texcoord = i.texcoord.xy + cvTextureOffset.xy;
    o.texcoord1 = float4(float2(0.5, -0.5) * (lerp(t6.xy, t24.xy, t26) / lerp(t6.z, t24.z, t26)) + 0.5, lerp(t11, t27, t26) / lerp(t6.z, t24.z, t26), saturate(-0.0500000007 * (lerp(t11, t27, t26) / lerp(t6.z, t24.z, t26)) + 0.0500000007));
    o.texcoord2 = t30;
    o.texcoord4 = 0.5 * (float3(t2.x * t21.x + t2.y * t21.y + t2.z * t21.z, t2.x * t22.x + t2.y * t22.y + t2.z * t22.z, dot(t2, -transpose(cmWorldView)[2].xyz)) + t30);

    return o;
}

struct ps_fuzzz_p0_PS_IN
{
    float4 color : COLOR;
    float3 color1 : COLOR1;
    float2 texcoord : TEXCOORD;
    float3 texcoord2 : TEXCOORD2;
    float3 texcoord4 : TEXCOORD4;
};

// Techniques: fuzzz (ps_2_0), no_fuzzz (ps_2_0)
float4 ps_fuzzz_p0(ps_fuzzz_p0_PS_IN i) : COLOR
{
    float4 t0 = tex2D(DIFFUSEMAP_SAMPLER, i.texcoord);
    float3 t2 = (2 * (tex2D(NORMALMAP_SAMPLER, i.texcoord).xyz) - 1) * magnitude_debug;
    return float4((0.400000006 * (pow(saturate(dot(t2, normalize(i.texcoord4))), 10)) + ambient_colour + (saturate(dot(t2, normalize(i.texcoord2)))) * i.color1) * (t0.xyz * i.color.xyz), t0.w * i.color.w);
}

struct ps_no_fuzzz_p0_PS_IN
{
    float2 texcoord : TEXCOORD;
    float4 color : COLOR;
};

// Techniques: no_fuzzz (ps_1_1)
float4 ps_no_fuzzz_p0(ps_no_fuzzz_p0_PS_IN i) : COLOR
{
    float4 t0 = tex2D(DIFFUSEMAP_SAMPLER, i.texcoord);
    return float4(t0.xyz * i.color.xyz * ambient_colour, t0.w * i.color.w);
}

struct vs_streak_flares_p0_VS_IN
{
    float4 position : POSITION;
    float4 color : COLOR;
    float4 texcoord : TEXCOORD;
    float4 texcoord1 : TEXCOORD1;
};

struct vs_streak_flares_p0_VS_OUT
{
    float4 color : COLOR;
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
};

// Techniques: streak_flares (vs_1_1)
// Techniques: streak_flares (vs_1_1)
vs_streak_flares_p0_VS_OUT vs_streak_flares_p0(vs_streak_flares_p0_VS_IN i)
{
    vs_streak_flares_p0_VS_OUT o;

    float4 t1 = mul(i.position, cmPrevWorldViewProj);
    float4 t2 = mul(i.position, cmWorldViewProj);
    float t3 = length(mul(float4((0.100000001 * min(abs(i.texcoord1.y), abs(i.texcoord1.x)) + i.position.xyz), i.position.w), (float4x2)cmWorldViewProj).yx - t2.yx);
    float3 t4 = t1.xyz / t1.w - t2.xyz / t2.w;
    float t5 = length(t4);
    float3 t6 = (0 < i.texcoord1.wxy) ? 1 : 0;
    float4 t7 = lerp(t1, t2, t6.y);
    float2 t8 = t4.xy / t5;
    o.color = lerp(i.color, i.color * (0.5 * t6.y + 0.5), t6.x);
    o.position = t6.x * (float4(sign(i.texcoord1.y) * (-t8.y * t3) + t7.x, sign(i.texcoord1.y) * (t8.x * t3) + t7.y, t7.zw) - 1000) + 1000;
    o.texcoord = float4(lerp(i.texcoord.x, lerp(min(10 * t5, 1), 0, t6.y), t6.x), lerp(i.texcoord.y, lerp(cvBaseAlphaRef.w, cvBaseAlphaRef.z, t6.z), t6.x), lerp(i.texcoord.z, 1 - t6.y, t6.x), -5);

    return o;
}

struct ps_streak_flares_p0_PS_IN
{
    float4 color : COLOR;
    float4 texcoord : TEXCOORD;
};

// Techniques: streak_flares (ps_2_0)
float4 ps_streak_flares_p0(ps_streak_flares_p0_PS_IN i) : COLOR
{
    return (tex2Dbias(DIFFUSEMAP_SAMPLER, i.texcoord)) * i.color;
}

struct ps_streak_flares_p0_PS_IN
{
    float2 texcoord : TEXCOORD;
    float4 color : COLOR;
};

// Techniques: streak_flares (ps_1_1), flares (ps_1_1)
float4 ps_streak_flares_p0_(ps_streak_flares_p0_PS_IN i) : COLOR
{
    return (tex2D(DIFFUSEMAP_SAMPLER, i.texcoord)) * i.color;
}

struct vs_flares_p0_vs_1_1_VS_IN
{
    float4 position : POSITION;
    float4 color : COLOR;
    float4 texcoord : TEXCOORD;
    float4 texcoord1 : TEXCOORD1;
};

struct vs_flares_p0_vs_1_1_VS_OUT
{
    float4 color : COLOR;
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
    float4 texcoord1 : TEXCOORD1;
};

// Techniques: flares (vs_1_1)
// Techniques: flares (vs_1_1)
vs_flares_p0_vs_1_1_VS_OUT vs_flares_p0_vs_1_1(vs_flares_p0_vs_1_1_VS_IN i)
{
    vs_flares_p0_vs_1_1_VS_OUT o;

    float2 t0 = 6.28318548 * frac(0.159154937 * i.texcoord1.z + float2(0.25, 0.5)) - 3.14159274;
    float2 t1 = t0 * t0;
    float2 t2 = t1 * (t1 * (t1 * (t1 * (-0.000000252398507 * t1 + 0.0000247609005) - 0.00138883968) + 0.0416666418) - 0.5) + 1;
    float3 t4 = normalize(transpose(cmWorldView)[2].xyz);
    float3 t5 = (1 - t2.y) * t4;
    float3 t6 = t5 * t4 + t2.y;
    float3 t7 = t5.yzx * t4 - t2.x * t4.zxy;
    float t11 = (0 < i.texcoord1.z) ? 1 : 0;
    float4 t14 = mul(float4(((float3(dot(lerp(float2(cmWorldView[0][0], cmWorldView[0][1]), mul(float3(t6.x, t7.x, (dot(float2(t5.z, t2.x), t4.xy))), (float3x2)cmWorldView), t11), i.texcoord1.xy), dot(lerp(float2(cmWorldView[1][0], cmWorldView[1][1]), mul(float3((dot(float2(t5.x, t2.x), t4.yz)), t6.y, t7.y), (float3x2)cmWorldView), t11), i.texcoord1.xy), dot(lerp(float2(cmWorldView[2][0], cmWorldView[2][1]), mul(float3(t7.z, (dot(float2(t2.x, t5.y), t4.xz)), t6.z), (float3x2)cmWorldView), t11), i.texcoord1.xy))) + i.position.xyz), i.position.w), WorldViewProj);
    o.color = i.color;
    o.position = t14;
    o.texcoord = float4(i.texcoord.xyz, -5);
    o.texcoord1 = float4(float2(0.5, -0.5) * (t14.xy / t14.w) + 0.5, t14.z / t14.w, saturate(-0.0500000007 * (t14.z / t14.w) + 0.0500000007));

    return o;
}

struct ps_flares_p0_PS_IN
{
    float4 color : COLOR;
    float4 texcoord : TEXCOORD;
    float4 texcoord1 : TEXCOORD1;
};

// Techniques: flares (ps_2_0)
float4 ps_flares_p0(ps_flares_p0_PS_IN i) : COLOR
{
    float4 t1 = tex2Dbias(DIFFUSEMAP_SAMPLER, i.texcoord);
    return float4(t1.xyz * i.color.xyz, saturate(saturate((0.400000006 * i.texcoord1.w - (i.texcoord1.z - (tex2D(HEIGHTMAP_SAMPLER, i.texcoord1.xy).x))) / i.texcoord1.w) + cvBaseAlphaRef.x) * (t1.w * i.color.w));
}

struct vs_flares_p0_vs_1_1_2_VS_IN
{
    float4 position : POSITION;
    float4 color : COLOR;
    float4 texcoord : TEXCOORD;
    float4 texcoord1 : TEXCOORD1;
};

struct vs_flares_p0_vs_1_1_2_VS_OUT
{
    float4 color : COLOR;
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
};

// Techniques: flares (vs_1_1)
// Techniques: flares (vs_1_1)
vs_flares_p0_vs_1_1_2_VS_OUT vs_flares_p0_vs_1_1_2(vs_flares_p0_vs_1_1_2_VS_IN i)
{
    vs_flares_p0_vs_1_1_2_VS_OUT o;

    float2 t0 = 6.28318548 * frac(0.159154937 * i.texcoord1.z + float2(0.25, 0.5)) - 3.14159274;
    float2 t1 = t0 * t0;
    float2 t2 = t1 * (t1 * (t1 * (t1 * (-0.000000252398507 * t1 + 0.0000247609005) - 0.00138883968) + 0.0416666418) - 0.5) + 1;
    float3 t4 = normalize(transpose(cmWorldView)[2].xyz);
    float3 t5 = (1 - t2.y) * t4;
    float3 t6 = t5 * t4 + t2.y;
    float3 t7 = t5.yzx * t4 - t2.x * t4.zxy;
    float t11 = (0 < i.texcoord1.z) ? 1 : 0;
    o.color = i.color;
    o.position = mul(float4(((float3(dot(lerp(float2(cmWorldView[0][0], cmWorldView[0][1]), mul(float3(t6.x, t7.x, (dot(float2(t5.z, t2.x), t4.xy))), (float3x2)cmWorldView), t11), i.texcoord1.xy), dot(lerp(float2(cmWorldView[1][0], cmWorldView[1][1]), mul(float3((dot(float2(t5.x, t2.x), t4.yz)), t6.y, t7.y), (float3x2)cmWorldView), t11), i.texcoord1.xy), dot(lerp(float2(cmWorldView[2][0], cmWorldView[2][1]), mul(float3(t7.z, (dot(float2(t2.x, t5.y), t4.xz)), t6.z), (float3x2)cmWorldView), t11), i.texcoord1.xy))) + i.position.xyz), i.position.w), WorldViewProj);
    o.texcoord = i.texcoord;

    return o;
}

technique fuzzz <int shader = 2;>
{
    pass p0
    {
        FogEnable = FALSE;
        ColorWriteEnable = 7;
        ZEnable = TRUE;
        ZWriteEnable = FALSE;
        ZFunc = LessEqual;
        CullMode = None;
        VertexShader = compile vs_1_1 vs_fuzzz_p0();
        PixelShader = compile ps_2_0 ps_fuzzz_p0();
    }
}

technique no_fuzzz <int shader = 2;>
{
    pass p0
    {
        FogEnable = FALSE;
        ColorWriteEnable = 7;
        ZEnable = TRUE;
        ZWriteEnable = FALSE;
        ZFunc = LessEqual;
        CullMode = None;
        VertexShader = compile vs_1_1 vs_fuzzz_p0();
        PixelShader = compile ps_2_0 ps_fuzzz_p0();
    }
}

technique no_fuzzz <int shader = 1;>
{
    pass p0
    {
        FogEnable = FALSE;
        ColorWriteEnable = 7;
        ZEnable = TRUE;
        ZWriteEnable = FALSE;
        ZFunc = LessEqual;
        CullMode = None;
        VertexShader = compile vs_1_1 vs_fuzzz_p0();
        PixelShader = compile ps_1_1 ps_no_fuzzz_p0();
    }
}

technique streak_flares <int shader = 2;>
{
    pass p0
    {
        CullMode = None;
        AlphaBlendEnable = TRUE;
        SrcBlend = SrcAlpha;
        DestBlend = One;
        ZEnable = TRUE;
        ZWriteEnable = FALSE;
        VertexShader = compile vs_1_1 vs_streak_flares_p0();
        PixelShader = compile ps_2_0 ps_streak_flares_p0();
    }
}

technique streak_flares <int shader = 1;>
{
    pass p0
    {
        CullMode = None;
        AlphaBlendEnable = TRUE;
        SrcBlend = SrcAlpha;
        DestBlend = One;
        ZEnable = TRUE;
        ZWriteEnable = FALSE;
        VertexShader = compile vs_1_1 vs_streak_flares_p0();
        PixelShader = compile ps_1_1 ps_streak_flares_p0_();
    }
}

technique flares <int shader = 2;>
{
    pass p0
    {
        CullMode = None;
        AlphaBlendEnable = TRUE;
        SrcBlend = SrcAlpha;
        DestBlend = One;
        ZEnable = TRUE;
        ZWriteEnable = FALSE;
        VertexShader = compile vs_1_1 vs_flares_p0_vs_1_1();
        PixelShader = compile ps_2_0 ps_flares_p0();
    }
}

technique flares <int shader = 1;>
{
    pass p0
    {
        CullMode = None;
        AlphaBlendEnable = TRUE;
        SrcBlend = SrcAlpha;
        DestBlend = One;
        ZEnable = TRUE;
        ZWriteEnable = FALSE;
        VertexShader = compile vs_1_1 vs_flares_p0_vs_1_1_2();
        PixelShader = compile ps_1_1 ps_streak_flares_p0_();
    }
}
