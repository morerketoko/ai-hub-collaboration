import java.util.ArrayList;
import java.util.HashSet;
import dev.tr7zw.itemswapper.overlay.logic.GuiSlot;
import dev.tr7zw.itemswapper.overlay.logic.WidgetArea;
import dev.tr7zw.itemswapper.util.WidgetUtil;

class ItemSwapperLayoutTrial {
    static void verify(int rows) {
        var area = new WidgetArea(0,0,0,0,null,0,0);
        var slots = new ArrayList<GuiSlot>();
        WidgetUtil.setupSlots(area,slots,9,rows,false,WidgetUtil.WIDGETS_LOCATION);
        if (slots.size() != 9*rows || area.getBackgroundSizeX() != 168 || area.getBackgroundSizeY() != 18*rows+6)
            throw new AssertionError("Incorrect grid size");
        var positions = new HashSet<String>();
        var ids = new HashSet<Integer>();
        for (int index = 0; index < slots.size(); index++) {
            var slot = slots.get(index);
            if (slot.id() != index || !ids.add(slot.id()) || !positions.add(slot.x()+":"+slot.y())) throw new AssertionError("Unexpected slot identity");
            if (slot.x()-slots.get(0).x() != index%9*18 || slot.y()-slots.get(0).y() != index/9*18) throw new AssertionError("Unexpected position");
        }
    }
    public static void main(String[] args) {
        verify(1); verify(3);
        System.out.println("Verified hotbar and inventory layouts: 9 and 27 distinct slots");
    }
}
