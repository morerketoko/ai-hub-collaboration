package audit.probe;

import java.nio.file.Path;
import com.github.exopandora.shouldersurfing.api.client.Perspective;
import com.github.exopandora.shouldersurfing.client.ShoulderSurfing;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.screens.TitleScreen;
import net.minecraft.core.BlockPos;
import net.minecraft.core.Direction;
import net.minecraft.world.level.block.Blocks;
import net.minecraft.world.level.storage.LevelResource;
import net.minecraft.world.phys.BlockHitResult;
import net.minecraft.world.phys.HitResult;
import net.minecraft.world.phys.Vec3;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.client.event.ClientTickEvent;
import net.neoforged.neoforge.common.NeoForge;
import net.xolt.freecam.Freecam;

@Mod("camera_mode_audit")
public final class CameraModeProbe {
    private final Path world = Path.of(System.getenv("CAMERA_TEST_WORLD")).toAbsolutePath().normalize();
    private int ticks, stage;
    private volatile BlockPos station;
    private Vec3 original;
    private Perspective previous;

    public CameraModeProbe() { NeoForge.EVENT_BUS.addListener(this::tick); }

    private void require(boolean ok, String label) {
        if (!ok) throw new IllegalStateException("CAMERA_CHECK_FAILED_" + label);
    }

    private void target(Minecraft client) {
        require(client.hitResult instanceof BlockHitResult && client.hitResult.getType() == HitResult.Type.BLOCK, "NO_HIT");
        var hit = (BlockHitResult) client.hitResult;
        var pos = hit.getBlockPos();
        require(pos.getZ() == station.getZ()+3 && Math.abs(pos.getX()-station.getX())<=2 && pos.getY()>=station.getY() && pos.getY()<=station.getY()+3 && hit.getDirection()==Direction.NORTH && client.level.getBlockState(pos).is(Blocks.LIME_CONCRETE), "TARGET_FACE");
    }

    private void tick(ClientTickEvent.Post event) {
        if (++ticks % 30 != 0) return;
        var client = Minecraft.getInstance();
        var shoulder = ShoulderSurfing.getInstance();
        if (stage == 0 && ticks >= 90 && client.screen instanceof TitleScreen) {
            require(world.getFileName().toString().startsWith("trial-camera-") && client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world), "SAVE");
            stage++;
            client.createWorldOpenFlows().openWorld(world.getFileName().toString(), client::stop);
        } else if (stage == 1 && client.player != null && client.screen == null) {
            var server = client.getSingleplayerServer();
            require(server != null && server.getWorldPath(LevelResource.ROOT).toAbsolutePath().normalize().equals(world), "WORLD");
            var identity = client.player.getUUID();
            previous = Perspective.current();
            shoulder.changePerspective(Perspective.FIRST_PERSON);
            stage++;
            server.execute(() -> {
                var player = server.getPlayerList().getPlayer(identity);
                var level = server.overworld();
                var base = new BlockPos(player.getBlockX(), level.getMaxBuildHeight()-12, player.getBlockZ());
                require(level.isEmptyBlock(base.below()) && level.isEmptyBlock(base) && level.isEmptyBlock(base.above()), "STATION");
                for (int dx=-2; dx<=2; dx++) for (int dy=0; dy<=3; dy++) require(level.isEmptyBlock(base.offset(dx,dy,3)), "FOOTPRINT");
                level.setBlockAndUpdate(base.below(), Blocks.STONE.defaultBlockState());
                for (int dx=-2; dx<=2; dx++) for (int dy=0; dy<=3; dy++) level.setBlockAndUpdate(base.offset(dx,dy,3), Blocks.LIME_CONCRETE.defaultBlockState());
                player.teleportTo(level,base.getX()+0.5,base.getY(),base.getZ()+0.5,0,0);
                station = base;
            });
        } else if (stage == 2 && station != null && client.player.blockPosition().equals(station)) {
            target(client);
            require(!Freecam.isEnabled(), "INITIAL_FREECAM");
            original = client.player.position();
            Freecam.toggle();
            stage++;
        } else if (stage == 3) {
            require(Freecam.isEnabled() && client.getCameraEntity()==Freecam.getFreeCamera() && client.getCameraEntity()!=client.player, "DETACH");
            Freecam.getFreeCamera().setPos(original.add(2,1,0));
            stage++;
        } else if (stage == 4) {
            require(client.getCameraEntity().position().distanceTo(original)>1 && client.player.position().distanceTo(original)<0.001, "INDEPENDENT");
            Freecam.toggle();
            stage++;
        } else if (stage == 5) {
            require(!Freecam.isEnabled() && client.getCameraEntity()==client.player && client.player.position().distanceTo(original)<0.001, "RESTORE");
            System.out.println("CAMERA_FREECAM_VERIFIED");
            shoulder.changePerspective(Perspective.SHOULDER_SURFING);
            stage++;
        } else if (stage == 6) {
            require(shoulder.isShoulderSurfing() && Perspective.current()==Perspective.SHOULDER_SURFING && client.gameRenderer.getMainCamera().getPosition().distanceTo(client.player.getEyePosition())>0.3, "SHOULDER");
            target(client);
            shoulder.changePerspective(Perspective.FIRST_PERSON);
            stage++;
        } else if (stage == 7) {
            require(!shoulder.isShoulderSurfing() && Perspective.current()==Perspective.FIRST_PERSON, "FIRST_PERSON");
            target(client);
            System.out.println("CAMERA_SHOULDER_AIM_VERIFIED");
            shoulder.changePerspective(previous);
            stage++;
            client.level.disconnect();
            client.disconnect();
            client.stop();
        }
    }
}
