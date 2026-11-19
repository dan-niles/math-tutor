import ballerinax/ai.anthropic;

final anthropic:ModelProvider anthropicModelprovider = check new (string `${anthropicKey}`, "claude-haiku-5-5");
final PixelGustEnvironmentalDataToolkit pixelGustEnvironmentalData = check new ("https://pixelgust.com/mcp");

