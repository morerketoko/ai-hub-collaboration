package audit.probe;

import java.nio.file.Path;
import java.util.List;
import java.util.stream.Stream;
import me.cominixo.betterf3.modules.BaseModule;
import me.cominixo.betterf3.modules.FpsModule;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.screens.TitleScreen;
import net.minecraft.network.chat.Component;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.client.event.ClientTickEvent;
import net.neoforged.neoforge.common.NeoForge;

@Mod("debug_info_audit")
public final class DebugInfoProbe {
    private static BaseModule module;
    private static String signature;
    private static int stage, samples;
    private boolean previousOverlay, previousLine, previousModule;
    private int ticks;

    public DebugInfoProbe() { NeoForge.EVENT_BUS.addListener(this::tick); }

    private static String normalized(Component text) { return text.getString().replaceAll("[0-9]+", "#"); }

    public static void observe(Minecraft client, boolean left, List<Component> text) {
        if (stage < 2 || stage > 4 || !client.getDebugOverlay().showDebugScreen() || !(left ? BaseModule.modules : BaseModule.modulesRight).contains(module) || text.stream().noneMatch(row -> !row.getString().isBlank())) return;
        if (stage != 3) {
            var own = module.linesFormatted(false).stream().filter(row -> !row.getString().isBlank()).toList();
            if (own.size()!=1 || text.stream().noneMatch(row -> row.getString().equals(own.getFirst().getString()))) return;
            if (stage==2) signature=normalized(own.getFirst());
            if (!normalized(own.getFirst()).equals(signature)) return;
        } else if (!module.linesFormatted(false).isEmpty() || text.stream().anyMatch(row -> normalized(row).equals(signature))) return;
        samples++;
    }

    private void tick(ClientTickEvent.Post event) {
        if (++ticks % 20 != 0) return;
        var client = Minecraft.getInstance();
        if (stage==0 && ticks>=80 && client.screen instanceof TitleScreen) {
            var world = Path.of(System.getenv("DEBUG_TEST_WORLD")).toAbsolutePath().normalize();
            if (!world.getFileName().toString().startsWith("trial-debug-") || !client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Unexpected save");
            stage++;
            client.createWorldOpenFlows().openWorld(world.getFileName().toString(), client::stop);
        } else if (stage==1 && client.player!=null && client.screen==null) {
            module = Stream.concat(BaseModule.modules.stream(), BaseModule.modulesRight.stream()).filter(entry -> entry instanceof FpsModule).findFirst().orElseThrow();
            previousOverlay = client.getDebugOverlay().showDebugScreen();
            previousModule = module.enabled;
            previousLine = module.line("fps").enabled;
            module.enabled = true;
            module.line("fps").enabled = true;
            if (!previousOverlay) client.getDebugOverlay().toggleOverlay();
            stage++;
        } else if (stage>=2 && stage<=4 && samples>=2) {
            if (stage==4) {
                module.enabled = previousModule;
                module.line("fps").enabled = previousLine;
                if (!previousOverlay) client.getDebugOverlay().toggleOverlay();
                stage++;
                System.out.println("DEBUG_FPS_VISIBLE_HIDDEN_RESTORED");
                client.level.disconnect();
                client.disconnect();
                client.stop();
            } else {
                module.line("fps").enabled = stage==3;
                samples = 0;
                stage++;
            }
        }
    }
}
