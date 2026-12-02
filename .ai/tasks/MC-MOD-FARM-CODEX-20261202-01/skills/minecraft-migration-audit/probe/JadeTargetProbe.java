package audit.probe;

import java.nio.file.Path;
import java.util.UUID;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.screens.TitleScreen;
import net.minecraft.core.BlockPos;
import net.minecraft.world.entity.EntityType;
import net.minecraft.world.level.block.Blocks;
import net.minecraft.world.level.storage.LevelResource;
import net.minecraft.world.phys.BlockHitResult;
import net.minecraft.world.phys.EntityHitResult;
import net.minecraft.world.phys.HitResult;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.client.event.ClientTickEvent;
import net.neoforged.neoforge.common.NeoForge;
import snownee.jade.api.BlockAccessor;
import snownee.jade.api.EntityAccessor;
import snownee.jade.impl.ObjectDataCenter;
import snownee.jade.overlay.WailaTickHandler;

@Mod("jade_target_audit")
public final class JadeTargetProbe {
    private final Path world=Path.of(System.getenv("JADE_TEST_WORLD")).toAbsolutePath().normalize();
    private int ticks, stage;
    private volatile BlockPos target;
    private UUID cowId;

    public JadeTargetProbe() { NeoForge.EVENT_BUS.addListener(this::tick); }

    private void tick(ClientTickEvent.Post event) {
        if (++ticks%20!=0) return;
        var client=Minecraft.getInstance();
        if (stage==0 && ticks>=80 && client.screen instanceof TitleScreen) {
            if (!world.getFileName().toString().startsWith("trial-jade-") || !client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
            stage++;
            client.createWorldOpenFlows().openWorld(world.getFileName().toString(),client::stop);
        } else if (stage==1 && client.player!=null && client.screen==null) {
            var server=client.getSingleplayerServer();
            if (server==null || !server.getWorldPath(LevelResource.ROOT).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong world");
            var id=client.player.getUUID();
            stage++;
            server.execute(() -> {
                var player=server.getPlayerList().getPlayer(id);
                var level=player.serverLevel();
                var base=new BlockPos(player.getBlockX(),level.getMaxBuildHeight()-12,player.getBlockZ());
                var block=base.south(3).above();
                var pen=base.east(3);
                for (var pos:new BlockPos[]{base,base.above(),base.below(),block,pen,pen.above(),pen.below()}) if (!level.isEmptyBlock(pos)) throw new IllegalStateException("Station occupied");
                level.setBlockAndUpdate(base.below(),Blocks.STONE.defaultBlockState());
                level.setBlockAndUpdate(pen.below(),Blocks.STONE.defaultBlockState());
                level.setBlockAndUpdate(block,Blocks.DIAMOND_BLOCK.defaultBlockState());
                var cow=EntityType.COW.create(level);
                cow.setNoAi(true);
                cow.moveTo(pen.getX()+0.5,pen.getY(),pen.getZ()+0.5,0,0);
                if (!level.addFreshEntity(cow)) throw new IllegalStateException("Cow not added");
                player.teleportTo(level,base.getX()+0.5,base.getY(),base.getZ()+0.5,0,0);
                cowId=cow.getUUID();
                target=block;
            });
        } else if (stage>=2 && target!=null) {
            var root=WailaTickHandler.instance().rootElement;
            if (root==null) return;
            var text=root.getTooltip().getMessage();
            String blockName=Blocks.DIAMOND_BLOCK.getName().getString(), cowName=EntityType.COW.getDescription().getString();
            var accessor=ObjectDataCenter.get();
            if (stage==3) {
                if (!(client.hitResult instanceof EntityHitResult hit) || !hit.getEntity().getUUID().equals(cowId) || !(accessor instanceof EntityAccessor entity) || !entity.getEntity().getUUID().equals(cowId) || !text.contains(cowName) || text.contains(blockName)) return;
                client.player.setYRot(0);
                client.player.setXRot(0);
                stage++;
            } else {
                if (!(client.hitResult instanceof BlockHitResult hit) || hit.getType()!=HitResult.Type.BLOCK || !hit.getBlockPos().equals(target) || !(accessor instanceof BlockAccessor block) || !block.getPosition().equals(target) || block.getBlock()!=Blocks.DIAMOND_BLOCK || !text.contains(blockName) || text.contains(cowName)) return;
                if (stage++==2) {
                    client.player.setYRot(-90);
                    client.player.setXRot(12);
                } else {
                    System.out.println("JADE_BLOCK_ENTITY_BLOCK_VERIFIED");
                    client.level.disconnect();
                    client.disconnect();
                    client.stop();
                }
            }
        }
    }
}
