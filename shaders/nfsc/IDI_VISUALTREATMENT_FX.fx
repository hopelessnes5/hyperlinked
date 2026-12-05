// Effect: IDI_VISUALTREATMENT_FX
// Decompiled from the RCData resources of NFSC.exe (SHA-256 5079564ca702a0556c5da78981d938a790d16d551f4936b8c3241d6cfd8088fc)
// with HlslDecompiler, then normalized mechanically (single-use temporaries
// inlined, shader functions renamed, technique annotations added).
// This is reconstructed HLSL, not the original source.

// Effect: IDI_VISUALTREATMENT_FX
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
shared float4 cvDownSampleOffset0 : REG_cvDownSampleOffset0;
shared float4 cvDownSampleOffset1 : REG_cvDownSampleOffset1;
shared float4 cvVisualEffectFadeColour : REG_cvVisualEffectFadeColour;
shared float cfVisualEffectFilterBlend : REG_cfVisualEffectFilterBlend;
shared float4 cvVisualTreatmentParams : REG_cvVisualTreatmentParams;
shared float cfBloomScale : REG_cfBloomScale;
shared float4 cvDepthOfFieldParams : REG_cvDepthOfFieldParams;
shared bool cbHDREnabled;
shared bool cbDepthOfFieldEnabled;
shared bool cbDrawDepthOfField;
shared float4 cvBlurParams : REG_cvBlurParams;
float4 cvTextureOffset : REG_cvTextureOffset;
texture DIFFUSEMAP_TEXTURE;

sampler DIFFUSEMAP_SAMPLER = sampler_state
{
    Texture = <DIFFUSEMAP_TEXTURE>;
    AddressU = Clamp;
    AddressV = Clamp;
    MipFilter = None;
    MinFilter = Linear;
    MagFilter = Linear;
};

texture MOTIONBLUR_TEXTURE;

sampler MOTIONBLUR_SAMPLER = sampler_state
{
    Texture = <MOTIONBLUR_TEXTURE>;
    AddressU = Clamp;
    AddressV = Clamp;
    MipFilter = None;
    MinFilter = Linear;
    MagFilter = Linear;
};

texture MISCMAP2_TEXTURE;

sampler MISCMAP2_SAMPLER = sampler_state
{
    Texture = <MISCMAP2_TEXTURE>;
    AddressU = Clamp;
    AddressV = Wrap;
    MipFilter = None;
    MinFilter = Linear;
    MagFilter = Linear;
};

texture MISCMAP3_TEXTURE;

sampler MISCMAP3_SAMPLER = sampler_state
{
    Texture = <MISCMAP3_TEXTURE>;
    AddressU = Clamp;
    AddressV = Clamp;
    MipFilter = None;
    MinFilter = Linear;
    MagFilter = Linear;
};

sampler MISCMAP4_SAMPLER = sampler_state
{
};

texture MISCMAP5_TEXTURE;

sampler MISCMAP5_SAMPLER = sampler_state
{
    Texture = <MISCMAP5_TEXTURE>;
    AddressU = Clamp;
    AddressV = Clamp;
    MipFilter = Linear;
    MinFilter = Linear;
    MagFilter = Linear;
};

texture MISCMAP6_TEXTURE;

sampler MISCMAP6_SAMPLER = sampler_state
{
    Texture = <MISCMAP6_TEXTURE>;
    AddressU = Clamp;
    AddressV = Clamp;
    MipFilter = Linear;
    MinFilter = Linear;
    MagFilter = Linear;
};

texture DEPTHBUFFER_TEXTURE;

sampler DEPTHBUFFER_SAMPLER = sampler_state
{
    Texture = <DEPTHBUFFER_TEXTURE>;
    AddressU = Clamp;
    AddressV = Clamp;
    MipFilter = Linear;
    MinFilter = Linear;
    MagFilter = Linear;
};

texture VOLUMEMAP_TEXTURE;

sampler3D VOLUMEMAP_SAMPLER = sampler_state
{
    Texture = <VOLUMEMAP_TEXTURE>;
    AddressU = Clamp;
    AddressV = Clamp;
    AddressW = Clamp;
    MipFilter = Linear;
    MinFilter = Linear;
    MagFilter = Linear;
};

