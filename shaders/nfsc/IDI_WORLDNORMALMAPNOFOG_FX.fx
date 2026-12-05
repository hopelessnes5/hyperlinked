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
texture DIFFUSEMAP_TEXTURE;

technique world_fixed <int shader = 0;>
{
	pass p0
	{
		FogEnable = FALSE;
		ColorWriteEnable = (ColorWriteMode);
		ZFunc = LessEqual;
		AddressU[0] = Wrap;
		AddressV[0] = Wrap;
		CullMode = None;
		Lighting = FALSE;
		MipFilter[0] = Linear;
		MinFilter[0] = Linear;
		MagFilter[0] = Linear;
		VertexShader = NULL;
		PixelShader = NULL;
		Texture[0] = <DIFFUSEMAP_TEXTURE>;
		ColorArg1[0] = Texture;
		ColorArg2[0] = Diffuse;
		ColorOp[0] = Modulate2x;
		AlphaArg1[0] = Texture;
		AlphaArg2[0] = Diffuse;
		AlphaOp[0] = Modulate;
		ColorOp[1] = Disable;
	}
}
