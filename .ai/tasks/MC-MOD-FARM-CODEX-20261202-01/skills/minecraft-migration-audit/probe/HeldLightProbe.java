package audit.probe;

import java.nio.file.Path;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.screens.TitleScreen;
import net.minecraft.client.renderer.LevelRenderer;
import net.minecraft.client.renderer.LightTexture;
import net.minecraft.core.BlockPos;
import net.minecraft.server.level.ServerPlayer;
import net.minecraft.world.InteractionHand;
import net.minecraft.world.item.ItemStack;
import net.minecraft.world.item.Items;
import net.minecraft.world.level.LightLayer;
import net.minecraft.world.level.block.Blocks;
import net.minecraft.world.level.storage.LevelResource;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.client.event.ClientTickEvent;
import net.neoforged.neoforge.common.NeoForge;

@Mod("held_light_audit")
public final class HeldLightProbe {
    private final Path world = Path.of(System.getenv("LIGHT_TEST_WORLD")).toAbsolutePath().normalize();
    private int ticks, stage;
    private volatile BlockPos first;

    public HeldLightProbe() { NeoForge.EVENT_BUS.addListener(this::tick); }

    private void move(ServerPlayer player, BlockPos destination) {
        player.teleportTo(player.serverLevel(), destination.getX()+0.5, destination.getY(), destination.getZ()+0.5, 0, 0);
    }

    private boolean pattern(Minecraft client, boolean litFirst, boolean litSecond) {
        try {
            var type = Class.forName("dev.lambdaurora.lambdynlights.LambDynLights");
            var engine = type.getMethod("get").invoke(null);
            boolean matches = true;
            for (int index=0; index<2; index++) {
                var sample = first.east(index*12).above();
                int raw = client.level.getBrightness(LightLayer.BLOCK, sample);
                double dynamic = (double) type.getMethod("getDynamicLightLevel", BlockPos.class).invoke(engine, sample);
                int rendering = LightTexture.block(LevelRenderer.getLightColor(client.level, sample));
                boolean lit = index == 0 ? litFirst : litSecond;
                matches &= raw == 0 && (lit ? dynamic >= 8 && rendering >= 8 : dynamic < 1 && rendering == 0);
            }
            return matches;
        } catch (ReflectiveOperationException failure) { throw new IllegalStateException(failure); }
    }

    private void tick(ClientTickEvent.Post event) {
        if (++ticks % 20 != 0) return;
        var client = Minecraft.getInstance();
        if (stage == 0 && ticks >= 80 && client.screen instanceof TitleScreen) {
            if (!world.getFileName().toString().startsWith("trial-light-") || !client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong test save");
            stage++;
            client.createWorldOpenFlows().openWorld(world.getFileName().toString(), client::stop);
        } else if (stage == 1 && client.player != null && client.screen == null) {
            var server = client.getSingleplayerServer();
            if (server == null || !server.getWorldPath(LevelResource.ROOT).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong integrated world");
            var id = client.player.getUUID();
            stage++;
            server.execute(() -> {
                var player = server.getPlayerList().getPlayer(id);
                var level = player.serverLevel();
                var base = new BlockPos(player.getBlockX(), level.getMaxBuildHeight()-12, player.getBlockZ());
                for (var station : new BlockPos[]{base,base.east(12)}) {
                    if (!level.isEmptyBlock(station.below()) || !level.isEmptyBlock(station) || !level.isEmptyBlock(station.above())) throw new IllegalStateException("Station occupied");
                    level.setBlockAndUpdate(station.below(), Blocks.STONE.defaultBlockState());
                }
                player.setItemInHand(InteractionHand.MAIN_HAND, ItemStack.EMPTY);
                player.setItemInHand(InteractionHand.OFF_HAND, ItemStack.EMPTY);
                move(player, base);
                first = base;
            });
        } else if (stage >= 2 && stage <= 5 && first != null) {
            var server = client.getSingleplayerServer();
            var id = client.player.getUUID();
            var position = stage <= 3 ? first : first.east(12);
            if (!client.player.blockPosition().equals(position) || !pattern(client,stage == 3,stage == 4)) return;
            if ((stage == 3 || stage == 4) != client.player.getMainHandItem().is(Items.TORCH)) return;
            if (stage == 2) server.execute(() -> server.getPlayerList().getPlayer(id).setItemInHand(InteractionHand.MAIN_HAND,new ItemStack(Items.TORCH)));
            if (stage == 3) server.execute(() -> move(server.getPlayerList().getPlayer(id),first.east(12)));
            if (stage == 4) server.execute(() -> server.getPlayerList().getPlayer(id).setItemInHand(InteractionHand.MAIN_HAND,ItemStack.EMPTY));
            if (stage++ == 5) {
                System.out.println("HELD_LIGHT_MOVED_AND_CLEARED");
                client.level.disconnect();
                client.disconnect();
                client.stop();
            }
        }
    }
}
