package audit.probe;

import java.nio.file.Path;
import com.klikli_dev.modonomicon.book.Book;
import com.klikli_dev.modonomicon.book.entries.BookEntry;
import com.klikli_dev.modonomicon.client.gui.BookGuiManager;
import com.klikli_dev.modonomicon.client.gui.book.BookAddress;
import com.klikli_dev.modonomicon.client.gui.book.entry.BookEntryScreen;
import com.klikli_dev.modonomicon.data.BookDataManager;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.screens.TitleScreen;
import net.minecraft.resources.ResourceLocation;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.client.event.ClientTickEvent;
import net.neoforged.neoforge.common.NeoForge;

@Mod("stable_handbook_audit")
public final class StableHandbookProbe {
    private final Path world = Path.of(System.getenv("HANDBOOK_TEST_WORLD")).toAbsolutePath().normalize();
    private int ticks, stage;
    private Book book;
    private BookEntry goals, commands;
    public StableHandbookProbe() { NeoForge.EVENT_BUS.addListener(this::tick); }

    private BookEntry entry(String path) {
        var hits = book.getEntries().values().stream().filter(value -> value.getId().getPath().equals(path)).toList();
        if (hits.size() != 1 || hits.getFirst().getPages().size() < 2) throw new IllegalStateException("Missing handbook entry: " + path);
        return hits.getFirst();
    }

    private void tick(ClientTickEvent.Post event) {
        if (++ticks % 20 != 0) return;
        var client = Minecraft.getInstance();
        if (stage == 0 && client.screen instanceof TitleScreen) {
            if (!world.getFileName().toString().startsWith("trial-handbook-") || !client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
            stage++; client.createWorldOpenFlows().openWorld(world.getFileName().toString(), client::stop);
        } else if (stage == 1 && client.player != null && client.screen == null) {
            book = BookDataManager.get().getBook(ResourceLocation.fromNamespaceAndPath("icys-better-horses", "stable_handbook"));
            goals = entry("basics/goals"); commands = entry("basics/horse_commands");
            stage++; BookGuiManager.get().openBook(BookAddress.ignoreSaved(goals, 0));
        } else if (stage >= 2 && stage <= 4 && client.screen instanceof BookEntryScreen screen) {
            var expected = stage == 3 ? commands : goals;
            if (screen.getBook() != book || screen.getEntry() != expected || screen.getTicksInBook() < 1) throw new IllegalStateException("Unexpected entry screen");
            if (stage == 4) {
                stage++; System.out.println("HANDBOOK_ENTRY_ROUND_TRIP"); client.setScreen(null); client.level.disconnect(); client.disconnect(); client.stop();
            } else {
                var next = stage == 2 ? commands : goals;
                stage++; BookGuiManager.get().openEntry(next, BookAddress.ignoreSaved(next, 0));
            }
        }
    }
}
