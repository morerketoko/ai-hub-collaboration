import java.lang.instrument.Instrumentation;
import java.nio.file.Files;
import java.nio.file.Path;

public final class BalmConfigReadback {
    public static void premain(String signal, Instrumentation instrumentation) {
        Thread.ofPlatform().daemon().start(() -> {
            try {
                while (!Files.exists(Path.of(signal))) Thread.sleep(200);
                for (Class<?> loaded : instrumentation.getAllLoadedClasses()) {
                    if (!loaded.getName().equals("net.blay09.mods.craftingtweaks.config.CraftingTweaksConfig")) continue;
                    Object active = loaded.getMethod("getActive").invoke(null);
                    Object common = active.getClass().getField("common").get(active);
                    boolean value = common.getClass().getField("compressRequiresCraftingGrid").getBoolean(common);
                    System.out.println("BALM_ACTIVE_GRID=" + value);
                    return;
                }
                System.out.println("BALM_READ_FAILED=not-loaded");
            } catch (Exception failure) {
                System.out.println("BALM_READ_FAILED=" + failure.getClass().getSimpleName());
            }
        });
    }
}
