import de.siphalor.amecs.key_modifiers.api.AmecsKeyModifiers;
import de.siphalor.amecs.key_modifiers.api.AmecsKeyModifierCombination;

class AmecsCombinationTrial {
    static AmecsKeyModifierCombination combination(int mask) {
        return new AmecsKeyModifierCombination().setShift((mask & 1) != 0)
            .setControl((mask & 2) != 0).setAlt((mask & 4) != 0);
    }

    public static void main(String[] args) {
        AmecsKeyModifiers.register(AmecsKeyModifiers.SHIFT);
        AmecsKeyModifiers.register(AmecsKeyModifiers.CONTROL);
        AmecsKeyModifiers.register(AmecsKeyModifiers.ALT);
        for (int held = 0; held < 8; held++) {
            var active = combination(held);
            for (int required = 0; required < 8; required++) {
                var binding = combination(required);
                if (active.equals(binding) != (held == required)
                        || active.contains(binding) != (held == required))
                    throw new AssertionError("Modifier match differs: " + held + "/" + required);
            }
            active.unset();
            if (!active.isUnset() || !active.equals(combination(0))) throw new AssertionError("Sticky modifier");
        }
        System.out.println("64 exact modifier matches/nonmatches and 8 resets verified");
    }
}
