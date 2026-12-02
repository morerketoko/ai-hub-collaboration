package audit.probe;

import com.sun.jna.Function;
import com.sun.jna.NativeLibrary;
import com.sun.jna.Pointer;
import java.nio.file.Files;
import java.nio.file.Path;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.components.EditBox;
import net.minecraft.client.gui.screens.Screen;
import net.minecraft.client.gui.screens.TitleScreen;
import net.minecraft.network.chat.Component;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.client.event.ClientTickEvent;
import net.neoforged.neoforge.common.NeoForge;
import org.lwjgl.glfw.GLFWNativeWin32;

@Mod("ime_focus_audit")
public final class ImeFocusProbe {
    private final Path world=Path.of(System.getenv("IME_TEST_WORLD")).toAbsolutePath().normalize();
    private final NativeLibrary imm=NativeLibrary.getInstance("imm32");
    private int ticks, stage, stable;
    private boolean chinese;
    public ImeFocusProbe() { NeoForge.EVENT_BUS.addListener(this::tick); }

    private static final class InputScreen extends Screen {
        private EditBox field;
        InputScreen() { super(Component.literal("IME test")); }
        @Override protected void init() {
            field=addRenderableWidget(new EditBox(font,10,10,120,20,Component.literal("Test input")));
            setInitialFocus(field);
        }
        @Override public boolean isPauseScreen() { return false; }
    }

    private boolean associated(Minecraft client) {
        var window=new Pointer(GLFWNativeWin32.glfwGetWin32Window(client.getWindow().getWindow()));
        var handle=imm.getFunction("ImmGetContext",Function.ALT_CONVENTION).invokePointer(new Object[]{window});
        if (handle==null) return false;
        if (imm.getFunction("ImmReleaseContext",Function.ALT_CONVENTION).invokeInt(new Object[]{window,handle})==0) throw new IllegalStateException("Context release failed");
        return true;
    }

    private void tick(ClientTickEvent.Post event) {
        var client=Minecraft.getInstance();
        if (stage==0 && ++ticks>=60 && client.screen instanceof TitleScreen) {
            if (!world.getFileName().toString().startsWith("trial-imefocus-") || !client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
            stage++; client.createWorldOpenFlows().openWorld(world.getFileName().toString(),client::stop); return;
        }
        if (stage==0 || stage>3 || client.player==null) return;
        boolean editing=stage==2;
        if (editing ? !(client.screen instanceof InputScreen form && form.field!=null && form.field.isFocused()) : client.screen!=null) { stable=0; return; }
        if (associated(client)!=editing) { stable=0; return; }
        if (++stable<20) return;
        stable=0;
        if (stage==1) { stage++; client.setScreen(new InputScreen()); }
        else if (stage==2) {
            var layout=NativeLibrary.getInstance("user32").getFunction("GetKeyboardLayout",Function.ALT_CONVENTION).invokePointer(new Object[]{0});
            chinese=(Pointer.nativeValue(layout)&1023)==4; stage++; client.setScreen(null);
        } else {
            try { Files.writeString(Path.of(System.getenv("IME_TEST_RESULT")),chinese ? "Chinese layout" : "Other layout"); }
            catch (java.io.IOException error) { throw new IllegalStateException(error); }
            stage++; System.out.println("IME_CONTEXT_ROUND_TRIP"); client.level.disconnect(); client.disconnect(); client.stop();
        }
    }
}
