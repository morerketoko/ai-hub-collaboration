package audit.probe;

import java.nio.file.Path;
import java.util.UUID;
import net.minecraft.client.CameraType;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.screens.TitleScreen;
import net.minecraft.world.entity.LivingEntity;
import net.minecraft.world.item.ItemStack;
import net.minecraft.world.item.Items;
import net.minecraft.world.level.storage.LevelResource;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.client.event.ClientTickEvent;
import net.neoforged.neoforge.common.NeoForge;
import net.neoforged.neoforge.event.tick.ServerTickEvent;

@Mod("weapon_layer_audit")
public final class WeaponLayerProbe {
    private final Path world=Path.of(System.getenv("WEAPON_TEST_WORLD")).toAbsolutePath().normalize();
    private volatile UUID owner;
    private volatile boolean ready;
    private volatile int serverSlot=-1;
    private CameraType previous;
    private int ticks, stage, samples;
    private static int expectedSlot=-1, bodyCorrect, bodyWrong;
    public WeaponLayerProbe() { NeoForge.EVENT_BUS.addListener(this::client); NeoForge.EVENT_BUS.addListener(this::server); }

    public static void record(LivingEntity entity, ItemStack stack) {
        var client=Minecraft.getInstance();
        if (expectedSlot<0 || entity!=client.player || (!stack.is(Items.DIAMOND_SWORD) && !stack.is(Items.IRON_AXE))) return;
        boolean attached=StackWalker.getInstance().walk(frames -> frames.anyMatch(frame -> frame.getClassName().startsWith("com.minecraftserverzone.weaponmaster.itemlayers.")));
        if (!attached) return;
        if (stack.is(expectedSlot==0 ? Items.IRON_AXE : Items.DIAMOND_SWORD)) bodyCorrect++; else bodyWrong++;
    }

    private void server(ServerTickEvent.Post event) {
        if (owner==null) return;
        var server=event.getServer();
        if (!server.getWorldPath(LevelResource.ROOT).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
        var player=server.getPlayerList().getPlayer(owner);
        if (player==null) return;
        if (!ready) {
            for (int index=0; index<9; index++) player.getInventory().setItem(index, ItemStack.EMPTY);
            player.getInventory().setItem(0,new ItemStack(Items.DIAMOND_SWORD)); player.getInventory().setItem(1,new ItemStack(Items.IRON_AXE)); player.inventoryMenu.broadcastChanges(); ready=true;
        }
        serverSlot=player.getInventory().selected;
    }

    private void client(ClientTickEvent.Post event) {
        var client=Minecraft.getInstance();
        if (stage==0 && ++ticks>60 && client.screen instanceof TitleScreen) {
            if (!world.getFileName().toString().startsWith("trial-weaponlayer-") || !client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
            stage++; client.createWorldOpenFlows().openWorld(world.getFileName().toString(),client::stop); return;
        }
        if (stage==0 || client.player==null || client.screen!=null) return;
        owner=client.player.getUUID();
        if (!ready || !client.player.getInventory().getItem(0).is(Items.DIAMOND_SWORD) || !client.player.getInventory().getItem(1).is(Items.IRON_AXE)) return;
        if (stage==1) { previous=client.options.getCameraType(); client.options.setCameraType(CameraType.THIRD_PERSON_BACK); stage++; }
        int slot=stage==3 ? 1 : 0;
        client.player.getInventory().selected=slot;
        if (serverSlot!=slot || !client.player.getMainHandItem().is(slot==0 ? Items.DIAMOND_SWORD : Items.IRON_AXE)) return;
        if (++samples==12) { expectedSlot=slot; bodyWrong=0; bodyCorrect=0; }
        if (samples<30) return;
        if (bodyCorrect<2 || bodyWrong!=0) throw new IllegalStateException("Attachment contrast failed at stage " + stage + ": " + bodyCorrect + "/" + bodyWrong);
        expectedSlot=-1; samples=0;
        if (stage++==4) { client.options.setCameraType(previous); System.out.println("WEAPON_LAYER_ROUND_TRIP"); client.level.disconnect(); client.disconnect(); client.stop(); }
    }
}
