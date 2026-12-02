package audit.probe;

import java.nio.file.Files;
import java.nio.file.Path;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.screens.TitleScreen;
import net.minecraft.core.BlockPos;
import net.minecraft.world.level.LightLayer;
import net.minecraft.world.level.block.Blocks;
import net.minecraft.world.level.storage.LevelResource;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.client.event.ClientTickEvent;
import net.neoforged.neoforge.common.NeoForge;
import net.neoforged.neoforge.event.tick.ServerTickEvent;

@Mod("block_light_audit")
public final class BlockLightProbe {
    private final Path world = Path.of(System.getenv("BLOCK_LIGHT_WORLD")).toAbsolutePath().normalize();
    private final StringBuilder observations = new StringBuilder();
    private int stage, ticks, transitions, elapsed;
    private long start;
    private BlockPos origin;
    private volatile boolean ready, done;
    public BlockLightProbe() { NeoForge.EVENT_BUS.addListener(this::client); NeoForge.EVENT_BUS.addListener(this::server); }

    private void server(ServerTickEvent.Post event) {
        if (!ready || done) return;
        var server = event.getServer();
        if (!world.equals(server.getWorldPath(LevelResource.ROOT).toAbsolutePath().normalize())) throw new AssertionError("Wrong save");
        var level = server.overworld();
        if (origin == null) {
            var player = server.getPlayerList().getPlayers().getFirst();
            if (player.serverLevel() != level) throw new AssertionError("Expected overworld");
            var chunk = player.chunkPosition();
            origin = new BlockPos(chunk.getMaxBlockX(),level.getMaxBuildHeight()-20,chunk.getMiddleBlockZ());
            for (int distance = 0; distance <= 15; distance++) {
                var pos = origin.east(distance);
                if (!level.hasChunkAt(pos) || !level.getBlockState(pos).is(Blocks.AIR) || level.getBrightness(LightLayer.BLOCK,pos) != 0) throw new AssertionError("Invalid dark air baseline");
            }
        } else {
            elapsed++;
            boolean lit = transitions % 2 == 1;
            boolean matches = true;
            for (int distance = 0; distance <= 15; distance++)
                matches &= level.getBrightness(LightLayer.BLOCK,origin.east(distance)) == (lit ? 15-distance : 0);
            if (!matches && elapsed < 200) return;
            if (!matches) throw new AssertionError("Light did not converge");
            observations.append(elapsed).append(' ').append((System.nanoTime()-start)/1000).append('\n');
            if (transitions == 10) {
                if (!level.getBlockState(origin).is(Blocks.AIR)) throw new AssertionError("Fixture not restored");
                try { Files.writeString(Path.of(System.getenv("BLOCK_LIGHT_RESULT")),observations); }
                catch (java.io.IOException error) { throw new IllegalStateException(error); }
                done = true; return;
            }
        }
        elapsed = 0; start = System.nanoTime();
        if (!level.setBlockAndUpdate(origin,(transitions % 2 == 0 ? Blocks.SEA_LANTERN : Blocks.AIR).defaultBlockState())) throw new AssertionError("Fixture unchanged");
        transitions++;
    }

    private void client(ClientTickEvent.Post event) {
        var client = Minecraft.getInstance();
        if (stage == 0 && ++ticks >= 80 && client.screen instanceof TitleScreen) {
            if (!world.getFileName().toString().startsWith("trial-blocklight-") || !client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
            stage++; client.createWorldOpenFlows().openWorld(world.getFileName().toString(),client::stop);
        } else if (stage == 1 && client.player != null && client.screen == null) {
            ready = true;
            if (done) { stage++; System.out.println("BLOCK_LIGHT_CYCLES"); client.level.disconnect(); client.disconnect(); client.stop(); }
        }
    }
}
