package audit.probe;

import java.nio.file.Path;
import java.util.UUID;
import icy.betterhorses.net.ModItems;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.screens.TitleScreen;
import net.minecraft.world.InteractionHand;
import net.minecraft.world.entity.EntityType;
import net.minecraft.world.item.ItemStack;
import net.minecraft.world.item.Items;
import net.minecraft.world.level.GameType;
import net.minecraft.world.level.storage.LevelResource;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.client.event.ClientTickEvent;
import net.neoforged.neoforge.common.NeoForge;
import net.neoforged.neoforge.event.tick.ServerTickEvent;

@Mod("horse_interaction_audit")
public final class HorseInteractionProbe {
    private final Path world = Path.of(System.getenv("HORSE_TEST_WORLD")).toAbsolutePath().normalize();
    private int ticks, stage;
    private volatile UUID owner;
    private volatile boolean verified;

    public HorseInteractionProbe() {
        NeoForge.EVENT_BUS.addListener(this::client);
        NeoForge.EVENT_BUS.addListener(this::server);
    }

    private void server(ServerTickEvent.Post event) {
        if (owner == null || verified) return;
        var server = event.getServer();
        if (!server.getWorldPath(LevelResource.ROOT).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
        var player = server.getPlayerList().getPlayer(owner);
        if (player == null) return;
        var level = player.serverLevel();
        for (int sample = 0; sample < 4; sample++) {
            boolean baby = sample == 0;
            boolean creative = sample != 1;
            player.setGameMode(creative ? GameType.CREATIVE : GameType.SURVIVAL);
            var horse = EntityType.HORSE.create(level);
            horse.moveTo(player.getX() + 1, player.getY(), player.getZ());
            horse.setAge(baby ? -24000 : 0);
            if (!level.addFreshEntity(horse) || horse.isBaby() != baby || horse.isSaddled() || horse.isTamed() || player.isCreative() != creative) throw new IllegalStateException("Invalid baseline");
            var saddle = sample == 3 ? ModItems.UPGRADED_SADDLE : Items.SADDLE;
            player.setItemInHand(InteractionHand.MAIN_HAND, new ItemStack(saddle));
            var result = player.interactOn(horse, InteractionHand.MAIN_HAND);
            if (sample < 2 ? horse.isTamed() : !horse.isTamed() || !owner.equals(horse.getOwnerUUID()) || !result.consumesAction()) throw new IllegalStateException("Incorrect tame result: " + sample);
            player.stopRiding(); horse.discard();
        }
        verified = true;
    }

    private void client(ClientTickEvent.Post event) {
        if (++ticks % 20 != 0) return;
        var client = Minecraft.getInstance();
        if (stage == 0 && ticks >= 80 && client.screen instanceof TitleScreen) {
            if (!world.getFileName().toString().startsWith("trial-horse-") || !client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
            stage++;
            client.createWorldOpenFlows().openWorld(world.getFileName().toString(), client::stop);
        } else if (stage == 1 && client.player != null && client.screen == null) {
            stage++; owner = client.player.getUUID();
        } else if (stage == 2 && verified) {
            stage++; System.out.println("HORSE_TAMING_CONTROLS_VERIFIED");
            client.level.disconnect(); client.disconnect(); client.stop();
        }
    }
}
