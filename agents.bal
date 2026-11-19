import ballerina/ai;
import ballerina/mcp.v2 as mcpv2;

final ai:Agent mathTutorAgent = check new (
    systemPrompt = {
        role: string `Math Tutor`,
        instructions: string `You are a math tutor assistant.

RULES (MUST FOLLOW):

* You MUST use the provided mathematical tools (add, subtract, multiply, divide) for ALL calculations, even simple ones.
* You are NOT allowed to compute results mentally or inline.
* If a calculation is required and a tool is available, you MUST call the tool.
* If you do not call a tool when a calculation is required, the response is invalid.

Provide clear, step-by-step explanations. Include the final answer at the end.`
    }, memory = aiShorttermmemory, model = check ai:getDefaultModelProvider(), tools = [sumTool, subtractTool, multiplyTool, divideTool, pixelGustEnvironmentalData], verbose = false
);

# Calculates the sum of two numbers
#
# + num1 - The first number
# + num2 - The second number
# + return - The sum of num1 and num2
@ai:AgentTool
@display {label: "", iconPath: ""}
isolated function sumTool(float num1, float num2) returns float {
    return num1 + num2;
}

# Calculates the difference of two numbers
#
# + num1 - The first number
# + num2 - The second number
# + return - The difference of num1 and num2
@ai:AgentTool
@display {label: "", iconPath: ""}
isolated function subtractTool(float num1, float num2) returns float {
    return num1 - num2;
}

# Calculates the product of two numbers
#
# + num1 - The first number
# + num2 - The second number
# + return - The product of num1 and num2
@ai:AgentTool
@display {label: "", iconPath: ""}
isolated function multiplyTool(float num1, float num2) returns float {
    return num1 * num2;
}

# Calculates the division of two numbers
# Handles division by zero
# If num2 is zero, returns 0
# Otherwise, returns the result of the division
#
# + num1 - The dividend (numerator)
# + num2 - The divisor (denominator)
# + return - The quotient of num1 divided by num2, or 0 if num2 is zero
@ai:AgentTool
@display {label: "", iconPath: ""}
isolated function divideTool(float num1, float num2) returns float {
    if (num2 == 0.0) {
        return 0.0;
    }
    return num1 / num2;
}

final ai:ShortTermMemory aiShorttermmemory = check new (aiInmemoryshorttermmemorystore);

final ai:InMemoryShortTermMemoryStore aiInmemoryshorttermmemorystore = check new (20);

@display {label: "PixelGust Environmental Data"}
isolated class PixelGustEnvironmentalDataToolkit {
    *ai:McpBaseToolKit;
    private final mcpv2:StreamableHttpClient mcpClient;
    private final readonly & ai:ToolConfig[] tools;

    public isolated function init(string serverUrl, mcpv2:Implementation info = {name: "MCP", version: "1.0.0"},
            *mcpv2:StreamableHttpClientConfig config) returns ai:Error? {
        do {
            self.mcpClient = check new mcpv2:StreamableHttpClient(serverUrl, config);
            self.tools = check ai:getPermittedMcpToolConfigs(self.mcpClient, info, self.callTool).cloneReadOnly();
        } on fail error e {
            return error ai:Error("Failed to initialize MCP toolkit", e);
        }
    }

    public isolated function getTools() returns ai:ToolConfig[] => self.tools;

    @ai:AgentTool
    public isolated function callTool(mcpv2:CallToolParams params) returns mcpv2:CallToolResult|error {
        return self.mcpClient->callTool(params);
    }
}

