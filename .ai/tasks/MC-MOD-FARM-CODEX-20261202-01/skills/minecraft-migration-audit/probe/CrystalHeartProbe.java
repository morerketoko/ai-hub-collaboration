package audit.probe;

import java.nio.file.Path;
import java.util.UUID;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.screens.TitleScreen;
import net.minecraft.core.registries.BuiltInRegistries;
import net.minecraft.resources.ResourceLocation;
import net.minecraft.world.InteractionHand;
import net.minecraft.world.item.Item;
import net.minecraft.world.item.ItemStack;
import net.minecraft.world.level.storage.LevelResource;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.client.event.ClientTickEvent;
import net.neoforged.neoforge.common.NeoForge;
import net.neoforged.neoforge.event.tick.ServerTickEvent;
import top.theillusivec4.curios.api.CuriosApi;
import top.theillusivec4.curios.api.type.inventory.IDynamicStackHandler;

@Mod("heart_effect_audit")
public final class CrystalHeartProbe {
    private final Path world = Path.of(System.getenv("HEART_TEST_WORLD")).toAbsolutePath().normalize();
    private int ticks, stage, dwell, slot;
    private volatile int phase;
    private volatile UUID owner;
    private volatile float baseline, equipped;
    private Item heart;
    private IDynamicStackHandler storage;

    public CrystalHeartProbe() {
        NeoForge.EVENT_BUS.addListener(this::client);
        NeoForge.EVENT_BUS.addListener(this::server);
    }

    private void server(ServerTickEvent.Post event) {
        if (owner == null) return;
        var server=event.getServer();
        if (!server.getWorldPath(LevelResource.ROOT).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong world");
        var player=server.getPlayerList().getPlayer(owner);
        if (player==null || ++dwell<20) return;
        var inventory=CuriosApi.getCuriosInventory(player).orElseThrow();
        if (phase==0) {
            heart=BuiltInRegistries.ITEM.getOptional(ResourceLocation.fromNamespaceAndPath("artifacts","crystal_heart")).orElseThrow();
            if (inventory.findFirstCurio(heart).isPresent()) throw new IllegalStateException("Heart already equipped");
            var stack=new ItemStack(heart);
            for (var name:CuriosApi.getItemStackSlots(stack,player).keySet()) {
                var group=inventory.getStacksHandler(name);
                if (group.isEmpty()) continue;
                var slots=group.get().getStacks();
                for (int index=0;index<slots.getSlots();index++) {
                    if (slots.getStackInSlot(index).isEmpty() && slots.isItemValid(index,stack) && slots.insertItem(index,stack.copy(),true).isEmpty()) {storage=slots;slot=index;break;}
                }
                if (storage!=null) break;
            }
            if (storage==null) throw new IllegalStateException("No free compatible accessory slot");
            player.setItemInHand(InteractionHand.MAIN_HAND,ItemStack.EMPTY);
            baseline=player.getMaxHealth();
            player.setItemInHand(InteractionHand.MAIN_HAND,stack);
            phase=1;
            dwell=0;
        } else if (phase==2) {
            if (player.getMaxHealth()!=baseline || !player.getMainHandItem().is(heart)) throw new IllegalStateException("Held-only control failed");
            var remainder=storage.insertItem(slot,player.getMainHandItem().copy(),false);
            if (!remainder.isEmpty()) throw new IllegalStateException("Equip rejected");
            player.setItemInHand(InteractionHand.MAIN_HAND,remainder);
            phase=3;
            dwell=0;
        } else if (phase==3 && inventory.findFirstCurio(heart).isPresent() && player.getMaxHealth()>baseline) {
            equipped=player.getMaxHealth();
            phase=4;
        } else if (phase==5) {
            var removed=storage.extractItem(slot,1,false);
            if (!removed.is(heart) || removed.getCount()!=1 || !player.getMainHandItem().isEmpty()) throw new IllegalStateException("Removal failed");
            player.setItemInHand(InteractionHand.MAIN_HAND,removed);
            phase=6;
            dwell=0;
        } else if (phase==6 && player.getMaxHealth()==baseline && storage.getStackInSlot(slot).isEmpty() && inventory.findFirstCurio(heart).isEmpty()) phase=7;
    }

    private void client(ClientTickEvent.Post event) {
        if (++ticks%20!=0) return;
        var client=Minecraft.getInstance();
        if (stage==0 && ticks>=80 && client.screen instanceof TitleScreen) {
            if (!world.getFileName().toString().startsWith("trial-artifact-") || !client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong test save");
            stage++;
            client.createWorldOpenFlows().openWorld(world.getFileName().toString(),client::stop);
        } else if (stage==1 && client.player!=null && client.screen==null) {
            stage++;
            owner=client.player.getUUID();
        } else if (stage==2) {
            var player=client.player;
            if (phase==1 && player.getMaxHealth()==baseline && player.getMainHandItem().is(heart)) phase=2;
            else if (phase==4 && player.getMaxHealth()==equipped && player.getMainHandItem().isEmpty()) phase=5;
            else if (phase==7 && player.getMaxHealth()==baseline && player.getMainHandItem().is(heart)) {
                stage++;
                System.out.println("CRYSTAL_HEART_EQUIP_REMOVE_VERIFIED");
                client.level.disconnect();
                client.disconnect();
                client.stop();
            }
        }
    }
}
