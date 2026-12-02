package audit.probe;

import java.nio.file.Path;
import java.util.List;
import mezz.jei.api.IModPlugin;
import mezz.jei.api.JeiPlugin;
import mezz.jei.api.constants.RecipeTypes;
import mezz.jei.api.constants.VanillaTypes;
import mezz.jei.api.recipe.RecipeIngredientRole;
import mezz.jei.api.runtime.IJeiRuntime;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.screens.TitleScreen;
import net.minecraft.client.gui.screens.inventory.InventoryScreen;
import net.minecraft.resources.ResourceLocation;
import net.minecraft.world.item.ItemStack;
import net.minecraft.world.item.Items;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.client.event.ClientTickEvent;
import net.neoforged.neoforge.common.NeoForge;

@Mod("jei_local_audit")
public final class JeiClientProbe {
    private static IJeiRuntime runtime;
    private int stage, ticks;
    private String previous;
    private ItemStack selected;

    @JeiPlugin
    public static final class Plugin implements IModPlugin {
        public ResourceLocation getPluginUid() { return ResourceLocation.fromNamespaceAndPath("jei_local_audit", "probe"); }
        public void onRuntimeAvailable(IJeiRuntime available) { runtime = available; }
    }

    public JeiClientProbe() { NeoForge.EVENT_BUS.addListener(this::tick); }

    private void show(RecipeIngredientRole role, String recipe) {
        var focus = runtime.getJeiHelpers().getFocusFactory().createFocus(role, VanillaTypes.ITEM_STACK, selected);
        boolean match = runtime.getRecipeManager().createRecipeLookup(RecipeTypes.CRAFTING).limitFocus(List.of(focus)).get()
            .anyMatch(holder -> holder.id().equals(ResourceLocation.withDefaultNamespace(recipe)));
        if (!match) throw new IllegalStateException("Expected recipe not found: " + recipe);
        runtime.getRecipesGui().show(focus);
    }

    private void verify(RecipeIngredientRole role) {
        var gui = runtime.getRecipesGui();
        if (!gui.isOpen() || gui.getFocuses().stream().noneMatch(focus -> focus.getRole() == role && focus.getTypedValue().getIngredient() instanceof ItemStack stack && stack.is(Items.STICK))
            || gui.getRecipeCategories().stream().noneMatch(category -> category.getRecipeType().equals(RecipeTypes.CRAFTING))) throw new IllegalStateException("Recipe screen focus mismatch: " + role);
    }

    private void tick(ClientTickEvent.Post event) {
        if (++ticks % 20 != 0) return;
        var client = Minecraft.getInstance();
        if (stage == 0 && client.screen instanceof TitleScreen && ticks >= 80) {
            var world = Path.of(System.getenv("JEI_TRIAL_WORLD")).toAbsolutePath().normalize();
            if (!world.getFileName().toString().startsWith("trial-jei-") || !client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong test save");
            stage++;
            client.createWorldOpenFlows().openWorld(world.getFileName().toString(), client::stop);
        } else if (stage == 1 && client.player != null && client.screen == null && runtime != null) {
            client.setScreen(new InventoryScreen(client.player));
            previous = runtime.getIngredientFilter().getFilterText();
            runtime.getIngredientFilter().setFilterText(new ItemStack(Items.STICK).getHoverName().getString());
            stage++;
        } else if (stage == 2) {
            selected = runtime.getIngredientFilter().getFilteredItemStacks().stream().filter(stack -> stack.is(Items.STICK)).findFirst().orElseThrow();
            show(RecipeIngredientRole.OUTPUT, "stick");
            stage++;
        } else if (stage == 3) {
            verify(RecipeIngredientRole.OUTPUT);
            System.out.println("JEI_STICK_OUTPUT_CONFIRMED");
            show(RecipeIngredientRole.INPUT, "torch");
            stage++;
        } else if (stage == 4) {
            verify(RecipeIngredientRole.INPUT);
            System.out.println("JEI_STICK_TORCH_USE_CONFIRMED");
            runtime.getIngredientFilter().setFilterText(previous);
            stage++;
            client.level.disconnect();
            client.disconnect();
            client.stop();
        }
    }
}
