package audit.probe;

import java.io.IOException;
import java.nio.file.Path;
import net.irisshaders.iris.Iris;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.screens.TitleScreen;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.client.event.ClientTickEvent;
import net.neoforged.neoforge.common.NeoForge;
import org.lwjgl.opengl.GL11;
import org.lwjgl.opengl.GL30;
import org.lwjgl.system.MemoryStack;

@Mod("iris_marker_audit")
public final class IrisMarkerProbe {
    private final Path world = Path.of(System.getenv("IRIS_TEST_WORLD")).toAbsolutePath().normalize();
    private int ticks, stage;
    private static final String PACK = "trial-iris-marker.zip";

    public IrisMarkerProbe() { NeoForge.EVENT_BUS.addListener(this::tick); }

    private void configure(boolean enabled) {
        var config = Iris.getIrisConfig();
        config.setShaderPackName(PACK); config.setShadersEnabled(enabled);
        try { config.save(); Iris.reload(); }
        catch (IOException error) { throw new IllegalStateException(error); }
    }

    private int matches(Minecraft client) {
        var target = client.getMainRenderTarget();
        int previous = GL11.glGetInteger(GL30.GL_READ_FRAMEBUFFER_BINDING), count = 0;
        try (var stack = MemoryStack.stackPush()) {
            GL30.glBindFramebuffer(GL30.GL_READ_FRAMEBUFFER, target.frameBufferId);
            var pixel = stack.malloc(4);
            for (int horizontal : new int[]{2, 4, 6}) for (int vertical : new int[]{3, 5}) {
                GL11.glReadPixels(target.viewWidth * horizontal / 8, target.viewHeight * vertical / 8, 1, 1, GL11.GL_RGBA, GL11.GL_UNSIGNED_BYTE, pixel);
                if ((pixel.get(0) & 255) > 247 && (pixel.get(1) & 255) < 8 && (pixel.get(2) & 255) > 247) count++;
            }
        } finally { GL30.glBindFramebuffer(GL30.GL_READ_FRAMEBUFFER, previous); }
        return count;
    }

    private void tick(ClientTickEvent.Post event) {
        var client = Minecraft.getInstance();
        if (++ticks % 60 != 0) return;
        if (stage == 0 && client.screen instanceof TitleScreen) {
            if (!world.getFileName().toString().startsWith("trial-iris-") || !client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
            stage++; client.createWorldOpenFlows().openWorld(world.getFileName().toString(), client::stop); return;
        }
        if (client.player == null || client.screen != null) return;
        if (stage == 1) { configure(false); stage++; }
        else if (stage == 2 || stage == 4) {
            if (Iris.getCurrentPack().isPresent() || matches(client) != 0) throw new IllegalStateException("Unexpected marker while disabled");
            if (stage++ == 2) configure(true);
            else { System.out.println("IRIS_PIXELS_OFF_ON_OFF"); client.level.disconnect(); client.disconnect(); client.stop(); }
        } else if (stage == 3) {
            if (Iris.getCurrentPack().isEmpty() || !Iris.getIrisConfig().getShaderPackName().orElseThrow().equals(PACK) || matches(client) != 6) throw new IllegalStateException("Enabled shader output not observed");
            configure(false); stage++;
        }
    }
}
