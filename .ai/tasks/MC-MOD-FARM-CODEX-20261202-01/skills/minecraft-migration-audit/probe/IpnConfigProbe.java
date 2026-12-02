package audit.probe;

import java.nio.file.Path;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.screens.TitleScreen;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.client.event.ClientTickEvent;
import net.neoforged.neoforge.common.NeoForge;
import org.anti_ad.mc.common.gui.screen.ConfigScreenBase;
import org.anti_ad.mc.ipnext.config.ConfigScreenSettings;
import org.anti_ad.mc.ipnext.config.GuiSettings;

@Mod("ipn_config_audit")
public final class IpnConfigProbe {
    private final Path world = Path.of(System.getenv("IPN_TEST_WORLD")).toAbsolutePath().normalize();
    private int ticks, stage;
    private boolean expected;
    public IpnConfigProbe() { NeoForge.EVENT_BUS.addListener(this::tick); }

    private void tick(ClientTickEvent.Post event) {
        if (++ticks % 20 != 0) return;
        var client = Minecraft.getInstance();
        if (stage == 0 && client.screen instanceof TitleScreen) {
            if (!world.getFileName().toString().startsWith("trial-ipnconfig-") || !client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
            stage++; client.createWorldOpenFlows().openWorld(world.getFileName().toString(), client::stop);
        } else if (stage == 1 && client.player != null && client.screen == null) {
            stage++; client.setScreen(new ConfigScreenBase(ConfigScreenSettings.INSTANCE));
        } else if (stage == 2 && client.screen instanceof ConfigScreenBase screen) {
            if (screen.getConfigHelper() != ConfigScreenSettings.INSTANCE || !screen.getConfigDeclarations().contains(GuiSettings.INSTANCE)) throw new IllegalStateException("Incorrect consumer config");
            var option = GuiSettings.INSTANCE.getSHOW_BUTTONS_BOTH_SIDES();
            option.resetToDefault(); expected = !option.getBooleanValue(); option.toggleNext();
            if (option.getBooleanValue() != expected) throw new IllegalStateException("Toggle failed");
            screen.getConfigHelper().getSaveManager().save(); stage++;
        } else if (stage == 3 && client.screen instanceof ConfigScreenBase screen) {
            var option = GuiSettings.INSTANCE.getSHOW_BUTTONS_BOTH_SIDES();
            option.resetToDefault();
            if (option.getBooleanValue() == expected) throw new IllegalStateException("Invalid reload control");
            ConfigScreenSettings.INSTANCE.getSaveLoadManager().load();
            if (option.getBooleanValue() != expected) throw new IllegalStateException("Reload failed");
            stage++; System.out.println("IPN_CONFIG_RELOADED"); client.setScreen(null); client.level.disconnect(); client.disconnect(); client.stop();
        }
    }
}
