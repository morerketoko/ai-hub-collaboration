package audit.probe;

import java.nio.file.Path;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.screens.TitleScreen;
import net.minecraft.world.level.storage.LevelResource;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.client.event.ClientTickEvent;
import net.neoforged.neoforge.common.NeoForge;
import net.neoforged.neoforge.event.tick.ServerTickEvent;

@Mod("subsidy_command_audit")
public final class SubsidyCommandProbe {
    private final Path world = Path.of(System.getenv("SUBSIDY_COMMAND_WORLD")).toAbsolutePath().normalize();
    private volatile boolean ready, verified;
    private int stage, ticks;

    public SubsidyCommandProbe() {
        NeoForge.EVENT_BUS.addListener(this::client);
        NeoForge.EVENT_BUS.addListener(this::server);
    }

    private void server(ServerTickEvent.Post event) {
        if (!ready || verified) return;
        var server = event.getServer();
        if (!world.equals(server.getWorldPath(LevelResource.ROOT).toAbsolutePath().normalize())) throw new AssertionError("Wrong server");
        var dispatcher = server.getCommands().getDispatcher();
        var source = server.createCommandSourceStack();
        if (dispatcher.getRoot().getChild("creative_inv") != null) throw new AssertionError("Command present");
        for (String mode : new String[]{"enable","disable"}) {
            var parsed = dispatcher.parse("creative_inv " + mode,source);
            if (parsed.getReader().getCursor() != 0 || !parsed.getContext().getNodes().isEmpty()) throw new AssertionError("Unexpected route");
        }
        for (String mode : new String[]{"creative","survival"}) {
            var parsed = dispatcher.parse("gamemode " + mode,source);
            if (parsed.getReader().canRead() || parsed.getContext().getCommand() == null) throw new AssertionError("Invalid control");
        }
        verified = true;
    }

    private void client(ClientTickEvent.Post event) {
        var client = Minecraft.getInstance();
        if (stage == 0 && ++ticks >= 80 && client.screen instanceof TitleScreen) {
            if (!world.getFileName().toString().startsWith("trial-subsidycmd-") || !client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
            stage++; client.createWorldOpenFlows().openWorld(world.getFileName().toString(),client::stop);
        } else if (stage == 1 && client.player != null && client.screen == null) {
            ready = true;
            if (verified) {
                stage++; System.out.println("SUBSIDY_COMMAND_ABSENCE_VERIFIED");
                client.level.disconnect(); client.disconnect(); client.stop();
            }
        }
    }
}
