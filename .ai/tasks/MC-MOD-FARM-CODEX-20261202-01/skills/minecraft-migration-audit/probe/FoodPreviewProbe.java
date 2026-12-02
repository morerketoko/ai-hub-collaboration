package audit.probe;

import java.nio.file.Path;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.screens.TitleScreen;
import net.minecraft.world.InteractionHand;
import net.minecraft.world.item.Item;
import net.minecraft.world.item.ItemStack;
import net.minecraft.world.item.Items;
import net.minecraft.world.level.GameType;
import net.minecraft.world.level.storage.LevelResource;
import net.minecraft.world.entity.player.Player;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.client.event.ClientTickEvent;
import net.neoforged.neoforge.common.NeoForge;

@Mod("food_preview_audit")
public final class FoodPreviewProbe {
    private static final Item[] sequence = {Items.STICK, Items.CARROT, Items.BREAD, Items.STICK};
    private static final float[] expected = {0, 3.6F, 6F, 0};
    private static int phase = -1, baseDraws, previewDraws;
    private int ticks, stage;
    private final Path world = Path.of(System.getenv("FOOD_TEST_WORLD")).toAbsolutePath().normalize();

    public FoodPreviewProbe() { NeoForge.EVENT_BUS.addListener(this::tick); }

    public static void observe(Player player, float saturation, float gained, float alpha) {
        if (phase < 0 || phase >= sequence.length || player != Minecraft.getInstance().player || !player.getMainHandItem().is(sequence[phase]) || player.getFoodData().getFoodLevel()!=10 || Math.abs(saturation-1)>0.001F) return;
        if (gained == 0) baseDraws++;
        else if (alpha > 0) {
            if (Math.abs(gained-expected[phase])>0.001F) throw new IllegalStateException("Unexpected saturation preview");
            previewDraws++;
        }
    }

    private void tick(ClientTickEvent.Post event) {
        if (++ticks % 20 != 0) return;
        var client = Minecraft.getInstance();
        if (stage == 0 && ticks >= 80 && client.screen instanceof TitleScreen) {
            if (!world.getFileName().toString().startsWith("trial-apple-") || !client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
            stage++;
            client.createWorldOpenFlows().openWorld(world.getFileName().toString(), client::stop);
        } else if (stage == 1 && client.player != null && client.screen == null) {
            var server = client.getSingleplayerServer();
            if (server == null || !server.getWorldPath(LevelResource.ROOT).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong world");
            var id = client.player.getUUID();
            stage++;
            phase = 0;
            server.execute(() -> {
                var player = server.getPlayerList().getPlayer(id);
                player.setGameMode(GameType.SURVIVAL);
                player.getFoodData().setFoodLevel(10);
                player.getFoodData().setSaturation(1);
                player.setItemInHand(InteractionHand.OFF_HAND,ItemStack.EMPTY);
                player.setItemInHand(InteractionHand.MAIN_HAND,new ItemStack(Items.STICK));
            });
        } else if (stage == 2 && baseDraws >= 5 && (expected[phase]==0 || previewDraws>=2)) {
            if (++phase == sequence.length) {
                stage++;
                System.out.println("FOOD_PREVIEW_CONTROLS_CONFIRMED");
                client.level.disconnect();
                client.disconnect();
                client.stop();
            } else {
                baseDraws = previewDraws = 0;
                var server = client.getSingleplayerServer();
                var id = client.player.getUUID();
                var item = sequence[phase];
                server.execute(() -> server.getPlayerList().getPlayer(id).setItemInHand(InteractionHand.MAIN_HAND,new ItemStack(item)));
            }
        }
    }
}
