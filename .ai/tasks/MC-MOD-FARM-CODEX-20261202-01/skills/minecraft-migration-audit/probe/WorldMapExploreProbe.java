package audit.probe;

import java.nio.file.Path;
import java.util.UUID;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.screens.TitleScreen;
import net.minecraft.core.BlockPos;
import net.minecraft.world.level.GameType;
import net.minecraft.world.level.storage.LevelResource;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.client.event.ClientTickEvent;
import net.neoforged.neoforge.common.NeoForge;
import net.neoforged.neoforge.event.tick.ServerTickEvent;
import xaero.map.MapProcessor;
import xaero.map.WorldMapSession;
import xaero.map.gui.GuiMap;

@Mod("world_map_explore_audit")
public final class WorldMapExploreProbe {
    private final Path world = Path.of(System.getenv("MAP_TEST_WORLD")).toAbsolutePath().normalize();
    private volatile UUID owner;
    private volatile BlockPos start, destination;
    private volatile int move;
    private int stage, ticks, layer;
    public WorldMapExploreProbe() { NeoForge.EVENT_BUS.addListener(this::client); NeoForge.EVENT_BUS.addListener(this::server); }

    private int recorded(MapProcessor processor, BlockPos center) {
        int found = 0;
        for (int dx : new int[]{-2, 0, 2}) for (int dz : new int[]{-2, 0, 2}) {
            int px = center.getX() + dx, pz = center.getZ() + dz;
            var chunk = processor.getMapChunk(layer, px >> 6, pz >> 6);
            if (chunk == null) continue;
            var tile = chunk.getTile((px >> 4) & 3, (pz >> 4) & 3);
            if (tile == null || !tile.isLoaded()) continue;
            var pixel = tile.getBlock(px & 15, pz & 15);
            if (pixel != null && pixel.getState() != null && !pixel.getState().isAir()) found++;
        }
        return found;
    }

    private void server(ServerTickEvent.Post event) {
        if (owner == null || (move != 0 && move != 2)) return;
        var server = event.getServer();
        if (!server.getWorldPath(LevelResource.ROOT).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
        var player = server.getPlayerList().getPlayer(owner);
        if (player == null) return;
        if (move == 0) {
            player.setGameMode(GameType.SPECTATOR);
            start = new BlockPos(player.getBlockX(), player.serverLevel().getMaxBuildHeight()-18, player.getBlockZ());
            destination = start.offset(768, 0, 64);
        }
        var next = move == 0 ? start : destination;
        player.teleportTo(player.serverLevel(), next.getX()+.5, next.getY(), next.getZ()+.5, 0, 0);
        if (!player.blockPosition().equals(next)) throw new IllegalStateException("Move failed");
        move++;
    }

    private void client(ClientTickEvent.Post event) {
        if (++ticks % 10 != 0) return;
        var client = Minecraft.getInstance();
        if (stage == 0 && client.screen instanceof TitleScreen) {
            if (!world.getFileName().toString().startsWith("trial-worldmap-") || !client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
            stage++; client.createWorldOpenFlows().openWorld(world.getFileName().toString(), client::stop); return;
        }
        if (client.player == null || WorldMapSession.getCurrentSession() == null) return;
        var processor = WorldMapSession.getCurrentSession().getMapProcessor();
        if (stage == 1 && client.screen == null) {
            owner = client.player.getUUID();
            if (move != 1 || !client.player.blockPosition().equals(start)) return;
            layer = processor.getCurrentCaveLayer();
            if (recorded(processor, start) != 9) return;
            if (recorded(processor, destination) != 0) throw new IllegalStateException("Destination already recorded");
            client.setScreen(new GuiMap(null, null, processor, client.player)); stage++;
        } else if (stage == 2 && client.screen instanceof GuiMap map && map.getMapProcessor() == processor) {
            client.setScreen(null); move = 2; stage++;
        } else if (stage == 3 && move == 3 && client.player.blockPosition().equals(destination) && processor.getCurrentCaveLayer() == layer && recorded(processor, destination) == 9) {
            client.setScreen(new GuiMap(null, null, processor, client.player)); stage++;
        } else if (stage == 4 && client.screen instanceof GuiMap map && map.getMapProcessor() == processor && recorded(processor, destination) == 9) {
            stage++; System.out.println("WORLD_MAP_NEW_TERRAIN"); client.setScreen(null); client.level.disconnect(); client.disconnect(); client.stop();
        }
    }
}
