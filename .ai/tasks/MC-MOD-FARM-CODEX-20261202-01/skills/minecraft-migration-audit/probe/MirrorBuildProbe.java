package audit.probe;

import java.nio.file.Path;
import java.util.UUID;
import neoforge.nl.requios.effortlessbuilding.buildmode.BuildModeEnum;
import neoforge.nl.requios.effortlessbuilding.buildmode.BuildSettings.ReplaceMode;
import neoforge.nl.requios.effortlessbuilding.buildmode.ModeOptions.ActionEnum;
import neoforge.nl.requios.effortlessbuilding.modifier.MirrorModifier;
import neoforge.nl.requios.effortlessbuilding.modifier.ModifierServerStorage;
import neoforge.nl.requios.effortlessbuilding.network.PlaceBuildModePacket;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.screens.TitleScreen;
import net.minecraft.core.BlockPos;
import net.minecraft.core.Direction;
import net.minecraft.world.InteractionHand;
import net.minecraft.world.item.ItemStack;
import net.minecraft.world.item.Items;
import net.minecraft.world.level.GameType;
import net.minecraft.world.level.block.Blocks;
import net.minecraft.world.level.storage.LevelResource;
import net.minecraft.world.phys.Vec3;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.client.event.ClientTickEvent;
import net.neoforged.neoforge.common.NeoForge;
import net.neoforged.neoforge.event.tick.ServerTickEvent;
import net.neoforged.neoforge.network.PacketDistributor;

@Mod("mirror_build_audit")
public final class MirrorBuildProbe {
    private final Path world = Path.of(System.getenv("MIRROR_TEST_WORLD")).toAbsolutePath().normalize();
    private volatile UUID owner;
    private volatile int phase;
    private BlockPos center;
    private MirrorModifier mirror;
    private int ticks, stage;
    public MirrorBuildProbe() { NeoForge.EVENT_BUS.addListener(this::server); NeoForge.EVENT_BUS.addListener(this::client); }

    private void server(ServerTickEvent.Post event) {
        if (owner == null || phase == 5) return;
        var server = event.getServer();
        if (!server.getWorldPath(LevelResource.ROOT).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
        var player = server.getPlayerList().getPlayer(owner);
        if (player == null) return;
        var level = player.serverLevel();
        if (phase == 0) {
            center = new BlockPos(player.getBlockX(), level.getMaxBuildHeight()-14, player.getBlockZ());
            for (int dx=-2; dx<=2; dx++) for (int dz=-2; dz<=2; dz++) for (int dy=-1; dy<=2; dy++) if (!level.isEmptyBlock(center.offset(dx,dy,dz))) throw new IllegalStateException("Occupied station");
            for (int dx=-2; dx<=2; dx++) for (int dz=-2; dz<=2; dz++) level.setBlockAndUpdate(center.offset(dx,-1,dz), Blocks.STONE.defaultBlockState());
            player.setGameMode(GameType.CREATIVE); player.teleportTo(level, center.getX()+.5, center.getY(), center.getZ()+2.5, 180, 35);
            player.setItemInHand(InteractionHand.MAIN_HAND, new ItemStack(Items.GOLD_BLOCK, 8));
            var modifiers = ModifierServerStorage.getModifiers(owner);
            if (!modifiers.getModifiers().isEmpty()) throw new IllegalStateException("Existing modifiers");
            mirror = new MirrorModifier(); mirror.originX = center.getX()+.5; mirror.originY = center.getY()+.5; mirror.originZ = center.getZ()+.5;
            mirror.mirrorX = true; mirror.mirrorY = false; mirror.mirrorZ = false; mirror.size = 8; mirror.setDimension(level.dimension().location().toString()); mirror.setEnabled(false); modifiers.addModifier(mirror); phase=1;
        } else if (phase == 2 && level.getBlockState(center.east()).is(Blocks.GOLD_BLOCK)) {
            if (!level.isEmptyBlock(center.west())) throw new IllegalStateException("Disabled mirror placed a block");
            mirror.setEnabled(true); phase=3;
        } else if (phase == 4 && level.getBlockState(center.east().north()).is(Blocks.GOLD_BLOCK) && level.getBlockState(center.west().north()).is(Blocks.GOLD_BLOCK)) {
            if (!level.isEmptyBlock(center.north()) || !level.isEmptyBlock(center.west())) throw new IllegalStateException("Unexpected placement");
            ModifierServerStorage.getModifiers(owner).clearModifiers(); phase=5;
        }
    }

    private void client(ClientTickEvent.Post event) {
        if (++ticks % 10 != 0) return;
        var client = Minecraft.getInstance();
        if (stage == 0 && client.screen instanceof TitleScreen) {
            if (!world.getFileName().toString().startsWith("trial-mirror-") || !client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
            stage++; client.createWorldOpenFlows().openWorld(world.getFileName().toString(), client::stop); return;
        }
        if (stage != 1 || client.player == null || client.screen != null) return;
        owner = client.player.getUUID();
        if ((phase == 1 || phase == 3) && client.player.getMainHandItem().is(Items.GOLD_BLOCK)) {
            var pos = phase == 1 ? center.east() : center.east().north(); phase++;
            PacketDistributor.sendToServer(new PlaceBuildModePacket(BuildModeEnum.SINGLE, pos,pos,pos,Direction.UP,Vec3.atBottomCenterOf(pos),ActionEnum.FULL,ActionEnum.CUBE_FULL,ActionEnum.SHORT_EDGE,ActionEnum.CIRCLE_START_CENTER,ReplaceMode.ONLY_AIR,true));
        } else if (phase == 5 && client.level.getBlockState(center.east().north()).is(Blocks.GOLD_BLOCK) && client.level.getBlockState(center.west().north()).is(Blocks.GOLD_BLOCK)) {
            stage++; System.out.println("MIRROR_OFF_ON_VERIFIED"); client.level.disconnect(); client.disconnect(); client.stop();
        }
    }
}
