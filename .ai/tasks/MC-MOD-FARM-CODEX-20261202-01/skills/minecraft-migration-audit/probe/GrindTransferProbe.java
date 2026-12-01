package audit.probe;

import net.minecraft.commands.Commands;
import net.minecraft.core.BlockPos;
import net.minecraft.core.component.DataComponents;
import net.minecraft.core.registries.Registries;
import net.minecraft.network.chat.Component;
import net.minecraft.world.inventory.ClickType;
import net.minecraft.world.inventory.ContainerLevelAccess;
import net.minecraft.world.inventory.GrindstoneMenu;
import net.minecraft.world.item.ItemStack;
import net.minecraft.world.item.Items;
import net.minecraft.world.item.enchantment.Enchantments;
import net.minecraft.world.item.enchantment.ItemEnchantments;
import net.minecraft.world.level.block.Blocks;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.common.NeoForge;
import net.neoforged.neoforge.common.util.FakePlayerFactory;
import net.neoforged.neoforge.event.RegisterCommandsEvent;

@Mod("grind_audit")
public final class GrindTransferProbe {
    public GrindTransferProbe() {
        NeoForge.EVENT_BUS.addListener(this::register);
    }

    private void register(RegisterCommandsEvent event) {
        event.getDispatcher().register(Commands.literal("grind_audit").requires(source -> source.hasPermission(2)).executes(context -> {
            var source = context.getSource();
            var level = source.getLevel();
            var pos = BlockPos.containing(source.getPosition());
            if (!level.getBlockState(pos).is(Blocks.GRINDSTONE)) return 0;
            var player = FakePlayerFactory.getMinecraft(level);
            player.giveExperienceLevels(30);
            var menu = new GrindstoneMenu(1, player.getInventory(), ContainerLevelAccess.create(level, pos));
            var sharp = level.registryAccess().registryOrThrow(Registries.ENCHANTMENT).getHolderOrThrow(Enchantments.SHARPNESS);
            var sword = new ItemStack(Items.IRON_SWORD);
            sword.enchant(sharp, 3);
            menu.getSlot(0).set(sword);
            menu.getSlot(1).set(new ItemStack(Items.BOOK));
            if (menu.getSlot(2).getItem().isEmpty()) {
                source.sendSuccess(() -> Component.literal("GRIND_EMPTY_RESULT"), false);
                return 1;
            }
            menu.clicked(2, 0, ClickType.PICKUP, player);
            var book = menu.getCarried();
            var stored = book.getOrDefault(DataComponents.STORED_ENCHANTMENTS, ItemEnchantments.EMPTY);
            var remaining = menu.getSlot(0).getItem();
            if (!book.is(Items.ENCHANTED_BOOK) || book.getCount() != 1 || stored.size() != 1 || stored.getLevel(sharp) != 3 || !remaining.is(Items.IRON_SWORD) || remaining.getCount() != 1 || remaining.isEnchanted() || !menu.getSlot(1).getItem().isEmpty() || !menu.getSlot(2).getItem().isEmpty()) throw new IllegalStateException("Unsettled transfer");
            source.sendSuccess(() -> Component.literal("GRIND_BOOK_TRANSFER_OK level=" + player.experienceLevel), false);
            return 1;
        }));
    }
}
