package audit.probe;

import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.concurrent.CompletableFuture;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.screens.TitleScreen;
import net.minecraft.world.level.chunk.status.ChunkStatus;
import net.minecraft.world.level.storage.LevelResource;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.client.event.ClientTickEvent;
import net.neoforged.neoforge.common.NeoForge;
import net.neoforged.neoforge.event.server.ServerStoppedEvent;
import net.neoforged.neoforge.event.tick.ServerTickEvent;

@Mod("chunk_batch_audit")
public final class ChunkBatchProbe {
    private final Path world = Path.of(System.getenv("CHUNK_BATCH_WORLD")).toAbsolutePath().normalize();
    private final Path output = Path.of(System.getenv("CHUNK_BATCH_OUT"));
    private final int region = Integer.parseInt(System.getenv("CHUNK_BATCH_REGION"));
    private final ArrayList<CompletableFuture<?>> requests = new ArrayList<>();
    private int ticks, stage;
    private long start;
    private volatile boolean ready, completed;
    public ChunkBatchProbe() { NeoForge.EVENT_BUS.addListener(this::client); NeoForge.EVENT_BUS.addListener(this::server); NeoForge.EVENT_BUS.addListener(this::stopped); }

    private void server(ServerTickEvent.Post event) {
        if (!ready || completed) return;
        var server = event.getServer();
        if (!world.equals(server.getWorldPath(LevelResource.ROOT).toAbsolutePath().normalize())) throw new AssertionError("Wrong save");
        var chunks = server.overworld().getChunkSource();
        if (requests.isEmpty()) {
            start = System.nanoTime();
            for (int index = 0; index < 4; index++) requests.add(chunks.getChunkFuture(region*32+16+index%2,region*32+16+index/2,ChunkStatus.FULL,true));
            return;
        }
        if (!requests.stream().allMatch(CompletableFuture::isDone)) return;
        for (int index = 0; index < 4; index++) {
            requests.get(index).join();
            var chunk = chunks.getChunkNow(region*32+16+index%2,region*32+16+index/2);
            if (chunk == null || chunk.getPersistedStatus() != ChunkStatus.FULL) throw new AssertionError("Chunk not full");
        }
        try { Files.writeString(output.resolve("ms"),Long.toString((System.nanoTime()-start)/1000000)); }
        catch (java.io.IOException error) { throw new IllegalStateException(error); }
        completed = true;
    }
    private void stopped(ServerStoppedEvent event) {
        if (!completed || !world.equals(event.getServer().getWorldPath(LevelResource.ROOT).toAbsolutePath().normalize())) return;
        try { Files.copy(world.resolve("region/r."+region+"."+region+".mca"),output.resolve("sample.mca")); }
        catch (java.io.IOException error) { throw new IllegalStateException(error); }
    }
    private void client(ClientTickEvent.Post event) {
        var client = Minecraft.getInstance();
        if (stage == 0 && ++ticks >= 80 && client.screen instanceof TitleScreen) {
            if (!world.getFileName().toString().startsWith("trial-chunkbatch-") || !client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
            stage++; client.createWorldOpenFlows().openWorld(world.getFileName().toString(),client::stop);
        } else if (stage == 1 && client.player != null && client.screen == null) {
            ready = true;
            if (completed) { stage++; System.out.println("CHUNK_BATCH_FULL"); client.level.disconnect(); client.disconnect(); client.stop(); }
        }
    }
}
