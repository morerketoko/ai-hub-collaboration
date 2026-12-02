package audit.probe;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Arrays;
import dynamic_fps.impl.DynamicFPSMod;
import dynamic_fps.impl.PowerState;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.screens.TitleScreen;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.client.event.ClientTickEvent;
import net.neoforged.neoforge.client.event.ScreenEvent;
import net.neoforged.neoforge.common.NeoForge;
import static org.lwjgl.glfw.GLFW.*;

@Mod("focus_rate_audit")
public final class FocusRateProbe {
    private final double[] rates = new double[3];
    private long helper, since;
    private int stage, ticks, frames;
    public FocusRateProbe() { NeoForge.EVENT_BUS.addListener(this::tick); NeoForge.EVENT_BUS.addListener(this::draw); }

    private void draw(ScreenEvent.Render.Post event) { if (event.getScreen() instanceof TitleScreen) frames++; }

    private void tick(ClientTickEvent.Post event) {
        var client = Minecraft.getInstance();
        if (stage == 3 && client.player != null && client.screen == null) {
            stage++; client.level.disconnect(); client.disconnect(); client.stop(); return;
        }
        if (stage >= 3 || !(client.screen instanceof TitleScreen) || ++ticks < 100) return;
        long game = client.getWindow().getWindow();
        if (ticks == 100) glfwFocusWindow(game);
        boolean focused = stage != 1;
        if (ticks % 20 == 0) System.out.println("FOCUS_SAMPLE_" + stage + "_" + DynamicFPSMod.powerState() + "_" + glfwGetWindowAttrib(game, GLFW_FOCUSED));
        if ((glfwGetWindowAttrib(game, GLFW_FOCUSED) == GLFW_TRUE) != focused || DynamicFPSMod.powerState() != (focused ? PowerState.FOCUSED : PowerState.UNFOCUSED)) { since = 0; return; }
        long now = System.nanoTime();
        if (since == 0) { since = now; frames = 0; return; }
        if (now - since < 8_000_000_000L) return;
        rates[stage] = frames * 1e9 / (now - since); stage++; since = 0;
        if (stage == 1) {
            glfwDefaultWindowHints(); glfwWindowHint(GLFW_CLIENT_API, GLFW_NO_API); glfwWindowHint(GLFW_VISIBLE, GLFW_FALSE);
            helper = glfwCreateWindow(128, 128, "FPS focus test", 0, 0); glfwDefaultWindowHints();
            if (helper == 0) throw new IllegalStateException("No focus helper");
            int[] left = {0}, top = {0}; double[] cursorX = {0}, cursorY = {0};
            glfwGetWindowPos(game, left, top); glfwGetCursorPos(game, cursorX, cursorY);
            glfwSetWindowPos(helper, left[0] + (int)cursorX[0] - 64, top[0] + (int)cursorY[0] - 64); glfwShowWindow(helper); glfwFocusWindow(helper); glfwSetCursorPos(helper, 60, 60);
        } else if (stage == 2) {
            glfwDestroyWindow(helper); glfwFocusWindow(game);
        } else {
            if (!(rates[1] > 0 && rates[1] < .8 * Math.min(rates[0], rates[2]))) throw new IllegalStateException("No repeatable focus contrast");
            try { Files.writeString(Path.of(System.getenv("FOCUS_TEST_METRICS")), Arrays.toString(rates)); }
            catch (IOException error) { throw new IllegalStateException(error); }
            System.out.println("FOCUS_RATES_VERIFIED");
            var world = Path.of(System.getenv("FOCUS_TEST_WORLD")).toAbsolutePath().normalize();
            if (!world.getFileName().toString().startsWith("trial-focusfps-") || !client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
            client.createWorldOpenFlows().openWorld(world.getFileName().toString(), client::stop);
        }
    }
}
