package audit.probe;

import java.util.HashSet;
import java.util.Set;
import java.util.UUID;
import net.minecraft.commands.Commands;
import net.minecraft.core.BlockPos;
import net.minecraft.network.chat.Component;
import net.minecraft.server.level.ServerLevel;
import net.minecraft.world.entity.MobSpawnType;
import net.minecraft.world.entity.monster.ZombifiedPiglin;
import net.minecraft.world.level.Level;
import net.minecraft.world.level.block.Blocks;
import net.minecraft.world.phys.AABB;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.common.NeoForge;
import net.neoforged.neoforge.common.util.FakePlayerFactory;
import net.neoforged.neoforge.event.RegisterCommandsEvent;
import net.neoforged.neoforge.event.entity.EntityJoinLevelEvent;
import net.neoforged.neoforge.event.entity.living.FinalizeSpawnEvent;
import net.neoforged.neoforge.event.entity.living.LivingDeathEvent;

@Mod("fresh_spawner_audit")
public final class FreshSpawnerProbe {
    private ServerLevel nether;
    private BlockPos origin;
    private final Set<UUID> prepared = new HashSet<>(), joined = new HashSet<>(), crossed = new HashSet<>(), died = new HashSet<>();

    public FreshSpawnerProbe() {
        NeoForge.EVENT_BUS.addListener(this::register);
        NeoForge.EVENT_BUS.addListener(this::spawn);
        NeoForge.EVENT_BUS.addListener(this::join);
        NeoForge.EVENT_BUS.addListener(this::death);
    }

    private void spawn(FinalizeSpawnEvent event) {
        if (nether == null || event.getLevel() != nether || !(event.getEntity() instanceof ZombifiedPiglin) || event.getSpawnType() != MobSpawnType.SPAWNER) return;
        var spawner = event.getSpawner();
        if (spawner != null && spawner.left().filter(block -> origin.equals(block.getBlockPos())).isPresent()) prepared.add(event.getEntity().getUUID());
    }

    private void join(EntityJoinLevelEvent event) {
        var id = event.getEntity().getUUID();
        if (event.getLevel() == nether && prepared.contains(id)) joined.add(id);
        if (event.getLevel().dimension() == Level.OVERWORLD && joined.contains(id)) crossed.add(id);
    }

    private void death(LivingDeathEvent event) {
        var entity = event.getEntity();
        if (entity.level().dimension() == Level.OVERWORLD && crossed.contains(entity.getUUID())) died.add(entity.getUUID());
    }

    private void register(RegisterCommandsEvent event) {
        event.getDispatcher().register(Commands.literal("fresh_spawner_arm").requires(source -> source.hasPermission(2)).executes(context -> {
            var level = context.getSource().getLevel();
            var pos = BlockPos.containing(context.getSource().getPosition());
            if (nether != null || level.dimension() != Level.NETHER || !level.getBlockState(pos).is(Blocks.SPAWNER)) return 0;
            for (var dimension : level.getServer().getAllLevels()) {
                for (var entity : dimension.getAllEntities()) {
                    if (entity instanceof ZombifiedPiglin && entity.getTags().contains("pw_new")) entity.discard();
                }
            }
            var player = FakePlayerFactory.getMinecraft(level);
            player.setPos(pos.getX()+0.5, pos.getY()+12, pos.getZ()+0.5);
            nether = level; origin = pos;
            level.players().add(player);
            if (!level.players().contains(player)) throw new IllegalStateException("Unexpected activation setup");
            int present = level.getEntitiesOfClass(ZombifiedPiglin.class, new AABB(pos).inflate(8)).size();
            context.getSource().sendSuccess(() -> Component.literal("PREEXISTING_NEAR_SPAWNER="+present), false);
            context.getSource().sendSuccess(() -> Component.literal("FRESH_SPAWNER_ARMED"), false);
            return 1;
        }));
        event.getDispatcher().register(Commands.literal("fresh_spawner_report").requires(source -> source.hasPermission(2)).executes(context -> {
            context.getSource().sendSuccess(() -> Component.literal("FRESH_COUNTS prepared="+prepared.size()+" joined="+joined.size()+" crossed="+crossed.size()+" died="+died.size()), false);
            return 1;
        }));
    }
}
