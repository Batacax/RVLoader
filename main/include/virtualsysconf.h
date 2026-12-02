#pragma once

namespace SYSCONF {
    void setConfBuffer(u8* buffer);
    void setConfTxtBuffer(u8* buffer);
    void decencTextBuffer();
    s32 injectGC2Wiimote();
    void setRegion(u32 gameID, s32 forcedLang = -1);
    void setRegionSetting(u32 gameID);
};
