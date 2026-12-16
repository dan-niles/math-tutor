import ballerina/http;
import ballerinax/amp;

listener amp:Listener MathTutorListener = new (listenOn = 8000);

service amp:ChatService / on MathTutorListener {
    resource function post chat(@http:Payload amp:ChatRequest request)
            returns amp:ChatResponse|error {
        string reply = check mathTutorAgent.run(request.message, request.sessionId);
        return {response: reply};
    }
}
