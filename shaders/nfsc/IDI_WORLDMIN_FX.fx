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

technique world_min <int shader = 0;>
{
	pass p0
	{
		FogEnable = FALSE;
		ZEnable = TRUE;
		ZWriteEnable = FALSE;
		Lighting = FALSE;
		ColorVertex = TRUE;
		DiffuseMaterialSource = Color1;
		CullMode = None;
		ColorWriteEnable = 8;
		AlphaTestEnable = FALSE;
		AlphaBlendEnable = FALSE;
		VertexShader = NULL;
		PixelShader = NULL;
		FVF = 322;
	}
}
