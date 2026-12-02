package audit.probe;

import java.nio.file.Path;
import java.util.UUID;
import dev.tr7zw.entityculling.access.Cullable;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.screens.TitleScreen;
import net.minecraft.core.BlockPos;
import net.minecraft.world.entity.EntityType;
import net.minecraft.world.entity.animal.Cow;
import net.minecraft.world.level.GameType;
import net.minecraft.world.level.block.Blocks;
import net.minecraft.world.level.storage.LevelResource;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.client.event.ClientTickEvent;
import net.neoforged.neoforge.client.event.RenderLivingEvent;
import net.neoforged.neoforge.common.NeoForge;
import net.neoforged.neoforge.event.tick.ServerTickEvent;

@Mod("entity_occlusion_audit")
public final class EntityOcclusionProbe {
    private final Path world = Path.of(System.getenv("CULL_TEST_WORLD")).toAbsolutePath().normalize();
    private volatile UUID owner;
    private volatile int phase;
    private int subject, control, stage, ticks, stable, subjectDraws, controlDraws;
    private BlockPos origin;
    public EntityOcclusionProbe() { NeoForge.EVENT_BUS.addListener(this::client); NeoForge.EVENT_BUS.addListener(this::server); NeoForge.EVENT_BUS.addListener(this::draw); }

    private void draw(RenderLivingEvent.Post<?,?> event) {
        if (phase != 1 && phase != 3 && phase != 5) return;
        if (event.getEntity().getId() == subject) subjectDraws++;
        if (event.getEntity().getId() == control) controlDraws++;
    }

    private void server(ServerTickEvent.Post event) {
        if (owner == null || (phase != 0 && phase != 2 && phase != 4)) return;
        var server = event.getServer();
        if (!server.getWorldPath(LevelResource.ROOT).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
        var player = server.getPlayerList().getPlayer(owner);
        if (player == null) return;
        var level = player.serverLevel();
        if (phase == 0) {
            origin = new BlockPos(player.getBlockX(), level.getMaxBuildHeight()-14, player.getBlockZ());
            for (int dx=-3; dx<=7; dx++) for (int dz=0; dz<=13; dz++) for (int dy=-1; dy<=5; dy++) if (!level.isEmptyBlock(origin.offset(dx,dy,dz))) throw new IllegalStateException("Occupied volume");
            level.setBlockAndUpdate(origin.below(), Blocks.STONE.defaultBlockState());
            player.setGameMode(GameType.CREATIVE); player.teleportTo(level, origin.getX()+.5,origin.getY(),origin.getZ()+.5,0,0);
            for (int dx : new int[]{0,6}) {
                Cow cow = EntityType.COW.create(level); cow.setNoAi(true); cow.setNoGravity(true);
                cow.moveTo(origin.getX()+dx+.5,origin.getY(),origin.getZ()+12.5,180,0);
                if (!level.addFreshEntity(cow)) throw new IllegalStateException("Spawn failed");
                if (dx == 0) subject = cow.getId(); else control = cow.getId();
            }
        } else {
            for (int dx=-2; dx<=1; dx++) for (int dy=-1; dy<=4; dy++) for (int dz=5; dz<=6; dz++) level.setBlockAndUpdate(origin.offset(dx,dy,dz), (phase == 2 ? Blocks.STONE : Blocks.AIR).defaultBlockState());
        }
        phase++;
    }

    private void client(ClientTickEvent.Post event) {
        var client = Minecraft.getInstance();
        if (stage == 0 && ++ticks >= 60 && client.screen instanceof TitleScreen) {
            if (!world.getFileName().toString().startsWith("trial-entitycull-") || !client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
            stage++; client.createWorldOpenFlows().openWorld(world.getFileName().toString(),client::stop); return;
        }
        if (stage != 1 || client.screen != null || client.player == null) return;
        owner = client.player.getUUID(); int sample = phase;
        if (sample != 1 && sample != 3 && sample != 5) return;
        boolean hidden = sample == 3;
        if (!(client.level.getEntity(subject) instanceof Cow test) || !(client.level.getEntity(control) instanceof Cow comparison) || !client.player.blockPosition().equals(origin) || !client.level.getBlockState(origin.offset(0,1,5)).is(hidden ? Blocks.STONE : Blocks.AIR) || ((Cullable)test).isCulled() != hidden || ((Cullable)comparison).isCulled()) { stable=0; return; }
        if (stable++ == 0) { subjectDraws=0; controlDraws=0; }
        if (stable < 60) return;
        if (controlDraws < 3 || (hidden ? subjectDraws != 0 : subjectDraws < 3)) throw new IllegalStateException("Render count contrast failed at phase " + sample);
        stable=0;
        if (sample == 5) { stage++; System.out.println("COW_VISIBLE_HIDDEN_VISIBLE"); client.level.disconnect(); client.disconnect(); client.stop(); }
        else phase++;
    }
}
