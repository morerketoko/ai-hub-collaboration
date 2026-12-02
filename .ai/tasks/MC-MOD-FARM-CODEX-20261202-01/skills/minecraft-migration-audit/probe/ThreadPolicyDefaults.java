import com.github.getchoo.smoothboot.config.SmoothBootConfig;

class ThreadPolicyDefaults {
    public static void main(String[] args) {
        var policy = new SmoothBootConfig.ThreadPriority();
        System.out.printf("%d %d %d %d %d%n",policy.game,policy.integratedServer,policy.main,policy.io,policy.bootstrap);
    }
}
