package audit.probe;

import java.nio.file.Path;
import com.quickskin.mod.networking.protocol.ProtocolSessions;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.screens.TitleScreen;
import net.minecraft.server.level.ServerPlayer;
import net.minecraft.world.level.storage.LevelResource;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.client.event.ClientTickEvent;
import net.neoforged.neoforge.common.NeoForge;

@Mod("consumer_link_audit")
public final class ConsumerHandshakeProbe {
    public static volatile boolean hello;
    private static volatile int acknowledged;
    private static final Path world=Path.of(System.getenv("ARCH_TEST_WORLD")).toAbsolutePath().normalize();
    private int stage,ticks;

    public ConsumerHandshakeProbe() { NeoForge.EVENT_BUS.addListener(this::tick); }

    public static void record(ServerPlayer player,int version) {
        if (!player.serverLevel().getServer().getWorldPath(LevelResource.ROOT).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong world");
        var profile=ProtocolSessions.getInstance().serverProfile(player.getUUID(),player.connection);
        if (profile.negotiated() && profile.version()==version) acknowledged=version;
    }

    private void tick(ClientTickEvent.Post event) {
        if (++ticks%20!=0) return;
        var client=Minecraft.getInstance();
        if (stage==0 && ticks>=80 && client.screen instanceof TitleScreen) {
            if (!world.getFileName().toString().startsWith("trial-arch-") || !client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
            stage++;
            client.createWorldOpenFlows().openWorld(world.getFileName().toString(),client::stop);
        } else if (stage==1 && client.player!=null && client.screen==null && acknowledged>0) {
            var profile=ProtocolSessions.getInstance().clientProfile(client.player.connection);
            if (!profile.negotiated() || profile.version()!=acknowledged) return;
            stage++;
            System.out.println("ARCH_CONSUMER_NEGOTIATED");
            client.level.disconnect();
            client.disconnect();
            client.stop();
        }
    }
}
