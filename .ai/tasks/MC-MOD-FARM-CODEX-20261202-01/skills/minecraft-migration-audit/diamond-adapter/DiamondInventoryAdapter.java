package audit.adapter;

import net.minecraft.core.registries.BuiltInRegistries;
import net.minecraft.resources.ResourceLocation;
import net.minecraft.world.Container;
import net.minecraft.world.WorldlyContainer;
import net.minecraft.world.level.block.Blocks;
import net.neoforged.bus.api.IEventBus;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.capabilities.Capabilities;
import net.neoforged.neoforge.capabilities.RegisterCapabilitiesEvent;
import net.neoforged.neoforge.items.wrapper.InvWrapper;
import net.neoforged.neoforge.items.wrapper.SidedInvWrapper;

@Mod("farm_diamond_adapter")
public final class DiamondInventoryAdapter {
    public DiamondInventoryAdapter(IEventBus bus) {
        bus.addListener(this::register);
    }

    private void register(RegisterCapabilitiesEvent event) {
        var block = BuiltInRegistries.BLOCK.get(ResourceLocation.fromNamespaceAndPath("ironchest", "diamond_chest"));
        if (block == Blocks.AIR) return;
        event.registerBlock(Capabilities.ItemHandler.BLOCK, (level, pos, state, entity, side) -> {
            if (!(entity instanceof Container container) || entity.isRemoved() || container.getContainerSize() != 108) return null;
            if (container instanceof WorldlyContainer sided) return side == null ? null : new SidedInvWrapper(sided, side);
            return new InvWrapper(container);
        }, block);
    }
}
