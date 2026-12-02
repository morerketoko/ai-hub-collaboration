import com.example.ai.build.BuildTaskQueue;
import com.example.client.AiClientState;
import com.example.config.AiBuilderConfig;
import java.util.Arrays;

class BuildQueueTrial {
    static void check(boolean condition) { if (!condition) throw new AssertionError("Invalid build fixture state"); }
    public static void main(String[] args) throws Exception {
        int[] cells = new int[3];
        String description = "test three-block row";
        check(!AiClientState.hasPendingApproval());
        AiClientState.setPendingApproval(description);
        check(AiClientState.hasPendingApproval() && description.equals(AiClientState.getPendingDescription()));
        AiClientState.clearPendingApproval();
        check(!AiClientState.hasPendingApproval() && AiClientState.getPendingDescription().isEmpty());
        AiBuilderConfig.get().ticksPerBlock = 2;
        for (int index = 0; index < cells.length; index++) {
            int position = index;
            BuildTaskQueue.enqueue(() -> cells[position] = position+1);
        }
        check(BuildTaskQueue.pendingCount() == 3 && Arrays.equals(cells,new int[]{0,0,0}));
        var tick = BuildTaskQueue.class.getDeclaredMethod("tick"); tick.setAccessible(true);
        tick.invoke(null); check(BuildTaskQueue.pendingCount() == 3);
        tick.invoke(null); check(BuildTaskQueue.pendingCount() == 2 && Arrays.equals(cells,new int[]{1,0,0}));
        BuildTaskQueue.clear();
        for (int count = 0; count < 6; count++) tick.invoke(null);
        check(BuildTaskQueue.pendingCount() == 0 && Arrays.equals(cells,new int[]{1,0,0}));
        System.out.println("Pending description cleared; first action retained, two queued actions cancelled");
    }
}
