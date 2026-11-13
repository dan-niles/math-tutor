import ballerinax/ai.anthropic;

final anthropic:ModelProvider anthropicModelprovider = check new (string `${anthropicKey}`, "claude-haiku-5-5");
