package audit.probe;

import java.nio.file.Path;
import java.util.UUID;
import com.mojang.blaze3d.platform.NativeImage;
import com.quickskin.mod.client.services.PlayerAppearanceService;
import com.quickskin.mod.common.data.PlayerAppearance;
import com.quickskin.mod.common.data.PlayerAppearanceRepository;
import com.quickskin.mod.platform.MinecraftTextures;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.screens.TitleScreen;
import net.minecraft.client.renderer.texture.DynamicTexture;
import net.minecraft.resources.ResourceLocation;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.client.event.ClientTickEvent;
import net.neoforged.neoforge.common.NeoForge;

@Mod("skin_switch_audit")
public final class SkinSwitchProbe {
    private int ticks, stage;
    public SkinSwitchProbe() { NeoForge.EVENT_BUS.addListener(this::client); }

    private ResourceLocation texture(Minecraft client, String name, int color) {
        var image = new NativeImage(64,64,false);
        image.fillRect(0,0,64,64,color);
        return client.getTextureManager().register(name,new DynamicTexture(image));
    }

    private void verify(Minecraft client) {
        var repository = PlayerAppearanceRepository.getInstance();
        var service = PlayerAppearanceService.getInstance();
        var subject = UUID.randomUUID();
        if (service.getSkinLocation(subject) != null) throw new AssertionError("Expected empty baseline");
        int[] colors = {0xff163bd4,0xffbc7912};
        var textures = new ResourceLocation[]{texture(client,"skin_audit_a",colors[0]),texture(client,"skin_audit_b",colors[1])};
        try (var readback = new NativeImage(64,64,false)) {
            for (int index : new int[]{0,1,0}) {
                var appearance = new PlayerAppearance(subject,"audit_"+index,null,"default");
                appearance.setSkinLocation(MinecraftTextures.reference(textures[index]));
                repository.setAppearance(appearance);
                var actual = service.getSkinLocation(subject);
                if (!textures[index].equals(actual)) throw new AssertionError("Wrong skin reference");
                client.getTextureManager().getTexture(actual).bind();
                readback.downloadTexture(0,false);
                if (readback.getPixelRGBA(8,8) != colors[index]) throw new AssertionError("Wrong rendered texture data");
            }
        } finally {
            repository.removeAppearance(subject);
            for (var location : textures) client.getTextureManager().release(location);
        }
        if (service.getSkinLocation(subject) != null) throw new AssertionError("Override still active");
    }

    private void client(ClientTickEvent.Post event) {
        if (++ticks % 20 != 0) return;
        var client = Minecraft.getInstance();
        if (stage == 0 && ticks >= 80 && client.screen instanceof TitleScreen) {
            var world = Path.of(System.getenv("SKIN_SWITCH_WORLD")).toAbsolutePath().normalize();
            if (!world.getFileName().toString().startsWith("trial-skinswitch-") || !client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
            stage++;
            client.createWorldOpenFlows().openWorld(world.getFileName().toString(), client::stop);
        } else if (stage == 1 && client.player != null && client.screen == null) {
            stage++;
            verify(client);
            System.out.println("SYNTHETIC_SKIN_ROUND_TRIP");
            client.level.disconnect(); client.disconnect(); client.stop();
        }
    }
}
