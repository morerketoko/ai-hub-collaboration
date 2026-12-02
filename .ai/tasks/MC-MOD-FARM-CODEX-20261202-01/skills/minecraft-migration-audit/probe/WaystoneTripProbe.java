package audit.probe;

import java.nio.file.Path;
import java.util.UUID;
import net.blay09.mods.waystones.api.Waystone;
import net.blay09.mods.waystones.api.WaystoneStyles;
import net.blay09.mods.waystones.api.WaystonesAPI;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.screens.TitleScreen;
import net.minecraft.core.BlockPos;
import net.minecraft.server.level.ServerPlayer;
import net.minecraft.world.level.GameType;
import net.minecraft.world.level.block.Blocks;
import net.minecraft.world.level.storage.LevelResource;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.client.event.ClientTickEvent;
import net.neoforged.neoforge.common.NeoForge;
import net.neoforged.neoforge.event.tick.ServerTickEvent;

@Mod("waystone_trip_audit")
public final class WaystoneTripProbe {
    private final Path world=Path.of(System.getenv("WAYSTONE_TEST_WORLD")).toAbsolutePath().normalize();
    private int stage, ticks;
    private volatile int phase;
    private volatile UUID owner;
    private Waystone first, second;

    public WaystoneTripProbe() {
        NeoForge.EVENT_BUS.addListener(this::client);
        NeoForge.EVENT_BUS.addListener(this::server);
    }

    private void travel(ServerPlayer player, Waystone from, Waystone to) {
        if (player.blockPosition().distSqr(from.getPos())>16 || !WaystonesAPI.isWaystoneActivated(player,to)) throw new IllegalStateException("Bad departure or destination");
        var context=WaystonesAPI.createDefaultTeleportContext(player,to,value -> value.setFromWaystone(from)).left().orElseThrow();
        if (!WaystonesAPI.tryTeleport(context).left().orElseThrow().contains(player)) throw new IllegalStateException("Player not teleported");
        if (player.blockPosition().distSqr(to.getPos())>16 || !player.level().dimension().equals(to.getDimension())) throw new IllegalStateException("Server arrival mismatch");
    }

    private void server(ServerTickEvent.Post event) {
        if (owner==null) return;
        var server=event.getServer();
        if (!server.getWorldPath(LevelResource.ROOT).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong world");
        var player=server.getPlayerList().getPlayer(owner);
        if (player==null) return;
        if (phase==0) {
            var level=player.serverLevel();
            var origin=new BlockPos(player.getBlockX(),level.getMaxBuildHeight()-12,player.getBlockZ());
            for (var base:new BlockPos[]{origin,origin.east(32)}) {
                for (int dx=-2;dx<=2;dx++) for (int dz=-2;dz<=2;dz++) for (int dy=-1;dy<=2;dy++) if (!level.isEmptyBlock(base.offset(dx,dy,dz))) throw new IllegalStateException("Station occupied");
                for (int dx=-2;dx<=2;dx++) for (int dz=-2;dz<=2;dz++) level.setBlockAndUpdate(base.offset(dx,-1,dz),Blocks.STONE.defaultBlockState());
            }
            first=WaystonesAPI.placeWaystone(level,origin,WaystoneStyles.DEFAULT).orElseThrow();
            second=WaystonesAPI.placeWaystone(level,origin.east(32),WaystoneStyles.MOSSY).orElseThrow();
            if (first.getWaystoneUid().equals(second.getWaystoneUid())) throw new IllegalStateException("Duplicate destination");
            for (var stone:new Waystone[]{first,second}) {
                if (!WaystonesAPI.getWaystoneAt(level,stone.getPos()).orElseThrow().getWaystoneUid().equals(stone.getWaystoneUid()) || WaystonesAPI.isWaystoneActivated(player,stone)) throw new IllegalStateException("Baseline mismatch");
                WaystonesAPI.activateWaystone(player,stone);
                if (!WaystonesAPI.isWaystoneActivated(player,stone)) throw new IllegalStateException("Activation failed");
            }
            player.setGameMode(GameType.SURVIVAL);
            player.giveExperienceLevels(30);
            player.teleportTo(level,origin.getX()+0.5,origin.getY(),origin.getZ()+1.5,0,0);
            phase=1;
        } else if (phase==2) {
            travel(player,first,second);
            phase=3;
        } else if (phase==4) {
            travel(player,second,first);
            phase=5;
        }
    }

    private void client(ClientTickEvent.Post event) {
        if (++ticks%20!=0) return;
        var client=Minecraft.getInstance();
        if (stage==0 && ticks>=80 && client.screen instanceof TitleScreen) {
            if (!world.getFileName().toString().startsWith("trial-waystone-") || !client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
            stage++;
            client.createWorldOpenFlows().openWorld(world.getFileName().toString(),client::stop);
        } else if (stage==1 && client.player!=null && client.screen==null) {
            stage++;
            owner=client.player.getUUID();
        } else if (stage==2 && (phase==1 || phase==3 || phase==5)) {
            var stone=phase==3?second:first;
            if (!client.level.dimension().equals(stone.getDimension()) || client.player.blockPosition().distSqr(stone.getPos())>16) return;
            if (phase==5) {
                stage++;
                System.out.println("WAYSTONE_ROUND_TRIP_VERIFIED");
                client.level.disconnect();
                client.disconnect();
                client.stop();
            } else phase++;
        }
    }
}
