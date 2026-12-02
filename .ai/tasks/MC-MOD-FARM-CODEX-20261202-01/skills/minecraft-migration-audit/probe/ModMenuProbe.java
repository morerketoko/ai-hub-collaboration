package audit.probe;

import java.nio.file.Path;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.components.Button;
import net.minecraft.client.gui.screens.TitleScreen;
import net.minecraft.network.chat.Component;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.client.event.ClientTickEvent;
import net.neoforged.neoforge.client.gui.ModListScreen;
import net.neoforged.neoforge.client.gui.widget.ModListWidget;
import net.neoforged.neoforge.client.gui.widget.ModsButton;
import net.neoforged.neoforge.common.NeoForge;

@Mod("mod_menu_audit")
public final class ModMenuProbe {
    private int ticks, stage;
    private TitleScreen title;
    private ModListScreen menu;

    public ModMenuProbe() { NeoForge.EVENT_BUS.addListener(this::tick); }

    private void tick(ClientTickEvent.Post event) {
        if (++ticks < 80 || ticks % 10 != 0) return;
        var client = Minecraft.getInstance();
        if (stage == 0 && client.screen instanceof TitleScreen screen) {
            title = screen;
            screen.children().stream().filter(ModsButton.class::isInstance).map(ModsButton.class::cast).findFirst().orElseThrow().onPress();
            stage++;
        } else if (stage == 1 && client.screen instanceof ModListScreen screen) {
            menu = screen;
            var list = screen.children().stream().filter(ModListWidget.class::isInstance).map(ModListWidget.class::cast).findFirst().orElseThrow();
            if (list.children().stream().noneMatch(entry -> entry.getInfo().getModId().equals("jade"))) throw new IllegalStateException("Missing Jade");
            var selected = list.children().stream().filter(entry -> entry.getInfo().getModId().equals("neoforge")).findFirst().orElseThrow();
            selected.mouseClicked(0, 0, 0);
            stage++;
        } else if (stage == 2 && client.screen == menu) {
            var label = Component.translatable("fml.menu.mods.config").getString();
            menu.children().stream().filter(Button.class::isInstance).map(Button.class::cast).filter(button -> button.active && button.getMessage().getString().equals(label)).findFirst().orElseThrow().onPress();
            stage++;
        } else if (stage == 3 && client.screen != null && client.screen.getClass().getName().startsWith("net.neoforged.neoforge.client.gui.ConfigurationScreen")) {
            client.screen.onClose();
            if (client.screen != menu) throw new IllegalStateException("Wrong parent");
            System.out.println("MOD_MENU_CONFIGURATION_OPENED");
            var world = Path.of(System.getenv("MENU_TEST_WORLD")).toAbsolutePath().normalize();
            if (!world.startsWith(client.gameDirectory.toPath().resolve("saves").toAbsolutePath().normalize()) || !world.getFileName().toString().startsWith("trial-menu-")) throw new IllegalStateException("Wrong save");
            client.setScreen(title);
            stage++;
            client.createWorldOpenFlows().openWorld(world.getFileName().toString(), client::stop);
        } else if (stage == 4 && client.player != null && client.screen == null) {
            stage++;
            client.level.disconnect(); client.disconnect(); client.stop();
        }
    }
}
