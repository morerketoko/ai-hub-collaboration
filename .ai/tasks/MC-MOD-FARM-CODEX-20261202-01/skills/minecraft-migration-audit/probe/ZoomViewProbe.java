package audit.probe;

import java.lang.reflect.Method;
import java.nio.file.Path;
import java.util.ArrayList;
import de.keksuccino.justzoom.KeyMappings;
import de.keksuccino.justzoom.ZoomHandler;
import net.minecraft.client.Camera;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.screens.TitleScreen;
import net.minecraft.client.renderer.GameRenderer;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.client.event.ClientTickEvent;
import net.neoforged.neoforge.common.NeoForge;

@Mod("zoom_view_audit")
public final class ZoomViewProbe {
    private final Path world = Path.of(System.getenv("ZOOM_TEST_WORLD")).toAbsolutePath().normalize();
    private final Method fov;
    private final ArrayList<Double> entering = new ArrayList<>(), leaving = new ArrayList<>();
    private int ticks, stage, elapsed;
    private double baseline, narrow, sensitivity;

    public ZoomViewProbe() throws ReflectiveOperationException {
        fov = GameRenderer.class.getDeclaredMethod("getFov", Camera.class, float.class, boolean.class);
        fov.setAccessible(true);
        NeoForge.EVENT_BUS.addListener(this::tick);
    }

    private double view(Minecraft client) {
        try { return (double) fov.invoke(client.gameRenderer, client.gameRenderer.getMainCamera(), 1.0f, true); }
        catch (ReflectiveOperationException error) { throw new IllegalStateException(error); }
    }

    private void tick(ClientTickEvent.Post event) {
        var client = Minecraft.getInstance();
        if (++ticks >= 80 && stage == 0 && client.screen instanceof TitleScreen) {
            if (!world.getFileName().toString().startsWith("trial-zoom-") || !client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
            stage++; client.createWorldOpenFlows().openWorld(world.getFileName().toString(), client::stop); return;
        }
        if (stage == 0 || client.player == null || client.screen != null) return;
        elapsed++;
        if (stage == 1 && elapsed >= 80) {
            if (ZoomHandler.isZooming() || KeyMappings.KEY_TOGGLE_ZOOM.isDown()) throw new IllegalStateException("Unexpected baseline");
            baseline = view(client); sensitivity = ZoomHandler.getMouseSensitivityScale();
            KeyMappings.KEY_TOGGLE_ZOOM.setDown(true); stage++; elapsed = 0;
        } else if (stage == 2) {
            entering.add(view(client));
            if (elapsed < 60) return;
            narrow = view(client);
            if (!ZoomHandler.isKeybindZooming() || !(narrow > 0 && narrow < baseline * .95 && ZoomHandler.getMouseSensitivityScale() < sensitivity)) throw new IllegalStateException("No zoom or sensitivity reduction");
            KeyMappings.KEY_TOGGLE_ZOOM.setDown(false); stage++; elapsed = 0;
        } else if (stage == 3) {
            leaving.add(view(client));
            if (elapsed < 60) return;
            if (ZoomHandler.isZooming() || Math.abs(view(client) - baseline) > .1 || Math.abs(ZoomHandler.getMouseSensitivityScale() - sensitivity) > .001) throw new IllegalStateException("Zoom not restored");
            if (ZoomHandler.shouldZoomInOutSmooth() && !(intermediate(entering) && intermediate(leaving))) throw new IllegalStateException("Missing intermediate view");
            stage++; System.out.println("ZOOM_VIEW_RESTORED"); client.level.disconnect(); client.disconnect(); client.stop();
        }
    }

    private boolean intermediate(ArrayList<Double> samples) {
        return samples.stream().anyMatch(value -> value > narrow + .1 && value < baseline - .1);
    }
}
