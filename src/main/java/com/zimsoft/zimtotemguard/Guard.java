package com.zimsoft.zimtotemguard;

import net.minecraft.entity.player.PlayerInventory;
import net.minecraft.item.Item;
import net.minecraft.item.ItemStack;
import net.minecraft.item.Items;
import net.minecraft.screen.ScreenHandler;
import net.minecraft.screen.slot.Slot;
import net.minecraft.screen.slot.SlotActionType;

/**
 * Правила защиты:
 *  - тотем из левой руки / 9-го слота не улетает в ПУСТОЙ слот инвентаря;
 *  - в занятый слот (свап) тотем можно;
 *  - тотемы в остальных ячейках двигаются свободно;
 *  - glowstone dust нельзя положить ни в один слот / руку, но выкинуть можно.
 */
public final class Guard {

    private static final Item TOTEM = Items.TOTEM_OF_UNDYING;
    private static final Item GLOW = Items.GLOWSTONE_DUST;

    /** 0 = обычный слот инвентаря, 1 = 9-й слот хотбара, 2 = левая рука, -1 = не инвентарь игрока. */
    private static final int ZONE_NORMAL = 0;
    private static final int ZONE_NINTH = 1;
    private static final int ZONE_OFFHAND = 2;
    private static final int ZONE_NONE = -1;

    /** Тотем сейчас на курсоре и был взят именно из 9-го слота / левой руки. */
    private static boolean armedTotem = false;

    private Guard() {
    }

    public static boolean shouldBlock(ScreenHandler handler, int slotIndex, int button, SlotActionType actionType) {
        if (handler == null || actionType == null) {
            return false;
        }
        // Выброс (Q / клик мимо окна) и креативное клонирование не трогаем.
        if (actionType == SlotActionType.THROW || actionType == SlotActionType.CLONE) {
            return false;
        }
        if (slotIndex < 0 || slotIndex >= handler.slots.size()) {
            return false;
        }

        Slot slot = handler.slots.get(slotIndex);
        ItemStack cursor = handler.getCursorStack();
        ItemStack target = slot.getStack();

        boolean glowOnCursor = !cursor.isEmpty() && cursor.isOf(GLOW);
        boolean totemOnCursor = !cursor.isEmpty() && cursor.isOf(TOTEM);

        switch (actionType) {
            case PICKUP:
            case PICKUP_ALL:
            case QUICK_CRAFT: {
                // Glowstone dust с курсора не кладётся ни в один слот.
                if (glowOnCursor) {
                    return true;
                }
                if (totemOnCursor) {
                    // Тотем на курсоре: в пустую ячейку только если он из защищённого слота.
                    if (target.isEmpty() && armedTotem && !isProtected(slot)) {
                        return true;
                    }
                    return false;
                }
                // Запоминаем, что тотем взят из 9-го слота или левой руки.
                if (cursor.isEmpty() && !target.isEmpty() && target.isOf(TOTEM) && isProtected(slot)) {
                    armedTotem = true;
                }
                return false;
            }
            case SWAP: {
                Slot source = findSwapSource(handler, button);
                if (source == null || source == slot) {
                    return false;
                }
                ItemStack src = source.getStack();
                boolean srcGlow = !src.isEmpty() && src.isOf(GLOW);
                boolean dstGlow = !target.isEmpty() && target.isOf(GLOW);
                // Glowstone dust не попадает ни в слот, ни в руку/хотбар.
                if (srcGlow || dstGlow) {
                    return true;
                }
                boolean srcTotem = !src.isEmpty() && src.isOf(TOTEM);
                // Тотем из руки/9-го слота не уходит в пустую ячейку инвентаря.
                if (srcTotem && target.isEmpty() && isProtected(source)) {
                    return true;
                }
                return false;
            }
            case QUICK_MOVE: {
                if (!target.isEmpty() && target.isOf(GLOW)) {
                    return true;
                }
                if (!target.isEmpty() && target.isOf(TOTEM) && isProtected(slot)) {
                    return true;
                }
                return false;
            }
            default:
                return false;
        }
    }

    /** Слот-источник для SWAP: button 0..8 = хотбар, 40 = левая рука. */
    private static Slot findSwapSource(ScreenHandler handler, int button) {
        if (button == 40) {
            for (Slot s : handler.slots) {
                if (zone(s) == ZONE_OFFHAND) {
                    return s;
                }
            }
            return null;
        }
        if (button >= 0 && button <= 8) {
            for (Slot s : handler.slots) {
                // button 8 = 9-й слот хотбара, у него отдельная зона, поэтому сверяем только индекс.
                if (s.inventory instanceof PlayerInventory && s.getIndex() == button) {
                    return s;
                }
            }
        }
        return null;
    }

    /** 9-й слот хотбара или левая рука — места, откуда тотем не выносим. */
    private static boolean isProtected(Slot slot) {
        int z = zone(slot);
        return z == ZONE_NINTH || z == ZONE_OFFHAND;
    }

    private static int zone(Slot slot) {
        if (!(slot.inventory instanceof PlayerInventory)) {
            return ZONE_NONE;
        }
        int index = slot.getIndex();
        if (index == 8) {
            return ZONE_NINTH;
        }
        if (index == 40) {
            return ZONE_OFFHAND;
        }
        if ((index >= 0 && index <= 7) || (index >= 9 && index <= 35)) {
            return ZONE_NORMAL;
        }
        return ZONE_NONE;
    }
}
