package audit.probe;

import net.blay09.mods.craftingtweaks.CraftingTweaksProviderManager;
import net.blay09.mods.craftingtweaks.network.RotateMessage;
import net.minecraft.commands.Commands;
import net.minecraft.network.chat.Component;
import net.minecraft.world.inventory.CraftingMenu;
import net.minecraft.world.item.Item;
import net.minecraft.world.item.ItemStack;
import net.minecraft.world.item.Items;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.common.NeoForge;
import net.neoforged.neoforge.common.util.FakePlayerFactory;
import net.neoforged.neoforge.event.RegisterCommandsEvent;

@Mod("grid_audit")
public final class GridRotationProbe {
    private static final Item[] ITEMS = {Items.STONE, Items.GLASS, Items.PAPER, Items.DIRT, Items.COAL, Items.SAND, Items.GRAVEL, Items.FLINT, Items.BONE};

    public GridRotationProbe() {
        NeoForge.EVENT_BUS.addListener(this::register);
    }

    private static void verify(CraftingMenu menu, int... expected) {
        for (int slot = 0; slot < expected.length; slot++) {
            var stack = menu.getSlot(slot + 1).getItem();
            int index = expected[slot];
            if (!stack.is(ITEMS[index]) || stack.getCount() != index + 1) throw new IllegalStateException("Unexpected slot " + slot);
        }
    }

    private void register(RegisterCommandsEvent event) {
        event.getDispatcher().register(Commands.literal("grid_rotation_audit").requires(source -> source.hasPermission(2)).executes(context -> {
            var player = FakePlayerFactory.getMinecraft(context.getSource().getLevel());
            var original = player.containerMenu;
            var menu = new CraftingMenu(1, player.getInventory());
            try {
                player.containerMenu = menu;
                var grid = CraftingTweaksProviderManager.getDefaultCraftingGrid(menu).orElseThrow();
                for (int index = 0; index < ITEMS.length; index++) menu.getSlot(index + 1).set(new ItemStack(ITEMS[index], index + 1));
                verify(menu, 0,1,2,3,4,5,6,7,8);
                RotateMessage.handle(player, new RotateMessage(grid.getId(), false));
                verify(menu, 3,0,1,6,4,2,7,8,5);
                RotateMessage.handle(player, new RotateMessage(grid.getId(), true));
                verify(menu, 0,1,2,3,4,5,6,7,8);
                context.getSource().sendSuccess(() -> Component.literal("GRID_ROUND_TRIP_OK"), false);
                return 1;
            } finally {
                player.containerMenu = original;
            }
        }));
    }
}
