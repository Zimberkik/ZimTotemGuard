package com.zimsoft.zimtotemguard;

import net.fabricmc.api.ClientModInitializer;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

public class ZimTotemGuard implements ClientModInitializer {

    public static final String MOD_ID = "zimtotemguard";
    public static final Logger LOGGER = LoggerFactory.getLogger(MOD_ID);

    @Override
    public void onInitializeClient() {
        LOGGER.info("[ZimTotemGuard] loaded");
    }
}
