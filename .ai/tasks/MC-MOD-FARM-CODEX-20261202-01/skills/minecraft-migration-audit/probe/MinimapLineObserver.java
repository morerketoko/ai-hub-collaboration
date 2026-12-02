package audit.hudmix;

import audit.probe.MinimapPositionProbe;
import java.util.List;
import net.minecraft.core.BlockPos;
import net.minecraft.network.chat.Component;
import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfoReturnable;
import xaero.hud.minimap.info.BuiltInInfoDisplays;
import xaero.hud.minimap.info.InfoDisplay;
import xaero.hud.minimap.info.render.compile.InfoDisplayCompiler;
import xaero.hud.minimap.module.MinimapSession;

@Mixin(value=InfoDisplayCompiler.class, remap=false)
public class MinimapLineObserver {
    @Inject(method="compile", at=@At("RETURN"))
    private void observe(InfoDisplay<?> display, MinimapSession session, int width, BlockPos pos, CallbackInfoReturnable<List<Component>> result) {
        if (display == BuiltInInfoDisplays.COORDINATES) MinimapPositionProbe.observe(pos, result.getReturnValue());
    }
}
