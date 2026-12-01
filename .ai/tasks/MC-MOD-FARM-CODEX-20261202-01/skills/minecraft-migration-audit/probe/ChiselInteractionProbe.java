package audit.probe;

import com.supermartijn642.rechiseled.ChiselItem;
import net.minecraft.commands.Commands;
import net.minecraft.core.BlockPos;
import net.minecraft.core.Direction;
import net.minecraft.core.registries.BuiltInRegistries;
import net.minecraft.network.chat.Component;
import net.minecraft.resources.ResourceLocation;
import net.minecraft.world.item.ItemStack;
import net.minecraft.world.level.block.Blocks;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.common.NeoForge;
import net.neoforged.neoforge.common.util.FakePlayerFactory;
import net.neoforged.neoforge.event.RegisterCommandsEvent;

@Mod("chisel_audit")
public final class ChiselInteractionProbe {
    public ChiselInteractionProbe() {
        NeoForge.EVENT_BUS.addListener(this::register);
    }

    private void register(RegisterCommandsEvent event) {
        event.getDispatcher().register(Commands.literal("chisel_audit").requires(source -> source.hasPermission(2)).executes(context -> {
            var source = context.getSource();
            var level = source.getLevel();
            var pos = BlockPos.containing(source.getPosition());
            if (!level.getBlockState(pos).is(Blocks.STONE) || !level.getBlockState(pos.above()).is(Blocks.DIRT)) return 0;
            var player = FakePlayerFactory.getMinecraft(level);
            var tool = new ItemStack(BuiltInRegistries.ITEM.get(ResourceLocation.parse("rechiseled:chisel")));
            var chisel = (ChiselItem) tool.getItem();
            for (String pattern : new String[]{"stone_big_tiles", "stone_bordered"}) {
                var key = ResourceLocation.fromNamespaceAndPath("rechiseled", pattern);
                ChiselItem.setStoredStack(tool, new ItemStack(BuiltInRegistries.ITEM.get(key)));
                if (chisel.leftClickBlock(player, tool, pos.above(), Direction.UP, false)) return 0;
                if (!chisel.leftClickBlock(player, tool, pos, Direction.EAST, false)) return 0;
                if (!level.getBlockState(pos).is(BuiltInRegistries.BLOCK.get(key)) || !level.getBlockState(pos.above()).is(Blocks.DIRT)) return 0;
                source.sendSuccess(() -> Component.literal("CHISEL_APPLIED=" + pattern), false);
            }
            return 1;
        }));
    }
}
