package audit.probe;

import net.minecraft.commands.Commands;
import net.minecraft.core.BlockPos;
import net.minecraft.network.chat.Component;
import net.minecraft.world.entity.monster.ZombifiedPiglin;
import net.minecraft.world.level.block.Blocks;
import net.minecraft.world.phys.AABB;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.common.NeoForge;
import net.neoforged.neoforge.event.RegisterCommandsEvent;

@Mod("pig_route_audit")
public final class PiglinRouteProbe {
    public PiglinRouteProbe() {
        NeoForge.EVENT_BUS.addListener(this::register);
    }

    private void register(RegisterCommandsEvent event) {
        event.getDispatcher().register(Commands.literal("pig_route_audit").requires(source -> source.hasPermission(2)).executes(context -> {
            var source = context.getSource();
            var level = source.getLevel();
            var origin = BlockPos.containing(source.getPosition());
            if (!level.getBlockState(origin).is(Blocks.SPAWNER)) return 0;
            var group = level.getEntitiesOfClass(ZombifiedPiglin.class, new AABB(origin).inflate(24), pig -> pig.getTags().contains("pw_new"));
            if (group.size() != 41) throw new IllegalStateException("Incomplete cohort");
            var targets = new int[][]{{2,-1,1},{3,0,1},{4,1,1},{5,1,1},{8,2,0}};
            for (int index = 0; index < targets.length; index++) {
                int[] offset = targets[index];
                var target = origin.offset(offset[0], offset[1], offset[2]);
                int exact = 0;
                int accepted = 0;
                for (var pig : group) {
                    var path = pig.getNavigation().createPath(target, 0);
                    if (path == null || !path.canReach()) continue;
                    accepted++;
                    if (path.getEndNode() != null && path.getEndNode().asBlockPos().equals(target)) exact++;
                }
                var message = "ROUTE_SAMPLE " + index + " accepted=" + accepted + " exact=" + exact;
                source.sendSuccess(() -> Component.literal(message), false);
            }
            return 1;
        }));
    }
}
