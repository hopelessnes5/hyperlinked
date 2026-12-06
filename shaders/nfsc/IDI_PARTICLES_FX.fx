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

    // World-space position and view/light directions.
    float3 worldPos = mul(i.position, (float4x3)cmWorldMat);
    float3 viewDir = normalize((cvLocalEyePos - worldPos));
    float3 lightDir = normalize((cavLightPositions[i.texcoord2.x].xyz - worldPos));
    // Projected position (xy from the 4x2 part, z from the fourth row).
    float3 clipPos = float3(mul(i.position, (float4x2)WorldViewProj), dot(transpose(WorldViewProj)[3], i.position));
    // Streak angle and a polynomial cosine approximation.
    float2 angles = 6.28318548 * frac(0.159154937 * i.texcoord1.z + float2(0.25, 0.5)) - 3.14159274;
    float2 angleSq = angles * angles;
    float2 cosAngles = angleSq * (angleSq * (angleSq * (angleSq * (-0.000000252398507 * angleSq + 0.0000247609005) - 0.00138883968) + 0.0416666418) - 0.5) + 1;
    // Clip/projected depth and view axis.
    float viewZ = dot(transpose(WorldViewProj)[2], i.position);
    float3 viewAxis = normalize(transpose(cmWorldView)[2].xyz);
    // Rotation of the view basis around the view axis by the streak angle.
    float3 axisScale = (1 - cosAngles.y) * viewAxis;
    float3 rotDiag = axisScale * viewAxis + cosAngles.y;
    float3 rotSkew = axisScale.yzx * viewAxis - cosAngles.x * viewAxis.zxy;
    // Off-diagonal terms of the rotation matrix used to build the billboard basis.
    float rotTermA = dot(float2(axisScale.z, cosAngles.x), viewAxis.xy);
    float rotTermB = dot(float2(axisScale.x, cosAngles.x), viewAxis.yz);
    float rotTermC = dot(float2(cosAngles.x, axisScale.y), viewAxis.xz);
    // Billboard mask: rotate only when the streak flag is set.
    float billboardMask = (0 < i.texcoord1.z) ? 1 : 0;
    float3 axis0 = lerp(transpose(cmWorldView)[0].xyz, float3(dot(transpose(cmWorldView)[0].xyz, float3(rotDiag.x, rotSkew.x, rotTermA)), dot(transpose(cmWorldView)[0].xyz, float3(rotTermB, rotDiag.y, rotSkew.y)), dot(transpose(cmWorldView)[0].xyz, float3(rotSkew.z, rotTermC, rotDiag.z))), billboardMask);
    float3 axis1 = lerp(transpose(cmWorldView)[1].xyz, float3(dot(transpose(cmWorldView)[1].xyz, float3(rotDiag.x, rotSkew.x, rotTermA)), dot(transpose(cmWorldView)[1].xyz, float3(rotTermB, rotDiag.y, rotSkew.y)), dot(transpose(cmWorldView)[1].xyz, float3(rotSkew.z, rotTermC, rotDiag.z))), billboardMask);
    // Billboarded world position.
    float3 billboardPos = (axis0 * i.texcoord1.x + axis1 * i.texcoord1.y) + i.position.xyz;
    float3 billboardClip = float3(mul(float4(billboardPos, i.position.w), (float4x2)WorldViewProj), dot(transpose(WorldViewProj)[3], float4(billboardPos, i.position.w)));
    // Streak length and fade between the projected and billboarded positions.
    float streakLen = length(billboardClip.yx / billboardClip.z - clipPos.yx / clipPos.z);
    float streakFade = min(streakLen, 0.649999976) / streakLen;
    float billboardZ = dot(transpose(WorldViewProj)[2], float4(billboardPos, i.position.w));
    // Light direction expressed in the billboard basis.
    float lightAxis0XY = lightDir.x * axis0.x + lightDir.y * axis0.y;
    float lightAxis1XY = lightDir.x * axis1.x + lightDir.y * axis1.y;
    float3 lightDirBillboard = float3(lightAxis0XY + lightDir.z * axis0.z, lightAxis1XY + lightDir.z * axis1.z, dot(lightDir, (-transpose(cmWorldView)[2].xyz)));
    o.color = saturate(2 * i.color);
    o.color1 = (saturate(dot(lightDir, -cavLightDirections[i.texcoord2.x].xyz))) * cavLightColours[i.texcoord2.x].xyz;
    o.position = float4(lerp(clipPos.xy, billboardClip.xy, streakFade), lerp(viewZ, billboardZ, streakFade), lerp(clipPos.z, billboardClip.z, streakFade));
    o.texcoord = i.texcoord.xy + cvTextureOffset.xy;
    float2 screenUv = lerp(clipPos.xy, billboardClip.xy, streakFade) / lerp(clipPos.z, billboardClip.z, streakFade);
    o.texcoord1 = float4(float2(0.5, -0.5) * screenUv + 0.5, lerp(viewZ, billboardZ, streakFade) / lerp(clipPos.z, billboardClip.z, streakFade), saturate(-0.0500000007 * (lerp(viewZ, billboardZ, streakFade) / lerp(clipPos.z, billboardClip.z, streakFade)) + 0.0500000007));
    o.texcoord2 = lightDirBillboard;
    o.texcoord4 = 0.5 * (float3(viewDir.x * axis0.x + viewDir.y * axis0.y + viewDir.z * axis0.z, viewDir.x * axis1.x + viewDir.y * axis1.y + viewDir.z * axis1.z, dot(viewDir, -transpose(cmWorldView)[2].xyz)) + lightDirBillboard);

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
    // Diffuse and tangent-space normal samples.
    float4 diffuseSample = tex2D(DIFFUSEMAP_SAMPLER, i.texcoord);
    float3 normalSample = (2 * (tex2D(NORMALMAP_SAMPLER, i.texcoord).xyz) - 1) * magnitude_debug;
    // Ambient + rim-style normal lighting, tinted by vertex colour.
    return float4((0.400000006 * (pow(saturate(dot(normalSample, normalize(i.texcoord4))), 10)) + ambient_colour + (saturate(dot(normalSample, normalize(i.texcoord2)))) * i.color1) * (diffuseSample.xyz * i.color.xyz), diffuseSample.w * i.color.w);
}