texture BLENDVOLUMEMAP_TEXTURE;

sampler3D BLENDVOLUMEMAP_SAMPLER = sampler_state
{
    Texture = <BLENDVOLUMEMAP_TEXTURE>;
    AddressU = Clamp;
    AddressV = Clamp;
    AddressW = Clamp;
    MipFilter = Linear;
    MinFilter = Linear;
    MagFilter = Linear;
};

float kWeights[8] = { 6, 5, 4, 3, 2, 1, 1, 1 };

struct vs_visualtreatment_p0_vs_1_1_VS_IN
{
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
};

struct vs_visualtreatment_p0_vs_1_1_VS_OUT
{
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
};

// Techniques: visualtreatment (vs_1_1), screen_passthru (vs_1_1)
// Techniques: visualtreatment (vs_1_1)
vs_visualtreatment_p0_vs_1_1_VS_OUT vs_visualtreatment_p0_vs_1_1(vs_visualtreatment_p0_vs_1_1_VS_IN i)
{
    vs_visualtreatment_p0_vs_1_1_VS_OUT o;

    o.position = i.position;
    o.texcoord = i.texcoord;

    return o;
}

// Techniques: visualtreatment (ps_2_0)
half4 ps_visualtreatment_p0_ps_2_0(half2 texcoord : TEXCOORD) : COLOR
{
    half4 t0 = tex2D(DIFFUSEMAP_SAMPLER, texcoord);
    return half4((half3)(((tex3D(VOLUMEMAP_SAMPLER, (half3)(cfBloomScale * (tex2D(MISCMAP3_SAMPLER, texcoord).xyz) + t0.xyz)).xyz) * (tex2D(MISCMAP2_SAMPLER, texcoord).z)) * cvVisualTreatmentParams.x), t0.w);
}

struct vs_visualtreatment_enchanced_p0_VS_IN
{
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
};

struct vs_visualtreatment_enchanced_p0_VS_OUT
{
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
};

// Techniques: visualtreatment_enchanced (vs_2_0), uvesovercliff (vs_2_0), uvesovercliffdarken (vs_2_0)
// Techniques: visualtreatment_enchanced (vs_2_0), uvesovercliff (vs_2_0), uvesovercliffdarken (vs_2_0)
vs_visualtreatment_enchanced_p0_VS_OUT vs_visualtreatment_enchanced_p0(vs_visualtreatment_enchanced_p0_VS_IN i)
{
    vs_visualtreatment_enchanced_p0_VS_OUT o;

    o.position = i.position;
    o.texcoord = i.texcoord;

    return o;
}

// Techniques: visualtreatment_enchanced (ps_2_0)
half4 ps_visualtreatment_enchanced_p0(half2 texcoord : TEXCOORD) : COLOR
{
    half t0 = tex2D(DEPTHBUFFER_SAMPLER, texcoord).x;
    half t1 = 1 - -(t0 - 1) * (t0 - 1) >= 0 ? 0.999999881 : t0;
    half4 t2 = tex2D(DIFFUSEMAP_SAMPLER, texcoord);
    half2 t3 = tex2D(MISCMAP2_SAMPLER, texcoord).yz;
    half t9 = saturate(t1 * (half)(((abs((half)((1 / t1) - cvDepthOfFieldParams.x))) - cvDepthOfFieldParams.y) * cvDepthOfFieldParams.z));
    float t10 = -t9 >= 0 ? 0.5 : 0;
    half t11 = t9 * cvDepthOfFieldParams.w;
    half3 t15 = lerp(t2.xyz, (tex2Dbias(MISCMAP6_SAMPLER, half4(texcoord, 0, (t11))).xyz), (saturate(t11)));
    half4 t20 = float4(-cbDepthOfFieldEnabled >= 0 ? t2.xyz : (float3(-cbDrawDepthOfField >= 0 ? t15.x : (t10 + (0.300000012 * (1 - t9) + t15.x)), -cbDrawDepthOfField >= 0 ? t15.yz : (t10 + t15.yz))), -cbDepthOfFieldEnabled >= 0 ? t2.w : t2.w);
    half t21 = t20.x;
    half2 t22 = t20.yz;
    half3 t25 = lerp((tex3D(VOLUMEMAP_SAMPLER, float3(t21, t22)).xyz), (tex3D(BLENDVOLUMEMAP_SAMPLER, float3(t21, t22)).xyz), cvVisualTreatmentParams.z);
    return (half4)float4((lerp((lerp(t25, (dot(float3(0.212500006, 0.715399981, 0.0720999986), t25)), (saturate(t3.x) * cvVisualTreatmentParams.y)) * t3.y + (half3)((tex2D(MISCMAP3_SAMPLER, texcoord).xyz) * cfBloomScale)), cvVisualEffectFadeColour.xyz, cvVisualEffectFadeColour.w)) * cvVisualTreatmentParams.xxx, t20.w);
}

