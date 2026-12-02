package audit.probe;

import java.nio.file.Path;
import java.util.HashMap;
import java.util.Map;
import java.util.UUID;
import com.sk89q.worldedit.EditSession;
import com.sk89q.worldedit.WorldEdit;
import com.sk89q.worldedit.math.BlockVector3;
import com.sk89q.worldedit.neoforge.NeoForgeAdapter;
import com.sk89q.worldedit.regions.selector.CuboidRegionSelector;
import com.sk89q.worldedit.world.block.BlockTypes;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.screens.TitleScreen;
import net.minecraft.core.BlockPos;
import net.minecraft.server.level.ServerPlayer;
import net.minecraft.world.level.GameType;
import net.minecraft.world.level.block.Blocks;
import net.minecraft.world.level.block.state.BlockState;
import net.minecraft.world.level.storage.LevelResource;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.client.event.ClientTickEvent;
import net.neoforged.neoforge.common.NeoForge;
import net.neoforged.neoforge.event.tick.ServerTickEvent;

@Mod("edit_region_audit")
public final class EditRegionProbe {
    private final Path world = Path.of(System.getenv("EDIT_TEST_WORLD")).toAbsolutePath().normalize();
    private final Map<BlockPos,BlockState> before = new HashMap<>();
    private BlockPos first;
    private volatile UUID owner;
    private volatile boolean verified;
    private int ticks, stage, phase, wait;
    public EditRegionProbe() { NeoForge.EVENT_BUS.addListener(this::client); NeoForge.EVENT_BUS.addListener(this::server); }

    private EditSession history;

    private boolean matches(ServerPlayer player,boolean filled) {
        for (var entry : before.entrySet()) {
            var pos=entry.getKey(); int dx=pos.getX()-first.getX(),dy=pos.getY()-first.getY(),dz=pos.getZ()-first.getZ();
            boolean inside=dx>=0 && dx<3 && dy>=0 && dy<2 && dz>=0 && dz<2;
            var expected=inside && filled ? Blocks.GOLD_BLOCK.defaultBlockState() : entry.getValue();
            if (!player.serverLevel().getBlockState(pos).equals(expected)) return false;
        }
        return true;
    }

    private void server(ServerTickEvent.Post event) {
        if (owner==null || verified) return;
        var server=event.getServer();
        if (!server.getWorldPath(LevelResource.ROOT).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
        var player=server.getPlayerList().getPlayer(owner); if (player==null) return;
        var level=player.serverLevel();
        if (phase==0) {
            first=new BlockPos(player.getBlockX(),level.getMaxBuildHeight()-14,player.getBlockZ());
            for (var cursor : BlockPos.betweenClosed(first.offset(-1,-1,-1),first.offset(3,2,2))) { if (!level.isEmptyBlock(cursor)) throw new IllegalStateException("Occupied station"); }
            level.setBlockAndUpdate(first,Blocks.COPPER_BLOCK.defaultBlockState()); level.setBlockAndUpdate(first.offset(2,1,1),Blocks.BRICKS.defaultBlockState());
            for (var cursor : BlockPos.betweenClosed(first.offset(-1,-1,-1),first.offset(3,2,2))) before.put(cursor.immutable(),level.getBlockState(cursor));
            if (before.size()!=80) throw new IllegalStateException("Invalid volume");
            player.setGameMode(GameType.CREATIVE);
            var last=first.offset(2,1,1);
            var adapted=NeoForgeAdapter.adapt(level);
            var selector=new CuboidRegionSelector(adapted,BlockVector3.at(first.getX(),first.getY(),first.getZ()),BlockVector3.at(last.getX(),last.getY(),last.getZ()));
            history=WorldEdit.getInstance().newEditSession(adapted);
            try (var edit=history) {
                var region=selector.getRegion();
                if (region.getVolume()!=12 || edit.setBlocks(region,BlockTypes.GOLD_BLOCK.getDefaultState())!=12) throw new IllegalStateException("Unexpected fill count");
            } catch (com.sk89q.worldedit.WorldEditException error) { throw new IllegalStateException(error); }
            phase++;
        } else if (matches(player,phase==1 || phase==3)) {
            wait=0;
            if (phase==4) { verified=true; return; }
            try (var target=WorldEdit.getInstance().newEditSession(NeoForgeAdapter.adapt(level))) {
                if (phase==2) history.redo(target); else history.undo(target);
            }
            phase++;
        } else if (++wait>150) throw new IllegalStateException("WorldEdit readback failed at phase "+phase);
    }

    private void client(ClientTickEvent.Post event) {
        var client=Minecraft.getInstance();
        if (stage==0 && ++ticks>=60 && client.screen instanceof TitleScreen) {
            if (!world.getFileName().toString().startsWith("trial-editregion-") || !client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
            stage++; client.createWorldOpenFlows().openWorld(world.getFileName().toString(),client::stop);
        } else if (stage==1 && client.player!=null && client.screen==null) {
            owner=client.player.getUUID();
            if (verified) { stage++; System.out.println("EDIT_REGION_UNDO_REDO"); client.level.disconnect(); client.disconnect(); client.stop(); }
        }
    }
}
