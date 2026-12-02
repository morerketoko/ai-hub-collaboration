package audit.probe;

import java.nio.file.Path;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.screens.TitleScreen;
import net.minecraft.core.BlockPos;
import net.minecraft.core.Direction;
import net.minecraft.core.registries.BuiltInRegistries;
import net.minecraft.resources.ResourceLocation;
import net.minecraft.world.InteractionHand;
import net.minecraft.world.inventory.ChestMenu;
import net.minecraft.world.inventory.ClickType;
import net.minecraft.world.item.Item;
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

@Mod("ender_storage_audit")
public final class EnderStorageProbe {
    private final Path world=Path.of(System.getenv("ENDER_TEST_WORLD")).toAbsolutePath().normalize();
    private volatile BlockPos chest;
    private volatile boolean confirmed;
    private Item bag;
    private int stage,ticks;

    public EnderStorageProbe() { NeoForge.EVENT_BUS.addListener(this::tick); }

    private boolean emeralds(ItemStack stack) { return stack.is(Items.EMERALD) && stack.getCount()==7; }

    private void transfer(Minecraft client, ChestMenu menu, int source, int dest) {
        if (!emeralds(menu.getSlot(source).getItem()) || !menu.getSlot(dest).getItem().isEmpty() || !menu.getCarried().isEmpty()) throw new IllegalStateException("Transfer precondition");
        for (int slot:new int[]{source,dest}) client.gameMode.handleInventoryMouseClick(menu.containerId,slot,0,ClickType.PICKUP,client.player);
    }

    private void tick(ClientTickEvent.Post event) {
        if (++ticks%20!=0) return;
        var client=Minecraft.getInstance();
        if (stage==0 && ticks>=80 && client.screen instanceof TitleScreen) {
            if (!world.getFileName().toString().startsWith("trial-ender-") || !client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
            stage++;
            client.createWorldOpenFlows().openWorld(world.getFileName().toString(),client::stop);
        } else if (stage==1 && client.player!=null && client.screen==null) {
            var server=client.getSingleplayerServer();
            if (server==null || !server.getWorldPath(LevelResource.ROOT).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong world");
            var id=client.player.getUUID();
            bag=BuiltInRegistries.ITEM.getOptional(ResourceLocation.fromNamespaceAndPath("simple_ender_backpack","ender_backpack")).orElseThrow();
            stage++;
            server.execute(() -> {
                var player=server.getPlayerList().getPlayer(id);
                var level=player.serverLevel();
                var base=new BlockPos(player.getBlockX(),level.getMaxBuildHeight()-12,player.getBlockZ());
                var pos=base.south(2);
                for (var air:new BlockPos[]{base.below(),base,base.above(),pos,pos.above()}) if (!level.isEmptyBlock(air)) throw new IllegalStateException("Test footprint occupied");
                level.setBlockAndUpdate(base.below(),Blocks.STONE.defaultBlockState());
                level.setBlockAndUpdate(pos,Blocks.ENDER_CHEST.defaultBlockState());
                player.setGameMode(GameType.SURVIVAL);
                player.teleportTo(level,base.getX()+0.5,base.getY(),base.getZ()+0.5,0,0);
                player.getEnderChestInventory().setItem(1,new ItemStack(Items.EMERALD,7));
                player.getEnderChestInventory().setItem(24,ItemStack.EMPTY);
                player.getInventory().setItem(9,ItemStack.EMPTY);
                player.setItemInHand(InteractionHand.MAIN_HAND,new ItemStack(bag));
                player.inventoryMenu.broadcastChanges();
                chest=pos;
            });
        } else if ((stage==2 || stage==7) && chest!=null && client.screen==null && client.player.getMainHandItem().is(bag) && client.level.getBlockState(chest).is(Blocks.ENDER_CHEST)) {
            client.gameMode.useItem(client.player,InteractionHand.MAIN_HAND);
            stage++;
        } else if (stage==3 && client.player.containerMenu instanceof ChestMenu menu && emeralds(menu.getSlot(1).getItem())) {
            transfer(client,menu,1,27);
            client.player.closeContainer();
            stage++;
        } else if (stage==4 && client.screen==null && emeralds(client.player.getInventory().getItem(9))) {
            var hit=new BlockHitResult(Vec3.atCenterOf(chest).add(0,0,-0.5),Direction.NORTH,chest,false);
            client.gameMode.useItemOn(client.player,InteractionHand.MAIN_HAND,hit);
            stage++;
        } else if (stage==5 && client.player.containerMenu instanceof ChestMenu menu && emeralds(menu.getSlot(27).getItem())) {
            if (!menu.getSlot(1).getItem().isEmpty()) throw new IllegalStateException("Removal not shared");
            var server=client.getSingleplayerServer();
            var id=client.player.getUUID();
            server.execute(() -> {
                var container=server.getPlayerList().getPlayer(id).getEnderChestInventory();
                confirmed=container.isActiveChest((net.minecraft.world.level.block.entity.EnderChestBlockEntity)server.getPlayerList().getPlayer(id).serverLevel().getBlockEntity(chest));
            });
            if (confirmed) {
                transfer(client,menu,27,24);
                client.player.closeContainer();
                stage=7;
            }
        } else if (stage==8 && client.player.containerMenu instanceof ChestMenu menu && emeralds(menu.getSlot(24).getItem()) && menu.getSlot(1).getItem().isEmpty() && menu.getSlot(27).getItem().isEmpty() && menu.getCarried().isEmpty()) {
            stage++;
            System.out.println("ENDER_BACKPACK_SHARED_STORAGE_VERIFIED");
            client.player.closeContainer();
            client.level.disconnect();
            client.disconnect();
            client.stop();
        }
    }
}
