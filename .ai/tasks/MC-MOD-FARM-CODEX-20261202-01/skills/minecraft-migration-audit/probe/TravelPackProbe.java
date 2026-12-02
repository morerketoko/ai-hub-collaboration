package audit.probe;

import java.nio.file.Path;
import java.util.UUID;
import com.tiviacz.travelersbackpack.capability.AttachmentUtils;
import com.tiviacz.travelersbackpack.init.ModItems;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.screens.TitleScreen;
import net.minecraft.server.MinecraftServer;
import net.minecraft.server.level.ServerPlayer;
import net.minecraft.world.item.ItemStack;
import net.minecraft.world.item.Items;
import net.minecraft.world.level.storage.LevelResource;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.client.event.ClientTickEvent;
import net.neoforged.neoforge.common.NeoForge;
import net.neoforged.neoforge.event.tick.ServerTickEvent;
import top.theillusivec4.curios.api.CuriosApi;

@Mod("travel_pack_audit")
public final class TravelPackProbe {
    private final Path world = Path.of(System.getenv("PACK_TEST_WORLD")).toAbsolutePath().normalize();
    private volatile UUID owner;
    private volatile int phase;
    private MinecraftServer first;
    private int ticks, stage, slotCount;

    public TravelPackProbe() {
        NeoForge.EVENT_BUS.addListener(this::client);
        NeoForge.EVENT_BUS.addListener(this::server);
    }

    private void contents(ServerPlayer player, boolean write) {
        if (!AttachmentUtils.getWearingBackpack(player).is(ModItems.STANDARD_TRAVELERS_BACKPACK.get())) throw new IllegalStateException("Wrong equipped pack");
        var storage = AttachmentUtils.getBackpackWrapper(player, AttachmentUtils.STORAGE_ONLY.get()).getStorage();
        if (write) {
            slotCount = storage.getSlots();
            if (slotCount < 3) throw new IllegalStateException("Missing storage");
            for (int index = 0; index < slotCount; index++) if (!storage.getStackInSlot(index).isEmpty()) throw new IllegalStateException("Not empty");
            if (!storage.insertItem(0, new ItemStack(Items.AMETHYST_SHARD, 7), false).isEmpty() || !storage.insertItem(slotCount - 1, new ItemStack(Items.BRICK, 13), false).isEmpty()) throw new IllegalStateException("Storage rejected items");
        }
        if (storage.getSlots() != slotCount) throw new IllegalStateException("Capacity changed");
        for (int index = 0; index < slotCount; index++) {
            var stack = storage.getStackInSlot(index);
            boolean valid = index == 0 ? stack.is(Items.AMETHYST_SHARD) && stack.getCount() == 7 : index == slotCount - 1 ? stack.is(Items.BRICK) && stack.getCount() == 13 : stack.isEmpty();
            if (!valid) throw new IllegalStateException("Inventory mismatch");
        }
    }

    private void server(ServerTickEvent.Post event) {
        if (owner == null || (phase != 0 && phase != 2)) return;
        var server = event.getServer();
        if (!server.getWorldPath(LevelResource.ROOT).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
        var player = server.getPlayerList().getPlayer(owner);
        if (player == null) return;
        var back = CuriosApi.getCuriosInventory(player).orElseThrow().getStacksHandler("back").orElseThrow().getStacks();
        if (phase == 0) {
            first = server;
            var pack = new ItemStack(ModItems.STANDARD_TRAVELERS_BACKPACK.get());
            if (!back.getStackInSlot(0).isEmpty() || AttachmentUtils.isWearingBackpack(player) || !back.isItemValid(0, pack) || !back.insertItem(0, pack, false).isEmpty()) throw new IllegalStateException("Equip failed");
            contents(player, true); phase = 1;
        } else if (server != first) {
            if (!back.getStackInSlot(0).is(ModItems.STANDARD_TRAVELERS_BACKPACK.get())) throw new IllegalStateException("Equipment not restored");
            contents(player, false); phase = 3;
        }
    }

    private void client(ClientTickEvent.Post event) {
        if (++ticks % 20 != 0) return;
        var client = Minecraft.getInstance();
        if ((stage == 0 || stage == 2) && ticks >= 80 && client.screen instanceof TitleScreen) {
            if (!world.getFileName().toString().startsWith("trial-travelpack-") || !client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
            if (stage == 2) phase = 2;
            stage++;
            client.createWorldOpenFlows().openWorld(world.getFileName().toString(), client::stop);
        } else if (stage == 1 && client.player != null && client.screen == null) {
            owner = client.player.getUUID();
            if (phase == 1) { stage++; client.level.disconnect(); client.disconnect(); client.setScreen(new TitleScreen()); }
        } else if (stage == 3 && phase == 3 && client.player != null && client.screen == null) {
            stage++; System.out.println("PACK_RESTART_VERIFIED"); client.level.disconnect(); client.disconnect(); client.stop();
        }
    }
}
