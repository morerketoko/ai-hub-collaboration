package audit.probe;

import net.blay09.mods.trashslot.TrashHelper;
import net.blay09.mods.trashslot.network.MessageTrashSlotClick;
import net.minecraft.commands.Commands;
import net.minecraft.network.chat.Component;
import net.minecraft.server.level.ServerPlayer;
import net.minecraft.world.item.ItemStack;
import net.minecraft.world.item.Items;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.common.NeoForge;
import net.neoforged.neoforge.common.util.FakePlayerFactory;
import net.neoforged.neoforge.event.RegisterCommandsEvent;

@Mod("trashslot_audit")
public final class TrashSlotClickProbe {
    public TrashSlotClickProbe() {
        NeoForge.EVENT_BUS.addListener(this::register);
    }

    private static boolean paper(ItemStack stack, int count) {
        return count == 0 ? stack.isEmpty() : stack.is(Items.PAPER) && stack.getCount() == count;
    }

    private static void check(ServerPlayer player, int carried, int trash) {
        if (!paper(player.containerMenu.getCarried(), carried) || !paper(TrashHelper.getTrashItem(player), trash))
            throw new IllegalStateException("Unexpected cursor or trash contents");
    }

    private static void click(ServerPlayer player, boolean right) {
        MessageTrashSlotClick.handle(player, new MessageTrashSlotClick(player.containerMenu.getCarried().copy(), right));
    }

    private void register(RegisterCommandsEvent event) {
        event.getDispatcher().register(Commands.literal("trashslot_audit").requires(source -> source.hasPermission(2)).executes(context -> {
            var player = FakePlayerFactory.getMinecraft(context.getSource().getLevel());
            check(player, 0, 0);
            var menu = player.containerMenu;
            menu.setCarried(new ItemStack(Items.PAPER, 7));
            click(player, false);
            check(player, 0, 7);
            click(player, true);
            check(player, 1, 6);
            var retrieved = menu.getCarried();
            menu.setCarried(ItemStack.EMPTY);
            click(player, false);
            check(player, 6, 0);
            if (!paper(retrieved, 1)) throw new IllegalStateException("Single retrieval changed");
            menu.setCarried(ItemStack.EMPTY);
            context.getSource().sendSuccess(() -> Component.literal("TRASHSLOT_SEVEN_RECOVERED"), false);
            return 1;
        }));
    }
}
