package audit.probe;

import java.util.HashSet;
import java.util.Set;
import java.util.UUID;
import net.minecraft.commands.Commands;
import net.minecraft.core.BlockPos;
import net.minecraft.network.chat.Component;
import net.minecraft.server.level.ServerLevel;
import net.minecraft.world.entity.MobSpawnType;
import net.minecraft.world.entity.monster.Skeleton;
import net.minecraft.world.item.Items;
import net.minecraft.world.level.block.Blocks;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.common.NeoForge;
import net.neoforged.neoforge.common.util.FakePlayerFactory;
import net.neoforged.neoforge.event.RegisterCommandsEvent;
import net.neoforged.neoforge.event.entity.EntityJoinLevelEvent;
import net.neoforged.neoforge.event.entity.living.FinalizeSpawnEvent;
import net.neoforged.neoforge.event.entity.living.LivingDropsEvent;

@Mod("bone_spawn_audit")
public final class BoneSpawnerProbe {
    private ServerLevel level;
    private BlockPos pos;
    private final Set<UUID> prepared = new HashSet<>(), spawned = new HashSet<>(), dropped = new HashSet<>();
    private int bones, arrows;

    public BoneSpawnerProbe() {
        NeoForge.EVENT_BUS.addListener(this::commands);
        NeoForge.EVENT_BUS.addListener(this::spawn);
        NeoForge.EVENT_BUS.addListener(this::join);
        NeoForge.EVENT_BUS.addListener(this::drops);
    }

    private void commands(RegisterCommandsEvent event) {
        event.getDispatcher().register(Commands.literal("bone_spawn_arm").requires(source -> source.hasPermission(2)).executes(context -> {
            var source = context.getSource();
            if (level != null) return 0;
            pos = BlockPos.containing(source.getPosition());
            if (!source.getLevel().getBlockState(pos).is(Blocks.SPAWNER)) return 0;
            level = source.getLevel();
            var player = FakePlayerFactory.getMinecraft(level);
            player.setPos(pos.getX()+0.5,pos.getY()+10,pos.getZ()+0.5);
            level.players().add(player);
            source.sendSuccess(() -> Component.literal("BONE_ARMED"),false);
            return 1;
        }));
        event.getDispatcher().register(Commands.literal("bone_spawn_report").requires(source -> source.hasPermission(2)).executes(context -> {
            context.getSource().sendSuccess(() -> Component.literal("BONE_TRACE spawned="+spawned.size()+" dropEvents="+dropped.size()+" bones="+bones+" arrows="+arrows),false);
            return 1;
        }));
    }

    private void spawn(FinalizeSpawnEvent event) {
        if (event.getLevel()!=level || !(event.getEntity() instanceof Skeleton) || event.getSpawnType()!=MobSpawnType.SPAWNER) return;
        var spawner=event.getSpawner();
        if (spawner!=null && spawner.left().filter(block -> pos.equals(block.getBlockPos())).isPresent()) prepared.add(event.getEntity().getUUID());
    }
    private void join(EntityJoinLevelEvent event) {
        if (event.getLevel()==level && prepared.contains(event.getEntity().getUUID())) spawned.add(event.getEntity().getUUID());
    }
    private void drops(LivingDropsEvent event) {
        var id=event.getEntity().getUUID();
        if (!spawned.contains(id) || !dropped.add(id)) return;
        for (var entity : event.getDrops()) {
            var stack=entity.getItem();
            if (stack.is(Items.BONE)) bones+=stack.getCount();
            if (stack.is(Items.ARROW)) arrows+=stack.getCount();
        }
    }
}
