package audit.probe;

import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Arrays;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.screens.TitleScreen;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.client.event.ClientTickEvent;
import net.neoforged.neoforge.client.event.RenderFrameEvent;
import net.neoforged.neoforge.common.NeoForge;

@Mod("sodium_frame_audit")
public final class SodiumFrameProbe {
    private int ticks, stage, count, minimum = Integer.MAX_VALUE, maximum;
    private long last;
    private final long[] intervals = new long[120];
    private Object renderer;
    private java.lang.reflect.Method visible;
    private String baseline;

    public SodiumFrameProbe() {
        NeoForge.EVENT_BUS.addListener(this::tick);
        NeoForge.EVENT_BUS.addListener(this::frame);
    }

    private String scene(Minecraft client) {
        var camera = client.gameRenderer.getMainCamera();
        return camera.getBlockPosition().asLong()+":"+camera.getYRot()+":"+camera.getXRot()+":"+client.options.renderDistance().get()+":"+client.options.fov().get()+":"+client.getWindow().getWidth()+":"+client.getWindow().getHeight();
    }

    private void frame(RenderFrameEvent.Post event) {
        if (stage != 2) return;
        var client = Minecraft.getInstance();
        String current = scene(client);
        if (client.screen != null || !current.equals(baseline)) {
            baseline = current; last = 0; count = 0; minimum = Integer.MAX_VALUE; maximum = 0; return;
        }
        try {
            int sections = (int)visible.invoke(renderer);
            if (sections <= 0) throw new IllegalStateException("Empty terrain");
            minimum = Math.min(minimum,sections); maximum = Math.max(maximum,sections);
            long now = System.nanoTime();
            if (last != 0) intervals[count++] = (now-last)/1000;
            last = now;
            if (count == intervals.length) {
                Arrays.sort(intervals);
                Files.writeString(Path.of(System.getenv("SODIUM_FRAME_RESULT")),minimum+" "+maximum+" "+intervals[59]+" "+intervals[113]+" "+baseline);
                stage = 3;
            }
        } catch (ReflectiveOperationException | java.io.IOException error) { throw new IllegalStateException(error); }
    }

    private void tick(ClientTickEvent.Post event) {
        var client = Minecraft.getInstance();
        if (stage == 0 && ++ticks >= 80 && client.screen instanceof TitleScreen) {
            var world = Path.of(System.getenv("SODIUM_FRAME_WORLD")).toAbsolutePath().normalize();
            if (!world.getFileName().toString().startsWith("trial-sodiumframe-") || !client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
            stage++; ticks = 0;
            client.createWorldOpenFlows().openWorld(world.getFileName().toString(),client::stop);
        } else if (stage == 1 && client.player != null && client.screen == null && ++ticks >= 160) {
            try {
                var type = Class.forName("net.caffeinemc.mods.sodium.client.render.SodiumWorldRenderer");
                renderer = type.getMethod("instance").invoke(null); visible = type.getMethod("getVisibleChunkCount");
            } catch (ReflectiveOperationException error) { throw new IllegalStateException(error); }
            var anchor = new net.minecraft.world.entity.decoration.ArmorStand(client.level,client.player.getBlockX()+0.5,client.player.getBlockY()+2,client.player.getBlockZ()+0.5);
            anchor.setNoGravity(true); anchor.setYRot(0); anchor.setXRot(0);
            anchor.setOldPosAndRot(); client.setCameraEntity(anchor);
            stage++;
        } else if (stage == 3) {
            stage++; System.out.println("SODIUM_FRAME_SAMPLE");
            client.level.disconnect(); client.disconnect(); client.stop();
        }
    }
}
