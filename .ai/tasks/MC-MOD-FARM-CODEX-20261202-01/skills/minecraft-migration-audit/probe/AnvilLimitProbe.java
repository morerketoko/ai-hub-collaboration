package audit.probe;

import net.minecraft.commands.Commands;
import net.minecraft.core.BlockPos;
import net.minecraft.core.registries.Registries;
import net.minecraft.network.chat.Component;
import net.minecraft.world.inventory.AnvilMenu;
import net.minecraft.world.inventory.ClickType;
import net.minecraft.world.inventory.ContainerLevelAccess;
import net.minecraft.world.item.ItemStack;
import net.minecraft.world.item.Items;
import net.minecraft.world.item.enchantment.Enchantments;
import net.minecraft.world.level.block.Blocks;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.common.NeoForge;
import net.neoforged.neoforge.common.util.FakePlayerFactory;
import net.neoforged.neoforge.event.RegisterCommandsEvent;

@Mod("anvil_limit_audit")
public final class AnvilLimitProbe {
    public AnvilLimitProbe() {
        NeoForge.EVENT_BUS.addListener(this::register);
    }

    private void register(RegisterCommandsEvent event) {
        event.getDispatcher().register(Commands.literal("anvil_limit_audit").requires(source -> source.hasPermission(2)).executes(context -> {
            var source = context.getSource();
            var level = source.getLevel();
            var pos = BlockPos.containing(source.getPosition());
            if (!level.getBlockState(pos).is(Blocks.ANVIL)) return 0;
            var player = FakePlayerFactory.getMinecraft(level);
            if (player.getAbilities().instabuild) return 0;
            player.giveExperienceLevels(39);
            var sharp = level.registryAccess().registryOrThrow(Registries.ENCHANTMENT).getHolderOrThrow(Enchantments.SHARPNESS);
            var axe = new ItemStack(Items.GOLDEN_AXE);
            axe.enchant(sharp, 5);
            var menu = new AnvilMenu(1, player.getInventory(), ContainerLevelAccess.create(level, pos));
            menu.getSlot(0).set(axe.copy());
            menu.getSlot(1).set(axe.copy());
            int quote = menu.getCost();
            menu.clicked(2, 0, ClickType.PICKUP, player);
            var output = menu.getCarried();
            if (!output.is(Items.GOLDEN_AXE) || output.getCount() != 1 || !menu.getSlot(0).getItem().isEmpty() || !menu.getSlot(1).getItem().isEmpty() || !menu.getSlot(2).getItem().isEmpty()) throw new IllegalStateException("Incomplete merge");
            source.sendSuccess(() -> Component.literal("AXE_MERGED sharp=" + output.getEnchantments().getLevel(sharp) + " quote=" + quote), false);
            return 1;
        }));
    }
}
