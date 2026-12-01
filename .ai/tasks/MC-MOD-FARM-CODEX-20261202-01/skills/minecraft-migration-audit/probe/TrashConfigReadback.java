import java.lang.instrument.Instrumentation;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.function.Supplier;

public final class TrashConfigReadback {
    public static void premain(String signal, Instrumentation instrumentation) {
        Thread.ofPlatform().daemon().start(() -> {
            try {
                while (!Files.exists(Path.of(signal))) Thread.sleep(200);
                for (Class<?> loaded : instrumentation.getAllLoadedClasses()) {
                    if (!loaded.getName().equals("com.supermartijn642.trashcans.TrashCansConfig")) continue;
                    Supplier<?> option = (Supplier<?>) loaded.getField("retrieveDeletedItems").get(null);
                    System.out.println("TRASH_ACTIVE_OPTION=" + option.get());
                    return;
                }
                System.out.println("TRASH_READ_FAILED=not-loaded");
            } catch (ReflectiveOperationException failure) {
                System.out.println("TRASH_READ_FAILED=" + failure.getClass().getSimpleName());
            } catch (InterruptedException interrupted) {
                Thread.currentThread().interrupt();
            }
        });
    }
}
