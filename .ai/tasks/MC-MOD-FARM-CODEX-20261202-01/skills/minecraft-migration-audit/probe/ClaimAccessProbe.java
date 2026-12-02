package audit.probe;

import java.nio.file.Path;
import java.util.UUID;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.screens.TitleScreen;
import net.minecraft.core.BlockPos;
import net.minecraft.core.Direction;
import net.minecraft.server.level.ServerPlayer;
import net.minecraft.world.InteractionHand;
import net.minecraft.world.item.ItemStack;
import net.minecraft.world.item.Items;
import net.minecraft.world.level.GameType;
import net.minecraft.world.level.block.Blocks;
import net.minecraft.world.level.storage.LevelResource;
import net.minecraft.world.phys.BlockHitResult;
import net.minecraft.world.phys.Vec3;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.client.event.ClientTickEvent;
import net.neoforged.neoforge.common.NeoForge;
import net.neoforged.neoforge.event.tick.ServerTickEvent;
import xaero.pac.common.server.api.OpenPACServerAPI;

@Mod("claim_access_audit")
public final class ClaimAccessProbe {
    private final Path world = Path.of(System.getenv("CLAIM_TEST_WORLD")).toAbsolutePath().normalize();
    private volatile UUID actor;
    private volatile boolean verified;
    private int ticks, stage;
    public ClaimAccessProbe() { NeoForge.EVENT_BUS.addListener(this::client); NeoForge.EVENT_BUS.addListener(this::server); }

    private void place(ServerPlayer player, BlockPos pos, boolean allowed) {
        var level = player.serverLevel();
        if (!level.isEmptyBlock(pos) || !level.getBlockState(pos.below()).is(Blocks.STONE)) throw new IllegalStateException("Invalid placement baseline");
        player.setItemInHand(InteractionHand.MAIN_HAND,new ItemStack(Items.GOLD_BLOCK,4));
        player.gameMode.useItemOn(player,level,player.getMainHandItem(),InteractionHand.MAIN_HAND,new BlockHitResult(Vec3.atBottomCenterOf(pos),Direction.UP,pos.below(),false));
        if (allowed ? !level.getBlockState(pos).is(Blocks.GOLD_BLOCK) || player.getMainHandItem().getCount()!=3 : !level.isEmptyBlock(pos) || player.getMainHandItem().getCount()!=4) throw new IllegalStateException("Placement contrast failed: " + allowed);
        if (allowed) level.removeBlock(pos,false);
    }

    private void server(ServerTickEvent.Post event) {
        if (actor==null || verified) return;
        var server=event.getServer();
        if (!server.getWorldPath(LevelResource.ROOT).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
        var player=server.getPlayerList().getPlayer(actor); if (player==null) return;
        var api=OpenPACServerAPI.get(server); var claims=api.getServerClaimsManager(); var protection=api.getChunkProtection();
        var level=player.serverLevel(); var dimension=level.dimension().location(); var chunk=player.chunkPosition();
        int cx=chunk.x, cz=chunk.z;
        for (int attempt=0; claims.get(dimension,cx,cz)!=null && attempt<8; attempt++) cx++;
        if (claims.get(dimension,cx,cz)!=null) throw new IllegalStateException("No unclaimed station");
        var pos=new BlockPos(cx*16+8,level.getMaxBuildHeight()-12,cz*16+8);
        for (var check:new BlockPos[]{pos,pos.below(),pos.south(),pos.south().above(),pos.south().below()}) if (!level.isEmptyBlock(check)) throw new IllegalStateException("Station occupied");
        level.setBlockAndUpdate(pos.below(),Blocks.STONE.defaultBlockState()); level.setBlockAndUpdate(pos.south().below(),Blocks.STONE.defaultBlockState());
        player.setGameMode(GameType.SURVIVAL); player.teleportTo(level,pos.getX()+.5,pos.getY(),pos.getZ()+1.5,180,40);
        var guest=UUID.randomUUID(); place(player,pos,true);
        for (var owner:new UUID[]{guest,actor}) {
            var claim=claims.claim(dimension,owner,-1,cx,cz,false);
            if (claim==null) throw new IllegalStateException("Claim not created");
            try {
                if (!claims.get(dimension,cx,cz).getPlayerId().equals(owner)) throw new IllegalStateException("Wrong owner");
                if (protection.hasChunkAccess(actor,dimension,cx,cz)!=owner.equals(actor) || protection.hasChunkAccess(guest,dimension,cx,cz)!=owner.equals(guest)) throw new IllegalStateException("Identity contrast failed");
                place(player,pos,owner.equals(actor));
            } finally { claims.unclaim(dimension,cx,cz); }
            if (claims.get(dimension,cx,cz)!=null) throw new IllegalStateException("Claim not released");
        }
        place(player,pos,true); verified=true;
    }

    private void client(ClientTickEvent.Post event) {
        var client=Minecraft.getInstance();
        if (stage==0 && ++ticks>60 && client.screen instanceof TitleScreen) {
            if (!world.getFileName().toString().startsWith("trial-claim-") || !client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
            stage++; client.createWorldOpenFlows().openWorld(world.getFileName().toString(),client::stop);
        } else if (stage==1 && client.player!=null && client.screen==null) {
            actor=client.player.getUUID();
            if (verified) { stage++; System.out.println("CLAIM_ACCESS_CROSSOVER"); client.level.disconnect(); client.disconnect(); client.stop(); }
        }
    }
}
