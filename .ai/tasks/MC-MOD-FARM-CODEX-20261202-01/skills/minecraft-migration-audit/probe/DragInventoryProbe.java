package audit.probe;

import java.nio.file.Path;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.screens.TitleScreen;
import net.minecraft.client.gui.screens.inventory.InventoryScreen;
import net.minecraft.world.entity.player.Player;
import net.minecraft.world.inventory.ClickType;
import net.minecraft.world.item.ItemStack;
import net.minecraft.world.item.Items;
import net.minecraft.world.level.GameType;
import net.minecraft.world.level.storage.LevelResource;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.client.event.ClientTickEvent;
import net.neoforged.neoforge.common.NeoForge;
import yalter.mousetweaks.Main;
import yalter.mousetweaks.MouseButton;

@Mod("drag_inventory_audit")
public final class DragInventoryProbe {
    private int stage, ticks;
    private volatile boolean confirmed;
    private final Path world=Path.of(System.getenv("DRAG_TEST_WORLD")).toAbsolutePath().normalize();

    public DragInventoryProbe() { NeoForge.EVENT_BUS.addListener(this::tick); }

    private boolean matches(Player player, boolean after) {
        var menu=player.inventoryMenu;
        int[] apples=after ? new int[]{0,2,4,1} : new int[]{10,0,3,0};
        for (int index=0;index<apples.length;index++) {
            var stack=menu.getSlot(9+index).getItem();
            if (apples[index]==0 ? !stack.isEmpty() : !stack.is(Items.APPLE) || stack.getCount()!=apples[index]) return false;
        }
        var stick=menu.getSlot(13).getItem();
        var cursor=menu.getCarried();
        return stick.is(Items.STICK) && stick.getCount()==5 && (after ? cursor.is(Items.APPLE) && cursor.getCount()==6 : cursor.isEmpty());
    }

    private void mouse(InventoryScreen screen, int slotIndex, int action) {
        var slot=screen.getMenu().getSlot(slotIndex);
        int xpos=screen.getGuiLeft()+slot.x+4, ypos=screen.getGuiTop()+slot.y+4;
        if (action==0) Main.onMouseClicked(screen,xpos,ypos,MouseButton.RIGHT);
        else if (action==1) Main.onMouseDrag(screen,xpos,ypos,MouseButton.RIGHT);
        else Main.onMouseReleased(screen,xpos,ypos,MouseButton.RIGHT);
    }

    private void tick(ClientTickEvent.Post event) {
        if (++ticks%20!=0) return;
        var client=Minecraft.getInstance();
        if (stage==0 && ticks>=80 && client.screen instanceof TitleScreen) {
            if (!world.getFileName().toString().startsWith("trial-mouse-") || !client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
            stage++;
            client.createWorldOpenFlows().openWorld(world.getFileName().toString(),client::stop);
        } else if (stage==1 && client.player!=null && client.screen==null) {
            var server=client.getSingleplayerServer();
            if (server==null || !server.getWorldPath(LevelResource.ROOT).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong world");
            var id=client.player.getUUID();
            stage++;
            server.execute(() -> {
                var player=server.getPlayerList().getPlayer(id);
                player.setGameMode(GameType.SURVIVAL);
                ItemStack[] stacks={new ItemStack(Items.APPLE,10),ItemStack.EMPTY,new ItemStack(Items.APPLE,3),ItemStack.EMPTY,new ItemStack(Items.STICK,5)};
                for (int index=0;index<stacks.length;index++) player.getInventory().setItem(9+index,stacks[index]);
                player.inventoryMenu.broadcastChanges();
            });
        } else if (stage==2 && matches(client.player,false)) {
            client.setScreen(new InventoryScreen(client.player));
            stage++;
        } else if (stage==3 && client.screen instanceof InventoryScreen screen) {
            client.gameMode.handleInventoryMouseClick(client.player.inventoryMenu.containerId,9,0,ClickType.PICKUP,client.player);
            mouse(screen,13,0);
            for (int slot:new int[]{10,10,11,12,13,10}) mouse(screen,slot,1);
            mouse(screen,10,2);
            mouse(screen,12,1);
            stage++;
        } else if (stage==4 && matches(client.player,true)) {
            var server=client.getSingleplayerServer();
            var id=client.player.getUUID();
            server.execute(() -> confirmed=matches(server.getPlayerList().getPlayer(id),true));
            if (confirmed) {
                stage++;
                System.out.println("DRAG_SLOT_COUNTS_VERIFIED");
                client.level.disconnect();
                client.disconnect();
                client.stop();
            }
        }
    }
}
