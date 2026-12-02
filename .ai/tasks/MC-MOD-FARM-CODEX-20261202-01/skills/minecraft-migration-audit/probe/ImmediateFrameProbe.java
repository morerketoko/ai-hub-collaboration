package audit.probe;

import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Arrays;
import java.util.zip.CRC32;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.GuiGraphics;
import net.minecraft.client.gui.screens.Screen;
import net.minecraft.client.gui.screens.TitleScreen;
import net.minecraft.network.chat.Component;
import net.neoforged.fml.ModList;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.client.event.ClientTickEvent;
import net.neoforged.neoforge.common.NeoForge;
import org.lwjgl.opengl.GL11;
import org.lwjgl.opengl.GL30;
import org.lwjgl.system.MemoryUtil;

@Mod("immediate_frame_audit")
public final class ImmediateFrameProbe {
    private final Path world = Path.of(System.getenv("IMMEDIATE_WORLD")).toAbsolutePath().normalize();
    private int stage, ticks;
    private final class Scene extends Screen {
        private final long[] intervals = new long[120], draws = new long[120];
        private long last;
        private int frame;
        private Scene() { super(Component.literal("GUI frame test")); }
        @Override public void render(GuiGraphics graphics, int mouseX, int mouseY, float partial) {
            long now = System.nanoTime();
            graphics.fill(0,0,width,height,0xff172b39);
            for (int row=0; row<24; row++) for (int col=0; col<32; col++) {
                int color = ((col+row)%2==0) ? 0xff2070a0 : 0xffd09030;
                graphics.fill(col*width/32,row*height/24,(col+1)*width/32,(row+1)*height/24,color);
            }
            graphics.flush(); GL11.glFinish();
            if (frame>=60 && frame<180) { intervals[frame-60]=now-last; draws[frame-60]=System.nanoTime()-now; }
            last=now;
            if (++frame!=180) return;
            var target=minecraft.getMainRenderTarget();
            int previous=GL11.glGetInteger(GL30.GL_READ_FRAMEBUFFER_BINDING);
            var pixels=MemoryUtil.memAlloc(Math.multiplyExact(4,Math.multiplyExact(target.viewWidth,target.viewHeight)));
            try {
                GL30.glBindFramebuffer(GL30.GL_READ_FRAMEBUFFER,target.frameBufferId);
                GL11.glReadPixels(0,0,target.viewWidth,target.viewHeight,GL11.GL_RGBA,GL11.GL_UNSIGNED_BYTE,pixels);
                int blue=0, orange=0;
                for (int offset=0;offset<pixels.limit();offset+=4) {
                    if ((pixels.get(offset)&255)==32 && (pixels.get(offset+1)&255)==112 && (pixels.get(offset+2)&255)==160) blue++;
                    if ((pixels.get(offset)&255)==208 && (pixels.get(offset+1)&255)==144 && (pixels.get(offset+2)&255)==48) orange++;
                }
                if (Math.min(blue,orange)<target.viewWidth*target.viewHeight*.40) throw new IllegalStateException("Test pattern missing");
                var crc=new CRC32(); crc.update(pixels); Arrays.sort(intervals); Arrays.sort(draws);
                Files.writeString(Path.of(System.getenv("IMMEDIATE_METRICS")),"["+target.viewWidth+","+target.viewHeight+","+crc.getValue()+","+intervals[59]/1e6+","+intervals[113]/1e6+","+draws[59]/1e6+"]");
            } catch (java.io.IOException error) { throw new IllegalStateException(error); }
            finally { GL30.glBindFramebuffer(GL30.GL_READ_FRAMEBUFFER,previous); MemoryUtil.memFree(pixels); }
            stage=2;
        }
    }
    public ImmediateFrameProbe() { NeoForge.EVENT_BUS.addListener(this::tick); }
    private void tick(ClientTickEvent.Post event) {
        var client=Minecraft.getInstance();
        if (stage==0 && ++ticks>80 && client.screen instanceof TitleScreen) {
            if (ModList.get().isLoaded("immediatelyfast")!=Boolean.parseBoolean(System.getenv("IMMEDIATE_ENABLED"))) throw new IllegalStateException("Wrong mod state");
            if (!world.getFileName().toString().startsWith("trial-immediate-") || !client.gameDirectory.toPath().resolve("saves").resolve(world.getFileName()).toAbsolutePath().normalize().equals(world)) throw new IllegalStateException("Wrong save");
            stage++; client.setScreen(new Scene());
        } else if (stage==2) {
            stage++; System.out.println("GUI_FRAME_SERIES_VERIFIED"); client.setScreen(new TitleScreen()); client.createWorldOpenFlows().openWorld(world.getFileName().toString(),client::stop);
        } else if (stage==3 && client.player!=null && client.screen==null) {
            stage++; client.level.disconnect(); client.disconnect(); client.stop();
        }
    }
}
