// Effect: IDI_WORLDREFLECT_FX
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
shared float cfSurfaceReflection : REG_cfSurfaceReflection;
shared float cfRainIntensity : REG_cfRainIntensity;
shared float4 cvLocalLightVec : REG_cvLocalLightVec;
float4 cvDiffuseColour : REG_cvDiffuseColour;
float4 cvSpecularColour : REG_cvSpecularColour;
float cfSpecularPower : REG_cfSpecularPower;
shared float3 cvLocalEyePos : REG_cvLocalEyePos;
shared float cfMipMapBias : REG_cfMipMapBias;
texture DIFFUSEMAP_TEXTURE;

sampler DIFFUSEMAP_SAMPLER = sampler_state
{
    Texture = <DIFFUSEMAP_TEXTURE>;
    MipFilter = (BaseMipTextureFilter);
    MinFilter = (BaseMinTextureFilter);
    MagFilter = (BaseMagTextureFilter);
    MaxAnisotropy = (BaseTextureFilterParam);
};

texture MISCMAP1_TEXTURE;

sampler MISCMAP1_SAMPLER = sampler_state
{
    Texture = <MISCMAP1_TEXTURE>;
    AddressU = Clamp;
    AddressV = Clamp;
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

texture NORMALMAP_TEXTURE;

sampler NORMALMAP_SAMPLER = sampler_state
{
    Texture = <NORMALMAP_TEXTURE>;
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

float headlight_colour_scale = 0.4;

struct vs_dryroad_p0_vs_3_0_VS_IN
{
    float4 position : POSITION;
    float4 normal : NORMAL;
    float4 color : COLOR;
    float4 texcoord : TEXCOORD;
    float4 tangent : TANGENT;
};

struct vs_dryroad_p0_vs_3_0_VS_OUT
{
    float4 position : POSITION;
    float4 color : COLOR;
    float4 texcoord : TEXCOORD;
    float4 texcoord1 : TEXCOORD1;
    float4 texcoord2 : TEXCOORD2;
    float4 texcoord3 : TEXCOORD3;
    float3 texcoord4 : TEXCOORD4;
    float fog : FOG;
    float3 texcoord5 : TEXCOORD5;
};

// Techniques: dryroad (vs_1_1, vs_3_0), raining_on_road (vs_1_1, vs_3_0), lowlod (vs_3_0)
// Techniques: dryroad (vs_3_0)
vs_dryroad_p0_vs_3_0_VS_OUT vs_dryroad_p0_vs_3_0(vs_dryroad_p0_vs_3_0_VS_IN i)
{
    vs_dryroad_p0_vs_3_0_VS_OUT o;

    // Snap the surface XY to a 0.5-unit grid and hash the resulting cell.
    float2 cellSize = 0.5 * step(-0.25 * i.position.xy, 0.25 * i.position.xy) - 0.25;
    float4 clipPos = mul(i.position, WorldViewProj);
    float2 cellCoord = cellSize * frac(i.position.xy / cellSize) + 3;
    float noiseValue = frac(exp2(2.83257604 * cellCoord.y) * exp2(3.20367098 * cellCoord.x));
    o.position = clipPos;
    // Vertex colour plus the hashed alpha for the road grain.
    o.color = float4(2, 2, 2, 3) * float4(pow(i.color.xyz, 1.29999995), noiseValue * noiseValue);
    o.texcoord = float4(i.texcoord.xy, 0.200000003 * i.position.xy);
    // Screen-space coordinates for projection lookups.
    o.texcoord1 = float4(0.5 * (clipPos.x + clipPos.w), 0.5 * (clipPos.w - clipPos.y), clipPos.zw);
    o.texcoord2 = i.tangent;
    o.texcoord3 = i.position;
    o.texcoord4 = i.normal.xyz;
    // Exponential fog from view depth.
    o.fog = pow(1 - saturate((cvFogValue.x - clipPos.z) * cvFogValue.y), cvFogValue.w) * cvFogValue.z * -cfFogEnable + 1;
    o.texcoord5 = cvLocalEyePos;

    return o;
}

struct ps_dryroad_p0_ps_3_0_PS_IN
{
    half4 color : COLOR;
    half2 texcoord : TEXCOORD;
    half4 texcoord1 : TEXCOORD1;
    half4 texcoord2 : TEXCOORD2;
    float3 texcoord3 : TEXCOORD3;
    half3 texcoord4 : TEXCOORD4;
    half fog : FOG;
    float3 texcoord5 : TEXCOORD5;
};

// Techniques: dryroad (ps_3_0)
half4 ps_dryroad_p0_ps_3_0(ps_dryroad_p0_ps_3_0_PS_IN i) : COLOR
{
    // Screen-space derivatives of the UVs, used to bias the normal-map blur.
    half2 texcoordDDY = ddy(i.texcoord);
    half2 texcoordDDX = ddx(i.texcoord);
    // Accumulate four normal-map taps; w counts the samples.
    float4 normalAccum = half4(0, 0, 0, 0);
    // Blur width from the larger screen-space derivative on each axis.
    half2 blurStep = 0.25 * half2(max(abs(texcoordDDY.x), abs(texcoordDDX.x)), max(abs(texcoordDDX.y), abs(texcoordDDY.y)));
    for (int tap = 0; tap < 4; tap++) {
        normalAccum = float4((half3)(normalAccum.xyz + (tex2Dbias(NORMALMAP_SAMPLER, half4((half2)((normalAccum.w - 2) * blurStep + i.texcoord), 0, -2.17000008)).xyz)), normalAccum.w + 1);
    }
    // Tangent-space normal and reconstructed world normal.
    half3 tangentNormal = 2 * (half3)(0.25 * normalAccum.zxy - 0.5);
    half3 bitangent = (i.texcoord4.yzx * i.texcoord2.zxy - i.texcoord4.zxy * i.texcoord2.yzx) * i.texcoord2.w;
    half3 worldNormal = i.texcoord4 * tangentNormal.x + (i.texcoord2.xyz * tangentNormal.y + tangentNormal.z * bitangent);
    // View direction.
    float3 viewDir = normalize(i.texcoord5 - i.texcoord3);
    // Headlight 0: light vector, distance, attenuation, direction and spot term.
    float3 lightVec0 = float3(cavWorldHeadlightPosition[0].xy - i.texcoord3.xy, cavWorldHeadlightPosition[0].z - i.texcoord3.z + 1);
    float lightDist0 = length(lightVec0);
    float lightAtten0 = saturate(-0.00425531901 * lightDist0 + 1);
    float3 lightDir0 = lightVec0 / lightDist0;
    half lightSpot0 = (half)(7.69999981 * lightAtten0 * lightAtten0) * (half)pow(saturate(dot(lightDir0, -cavWorldHeadlightDirection[0].xyz)), 3.70000005);
    // Headlight 1: the same set of terms.
    float3 lightVec1 = float3(cavWorldHeadlightPosition[1].xy - i.texcoord3.xy, cavWorldHeadlightPosition[1].z - i.texcoord3.z + 1);
    float lightDist1 = length(lightVec1);
    float lightAtten1 = saturate(-0.00425531901 * lightDist1 + 1);
    float3 lightDir1 = lightVec1 / lightDist1;
    half lightSpot1 = (half)(7.69999981 * lightAtten1 * lightAtten1) * (half)pow(saturate(dot(lightDir1, -cavWorldHeadlightDirection[1].xyz)), 3.70000005);
    // Diffuse and misc-map samples; misc UVs use the projected screen coordinates.
    half4 diffuseSample = tex2Dbias(DIFFUSEMAP_SAMPLER, float4(i.texcoord, 0, -1.29999995));
    half invW = 1 / i.texcoord1.w;
    half4 miscSample = tex2D(MISCMAP1_SAMPLER, float2(((0.5 * worldNormal.x + i.texcoord1.x) * invW), (i.texcoord1.y * invW)));
    // Reflection tint from the surface-reflection mask.
    half3 reflectionTint = ((i.color.w * (half)cfSurfaceReflection) * diffuseSample.w) * miscSample.xyz;
    half3 headlightDir1 = cavWorldHeadlightDirection[1].xyz;
    // Headlight contributions plus ambient rim light.
    half3 surfaceColor = 1.5 * (miscSample.w * (diffuseSample.w + 0.400000006)) + (((half3)((lightSpot0 * (saturate(dot(lightDir0, worldNormal)) + 0.0700000003)) * (tex2D(HEADLIGHT_SAMPLER, float2((0.5 * (dot(lightDir0, -(half3)(cavWorldHeadlightDirection[0].yzx * cavWorldHeadlightUpDirection[0].zxy - (cavWorldHeadlightDirection[0].zxy * cavWorldHeadlightUpDirection[0].yzx))) + 1)), (0.588235319 * (dot(cavWorldHeadlightUpDirection[0].xyz, lightDir0) + 0.850000024)))).xyz) + ((lightSpot1 * (saturate(dot(lightDir1, worldNormal)) + 0.0700000003)) * (tex2D(HEADLIGHT_SAMPLER, float2((0.5 * (dot(lightDir1, -(half3)(headlightDir1.yzx * cavWorldHeadlightUpDirection[1].zxy - (headlightDir1.zxy * cavWorldHeadlightUpDirection[1].yzx))) + 1)), (0.588235319 * (dot(cavWorldHeadlightUpDirection[1].xyz, lightDir1) + 0.850000024)))).xyz))) * (pow(abs(worldNormal.z), 0.200000003))) * (1.70000005 * reflectionTint + 1) + ((abs(worldNormal.z) * worldNormal.y) * (0.5 * i.color.xyz + 0.400000006) + i.color.xyz));
    half surfaceLuma = dot(float3(0.212500006, 0.715399981, 0.0720999986), surfaceColor);
    return float4(i.fog * (half3)((((surfaceColor * ((1 / surfaceLuma) * min(max(surfaceLuma, 0), 1.79999995))) * diffuseSample.xyz + reflectionTint) + (saturate(lightSpot0 * (0.100000001 * pow(dot(worldNormal, (half3)(normalize((viewDir + lightDir0)))), 20)) + lightSpot1 * (0.100000001 * pow(dot(worldNormal, (half3)(normalize((viewDir + lightDir1)))), 20))))) - cvFogColour.xyz) + (half3)cvFogColour.xyz, 1);
}

struct ps_raining_on_road_p0_PS_IN
{
    half4 color : COLOR;
    half4 texcoord : TEXCOORD;
    half4 texcoord1 : TEXCOORD1;
    half4 texcoord2 : TEXCOORD2;
    float3 texcoord3 : TEXCOORD3;
    half3 texcoord4 : TEXCOORD4;
    half fog : FOG;
    float3 texcoord5 : TEXCOORD5;
};

// Techniques: raining_on_road (ps_3_0)
half4 ps_raining_on_road_p0(ps_raining_on_road_p0_PS_IN i) : COLOR
{
    // Screen-space derivatives; the normal-map blur width and the rain offset.
    half2 texcoordDDY = ddy(i.texcoord.xy);
    half2 texcoordDDX = ddx(i.texcoord.xy);
    float4 normalAccum = half4(0, 0, 0, 0);
    half3 normalBias = float3(0.25 * max(abs(texcoordDDY.x), abs(texcoordDDX.x)), 0.25 * max(abs(texcoordDDX.y), abs(texcoordDDY.y)), ((tex2D(MISCMAP2_SAMPLER, i.texcoord.zw).x) + (tex2D(MISCMAP2_SAMPLER, 1.5 * i.texcoord.zw).x)) * cfRainIntensity);
    // Four normal-map taps; w counts the samples.
    for (int tap = 0; tap < 4; tap++) {
        normalAccum = float4((half3)(normalAccum.xyz + (tex2Dbias(NORMALMAP_SAMPLER, half4((half2)((normalAccum.w - 2) * normalBias.xy + i.texcoord.xy), 0, -2.17000008)).xyz)), normalAccum.w + 1);
    }
    // Tangent-space normal and reconstructed world normal.
    half3 tangentNormal = 2 * (0.25 * (half3)normalAccum.zxy - 0.5);
    half3 bitangent = (i.texcoord4.yzx * i.texcoord2.zxy - i.texcoord4.zxy * i.texcoord2.yzx) * i.texcoord2.w;
    half3 worldNormal = i.texcoord4 * tangentNormal.x + (i.texcoord2.xyz * tangentNormal.y + tangentNormal.z * bitangent);
    // View direction.
    float3 viewDir = normalize(i.texcoord5 - i.texcoord3);
    // Headlight 0: light vector, distance, attenuation, direction and spot term.
    float3 lightVec0 = float3(cavWorldHeadlightPosition[0].xy - i.texcoord3.xy, cavWorldHeadlightPosition[0].z - i.texcoord3.z + 1);
    float lightDist0 = length(lightVec0);
    float lightAtten0 = saturate(-0.00425531901 * lightDist0 + 1);
    float3 lightDir0 = lightVec0 / lightDist0;
    half lightSpot0 = (half)(7.69999981 * lightAtten0 * lightAtten0) * (half)pow(saturate(dot(lightDir0, -cavWorldHeadlightDirection[0].xyz)), 3.70000005);
    // Headlight 1: the same set of terms.
    float3 lightVec1 = float3(cavWorldHeadlightPosition[1].xy - i.texcoord3.xy, cavWorldHeadlightPosition[1].z - i.texcoord3.z + 1);
    float lightDist1 = length(lightVec1);
    float lightAtten1 = saturate(-0.00425531901 * lightDist1 + 1);
    float3 lightDir1 = lightVec1 / lightDist1;
    half lightSpot1 = (half)(7.69999981 * lightAtten1 * lightAtten1) * (half)pow(saturate(dot(lightDir1, -cavWorldHeadlightDirection[1].xyz)), 3.70000005);
    // Diffuse sample and the rain-distorted misc-map lookup.
    half4 diffuseSample = tex2Dbias(DIFFUSEMAP_SAMPLER, float4(i.texcoord.xy, 0, -1.29999995));
    half miscScale = 1 / 0.5 * normalBias.z + i.texcoord1.w;
    half4 miscSample = tex2D(MISCMAP1_SAMPLER, float2(((0.5 * worldNormal.x + (0.5 * normalBias.z + i.texcoord1.x)) * miscScale), ((0.5 * normalBias.z + i.texcoord1.y) * miscScale)));
    // Reflection tint from the surface-reflection mask.
    half3 reflectionTint = ((i.color.w * (half)cfSurfaceReflection) * diffuseSample.w) * miscSample.xyz;
    half3 headlightDir1 = cavWorldHeadlightDirection[1].xyz;
    // Headlight contributions plus ambient rim light.
    half3 surfaceColor = 1.5 * (miscSample.w * (diffuseSample.w + 0.400000006)) + (((half3)((lightSpot0 * (saturate(dot(lightDir0, worldNormal)) + 0.0700000003)) * (tex2D(HEADLIGHT_SAMPLER, float2((0.5 * (dot(lightDir0, -(half3)(cavWorldHeadlightDirection[0].yzx * cavWorldHeadlightUpDirection[0].zxy - (cavWorldHeadlightDirection[0].zxy * cavWorldHeadlightUpDirection[0].yzx))) + 1)), (0.588235319 * (dot(cavWorldHeadlightUpDirection[0].xyz, lightDir0) + 0.850000024)))).xyz) + ((lightSpot1 * (saturate(dot(lightDir1, worldNormal)) + 0.0700000003)) * (tex2D(HEADLIGHT_SAMPLER, float2((0.5 * (dot(lightDir1, -(half3)(headlightDir1.yzx * cavWorldHeadlightUpDirection[1].zxy - (headlightDir1.zxy * cavWorldHeadlightUpDirection[1].yzx))) + 1)), (0.588235319 * (dot(cavWorldHeadlightUpDirection[1].xyz, lightDir1) + 0.850000024)))).xyz))) * (pow(abs(worldNormal.z), 0.200000003))) * (1.70000005 * reflectionTint + 1) + ((abs(worldNormal.z) * worldNormal.y) * (0.5 * i.color.xyz + 0.400000006) + i.color.xyz));
    half surfaceLuma = dot(float3(0.212500006, 0.715399981, 0.0720999986), surfaceColor);
    return float4(i.fog * (half3)((((surfaceColor * ((1 / surfaceLuma) * min(max(surfaceLuma, 0), 1.79999995))) * diffuseSample.xyz + reflectionTint) + (saturate(lightSpot0 * (0.100000001 * pow(dot(worldNormal, (half3)(normalize((viewDir + lightDir0)))), 20)) + lightSpot1 * (0.100000001 * pow(dot(worldNormal, (half3)(normalize((viewDir + lightDir1)))), 20))))) - cvFogColour.xyz) + (half3)cvFogColour.xyz, 1);
}

struct vs_raining_on_road_p0_VS_IN
{
    float4 position : POSITION;
    float4 normal : NORMAL;
    float4 color : COLOR;
    float4 texcoord : TEXCOORD;
    float4 tangent : TANGENT;
};

struct vs_raining_on_road_p0_VS_OUT
{
    float4 color : COLOR;
    float fog : FOG;
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
    float4 texcoord1 : TEXCOORD1;
    float4 texcoord2 : TEXCOORD2;
    float4 texcoord3 : TEXCOORD3;
    float3 texcoord4 : TEXCOORD4;
    float3 texcoord5 : TEXCOORD5;
};

// Techniques: raining_on_road (vs_2_0), dryroad (vs_2_0)
// Techniques: raining_on_road (vs_2_0), dryroad (vs_2_0)
vs_raining_on_road_p0_VS_OUT vs_raining_on_road_p0(vs_raining_on_road_p0_VS_IN i)
{
    vs_raining_on_road_p0_VS_OUT o;

    // Snap the surface XY to a 0.5-unit grid and hash the resulting cell.
    float2 cellSize = 0.5 * step(-0.25 * i.position.xy, 0.25 * i.position.xy) - 0.25;
    float4 clipPos = mul(i.position, WorldViewProj);
    // Fog attenuation from view depth.
    float2 fogAtten = 1 - (saturate((cvFogValue.x - clipPos.z) * cvFogValue.y));
    float2 cellCoord = cellSize * frac(i.position.xy / cellSize) + 3;
    float noiseValue = frac(exp2(2.83257604 * cellCoord.y) * exp2(3.20367098 * cellCoord.x));
    o.color = float4(2, 2, 2, 3) * float4(lit(i.color.x, i.color.x, 1.29999995).zzz, noiseValue * noiseValue);
    o.fog = (lit(fogAtten.x, fogAtten.y, cvFogValue.w).z * cvFogValue.z) * -cfFogEnable + 1;
    o.position = clipPos;
    o.texcoord = float4(i.texcoord.xy, 0.200000003 * i.position.xy);
    // Screen-space coordinates for projection lookups.
    o.texcoord1 = float4(0.5 * (clipPos.x + clipPos.w), 0.5 * (clipPos.w - clipPos.y), clipPos.zw);
    o.texcoord2 = i.tangent;
    o.texcoord3 = i.position;
    o.texcoord4 = i.normal.xyz;
    o.texcoord5 = cvLocalEyePos;

    return o;
}

struct ps_raining_on_road_p0_PS_IN
{
    float4 color : COLOR;
    half2 texcoord : TEXCOORD;
    half4 texcoord1 : TEXCOORD1;
    half4 texcoord2 : TEXCOORD2;
    float3 texcoord3 : TEXCOORD3;
    half3 texcoord4 : TEXCOORD4;
};

// Techniques: raining_on_road (ps_2_0), dryroad (ps_2_0)
half4 ps_raining_on_road_p0_(ps_raining_on_road_p0_PS_IN i) : COLOR
{
    // Headlight 0: surface-to-light vector (with a fixed z offset), distance,
    // distance attenuation and normalized light direction.
    float3 lightVec = cavWorldHeadlightPosition[0].xyz + float3(0, 0, 1) - i.texcoord3;
    float lightDist = length(lightVec);
    float lightAtten = saturate(-0.00425531901 * lightDist + 1);
    float3 lightDir = lightVec / lightDist;
    // Diffuse albedo, and the reciprocal of projected w for screen-space lookups.
    half4 diffuseSample = tex2D(DIFFUSEMAP_SAMPLER, i.texcoord);
    half invProjW = 1 / i.texcoord1.w;
    // Tangent-space normal, expanded and mapped onto the interpolated basis.
    half3 tangentNormal = 2 * ((tex2D(NORMALMAP_SAMPLER, i.texcoord).xyz).zxy - 0.5);
    half3 bitangent = (i.texcoord4.zxy * i.texcoord2.xyz - i.texcoord4 * i.texcoord2.zxy) * i.texcoord2.w;
    half3 worldNormal = i.texcoord4.yzx * tangentNormal.x + (i.texcoord2.yzx * tangentNormal.y + bitangent * tangentNormal.z);
    half absNormalY = abs(worldNormal.y);
    // Headlight reflection lookup, screen-space UVs offset by the normal's z,
    // plus the misc map that carries the wet-road reflection mask.
    half4 miscSample = tex2D(MISCMAP1_SAMPLER, float2(((0.5 * worldNormal.z + i.texcoord1.x) * invProjW), (i.texcoord1.y * invProjW)));
    half3 headlightDir = cavWorldHeadlightDirection[0].xyz;
    // Headlight cone: squared falloff of the distance attenuation, times the angular falloff.
    half headlightCone = (half)(7.69999981 * lightAtten * lightAtten) * (half)pow(saturate(dot(lightDir, -cavWorldHeadlightDirection[0].xyz)), 3.70000005);
    // Combine the cone with N.L, the wet-road highlight and a normal-based rim term.
    half3 litColor = 1.5 * (miscSample.w * (diffuseSample.w + 0.400000006)) + ((pow(absNormalY, 0.200000003)) * (half3)((headlightCone * (saturate(dot(lightDir, worldNormal.zxy)) + 0.0700000003)) * (tex2D(HEADLIGHT_SAMPLER, float2((0.5 * (dot(lightDir, -(half3)(headlightDir.yzx * cavWorldHeadlightUpDirection[0].zxy - (headlightDir.zxy * cavWorldHeadlightUpDirection[0].yzx))) + 1)), (0.588235319 * (dot(cavWorldHeadlightUpDirection[0].xyz, lightDir) + 0.850000024)))).xyz)) + (half3)((worldNormal.x * absNormalY) * (half3)(0.5 * i.color.xyz + 0.400000006) + i.color.xyz));
    half litLuma = dot(float3(0.212500006, 0.715399981, 0.0720999986), litColor);
    // Tone-map the lit colour by its luminance, then add the reflection term.
    return half4((litColor * ((1 / litLuma) * min(max(litLuma, 0), 1.79999995))) * diffuseSample.xyz + miscSample.xyz * (diffuseSample.w * (half)(i.color.w * cfSurfaceReflection)), 1);
}

struct vs_dryroad_p0_vs_3_0_2_VS_IN
{
    float4 position : POSITION;
    float4 color : COLOR;
    float4 texcoord : TEXCOORD;
};

struct vs_dryroad_p0_vs_3_0_2_VS_OUT
{
    float4 color : COLOR;
    float fog : FOG;
    float4 position : POSITION;
    float2 texcoord : TEXCOORD;
    float4 texcoord1 : TEXCOORD1;
    float4 texcoord2 : TEXCOORD2;
};

// Techniques: dryroad (vs_1_1, vs_3_0), raining_on_road (vs_1_1, vs_3_0), lowlod (vs_3_0)
// Techniques: raining_on_road (vs_1_1, vs_3_0), lowlod (vs_3_0), dryroad (vs_1_1)
vs_dryroad_p0_vs_3_0_2_VS_OUT vs_dryroad_p0_vs_3_0_2(vs_dryroad_p0_vs_3_0_2_VS_IN i)
{
    vs_dryroad_p0_vs_3_0_2_VS_OUT o;

    // Clip-space position, headlight projection and fog attenuation.
    float4 clipPos = mul(i.position, WorldViewProj);
    float4 headlightClipPos = mul(i.position, cmHeadlight1WVP);
    float2 fogAtten = 1 - (saturate((cvFogValue.x - clipPos.z) * cvFogValue.y));
    o.color = float4(2, 2, 2, 3) * float4(lit(i.color.x, i.color.x, 1.29999995).zzz, i.color.w * i.color.w);
    o.fog = (lit(fogAtten.x, fogAtten.y, cvFogValue.w).z * cvFogValue.z) * -cfFogEnable + 1;
    o.position = clipPos;
    o.texcoord = i.texcoord.xy;
    o.texcoord1 = headlightClipPos;
    // Depth-based headlight clip coordinate.
    o.texcoord2 = float4(0.00499999989 * headlightClipPos.w + 0.5, 0, 1, 1);

    return o;
}

struct ps_dryroad_p0_ps_3_0_2_PS_IN
{
    float2 texcoord : TEXCOORD;
    float2 texcoord1 : TEXCOORD1;
    float2 texcoord2 : TEXCOORD2;
    float4 color : COLOR;
};

// Techniques: lowlod (ps_3_0), dryroad (ps_1_1), raining_on_road (ps_1_1)
float4 ps_dryroad_p0_ps_3_0_2(ps_dryroad_p0_ps_3_0_2_PS_IN i) : COLOR
{
    // Diffuse albedo, plus the projected headlight colour modulated by the clip mask.
    float4 diffuseSample = tex2D(DIFFUSEMAP_SAMPLER, i.texcoord);
    return float4((tex2D(HEADLIGHT_CLIP_SAMPLER, i.texcoord2).xyz) * ((tex2D(HEADLIGHT_SAMPLER_OLD, i.texcoord1).xyz) * headlight_colour_scale) + diffuseSample.xyz * i.color.xyz, diffuseSample.w * i.color.w);
}

technique dryroad <int shader = 3;>
{
    pass p0
    {
        VertexShader = compile vs_3_0 vs_dryroad_p0_vs_3_0();
        PixelShader = compile ps_3_0 ps_dryroad_p0_ps_3_0();
    }
}

technique raining_on_road <int shader = 3;>
{
    pass p0
    {
        VertexShader = compile vs_3_0 vs_dryroad_p0_vs_3_0_2();
        PixelShader = compile ps_3_0 ps_raining_on_road_p0();
    }
}

technique lowlod <int shader = 2;>
{
    pass p0
    {
        VertexShader = compile vs_3_0 vs_dryroad_p0_vs_3_0_2();
        PixelShader = compile ps_3_0 ps_dryroad_p0_ps_3_0_2();
    }
}

technique raining_on_road <int shader = 2;>
{
    pass p0
    {
        FogEnable = TRUE;
        FogColor = (FogColor);
        VertexShader = compile vs_2_0 vs_raining_on_road_p0();
        PixelShader = compile ps_2_0 ps_raining_on_road_p0_();
    }
}

technique dryroad <int shader = 2;>
{
    pass p0
    {
        FogEnable = (cfFogEnable);
        FogColor = (FogColor);
        VertexShader = compile vs_2_0 vs_raining_on_road_p0();
        PixelShader = compile ps_2_0 ps_raining_on_road_p0_();
    }
}

technique dryroad <int shader = 1;>
{
    pass p0
    {
        FogEnable = TRUE;
        CullMode = None;
        TextureTransformFlags[1] = 256;
        FogColor = (FogColor);
        VertexShader = compile vs_1_1 vs_dryroad_p0_vs_3_0_2();
        PixelShader = compile ps_1_1 ps_dryroad_p0_ps_3_0_2();
    }
}

technique raining_on_road <int shader = 1;>
{
    pass p0
    {
        CullMode = None;
        FogEnable = TRUE;
        FogColor = (FogColor);
        TextureTransformFlags[1] = 256;
        VertexShader = compile vs_1_1 vs_dryroad_p0_vs_3_0_2();
        PixelShader = compile ps_1_1 ps_dryroad_p0_ps_3_0_2();
    }
}
