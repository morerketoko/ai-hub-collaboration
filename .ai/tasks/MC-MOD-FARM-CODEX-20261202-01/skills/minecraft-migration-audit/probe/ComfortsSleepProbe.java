package audit.probe;

import net.minecraft.commands.Commands;
import net.minecraft.core.BlockPos;
import net.minecraft.core.Direction;
import net.minecraft.core.registries.BuiltInRegistries;
import net.minecraft.network.chat.Component;
import net.minecraft.resources.ResourceLocation;
import net.minecraft.world.phys.BlockHitResult;
import net.minecraft.world.phys.Vec3;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.common.NeoForge;
import net.neoforged.neoforge.common.util.FakePlayerFactory;
import net.neoforged.neoforge.event.RegisterCommandsEvent;

@Mod("comforts_audit")
public final class ComfortsSleepProbe {
    public ComfortsSleepProbe() {
        NeoForge.EVENT_BUS.addListener(this::register);
    }

    private void register(RegisterCommandsEvent event) {
        event.getDispatcher().register(Commands.literal("comforts_audit").requires(source -> source.hasPermission(2)).executes(context -> {
            var source = context.getSource();
            var level = source.getLevel();
            var head = BlockPos.containing(source.getPosition());
            var state = level.getBlockState(head);
            var key = ResourceLocation.parse("comforts:sleeping_bag_white");
            if (!state.is(BuiltInRegistries.BLOCK.get(key))) throw new IllegalStateException("Missing bag");
            var player = FakePlayerFactory.getMinecraft(level);
            var home = head.offset(10, 0, 0);
            player.setRespawnPosition(level.dimension(), home, 37.0F, true, false);
            player.setPos(head.getX() + 0.5, head.getY(), head.getZ() + 1.5);
            if (level.isDay()) throw new IllegalStateException("World has not ticked into night");
            state.useWithoutItem(level, player, new BlockHitResult(Vec3.atCenterOf(head), Direction.UP, head, false));
            if (!player.isSleeping() || !player.getSleepingPos().filter(head::equals).isPresent()) throw new IllegalStateException("Did not sleep in bag");
            for (int phase = 0; phase < 2; phase++) {
                if (phase == 1) player.stopSleepInBed(true, true);
                if (!home.equals(player.getRespawnPosition()) || !level.dimension().equals(player.getRespawnDimension()) || player.getRespawnAngle() != 37.0F || !player.isRespawnForced()) throw new IllegalStateException("Respawn changed");
            }
            if (player.isSleeping()) throw new IllegalStateException("Did not wake");
            source.sendSuccess(() -> Component.literal("BAG_SLEEP_WAKE_HOME_OK"), false);
            return 1;
        }));
    }
}