struct vs_motionblur_p0_VS_IN
{
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
    float4 texcoord1 : TEXCOORD1;
    float4 texcoord2 : TEXCOORD2;
    float4 texcoord3 : TEXCOORD3;
    float4 texcoord4 : TEXCOORD4;
    float4 texcoord5 : TEXCOORD5;
    float4 texcoord6 : TEXCOORD6;
    float4 texcoord7 : TEXCOORD7;
};

struct vs_motionblur_p0_VS_OUT
{
    float4 position : POSITION;
    float2 texcoord : TEXCOORD;
    float2 texcoord1 : TEXCOORD1;
    float2 texcoord2 : TEXCOORD2;
    float2 texcoord3 : TEXCOORD3;
    float2 texcoord4 : TEXCOORD4;
    float2 texcoord5 : TEXCOORD5;
    float2 texcoord6 : TEXCOORD6;
    float2 texcoord7 : TEXCOORD7;
};

// Techniques: motionblur (vs_3_0)
// Techniques: motionblur (vs_3_0)
vs_motionblur_p0_VS_OUT vs_motionblur_p0(vs_motionblur_p0_VS_IN i)
{
    vs_motionblur_p0_VS_OUT o;

    o.position = i.position;
    o.texcoord = i.texcoord.xy;
    o.texcoord1 = i.texcoord1.xy;
    o.texcoord2 = i.texcoord2.xy;
    o.texcoord3 = i.texcoord3.xy;
    o.texcoord4 = i.texcoord4.xy;
    o.texcoord5 = i.texcoord5.xy;
    o.texcoord6 = i.texcoord6.xy;
    o.texcoord7 = i.texcoord7.xy;

    return o;
}

struct ps_motionblur_p0_PS_IN
{
    float2 texcoord : TEXCOORD;
    float2 texcoord1 : TEXCOORD1;
    float2 texcoord2 : TEXCOORD2;
    float2 texcoord3 : TEXCOORD3;
    float2 texcoord4 : TEXCOORD4;
    float2 texcoord5 : TEXCOORD5;
    float2 texcoord6 : TEXCOORD6;
    float2 texcoord7 : TEXCOORD7;
};

