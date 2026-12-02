package audit.probe;

import java.nio.ByteOrder;
import java.nio.file.Path;
import java.util.EnumSet;
import ca.fxco.moreculling.MoreCulling;
import ca.fxco.moreculling.config.option.LeavesCullingMode;
import com.mojang.blaze3d.vertex.*;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.screens.TitleScreen;
import net.minecraft.core.BlockPos;
import net.minecraft.core.Direction;
import net.minecraft.util.RandomSource;
import net.minecraft.world.level.block.Blocks;
import net.minecraft.client.renderer.texture.OverlayTexture;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.client.event.ClientTickEvent;
import net.neoforged.neoforge.common.NeoForge;

@Mod("leaf_mesh_audit")
public final class LeafMeshProbe {
    private final Path world = Path.of(System.getenv("LEAF_TEST_WORLD")).toAbsolutePath().normalize();
    private int ticks, stage;
    public LeafMeshProbe() { NeoForge.EVENT_BUS.addListener(this::tick); }

    private EnumSet<Direction> faces(Minecraft client, BlockPos pos) {
        var directions = EnumSet.noneOf(Direction.class);
        var state = client.level.getBlockState(pos);
        var renderer = client.getBlockRenderer();
        try (var bytes = new ByteBufferBuilder(8192)) {
            var buffer = new BufferBuilder(bytes, VertexFormat.Mode.QUADS, DefaultVertexFormat.BLOCK);
            renderer.getModelRenderer().tesselateBlock(client.level, renderer.getBlockModel(state), state, pos, new PoseStack(), buffer, true, RandomSource.create(42), 42L, OverlayTexture.NO_OVERLAY);
            try (var mesh = buffer.buildOrThrow()) {
                var vertices = mesh.vertexBuffer().order(ByteOrder.nativeOrder());
                int size = DefaultVertexFormat.BLOCK.getVertexSize();
                for (int start = 0; start < mesh.drawState().vertexCount(); start += 4) {
                    var plane = EnumSet.allOf(Direction.class);
                    for (var direction : Direction.values()) {
                        int axis = switch (direction.getAxis()) { case X -> 0; case Y -> 1; case Z -> 2; };
                        int target = direction.getAxisDirection() == Direction.AxisDirection.POSITIVE ? 1 : 0;
                        for (int index = 0; index < 4; index++) if (Math.abs(vertices.getFloat((start + index) * size + 4 * axis) - target) > .001) plane.remove(direction);
                    }
                    if (plane.size() != 1 || !directions.add(plane.iterator().next())) throw new IllegalStateException("Unexpected quad");
                }
            }
        }
        return directions;
    }

    private void check(Minecraft client) {
        var config = MoreCulling.CONFIG;
        var original = config.leavesCullingMode;
        var pos = new BlockPos(client.player.getBlockX(), client.level.getMaxBuildHeight()-12, client.player.getBlockZ());
        var leaves = Blocks.OAK_LEAVES.defaultBlockState();
        if (!client.level.isEmptyBlock(pos)) throw new IllegalStateException("Occupied center");
        for (var direction : Direction.values()) if (!client.level.isEmptyBlock(pos.relative(direction))) throw new IllegalStateException("Occupied neighbor");
        var all = EnumSet.allOf(Direction.class);
        var exposed = EnumSet.complementOf(EnumSet.of(Direction.EAST, Direction.UP));
        try {
            client.level.setBlock(pos, leaves, 2); client.level.setBlock(pos.east(), leaves, 2); client.level.setBlock(pos.above(), leaves, 2);
            for (var mode : new LeavesCullingMode[]{LeavesCullingMode.DEFAULT, LeavesCullingMode.FAST, LeavesCullingMode.DEFAULT}) {
                config.leavesCullingMode = mode;
                if (!faces(client, pos).equals(mode == LeavesCullingMode.FAST ? exposed : all)) throw new IllegalStateException("Wrong leaf mesh: " + mode);
            }
        } finally {
            config.leavesCullingMode = original;
            for (var block : new BlockPos[]{pos, pos.east(), pos.above()}) client.level.setBlock(block, Blocks.AIR.defaultBlockState(), 2);
        }
    }

    private void tick(ClientTickEvent.Post event) {
        if (++ticks % 30 != 0) return;
        var client = Minecraft.getInstance();
        if (stage == 0 && client.screen instanceof TitleScreen) {
            if (!world.getFileName().toString().startsWith("trial-leafmesh-") || !client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
            stage++; client.createWorldOpenFlows().openWorld(world.getFileName().toString(), client::stop);
        } else if (stage == 1 && client.player != null && client.screen == null) {
            check(client); stage++; System.out.println("LEAF_MESH_6_4_6"); client.level.disconnect(); client.disconnect(); client.stop();
        }
    }
}
