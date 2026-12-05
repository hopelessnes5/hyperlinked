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

struct vs_visualtreatment_p0_VS_IN
{
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
};

struct vs_visualtreatment_p0_VS_OUT
{
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
};

// Techniques: visualtreatment (vs_1_1), screen_passthru (vs_1_1)
vs_visualtreatment_p0_VS_OUT vs_visualtreatment_p0(vs_visualtreatment_p0_VS_IN i)
{
    vs_visualtreatment_p0_VS_OUT o;

    o.position = i.position;
    o.texcoord = i.texcoord;

    return o;
}

half4 ps_visualtreatment_p0(half2 texcoord : TEXCOORD) : COLOR
{
    half4 t0 = tex2D(DIFFUSEMAP_SAMPLER, texcoord);
    half3 t1 = tex2D(MISCMAP3_SAMPLER, texcoord).xyz;
    half t2 = tex2D(MISCMAP2_SAMPLER, texcoord).z;
    half3 t3 = tex3D(VOLUMEMAP_SAMPLER, (half3)(cfBloomScale * t1 + t0.xyz)).xyz;
    half3 t4 = t3 * t2;
    return half4((half3)(t4 * cvVisualTreatmentParams.x), t0.w);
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
vs_visualtreatment_enchanced_p0_VS_OUT vs_visualtreatment_enchanced_p0(vs_visualtreatment_enchanced_p0_VS_IN i)
{
    vs_visualtreatment_enchanced_p0_VS_OUT o;

    o.position = i.position;
    o.texcoord = i.texcoord;

    return o;
}

half4 ps_visualtreatment_enchanced_p0(half2 texcoord : TEXCOORD) : COLOR
{
    half t0 = tex2D(DEPTHBUFFER_SAMPLER, texcoord).x;
    half t1 = 1 - -(t0 - 1) * (t0 - 1) >= 0 ? 0.999999881 : t0;
    half4 t2 = tex2D(DIFFUSEMAP_SAMPLER, texcoord);
    half2 t3 = tex2D(MISCMAP2_SAMPLER, texcoord).yz;
    half t4 = saturate(t3.x) * cvVisualTreatmentParams.y;
    half3 t5 = tex2D(MISCMAP3_SAMPLER, texcoord).xyz;
    half t6 = 1 / t1;
    half t7 = abs((half)(t6 - cvDepthOfFieldParams.x));
    half t8 = t7 - cvDepthOfFieldParams.y;
    half t9 = saturate(t1 * (half)(t8 * cvDepthOfFieldParams.z));
    float t10 = -t9 >= 0 ? 0.5 : 0;
    half t11 = t9 * cvDepthOfFieldParams.w;
    half t12 = saturate(t11);
    half t13 = t11;
    half3 t14 = tex2Dbias(MISCMAP6_SAMPLER, half4(texcoord, 0, t13)).xyz;
    half3 t15 = lerp(t2.xyz, t14, t12);
    half2 t16 = t10 + t15.yz;
    half t17 = 0.300000012 * (1 - t9) + t15.x;
    half t18 = t10 + t17;
    half3 t19 = float3(-cbDrawDepthOfField >= 0 ? t15.x : t18, -cbDrawDepthOfField >= 0 ? t15.yz : t16);
    half4 t20 = float4(-cbDepthOfFieldEnabled >= 0 ? t2.xyz : t19, -cbDepthOfFieldEnabled >= 0 ? t2.w : t2.w);
    half t21 = t20.x;
    half2 t22 = t20.yz;
    half3 t23 = tex3D(VOLUMEMAP_SAMPLER, float3(t21, t22)).xyz;
    half3 t24 = tex3D(BLENDVOLUMEMAP_SAMPLER, float3(t21, t22)).xyz;
    half3 t25 = lerp(t23, t24, cvVisualTreatmentParams.z);
    half t26 = dot(float3(0.212500006, 0.715399981, 0.0720999986), t25);
    half3 t27 = lerp(t25, t26, t4) * t3.y + (half3)(t5 * cfBloomScale);
    half3 t28 = lerp(t27, cvVisualEffectFadeColour.xyz, cvVisualEffectFadeColour.w);
    return (half4)float4(t28 * cvVisualTreatmentParams.xxx, t20.w);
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

half4 ps_motionblur_p0(ps_motionblur_p0_PS_IN i) : COLOR
{
    float t0 = 0.0434782617 * kWeights[1];
    float t1 = 0.0434782617 * kWeights[0];
    float t2 = 0.0434782617 * kWeights[2];
    float t3 = 0.0434782617 * kWeights[3];
    float t4 = 0.0434782617 * kWeights[4];
    float t5 = 0.0434782617 * kWeights[5];
    float t6 = 0.0434782617 * kWeights[6];
    float t7 = 0.0434782617 * kWeights[7];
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
    half3 t24 = cvBlurParams.x - t9;
    half3 t25 = 1 / t24;
    half t26 = t25.z;
    half t27 = t25.y;
    half3 t28 = float3(t25.x, t27, t26) * t9;
    half3 t29 = max(t9, t28);
    half3 t30 = cvBlurParams.x - t11;
    half3 t31 = 1 / t30;
    half t32 = t31.z;
    half t33 = t31.y;
    half3 t34 = float3(t31.x, t33, t32) * t11;
    half3 t35 = max(t11, t34);
    half4 t36 = float4(t35 * t1 + t29 * t0, t10.w * t1 + t8.w * t0);
    half3 t37 = cvBlurParams.x - t13;
    half3 t38 = 1 / t37;
    half t39 = t38.z;
    half t40 = t38.y;
    half3 t41 = float3(t38.x, t40, t39) * t13;
    half3 t42 = max(t13, t41);
    half4 t43 = half4(t42, t12.w) * t2 + t36;
    half3 t44 = cvBlurParams.x - t15;
    half3 t45 = 1 / t44;
    half t46 = t45.z;
    half t47 = t45.y;
    half3 t48 = float3(t45.x, t47, t46) * t15;
    half3 t49 = max(t15, t48);
    half4 t50 = half4(t49, t14.w) * t3 + t43;
    half3 t51 = cvBlurParams.x - t17;
    half3 t52 = 1 / t51;
    half t53 = t52.z;
    half t54 = t52.y;
    half3 t55 = float3(t52.x, t54, t53) * t17;
    half3 t56 = max(t17, t55);
    half4 t57 = half4(t56, t16.w) * t4 + t50;
    half3 t58 = cvBlurParams.x - t19;
    half3 t59 = 1 / t58;
    half t60 = t59.z;
    half t61 = t59.y;
    half3 t62 = float3(t59.x, t61, t60) * t19;
    half3 t63 = max(t19, t62);
    half4 t64 = half4(t63, t18.w) * t5 + t57;
    half3 t65 = cvBlurParams.x - t21;
    half3 t66 = 1 / t65;
    half t67 = t66.z;
    half t68 = t66.y;
    half3 t69 = float3(t66.x, t68, t67) * t21;
    half3 t70 = max(t21, t69);
    half4 t71 = half4(t70, t20.w) * t6 + t64;
    half3 t72 = cvBlurParams.x - t23;
    half3 t73 = 1 / t72;
    half t74 = t73.z;
    half t75 = t73.y;
    half3 t76 = float3(t73.x, t75, t74) * t23;
    half3 t77 = max(t23, t76);
    return half4(t77, t22.w) * t7 + t71;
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
vs_composite_blur_p0_VS_OUT vs_composite_blur_p0(vs_composite_blur_p0_VS_IN i)
{
    vs_composite_blur_p0_VS_OUT o;

    o.position = i.position;
    o.texcoord = i.texcoord;

    return o;
}

half4 ps_composite_blur_p0(half2 texcoord : TEXCOORD) : COLOR
{
    half4 t0 = tex2D(DIFFUSEMAP_SAMPLER, texcoord);
    half3 t1 = t0.xyz;
    half4 t2 = tex2D(MOTIONBLUR_SAMPLER, texcoord);
    return float4((half)(t2.w * cvBlurParams.x) * (t2.xyz - t1) + t1, t0.w);
}

half4 ps_uvesovercliff_p0(half2 texcoord : TEXCOORD) : COLOR
{
    half2 t0 = texcoord + (half2)cvTextureOffset.xy;
    float2 t1 = t0 >= 0 ? 0.25 : -0.25;
    half3 t2 = tex2D(DIFFUSEMAP_SAMPLER, texcoord).xyz;
    half t3 = 1.60000002 * (half)pow((half)(1.60000002 * (half)dot(float3(0.212500006, 0.715399981, 0.0720999986), t2)), 1.12000000);
    half t4 = t3 * saturate((half)frac(exp2(3.20367098 * (t1.x * frac(t0.x / t1.x) + 3)) * exp2(2.83257604 * (t1.y * frac(t0.y / t1.y) + 3))) - 0.5) - t3;
    return half4(0.300000012 * t4 + t3, 0.300000012 * t4 + t3, 0.300000012 * t4 + t3, t3);
}

half4 ps_uvesovercliffdarken_p0(half2 texcoord : TEXCOORD) : COLOR
{
    half4 t0 = tex2D(DIFFUSEMAP_SAMPLER, texcoord);
    return (half4)float4(lerp(t0.xyz, cvVisualEffectFadeColour.xyz, cvVisualEffectFadeColour.w), t0.w);
}

half4 ps_screen_passthru_p0(half2 texcoord : TEXCOORD) : COLOR
{
    half4 t0 = tex2D(DIFFUSEMAP_SAMPLER, texcoord);
    return t0;
}

struct vs_visualtreatment_p0_VS_IN
{
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
};

struct vs_visualtreatment_p0_VS_OUT
{
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
    float4 texcoord1 : TEXCOORD1;
};

// Techniques: visualtreatment (vs_1_1), screen_passthru (vs_1_1)
vs_visualtreatment_p0_VS_OUT vs_visualtreatment_p0(vs_visualtreatment_p0_VS_IN i)
{
    vs_visualtreatment_p0_VS_OUT o;

    o.position = i.position;
    o.texcoord = i.texcoord;
    o.texcoord1 = i.texcoord;

    return o;
}

struct ps_visualtreatment_p0_PS_IN
{
    float2 texcoord : TEXCOORD;
    float2 texcoord1 : TEXCOORD1;
};

float4 ps_visualtreatment_p0(ps_visualtreatment_p0_PS_IN i) : COLOR
{
    float3 t0 = tex2D(DIFFUSEMAP_SAMPLER, i.texcoord).xyz;
    float3 t1 = tex2D(MISCMAP3_SAMPLER, i.texcoord1).xyz;
    return float4((t1 * cfBloomScale + t0) * cvVisualTreatmentParams.xxx, tex2D(DIFFUSEMAP_SAMPLER, i.texcoord).w);
}

technique visualtreatment <int shader = 2;>
{
    pass p0
    {
        VertexShader = compile vs_1_1 vs_visualtreatment_p0();
        PixelShader = compile ps_2_0 ps_visualtreatment_p0();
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
        VertexShader = compile vs_1_1 vs_visualtreatment_p0();
        PixelShader = compile ps_2_0 ps_screen_passthru_p0();
    }
}

technique visualtreatment <int shader = 1;>
{
    pass p0
    {
        VertexShader = compile vs_1_1 vs_visualtreatment_p0();
        PixelShader = compile ps_1_1 ps_visualtreatment_p0();
    }
}
