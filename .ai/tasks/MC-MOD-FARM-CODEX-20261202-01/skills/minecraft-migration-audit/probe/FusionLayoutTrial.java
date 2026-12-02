import com.supermartijn642.fusion.texture.types.connecting.TextureConnections;
import com.supermartijn642.fusion.texture.types.connecting.layouts.HorizontalLayoutHandler;
import com.supermartijn642.fusion.texture.types.connecting.layouts.ConnectingTextureLayoutHandler;
import java.util.ArrayList;
import java.util.List;

class FusionLayoutTrial {
    static void verify(ConnectingTextureLayoutHandler layout, TextureConnections neighbors, int expected) {
        var emitted = new ArrayList<Integer>();
        layout.processQuad(null, (tile, quad) -> emitted.add(tile), neighbors);
        if (!emitted.equals(List.of(expected))) throw new AssertionError(emitted + " != " + expected);
    }

    public static void main(String[] args) {
        var horizontal = new HorizontalLayoutHandler();
        if (horizontal.getWidth() != 4 || horizontal.getHeight() != 1) throw new AssertionError("Atlas dimensions");
        for (int mask = 0; mask < 256; mask++) {
            boolean right = (mask & 4) != 0, left = (mask & 64) != 0;
            var neighbors = new TextureConnections((mask & 1) != 0, (mask & 2) != 0, right,
                (mask & 8) != 0, (mask & 16) != 0, (mask & 32) != 0, left, (mask & 128) != 0);
            verify(horizontal, neighbors, left ? (right ? 2 : 3) : (right ? 1 : 0));
        }
        System.out.println("Horizontal 4x1: 256 neighbor masks emitted the expected single tile");
    }
}
