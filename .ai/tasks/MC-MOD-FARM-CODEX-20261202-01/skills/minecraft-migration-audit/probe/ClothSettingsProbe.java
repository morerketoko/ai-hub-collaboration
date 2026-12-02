package audit.probe;

import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardOpenOption;
import java.io.IOException;
import me.cominixo.betterf3.config.GeneralOptions;
import me.cominixo.betterf3.config.gui.GeneralOptionsScreen;
import me.shedaniel.clothconfig2.gui.AbstractConfigScreen;
import me.shedaniel.clothconfig2.gui.entries.BooleanListEntry;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.components.Button;
import net.minecraft.client.gui.screens.TitleScreen;
import net.minecraft.network.chat.Component;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.common.NeoForge;
import net.neoforged.neoforge.client.event.ClientTickEvent;

@Mod("cloth_settings_audit")
public final class ClothSettingsProbe {
    private int ticks, stage;
    private final Path state = Path.of(System.getenv("CLOTH_PHASE_FILE"));
    public ClothSettingsProbe() { NeoForge.EVENT_BUS.addListener(this::tick); }
    private void tick(ClientTickEvent.Post event) {
        if (++ticks % 20 != 0) return;
        var client = Minecraft.getInstance();
        if (stage==0 && ticks>=80 && client.screen instanceof TitleScreen) {
            var world = Path.of(System.getenv("CLOTH_TEST_WORLD")).toAbsolutePath().normalize();
            if (!world.getFileName().toString().startsWith("trial-cloth-") || !client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong test save");
            stage++;
            client.createWorldOpenFlows().openWorld(world.getFileName().toString(), client::stop);
        } else if (stage==1 && client.player!=null && client.screen==null) {
            stage++;
            client.setScreen(GeneralOptionsScreen.configBuilder(null).build());
        } else if (stage==2 && client.screen instanceof AbstractConfigScreen screen) {
            var label = Component.translatable("config.betterf3.shadow_text").getString();
            var entries = screen.getCategorizedEntries().values().stream().flatMap(java.util.Collection::stream).filter(BooleanListEntry.class::isInstance).map(BooleanListEntry.class::cast).filter(entry -> entry.getFieldName().getString().equals(label)).toList();
            if (entries.size()!=1) throw new IllegalStateException("Expected unique shadow setting");
            var entry = entries.getFirst();
            boolean before = GeneralOptions.shadowText;
            if (entry.getValue()!=before) throw new IllegalStateException("Setting and screen disagree");
            try {
                if (!Files.exists(state)) Files.writeString(state, Boolean.toString(before), StandardOpenOption.CREATE_NEW);
                else if (Files.readString(state).equals(Boolean.toString(before))) throw new IllegalStateException("Change not persisted across restart");
            } catch (IOException error) { throw new IllegalStateException(error); }
            ((Button)entry.children().getFirst()).onPress();
            if (entry.getValue()==before) throw new IllegalStateException("Toggle did not change");
            screen.saveAll(true);
            if (GeneralOptions.shadowText==before) throw new IllegalStateException("Save callback did not update setting");
            stage++;
            System.out.println("CLOTH_PHASE_VERIFIED");
            client.level.disconnect();
            client.disconnect();
            client.stop();
        }
    }
}
