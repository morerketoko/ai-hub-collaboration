package audit.probe;

import java.nio.file.Path;
import com.github.exopandora.shouldersurfing.config.Config;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.screens.TitleScreen;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.client.event.ClientTickEvent;
import net.neoforged.neoforge.common.NeoForge;
import net.neoforged.neoforge.common.ModConfigSpec;

@Mod("shoulder_config_audit")
public final class ShoulderConfigProbe {
    private int stage, ticks;
    public ShoulderConfigProbe() { NeoForge.EVENT_BUS.addListener(this::tick); }

    private void tick(ClientTickEvent.Post event) {
        var client = Minecraft.getInstance();
        if (stage == 0 && ++ticks >= 80 && client.screen instanceof TitleScreen) {
            var world = Path.of(System.getenv("SHOULDER_CONFIG_WORLD")).toAbsolutePath().normalize();
            if (!world.getFileName().toString().startsWith("trial-shouldercfg-") || !client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
            stage++; client.createWorldOpenFlows().openWorld(world.getFileName().toString(),client::stop);
        } else if (stage == 1 && client.player != null && client.screen == null) {
            stage++;
            boolean base = Boolean.parseBoolean(System.getenv("SHOULDER_CONFIG_BASE"));
            boolean write = "write".equals(System.getenv("SHOULDER_CONFIG_STEP"));
            var audio = Config.CLIENT.getAudioConfig();
            if (audio.isPlayerSoundCentered() != (write ? base : !base)) throw new AssertionError("Unexpected initial value");
            if (write) {
                try {
                    var field = audio.getClass().getDeclaredField("isPlayerSoundCentered");
                    field.setAccessible(true);
                    var value = (ModConfigSpec.BooleanValue)field.get(audio);
                    value.set(!base); Config.CLIENT_SPEC.save();
                } catch (ReflectiveOperationException error) { throw new IllegalStateException(error); }
            }
            if (audio.isPlayerSoundCentered() == base) throw new AssertionError("Unexpected final value");
            System.out.println(write ? "SHOULDER_CONFIG_WRITE" : "SHOULDER_CONFIG_READ");
            client.level.disconnect(); client.disconnect(); client.stop();
        }
    }
}
