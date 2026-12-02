package audit.hudmix;

import audit.probe.FoodPreviewProbe;
import net.minecraft.world.entity.player.Player;
import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;
import squeek.appleskin.api.event.HUDOverlayEvent;
import squeek.appleskin.client.HUDOverlayHandler;

@Mixin(value=HUDOverlayHandler.class, remap=false)
public class FoodDrawObserver {
    @Inject(method="drawSaturationOverlay(Lsqueek/appleskin/api/event/HUDOverlayEvent$Saturation;Lnet/minecraft/world/entity/player/Player;FFI)V", at=@At("HEAD"), require=1)
    private static void observe(HUDOverlayEvent.Saturation event, Player player, float gained, float alpha, int update, CallbackInfo info) {
        FoodPreviewProbe.observe(player, event.saturationLevel, gained, alpha);
    }
}
