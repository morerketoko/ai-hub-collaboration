package audit.probe;

import java.lang.reflect.Field;
import java.nio.file.Path;
import java.util.Queue;
import me.flashyreese.mods.sodiumextra.client.SodiumExtraClientMod;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.screens.TitleScreen;
import net.minecraft.client.particle.ParticleEngine;
import net.minecraft.core.particles.ParticleTypes;
import net.minecraft.world.level.block.Blocks;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.client.event.ClientTickEvent;
import net.neoforged.neoforge.common.NeoForge;

@Mod("break_particle_audit")
public final class BreakParticleProbe {
    private final Path world = Path.of(System.getenv("BREAKFX_WORLD")).toAbsolutePath().normalize();
    private final Field pending;
    private int stage, ticks;

    public BreakParticleProbe() throws ReflectiveOperationException {
        pending = ParticleEngine.class.getDeclaredField("particlesToAdd");
        pending.setAccessible(true);
        NeoForge.EVENT_BUS.addListener(this::tick);
    }

    private void check(Minecraft client) throws IllegalAccessException {
        var options = SodiumExtraClientMod.options().particleSettings;
        var queue = (Queue<?>) pending.get(client.particleEngine);
        boolean original = options.blockBreak;
        if (!options.particles) throw new IllegalStateException("Global particles disabled");
        var pos = client.player.blockPosition();
        try {
            for (boolean enabled : new boolean[]{true, false, true}) {
                options.blockBreak = enabled;
                int before = queue.size();
                client.particleEngine.destroy(pos, Blocks.STONE.defaultBlockState());
                int delta = queue.size() - before;
                if (delta != (enabled ? 64 : 0)) throw new IllegalStateException("Unexpected stone fragment count: " + delta);
                int next = queue.size();
                var flame = client.particleEngine.createParticle(ParticleTypes.FLAME, pos.getX(), pos.getY(), pos.getZ(), 0, 0, 0);
                if (flame == null || !queue.contains(flame) || queue.size() != next + 1) throw new IllegalStateException("Independent particle control failed");
            }
        } finally { options.blockBreak = original; }
    }

    private void tick(ClientTickEvent.Post event) {
        if (++ticks % 30 != 0) return;
        var client = Minecraft.getInstance();
        if (stage == 0 && client.screen instanceof TitleScreen) {
            if (!world.getFileName().toString().startsWith("trial-breakfx-") || !client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
            stage++; client.createWorldOpenFlows().openWorld(world.getFileName().toString(), client::stop);
        } else if (stage == 1 && client.player != null && client.screen == null) {
            try { check(client); } catch (IllegalAccessException error) { throw new IllegalStateException(error); }
            stage++; System.out.println("BREAK_PARTICLES_64_0_64"); client.level.disconnect(); client.disconnect(); client.stop();
        }
    }
}
