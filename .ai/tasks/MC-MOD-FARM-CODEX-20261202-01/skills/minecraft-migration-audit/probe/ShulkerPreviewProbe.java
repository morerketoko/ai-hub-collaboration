package audit.probe;

import java.nio.file.Path;
import java.util.ArrayList;
import java.util.Collections;
import com.misterpemodder.shulkerboxtooltip.ShulkerBoxTooltipClient;
import com.misterpemodder.shulkerboxtooltip.api.PreviewContext;
import com.misterpemodder.shulkerboxtooltip.api.provider.PreviewProviderRegistry;
import com.misterpemodder.shulkerboxtooltip.impl.tooltip.PreviewClientTooltipComponent;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.GuiGraphics;
import net.minecraft.client.gui.screens.TitleScreen;
import net.minecraft.client.gui.screens.inventory.InventoryScreen;
import net.minecraft.core.component.DataComponents;
import net.minecraft.world.item.ItemStack;
import net.minecraft.world.item.Items;
import net.minecraft.world.item.component.ItemContainerContents;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.common.NeoForge;
import net.neoforged.neoforge.client.event.ClientTickEvent;
import net.neoforged.neoforge.client.event.RenderTooltipEvent;

@Mod("shulker_preview_audit")
public final class ShulkerPreviewProbe {
    private int stage, ticks;
    private boolean control, verified, previous;
    private ItemStack saved;

    public ShulkerPreviewProbe() {
        NeoForge.EVENT_BUS.addListener(this::tick);
        NeoForge.EVENT_BUS.addListener(this::tooltip);
    }

    private void tooltip(RenderTooltipEvent.Pre event) {
        var stack = event.getItemStack();
        boolean component = event.getComponents().stream().anyMatch(part -> part instanceof PreviewClientTooltipComponent && part.getWidth(event.getFont()) > 0 && part.getHeight() > 0);
        if (stage == 2 && stack.is(Items.STICK) && !component) control = true;
        if (stage != 3 || !stack.is(Items.PURPLE_SHULKER_BOX) || !component) return;
        var client = Minecraft.getInstance();
        var ctx = PreviewContext.builder(stack).withOwner(client.player).withRegistryLookup(client.level.registryAccess()).build();
        var provider = PreviewProviderRegistry.getInstance().get(stack);
        var slots = provider.getInventory(ctx);
        verified = slots.size()==27 && slots.get(1).is(Items.EMERALD) && slots.get(1).getCount()==7 && slots.get(24).is(Items.CARROT) && slots.get(24).getCount()==11 && slots.stream().filter(item -> !item.isEmpty()).count()==2;
    }

    private void tick(ClientTickEvent.Post event) {
        if (++ticks % 20 != 0) return;
        var client = Minecraft.getInstance();
        if (stage == 0 && ticks >= 80 && client.screen instanceof TitleScreen) {
            var world = Path.of(System.getenv("SHULKER_TEST_WORLD")).toAbsolutePath().normalize();
            if (!world.getFileName().toString().startsWith("trial-shulker-") || !client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
            stage++;
            client.createWorldOpenFlows().openWorld(world.getFileName().toString(), client::stop);
        } else if (stage == 1 && client.player != null && client.screen == null) {
            previous = ShulkerBoxTooltipClient.getConfig().preview.alwaysOn;
            ShulkerBoxTooltipClient.getConfig().preview.alwaysOn = true;
            saved = client.player.getInventory().getItem(9);
            client.player.getInventory().setItem(9, new ItemStack(Items.STICK));
            client.setScreen(new InventoryScreen(client.player) {
                @Override public void render(GuiGraphics graphics, int mouseX, int mouseY, float partial) {
                    var slot = getMenu().getSlot(9);
                    super.render(graphics, leftPos + slot.x + 4, topPos + slot.y + 4, partial);
                }
            });
            stage++;
        } else if (stage == 2 && control) {
            System.out.println("SHULKER_CONTROL_VERIFIED");
            var slots = new ArrayList<>(Collections.nCopies(27, ItemStack.EMPTY));
            slots.set(1, new ItemStack(Items.EMERALD, 7));
            slots.set(24, new ItemStack(Items.CARROT, 11));
            var box = new ItemStack(Items.PURPLE_SHULKER_BOX);
            box.set(DataComponents.CONTAINER, ItemContainerContents.fromItems(slots));
            client.player.getInventory().setItem(9, box);
            stage++;
        } else if (stage == 3 && verified) {
            System.out.println("SHULKER_PREVIEW_VERIFIED");
            client.player.getInventory().setItem(9, saved);
            ShulkerBoxTooltipClient.getConfig().preview.alwaysOn = previous;
            stage++;
            client.level.disconnect();
            client.disconnect();
            client.stop();
        }
    }
}
