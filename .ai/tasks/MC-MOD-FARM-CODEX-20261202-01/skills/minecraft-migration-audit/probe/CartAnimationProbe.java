package audit.probe;

import java.nio.file.Path;
import java.util.Arrays;
import icy.betterhorses.net.ModEntities;
import icy.betterhorses.net.client.render.HorseCartGeoModel;
import icy.betterhorses.net.entity.HorseCartEntity;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.screens.TitleScreen;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.client.event.ClientTickEvent;
import net.neoforged.neoforge.common.NeoForge;

@Mod("cart_animation_audit")
public final class CartAnimationProbe {
    private int stage, ticks;
    public CartAnimationProbe() { NeoForge.EVENT_BUS.addListener(this::client); }

    private void track(HorseCartGeoModel model, HorseCartEntity cart, String clip, double[] expected) {
        var animation = model.getAnimation(cart, clip);
        var frames = Arrays.stream(animation.boneAnimations()).filter(bone -> bone.boneName().equals("top"))
            .findFirst().orElseThrow().rotationKeyFrames().xKeyframes();
        if (frames.size() != expected.length) throw new AssertionError("Unexpected keyframe count: " + frames.size());
        for (int index = 0; index < expected.length; index++) {
            double angle = Math.toDegrees(frames.get(index).endValue().get());
            if (!Double.isFinite(angle) || Math.abs(angle + expected[index]) > 0.01) throw new AssertionError("Unexpected rotation: " + angle);
        }
    }

    private void client(ClientTickEvent.Post event) {
        if (++ticks % 20 != 0) return;
        var client = Minecraft.getInstance();
        if (stage == 0 && ticks >= 80 && client.screen instanceof TitleScreen) {
            var world = Path.of(System.getenv("CART_ANIM_WORLD")).toAbsolutePath().normalize();
            if (!world.getFileName().toString().startsWith("trial-cartanim-") || !client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
            stage++;
            client.createWorldOpenFlows().openWorld(world.getFileName().toString(), client::stop);
        } else if (stage == 1 && client.player != null && client.screen == null) {
            stage++;
            var cart = ModEntities.HORSE_CART.create(client.level);
            var model = new HorseCartGeoModel();
            track(model, cart, "chest", new double[]{0,97.5,90,94});
            track(model, cart, "chest close", new double[]{90,0,2.5,-2});
            System.out.println("CART_LID_TRACKS_VERIFIED");
            client.level.disconnect(); client.disconnect(); client.stop();
        }
    }
}
