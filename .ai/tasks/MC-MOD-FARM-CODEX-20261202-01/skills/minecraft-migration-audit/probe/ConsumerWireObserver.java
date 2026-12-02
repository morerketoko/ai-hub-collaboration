package audit.hudmix;

import audit.probe.ConsumerHandshakeProbe;
import com.quickskin.mod.networking.payloads.ProtocolAckPayload;
import com.quickskin.mod.networking.payloads.ProtocolHelloPayload;
import dev.architectury.networking.NetworkManager;
import net.minecraft.network.protocol.common.custom.CustomPacketPayload;
import net.minecraft.server.level.ServerPlayer;
import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;

@Mixin(value=NetworkManager.class, remap=false)
public class ConsumerWireObserver {
    @Inject(method="sendToServer(Lnet/minecraft/network/protocol/common/custom/CustomPacketPayload;)V", at=@At("HEAD"), require=1)
    private static void outgoing(CustomPacketPayload payload, CallbackInfo info) {
        if (payload instanceof ProtocolHelloPayload) ConsumerHandshakeProbe.hello=true;
    }

    @Inject(method="sendToPlayer(Lnet/minecraft/server/level/ServerPlayer;Lnet/minecraft/network/protocol/common/custom/CustomPacketPayload;)V", at=@At("HEAD"), require=1)
    private static void reply(ServerPlayer player, CustomPacketPayload payload, CallbackInfo info) {
        if (ConsumerHandshakeProbe.hello && payload instanceof ProtocolAckPayload ack && ack.acknowledgement().accepted()) ConsumerHandshakeProbe.record(player,ack.acknowledgement().selectedVersion());
    }
}