struct ps_no_fuzzz_p0_PS_IN
{
    float2 texcoord : TEXCOORD;
    float4 color : COLOR;
};

// Techniques: no_fuzzz (ps_1_1)
float4 ps_no_fuzzz_p0(ps_no_fuzzz_p0_PS_IN i) : COLOR
{
    // Diffuse sample tinted by vertex colour and ambient.
    float4 diffuseSample = tex2D(DIFFUSEMAP_SAMPLER, i.texcoord);
    return float4(diffuseSample.xyz * i.color.xyz * ambient_colour, diffuseSample.w * i.color.w);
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

    // Previous and current clip-space positions.
    float4 prevClip = mul(i.position, cmPrevWorldViewProj);
    float4 currClip = mul(i.position, cmWorldViewProj);
    // Screen-space streak span from the vertex extent.
    float streakSpan = length(mul(float4((0.100000001 * min(abs(i.texcoord1.y), abs(i.texcoord1.x)) + i.position.xyz), i.position.w), (float4x2)cmWorldViewProj).yx - currClip.yx);
    // Motion vector between the two projections.
    float3 clipDelta = prevClip.xyz / prevClip.w - currClip.xyz / currClip.w;
    float deltaLength = length(clipDelta);
    // Streak flags (x: enable, y: fade, z: alpha-select).
    float3 streakFlags = (0 < i.texcoord1.wxy) ? 1 : 0;
    float4 clipLerp = lerp(prevClip, currClip, streakFlags.y);
    float2 deltaDir = clipDelta.xy / deltaLength;
    o.color = lerp(i.color, i.color * (0.5 * streakFlags.y + 0.5), streakFlags.x);
    // Stretch the quad along the motion direction.
    o.position = streakFlags.x * (float4(sign(i.texcoord1.y) * (-deltaDir.y * streakSpan) + clipLerp.x, sign(i.texcoord1.y) * (deltaDir.x * streakSpan) + clipLerp.y, clipLerp.zw) - 1000) + 1000;
    // UVs: streak length, alpha reference, and fade.
    o.texcoord = float4(lerp(i.texcoord.x, lerp(min(10 * deltaLength, 1), 0, streakFlags.y), streakFlags.x), lerp(i.texcoord.y, lerp(cvBaseAlphaRef.w, cvBaseAlphaRef.z, streakFlags.z), streakFlags.x), lerp(i.texcoord.z, 1 - streakFlags.y, streakFlags.x), -5);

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

    // Streak angle and a polynomial cosine approximation.
    float2 angles = 6.28318548 * frac(0.159154937 * i.texcoord1.z + float2(0.25, 0.5)) - 3.14159274;
    float2 angleSq = angles * angles;
    float2 cosAngles = angleSq * (angleSq * (angleSq * (angleSq * (-0.000000252398507 * angleSq + 0.0000247609005) - 0.00138883968) + 0.0416666418) - 0.5) + 1;
    // View axis and rotation of the view basis around it.
    float3 viewAxis = normalize(transpose(cmWorldView)[2].xyz);
    float3 axisScale = (1 - cosAngles.y) * viewAxis;
    float3 rotDiag = axisScale * viewAxis + cosAngles.y;
    float3 rotSkew = axisScale.yzx * viewAxis - cosAngles.x * viewAxis.zxy;
    // Billboard mask: rotate only when the streak flag is set.
    float billboardMask = (0 < i.texcoord1.z) ? 1 : 0;
    // Off-diagonal terms of the rotation matrix used to build the billboard basis.
    float rotTermA = dot(float2(axisScale.z, cosAngles.x), viewAxis.xy);
    float rotTermB = dot(float2(axisScale.x, cosAngles.x), viewAxis.yz);
    float rotTermC = dot(float2(cosAngles.x, axisScale.y), viewAxis.xz);
    // Billboarded position projected to clip space.
    float4 clipPos = mul(float4(((float3(dot(lerp(float2(cmWorldView[0][0], cmWorldView[0][1]), mul(float3(rotDiag.x, rotSkew.x, rotTermA), (float3x2)cmWorldView), billboardMask), i.texcoord1.xy), dot(lerp(float2(cmWorldView[1][0], cmWorldView[1][1]), mul(float3(rotTermB, rotDiag.y, rotSkew.y), (float3x2)cmWorldView), billboardMask), i.texcoord1.xy), dot(lerp(float2(cmWorldView[2][0], cmWorldView[2][1]), mul(float3(rotSkew.z, rotTermC, rotDiag.z), (float3x2)cmWorldView), billboardMask), i.texcoord1.xy))) + i.position.xyz), i.position.w), WorldViewProj);
    o.color = i.color;
    o.position = clipPos;
    o.texcoord = float4(i.texcoord.xyz, -5);
    // Screen-space UVs from the projected position.
    o.texcoord1 = float4(float2(0.5, -0.5) * (clipPos.xy / clipPos.w) + 0.5, clipPos.z / clipPos.w, saturate(-0.0500000007 * (clipPos.z / clipPos.w) + 0.0500000007));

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
    // Diffuse sample with mip bias.
    float4 diffuseSample = tex2Dbias(DIFFUSEMAP_SAMPLER, i.texcoord);
    // Height-based soft fade multiplied into the alpha.
    return float4(diffuseSample.xyz * i.color.xyz, saturate(saturate((0.400000006 * i.texcoord1.w - (i.texcoord1.z - (tex2D(HEIGHTMAP_SAMPLER, i.texcoord1.xy).x))) / i.texcoord1.w) + cvBaseAlphaRef.x) * (diffuseSample.w * i.color.w));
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

    // Streak angle and a polynomial cosine approximation.
    float2 angles = 6.28318548 * frac(0.159154937 * i.texcoord1.z + float2(0.25, 0.5)) - 3.14159274;
    float2 angleSq = angles * angles;
    float2 cosAngles = angleSq * (angleSq * (angleSq * (angleSq * (-0.000000252398507 * angleSq + 0.0000247609005) - 0.00138883968) + 0.0416666418) - 0.5) + 1;
    // View axis and rotation of the view basis around it.
    float3 viewAxis = normalize(transpose(cmWorldView)[2].xyz);
    float3 axisScale = (1 - cosAngles.y) * viewAxis;
    float3 rotDiag = axisScale * viewAxis + cosAngles.y;
    float3 rotSkew = axisScale.yzx * viewAxis - cosAngles.x * viewAxis.zxy;
    // Billboard mask: rotate only when the streak flag is set.
    float billboardMask = (0 < i.texcoord1.z) ? 1 : 0;
    o.color = i.color;
    // Off-diagonal terms of the rotation matrix used to build the billboard basis.
    float rotTermA = dot(float2(axisScale.z, cosAngles.x), viewAxis.xy);
    float rotTermB = dot(float2(axisScale.x, cosAngles.x), viewAxis.yz);
    float rotTermC = dot(float2(cosAngles.x, axisScale.y), viewAxis.xz);
    // Billboarded position projected to clip space.
    o.position = mul(float4(((float3(dot(lerp(float2(cmWorldView[0][0], cmWorldView[0][1]), mul(float3(rotDiag.x, rotSkew.x, rotTermA), (float3x2)cmWorldView), billboardMask), i.texcoord1.xy), dot(lerp(float2(cmWorldView[1][0], cmWorldView[1][1]), mul(float3(rotTermB, rotDiag.y, rotSkew.y), (float3x2)cmWorldView), billboardMask), i.texcoord1.xy), dot(lerp(float2(cmWorldView[2][0], cmWorldView[2][1]), mul(float3(rotSkew.z, rotTermC, rotDiag.z), (float3x2)cmWorldView), billboardMask), i.texcoord1.xy))) + i.position.xyz), i.position.w), WorldViewProj);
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
