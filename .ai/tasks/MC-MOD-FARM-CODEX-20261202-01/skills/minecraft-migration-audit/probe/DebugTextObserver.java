package audit.hudmix;

import java.util.List;
import audit.probe.DebugInfoProbe;
import net.minecraft.client.Minecraft;
import net.minecraft.network.chat.Component;
import me.cominixo.betterf3.utils.DebugRenderer;
import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfoReturnable;

@Mixin(value=DebugRenderer.class, remap=false)
public class DebugTextObserver {
    @Inject(method="newText", at=@At("RETURN"), require=1)
    private static void observe(Minecraft client, boolean left, List<String> game, List<String> system, CallbackInfoReturnable<List<Component>> callback) {
        DebugInfoProbe.observe(client, left, callback.getReturnValue());
    }
}