// Techniques: motionblur (ps_3_0)
half4 ps_motionblur_p0(ps_motionblur_p0_PS_IN i) : COLOR
{
    float t0 = 0.0434782617 * kWeights[1];
    float t1 = 0.0434782617 * kWeights[0];
    half4 t8 = tex2D(MOTIONBLUR_SAMPLER, i.texcoord1);
    half3 t9 = t8.xyz;
    half4 t10 = tex2D(MOTIONBLUR_SAMPLER, i.texcoord);
    half3 t11 = t10.xyz;
    half4 t12 = tex2D(MOTIONBLUR_SAMPLER, i.texcoord2);
    half3 t13 = t12.xyz;
    half4 t14 = tex2D(MOTIONBLUR_SAMPLER, i.texcoord3);
    half3 t15 = t14.xyz;
    half4 t16 = tex2D(MOTIONBLUR_SAMPLER, i.texcoord4);
    half3 t17 = t16.xyz;
    half4 t18 = tex2D(MOTIONBLUR_SAMPLER, i.texcoord5);
    half3 t19 = t18.xyz;
    half4 t20 = tex2D(MOTIONBLUR_SAMPLER, i.texcoord6);
    half3 t21 = t20.xyz;
    half4 t22 = tex2D(MOTIONBLUR_SAMPLER, i.texcoord7);
    half3 t23 = t22.xyz;
    half3 t25 = 1 / (cvBlurParams.x - t9);
    half3 t31 = 1 / (cvBlurParams.x - t11);
    half3 t38 = 1 / (cvBlurParams.x - t13);
    half3 t45 = 1 / (cvBlurParams.x - t15);
    half3 t52 = 1 / (cvBlurParams.x - t17);
    half3 t59 = 1 / (cvBlurParams.x - t19);
    half3 t66 = 1 / (cvBlurParams.x - t21);
    half3 t73 = 1 / (cvBlurParams.x - t23);
    return half4((max(t23, (float3(t73.x, (t73.y), (t73.z)) * t23))), t22.w) * (0.0434782617 * kWeights[7]) + (half4((max(t21, (float3(t66.x, (t66.y), (t66.z)) * t21))), t20.w) * (0.0434782617 * kWeights[6]) + (half4((max(t19, (float3(t59.x, (t59.y), (t59.z)) * t19))), t18.w) * (0.0434782617 * kWeights[5]) + (half4((max(t17, (float3(t52.x, (t52.y), (t52.z)) * t17))), t16.w) * (0.0434782617 * kWeights[4]) + (half4((max(t15, (float3(t45.x, (t45.y), (t45.z)) * t15))), t14.w) * (0.0434782617 * kWeights[3]) + (half4((max(t13, (float3(t38.x, (t38.y), (t38.z)) * t13))), t12.w) * (0.0434782617 * kWeights[2]) + (float4((max(t11, (float3(t31.x, (t31.y), (t31.z)) * t11))) * t1 + (max(t9, (float3(t25.x, (t25.y), (t25.z)) * t9))) * t0, t10.w * t1 + t8.w * t0)))))));
}

struct vs_composite_blur_p0_VS_IN
{
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
};

struct vs_composite_blur_p0_VS_OUT
{
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
};

// Techniques: composite_blur (vs_3_0)
// Techniques: composite_blur (vs_3_0)
vs_composite_blur_p0_VS_OUT vs_composite_blur_p0(vs_composite_blur_p0_VS_IN i)
{
    vs_composite_blur_p0_VS_OUT o;

    o.position = i.position;
    o.texcoord = i.texcoord;

    return o;
}

// Techniques: composite_blur (ps_3_0)
half4 ps_composite_blur_p0(half2 texcoord : TEXCOORD) : COLOR
{
    half4 t0 = tex2D(DIFFUSEMAP_SAMPLER, texcoord);
    half3 t1 = t0.xyz;
    half4 t2 = tex2D(MOTIONBLUR_SAMPLER, texcoord);
    return float4((half)(t2.w * cvBlurParams.x) * (t2.xyz - t1) + t1, t0.w);
}

// Techniques: uvesovercliff (ps_2_0)
half4 ps_uvesovercliff_p0(half2 texcoord : TEXCOORD) : COLOR
{
    half2 t0 = texcoord + (half2)cvTextureOffset.xy;
    float2 t1 = t0 >= 0 ? 0.25 : -0.25;
    half t3 = 1.60000002 * (half)pow((half)(1.60000002 * (half)dot(float3(0.212500006, 0.715399981, 0.0720999986), (tex2D(DIFFUSEMAP_SAMPLER, texcoord).xyz))), 1.12000000);
    half t4 = t3 * saturate((half)frac(exp2(3.20367098 * (t1.x * frac(t0.x / t1.x) + 3)) * exp2(2.83257604 * (t1.y * frac(t0.y / t1.y) + 3))) - 0.5) - t3;
    return half4(0.300000012 * t4 + t3, 0.300000012 * t4 + t3, 0.300000012 * t4 + t3, t3);
}

