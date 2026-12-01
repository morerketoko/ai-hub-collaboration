package audit.probe;

import java.lang.reflect.Field;
import java.util.HashSet;
import java.util.Set;
import java.util.UUID;
import net.minecraft.commands.Commands;
import net.minecraft.core.BlockPos;
import net.minecraft.network.chat.Component;
import net.minecraft.server.level.ServerLevel;
import net.minecraft.world.entity.Mob;
import net.minecraft.world.entity.ai.goal.GoalSelector;
import net.minecraft.world.entity.ai.goal.MoveToBlockGoal;
import net.minecraft.world.entity.monster.ZombifiedPiglin;
import net.minecraft.world.phys.AABB;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.common.NeoForge;
import net.neoforged.neoforge.event.RegisterCommandsEvent;
import net.neoforged.neoforge.event.tick.ServerTickEvent;

@Mod("egg_goal_audit")
public final class EggGoalObserver {
    private ServerLevel level;
    private BlockPos egg;
    private int ticks;
    private final Set<UUID> equipped = new HashSet<>(), active = new HashSet<>(), tracking = new HashSet<>();
    private final Field selector, target;

    public EggGoalObserver() throws ReflectiveOperationException {
        selector = Mob.class.getDeclaredField("goalSelector");
        target = MoveToBlockGoal.class.getDeclaredField("blockPos");
        selector.setAccessible(true);
        target.setAccessible(true);
        NeoForge.EVENT_BUS.addListener(this::commands);
        NeoForge.EVENT_BUS.addListener(this::observe);
    }

    private void commands(RegisterCommandsEvent event) {
        event.getDispatcher().register(Commands.literal("egg_goal_arm").requires(source -> source.hasPermission(2)).executes(context -> {
            level = context.getSource().getLevel();
            egg = BlockPos.containing(context.getSource().getPosition());
            equipped.clear(); active.clear(); tracking.clear(); ticks = 0;
            return 1;
        }));
        event.getDispatcher().register(Commands.literal("egg_goal_report").requires(source -> source.hasPermission(2)).executes(context -> {
            context.getSource().sendSuccess(() -> Component.literal("EGG_GOAL ticks=" + ticks + " registered=" + equipped.size() + " running=" + active.size() + " targeted=" + tracking.size()), false);
            return 1;
        }));
    }

    private void observe(ServerTickEvent.Post event) {
        if (level == null || ticks >= 2400 || !level.tickRateManager().runsNormally()) return;
        ticks++;
        for (var pig : level.getEntitiesOfClass(ZombifiedPiglin.class, new AABB(egg).inflate(48), entity -> entity.getTags().contains("pw_new"))) {
            try {
                for (var wrapped : ((GoalSelector) selector.get(pig)).getAvailableGoals()) {
                    if (!wrapped.getGoal().getClass().getName().endsWith("Zombie$ZombieAttackTurtleEggGoal")) continue;
                    equipped.add(pig.getUUID());
                    if (!wrapped.isRunning()) continue;
                    active.add(pig.getUUID());
                    if (egg.equals(target.get(wrapped.getGoal()))) tracking.add(pig.getUUID());
                }
            } catch (IllegalAccessException failure) {
                throw new IllegalStateException(failure);
            }
        }
    }
}
