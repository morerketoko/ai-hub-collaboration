import com.bawnorton.mcchatgpt.util.Conversation;
import com.openai.client.okhttp.OpenAIOkHttpClient;
import com.openai.models.chat.completions.*;
import java.net.Proxy;

class McllmLoopbackTrial {
    static ChatCompletionMessageParam user(String text) {
        return ChatCompletionMessageParam.ofUser(ChatCompletionUserMessageParam.builder().content(text).build());
    }
    public static void main(String[] args) {
        int port = Integer.parseInt(args[0]);
        var client = OpenAIOkHttpClient.builder().baseUrl("http://127.0.0.1:"+port+"/v1")
            .apiKey("synthetic-unused").proxy(Proxy.NO_PROXY).maxRetries(0).build();
        try {
            var conversation = new Conversation();
            conversation.setPreviewMessage(user("preview-only"));
            conversation.setContext(user("discarded-context"));
            conversation.setContext(user("test-context"));
            for (int turn = 1; turn <= 2; turn++) {
                conversation.addMessage(user("test-question-"+turn));
                var request = ChatCompletionCreateParams.builder().model("loopback-fixture").messages(conversation.getMessages()).build();
                var result = client.chat().completions().create(request);
                var reply = result.choices().getFirst().message().content().orElseThrow();
                if (!reply.equals("fixture-answer-"+turn)) throw new AssertionError("Wrong reply");
                conversation.addMessage(ChatCompletionMessageParam.ofAssistant(ChatCompletionAssistantMessageParam.builder().content(reply).build()));
                conversation.resetContext();
            }
            if (conversation.getMessages().size() != 4 || conversation.getPreviewMessage() == null) throw new AssertionError("Wrong conversation state");
        } finally { client.close(); }
    }
}
