package com.zimsoft.zimtotemguard.mixin;

import com.zimsoft.zimtotemguard.Guard;
import net.minecraft.client.network.ClientPlayerInteractionManager;
import net.minecraft.entity.player.PlayerEntity;
import net.minecraft.screen.ScreenHandler;
import net.minecraft.screen.slot.SlotActionType;
import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;

@Mixin(ClientPlayerInteractionManager.class)
public class MixinClientPlayerInteractionManager {

    @Inject(method = "clickSlot", at = @At("HEAD"), cancellable = true)
    private void zimtotemguard$guardSlotClick(int syncId, int slotId, int button, SlotActionType actionType,
                                              PlayerEntity player, CallbackInfo ci) {
        if (player == null) {
            return;
        }
        ScreenHandler handler = player.currentScreenHandler;
        if (handler == null || handler.syncId != syncId) {
            return;
        }
        if (Guard.shouldBlock(handler, slotId, button, actionType)) {
            ci.cancel();
        }
    }
}
