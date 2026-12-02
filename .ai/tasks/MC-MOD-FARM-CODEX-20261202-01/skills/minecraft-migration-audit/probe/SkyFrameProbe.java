package audit.probe;

import java.nio.file.Path;
import java.nio.file.Files;
import java.util.Arrays;
import java.util.UUID;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.screens.TitleScreen;
import net.minecraft.core.BlockPos;
import net.minecraft.world.level.GameRules;
import net.minecraft.world.level.GameType;
import net.minecraft.world.level.block.Blocks;
import net.minecraft.world.level.storage.LevelResource;
import net.neoforged.fml.ModList;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.client.event.ClientTickEvent;
import net.neoforged.neoforge.client.event.RenderFrameEvent;
import net.neoforged.neoforge.common.NeoForge;
import net.neoforged.neoforge.event.tick.ServerTickEvent;

@Mod("sky_frame_audit")
public final class SkyFrameProbe {
    private final Path world=Path.of(System.getenv("BADOPT_WORLD")).toAbsolutePath().normalize();
    private final long[] intervals=new long[240];
    private volatile UUID owner;
    private volatile BlockPos station;
    private long last;
    private int frames, ticks, stage, color;
    public SkyFrameProbe() { NeoForge.EVENT_BUS.addListener(this::server); NeoForge.EVENT_BUS.addListener(this::client); NeoForge.EVENT_BUS.addListener(this::frame); }

    private void server(ServerTickEvent.Post event) {
        if (owner==null || station!=null) return;
        var server=event.getServer();
        if (!server.getWorldPath(LevelResource.ROOT).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
        var player=server.getPlayerList().getPlayer(owner);
        if (player==null) return;
        var level=player.serverLevel();
        var site=new BlockPos(player.getBlockX(),level.getMaxBuildHeight()-14,player.getBlockZ());
        if (!level.isEmptyBlock(site.below()) || !level.isEmptyBlock(site) || !level.isEmptyBlock(site.above())) throw new IllegalStateException("Occupied station");
        level.getGameRules().getRule(GameRules.RULE_DAYLIGHT).set(false,server);
        level.getGameRules().getRule(GameRules.RULE_WEATHER_CYCLE).set(false,server);
        level.setDayTime(6000); level.setWeatherParameters(60000,0,false,false);
        level.setBlockAndUpdate(site.below(),Blocks.STONE.defaultBlockState()); player.setGameMode(GameType.CREATIVE);
        player.teleportTo(level,site.getX()+.5,site.getY(),site.getZ()+.5,0,-35); station=site;
    }

    private void frame(RenderFrameEvent.Post event) {
        var client=Minecraft.getInstance();
        if (stage!=1 || station==null || client.player==null || client.screen!=null || !client.player.blockPosition().equals(station) || Math.abs(client.player.getXRot()+35)>.01 || client.level.getDayTime()!=6000 || client.level.getRainLevel(1)>0) return;
        long now=System.nanoTime();
        var rgb=client.level.getSkyColor(client.gameRenderer.getMainCamera().getPosition(),1);
        int current=((int)(255*rgb.x)<<16)|((int)(255*rgb.y)<<8)|(int)(255*rgb.z);
        if (frames==180) color=current;
        if (frames>=180) {
            if (current!=color || color==0) throw new IllegalStateException("Sky sample changed");
            intervals[frames-180]=now-last;
        }
        last=now;
        if (++frames!=420) return;
        Arrays.sort(intervals); var target=client.getMainRenderTarget();
        try { Files.writeString(Path.of(System.getenv("IMMEDIATE_METRICS")),"["+target.viewWidth+","+target.viewHeight+","+color+","+intervals[119]/1e6+","+intervals[227]/1e6+"]"); }
        catch (java.io.IOException error) { throw new IllegalStateException(error); }
        stage=2; System.out.println("SKY_FRAME_SERIES_VERIFIED");
    }

    private void client(ClientTickEvent.Post event) {
        var client=Minecraft.getInstance();
        if (stage==0 && ++ticks>=60 && client.screen instanceof TitleScreen) {
            if (ModList.get().isLoaded("badoptimizations")!=Boolean.parseBoolean(System.getenv("IMMEDIATE_ENABLED"))) throw new IllegalStateException("Wrong mod state");
            if (!world.getFileName().toString().startsWith("trial-badopt-") || !client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
            stage++; client.createWorldOpenFlows().openWorld(world.getFileName().toString(),client::stop);
        } else if (stage==1 && client.player!=null && client.screen==null) owner=client.player.getUUID();
        else if (stage==2) { stage++; client.level.disconnect(); client.disconnect(); client.stop(); }
    }
}
