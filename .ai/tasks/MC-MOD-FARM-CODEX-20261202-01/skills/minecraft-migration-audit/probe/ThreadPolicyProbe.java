package audit.probe;

import java.nio.file.Files;
import java.nio.file.Path;
import java.util.concurrent.CompletableFuture;
import net.minecraft.Util;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.screens.TitleScreen;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.client.event.ClientTickEvent;
import net.neoforged.neoforge.common.NeoForge;

@Mod("thread_policy_audit")
public final class ThreadPolicyProbe {
    private int stage, ticks, game;
    private CompletableFuture<Integer> server, background, io;
    public ThreadPolicyProbe() { NeoForge.EVENT_BUS.addListener(this::tick); }
    private static int priority() { return Thread.currentThread().getPriority(); }
    private void tick(ClientTickEvent.Post event) {
        var client = Minecraft.getInstance();
        if (stage == 0 && ++ticks >= 80 && client.screen instanceof TitleScreen) {
            var world = Path.of(System.getenv("THREAD_POLICY_WORLD")).toAbsolutePath().normalize();
            if (!world.getFileName().toString().startsWith("trial-threadpolicy-") || !client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
            stage++; client.createWorldOpenFlows().openWorld(world.getFileName().toString(),client::stop);
        } else if (stage == 1 && client.player != null && client.screen == null) {
            stage++; game = priority();
            server = CompletableFuture.supplyAsync(ThreadPolicyProbe::priority,client.getSingleplayerServer());
            background = CompletableFuture.supplyAsync(ThreadPolicyProbe::priority,Util.backgroundExecutor());
            io = CompletableFuture.supplyAsync(ThreadPolicyProbe::priority,Util.ioPool());
        } else if (stage == 2 && server.isDone() && background.isDone() && io.isDone()) {
            try { Files.writeString(Path.of(System.getenv("THREAD_POLICY_RESULT")),game+" "+server.join()+" "+background.join()+" "+io.join()); }
            catch (java.io.IOException error) { throw new IllegalStateException(error); }
            stage++; System.out.println("THREAD_POLICY_SAMPLED");
            client.level.disconnect(); client.disconnect(); client.stop();
        }
    }
}
