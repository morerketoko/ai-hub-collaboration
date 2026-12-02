package audit.probe;

import java.nio.file.Path;
import java.util.UUID;
import com.sidezbros.double_hotbar.DHModConfig;
import com.sidezbros.double_hotbar.DoubleHotbar.ClientForgeEvents;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.screens.TitleScreen;
import net.minecraft.world.InteractionHand;
import net.minecraft.world.entity.player.Player;
import net.minecraft.world.entity.projectile.Snowball;
import net.minecraft.world.item.ItemStack;
import net.minecraft.world.item.Items;
import net.minecraft.world.level.GameType;
import net.minecraft.world.level.storage.LevelResource;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.client.event.ClientTickEvent;
import net.neoforged.neoforge.common.NeoForge;
import net.neoforged.neoforge.event.entity.EntityJoinLevelEvent;
import net.neoforged.neoforge.event.tick.ServerTickEvent;

@Mod("double_bar_audit")
public final class DoubleBarProbe {
    private final Path world = Path.of(System.getenv("HOTBAR_TEST_WORLD")).toAbsolutePath().normalize();
    private volatile UUID owner;
    private volatile int phase, acknowledged, throwsSeen;
    private int ticks, row, selected;

    public DoubleBarProbe() {
        NeoForge.EVENT_BUS.addListener(this::tick);
        NeoForge.EVENT_BUS.addListener(this::server);
        NeoForge.EVENT_BUS.addListener(this::joined);
    }

    private boolean matches(Player player, int state) {
        boolean swapped = state==3 || state==4;
        for (int index=0; index<9; index++) {
            var sticks = player.getInventory().getItem((swapped?row:0)+index);
            var balls = player.getInventory().getItem((swapped?0:row)+index);
            if (!sticks.is(Items.STICK) || sticks.getCount()!=index+1 || !balls.is(Items.SNOWBALL) || balls.getCount()!=index+2-(state>=4 && index==selected?1:0)) return false;
        }
        return true;
    }

    private void joined(EntityJoinLevelEvent event) {
        if (!event.getLevel().isClientSide() && event.getEntity() instanceof Snowball ball && ball.getOwner()!=null && ball.getOwner().getUUID().equals(owner)) throwsSeen++;
    }

    private void server(ServerTickEvent.Post event) {
        int state = phase;
        if (state<2 || state>5 || owner==null) return;
        var player = event.getServer().getPlayerList().getPlayer(owner);
        if (player!=null && matches(player,state) && (state<4 || throwsSeen==1)) acknowledged=state;
    }

    private void tick(ClientTickEvent.Post event) {
        if (++ticks%20!=0) return;
        var client=Minecraft.getInstance();
        if (phase==0 && ticks>=80 && client.screen instanceof TitleScreen) {
            if (!world.getFileName().toString().startsWith("trial-hotbar-") || !client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
            phase++;
            client.createWorldOpenFlows().openWorld(world.getFileName().toString(),client::stop);
        } else if (phase==1 && client.player!=null && client.screen==null) {
            var server=client.getSingleplayerServer();
            if (server==null || !server.getWorldPath(LevelResource.ROOT).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong world");
            row=DHModConfig.INSTANCE.inventoryRow*9;
            if (row!=9 && row!=18 && row!=27) throw new IllegalStateException("Unexpected alternate row");
            selected=client.player.getInventory().selected;
            owner=client.player.getUUID();
            phase++;
            server.execute(() -> {
                var player=server.getPlayerList().getPlayer(owner);
                player.setGameMode(GameType.SURVIVAL);
                for (int index=0; index<9; index++) {
                    player.getInventory().setItem(index,new ItemStack(Items.STICK,index+1));
                    player.getInventory().setItem(row+index,new ItemStack(Items.SNOWBALL,index+2));
                }
                player.inventoryMenu.broadcastChanges();
            });
        } else if (phase>=2 && acknowledged==phase && matches(client.player,phase)) {
            int before=phase++;
            if (before==2 || before==4) ClientForgeEvents.swapStack(client.player,true,selected,false);
            else if (before==3) {
                if (!client.player.getMainHandItem().is(Items.SNOWBALL)) throw new IllegalStateException("Wrong main hand");
                client.gameMode.useItem(client.player,InteractionHand.MAIN_HAND);
            } else {
                if (throwsSeen!=1 || !client.player.getMainHandItem().is(Items.STICK)) throw new IllegalStateException("Throw or restoration mismatch");
                System.out.println("DOUBLE_BAR_THROW_AND_RESTORE");
                client.level.disconnect();
                client.disconnect();
                client.stop();
            }
        }
    }
}
