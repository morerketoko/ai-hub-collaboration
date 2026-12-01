package audit.probe;

import net.minecraft.commands.Commands;
import net.minecraft.core.BlockPos;
import net.minecraft.core.Direction;
import net.minecraft.network.chat.Component;
import net.minecraft.world.Container;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.capabilities.Capabilities;
import net.neoforged.neoforge.common.NeoForge;
import net.neoforged.neoforge.event.RegisterCommandsEvent;
import net.neoforged.neoforge.items.IItemHandler;

@Mod("farmcap_probe")
public final class CapabilityProbe {
    public CapabilityProbe() {
        NeoForge.EVENT_BUS.addListener(this::commands);
    }

    private void commands(RegisterCommandsEvent event) {
        event.getDispatcher().register(Commands.literal("farmcap_probe")
            .requires(source -> source.hasPermission(2))
            .executes(context -> {
                var source = context.getSource();
                var level = source.getLevel();
                var pos = BlockPos.containing(source.getPosition());
                if (!level.hasChunkAt(pos)) return 0;
                var entity = level.getBlockEntity(pos);
                var result = new StringBuilder("FARMCAP container=");
                result.append(entity instanceof Container container ? container.getContainerSize() : -1);
                result.append(" unsided=").append(slots(level.getCapability(Capabilities.ItemHandler.BLOCK, pos, null)));
                for (var face : Direction.values()) {
                    result.append(" ").append(face.getName()).append("=")
                        .append(slots(level.getCapability(Capabilities.ItemHandler.BLOCK, pos, face)));
                }
                source.sendSuccess(() -> Component.literal(result.toString()), false);
                return 1;
            }));
    }

    private static int slots(IItemHandler handler) {
        return handler == null ? -1 : handler.getSlots();
    }
}
