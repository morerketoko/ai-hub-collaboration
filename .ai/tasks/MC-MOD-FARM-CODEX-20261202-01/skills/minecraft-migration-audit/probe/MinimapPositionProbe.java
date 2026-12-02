package audit.probe;

import java.nio.file.Path;
import java.util.List;
import java.util.UUID;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.screens.TitleScreen;
import net.minecraft.core.BlockPos;
import net.minecraft.network.chat.Component;
import net.minecraft.world.level.GameType;
import net.minecraft.world.level.storage.LevelResource;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.client.event.ClientTickEvent;
import net.neoforged.neoforge.common.NeoForge;
import net.neoforged.neoforge.event.tick.ServerTickEvent;

@Mod("minimap_position_audit")
public final class MinimapPositionProbe {
    private final Path world = Path.of(System.getenv("MINIMAP_TEST_WORLD")).toAbsolutePath().normalize();
    private int ticks, stage, moves;
    private BlockPos first;
    private volatile UUID owner;
    private static volatile BlockPos target;
    private static volatile int observed;

    public MinimapPositionProbe() { NeoForge.EVENT_BUS.addListener(this::client); NeoForge.EVENT_BUS.addListener(this::server); }

    public static void observe(BlockPos pos, List<Component> lines) {
        var expected = target;
        var player = Minecraft.getInstance().player;
        if (expected == null || player == null || !expected.equals(player.blockPosition()) || !expected.equals(pos)) return;
        String single = pos.getX() + ", " + pos.getY() + ", " + pos.getZ();
        var text = lines.stream().map(Component::getString).toList();
        if (text.contains(single) || (text.contains(pos.getX() + ", " + pos.getZ()) && text.contains(Integer.toString(pos.getY())))) {
            target = null; observed++;
        }
    }

    private void server(ServerTickEvent.Post event) {
        if (owner == null || moves == 3 || observed != moves) return;
        var server = event.getServer();
        if (!server.getWorldPath(LevelResource.ROOT).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
        var player = server.getPlayerList().getPlayer(owner);
        if (player == null) return;
        if (moves == 0) { player.setGameMode(GameType.SPECTATOR); first = player.blockPosition().above(10); }
        var next = moves == 1 ? first.offset(32, 4, -17) : first;
        player.teleportTo(player.serverLevel(), next.getX() + .5, next.getY(), next.getZ() + .5, 0, 0);
        if (!player.blockPosition().equals(next)) throw new IllegalStateException("Move failed");
        moves++; target = next;
    }

    private void client(ClientTickEvent.Post event) {
        if (++ticks % 20 != 0) return;
        var client = Minecraft.getInstance();
        if (stage == 0 && client.screen instanceof TitleScreen) {
            if (!world.getFileName().toString().startsWith("trial-minimap-") || !client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
            stage++; client.createWorldOpenFlows().openWorld(world.getFileName().toString(), client::stop);
        } else if (stage == 1 && client.player != null && client.screen == null) {
            owner = client.player.getUUID();
            if (observed == 3) { stage++; System.out.println("MINIMAP_POSITION_ROUND_TRIP"); client.level.disconnect(); client.disconnect(); client.stop(); }
        }
    }
}
