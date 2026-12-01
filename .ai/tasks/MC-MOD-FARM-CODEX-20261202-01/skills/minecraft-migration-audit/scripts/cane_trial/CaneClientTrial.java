package audit.probe;

import java.nio.file.Path;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.screens.TitleScreen;
import net.minecraft.core.BlockPos;
import net.minecraft.core.Direction;
import net.minecraft.server.level.ServerPlayer;
import net.minecraft.world.level.GameType;
import net.minecraft.world.level.block.Blocks;
import net.minecraft.world.level.block.HopperBlock;
import net.minecraft.world.level.storage.LevelResource;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.common.NeoForge;
import net.neoforged.neoforge.client.event.ClientTickEvent;
import net.neoforged.neoforge.event.tick.ServerTickEvent;

@Mod("cane_client_trial")
public final class CaneClientTrial {
    private final Path world = Path.of(System.getenv("CANE_TRIAL_WORLD")).toAbsolutePath().normalize();
    private int menuTicks;
    private int elapsed;
    private volatile boolean finished;
    private boolean opened;

    public CaneClientTrial() {
        if (!world.getFileName().toString().startsWith("trial-cane-")) throw new IllegalArgumentException("Not a trial world");
        NeoForge.EVENT_BUS.addListener(this::client);
        NeoForge.EVENT_BUS.addListener(this::server);
    }

    private void client(ClientTickEvent.Post event) {
        var client = Minecraft.getInstance();
        if (!opened && client.screen instanceof TitleScreen && ++menuTicks >= 60) {
            if (!client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save root");
            opened = true;
            client.options.pauseOnLostFocus = false;
            client.createWorldOpenFlows().openWorld(world.getFileName().toString(), client::stop);
        }
        if (finished) {
            finished = false;
            if (client.level != null) client.level.disconnect();
            client.disconnect();
            client.stop();
        }
    }

    private void server(ServerTickEvent.Post event) {
        var server = event.getServer();
        if (!server.getWorldPath(LevelResource.ROOT).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong world");
        if (server.getPlayerList().getPlayerCount() != 1 || elapsed < 0) return;
        ServerPlayer player = server.getPlayerList().getPlayers().getFirst();
        var level = server.overworld();
        String[] coordinates = System.getenv("CANE_TRIAL_INPUT").split(",");
        var input = new BlockPos(Integer.parseInt(coordinates[0]), Integer.parseInt(coordinates[1]), Integer.parseInt(coordinates[2]));
        if (elapsed == 0) {
            player.setGameMode(GameType.CREATIVE);
            player.teleportTo(level, input.getX()+0.5, input.getY()+24, input.getZ()+0.5, 0, 0);
            player.getAbilities().flying = true;
            player.onUpdateAbilities();
        }
        if (++elapsed == 60) {
            var lower = input.below();
            boolean prepare = "1".equals(System.getenv("CANE_TRIAL_PREPARE"));
            if (prepare) {
                if (!level.isEmptyBlock(lower) || !level.isEmptyBlock(lower.east()) || !level.getBlockState(input).is(Blocks.HOPPER)) throw new IllegalStateException("Outlet precondition");
                level.setBlockAndUpdate(lower, Blocks.HOPPER.defaultBlockState().setValue(HopperBlock.FACING, Direction.EAST));
                level.setBlockAndUpdate(lower.east(), Blocks.BARREL.defaultBlockState());
            }
            if (!level.getBlockState(lower.east()).is(Blocks.BARREL) || !level.getBlockState(lower).is(Blocks.HOPPER)) throw new IllegalStateException("Missing outlet");
            System.out.println("CANE_CLIENT_TRIAL_READY");
            server.getCommands().performPrefixedCommand(server.createCommandSourceStack(), "tick sprint 2400");
        }
        if (elapsed >= 2460) {
            if (player.isSpectator() || player.level() != level || player.blockPosition().distSqr(input) > 1600) throw new IllegalStateException("Invalid station");
            elapsed = -1;
            System.out.println("CANE_CLIENT_TRIAL_WINDOW_COMPLETE");
            finished = true;
        }
    }
}
