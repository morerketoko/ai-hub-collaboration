package audit.probe;

import net.minecraft.commands.Commands;
import net.minecraft.core.BlockPos;
import net.minecraft.network.chat.Component;
import net.minecraft.world.entity.player.Player;
import net.minecraft.world.inventory.AnvilMenu;
import net.minecraft.world.inventory.ClickType;
import net.minecraft.world.inventory.ContainerLevelAccess;
import net.minecraft.world.item.ItemStack;
import net.minecraft.world.item.Items;
import net.minecraft.world.level.block.AnvilBlock;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.common.NeoForge;
import net.neoforged.neoforge.common.util.FakePlayerFactory;
import net.neoforged.neoforge.event.RegisterCommandsEvent;

@Mod("anvil_xp_audit")
public final class AnvilXpProbe {
    public AnvilXpProbe() {
        NeoForge.EVENT_BUS.addListener(this::register);
    }

    private static int points(Player player) {
        int level = player.experienceLevel;
        int base = level < 17 ? level * (level + 6) : level < 32 ? (5 * level * level - 81 * level + 720) / 2 : (9 * level * level - 325 * level + 4440) / 2;
        return base + Math.round(player.experienceProgress * player.getXpNeededForNextLevel());
    }

    private void register(RegisterCommandsEvent event) {
        event.getDispatcher().register(Commands.literal("anvil_xp_audit").requires(source -> source.hasPermission(2)).executes(context -> {
            var source = context.getSource();
            var level = source.getLevel();
            var pos = BlockPos.containing(source.getPosition());
            if (!(level.getBlockState(pos).getBlock() instanceof AnvilBlock)) return 0;
            var player = FakePlayerFactory.getMinecraft(level);
            if (player.getAbilities().instabuild || points(player) != 0) throw new IllegalStateException("Unexpected starting state");
            player.giveExperiencePoints(1395);
            if (player.experienceLevel != 30 || points(player) != 1395) throw new IllegalStateException("Unexpected XP setup");
            var menu = new AnvilMenu(1, player.getInventory(), ContainerLevelAccess.create(level, pos));
            menu.getSlot(0).set(new ItemStack(Items.PAPER));
            menu.setItemName("Audit Paper");
            int quote = menu.getCost();
            menu.clicked(2, 0, ClickType.PICKUP, player);
            var output = menu.getCarried();
            if (!output.is(Items.PAPER) || output.getCount() != 1 || !output.getHoverName().getString().equals("Audit Paper") || !menu.getSlot(0).getItem().isEmpty() || !menu.getSlot(2).getItem().isEmpty()) throw new IllegalStateException("Rename did not settle");
            source.sendSuccess(() -> Component.literal("ANVIL_XP_RESULT quote=" + quote + " after=" + points(player) + " level=" + player.experienceLevel), false);
            return 1;
        }));
    }
}