// Techniques: uvesovercliffdarken (ps_2_0)
half4 ps_uvesovercliffdarken_p0(half2 texcoord : TEXCOORD) : COLOR
{
    half4 t0 = tex2D(DIFFUSEMAP_SAMPLER, texcoord);
    return (half4)float4(lerp(t0.xyz, cvVisualEffectFadeColour.xyz, cvVisualEffectFadeColour.w), t0.w);
}

// Techniques: screen_passthru (ps_2_0)
half4 ps_screen_passthru_p0(half2 texcoord : TEXCOORD) : COLOR
{
    return (tex2D(DIFFUSEMAP_SAMPLER, texcoord));
}

struct vs_visualtreatment_p0_vs_1_1_2_VS_IN
{
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
};

struct vs_visualtreatment_p0_vs_1_1_2_VS_OUT
{
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
    float4 texcoord1 : TEXCOORD1;
};

// Techniques: visualtreatment (vs_1_1), screen_passthru (vs_1_1)
// Techniques: screen_passthru (vs_1_1), visualtreatment (vs_1_1)
vs_visualtreatment_p0_vs_1_1_2_VS_OUT vs_visualtreatment_p0_vs_1_1_2(vs_visualtreatment_p0_vs_1_1_2_VS_IN i)
{
    vs_visualtreatment_p0_vs_1_1_2_VS_OUT o;

    o.position = i.position;
    o.texcoord = i.texcoord;
    o.texcoord1 = i.texcoord;

    return o;
}

struct ps_visualtreatment_p0_ps_1_1_PS_IN
{
    float2 texcoord : TEXCOORD;
    float2 texcoord1 : TEXCOORD1;
};

// Techniques: visualtreatment (ps_1_1)
float4 ps_visualtreatment_p0_ps_1_1(ps_visualtreatment_p0_ps_1_1_PS_IN i) : COLOR
{
    return float4(((tex2D(MISCMAP3_SAMPLER, i.texcoord1).xyz) * cfBloomScale + (tex2D(DIFFUSEMAP_SAMPLER, i.texcoord).xyz)) * cvVisualTreatmentParams.xxx, tex2D(DIFFUSEMAP_SAMPLER, i.texcoord).w);
}

technique visualtreatment <int shader = 2;>
{
    pass p0
    {
        VertexShader = compile vs_1_1 vs_visualtreatment_p0_vs_1_1();
        PixelShader = compile ps_2_0 ps_visualtreatment_p0_ps_2_0();
    }
}

technique visualtreatment_enchanced <int shader = 2;>
{
    pass p0
    {
        VertexShader = compile vs_2_0 vs_visualtreatment_enchanced_p0();
        PixelShader = compile ps_2_0 ps_visualtreatment_enchanced_p0();
    }
}

technique motionblur <int shader = 3;>
{
    pass p0
    {
        VertexShader = compile vs_3_0 vs_motionblur_p0();
        PixelShader = compile ps_3_0 ps_motionblur_p0();
    }
}

technique composite_blur <int shader = 3;>
{
    pass p0
    {
        VertexShader = compile vs_3_0 vs_composite_blur_p0();
        PixelShader = compile ps_3_0 ps_composite_blur_p0();
    }
}

technique uvesovercliff <int shader = 2;>
{
    pass p0
    {
        VertexShader = compile vs_2_0 vs_visualtreatment_enchanced_p0();
        PixelShader = compile ps_2_0 ps_uvesovercliff_p0();
    }
}

technique uvesovercliffdarken <int shader = 2;>
{
    pass p0
    {
        VertexShader = compile vs_2_0 vs_visualtreatment_enchanced_p0();
        PixelShader = compile ps_2_0 ps_uvesovercliffdarken_p0();
    }
}

technique screen_passthru <int shader = 2;>
{
    pass p0
    {
        VertexShader = compile vs_1_1 vs_visualtreatment_p0_vs_1_1_2();
        PixelShader = compile ps_2_0 ps_screen_passthru_p0();
    }
}

technique visualtreatment <int shader = 1;>
{
    pass p0
    {
        VertexShader = compile vs_1_1 vs_visualtreatment_p0_vs_1_1_2();
        PixelShader = compile ps_1_1 ps_visualtreatment_p0_ps_1_1();
    }
}
