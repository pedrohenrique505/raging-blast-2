// rb2 - ReXGlue Recompiled Project
//
// Customize your app by overriding virtual hooks from rex::ReXApp.

#pragma once

#include <cstdlib>
#include <fstream>
#include <rex/rex_app.h>

// shm_cleanup.cpp: unlinks the guest memory shm object so it cannot leak.
void UnlinkGuestMemoryShm();

class Rb2App : public rex::ReXApp {
 public:
  using rex::ReXApp::ReXApp;

  static std::unique_ptr<rex::ui::WindowedApp> Create(
      rex::ui::WindowedAppContext& ctx) {
    return std::unique_ptr<Rb2App>(new Rb2App(ctx, "rb2",
        PPCImageConfig));
  }

  void OnPostLoadXexImage() override {
    if (const char* dump_path = std::getenv("RB2_DUMP_IMAGE");
        dump_path && *dump_path) {
      uint8_t* base = runtime()->virtual_membase();
      std::ofstream out(dump_path, std::ios::binary);
      if (out) {
        out.write(reinterpret_cast<const char*>(base + 0x82000000u), 0x690000);
        REXLOG_INFO("Dumped decrypted XEX image to {}", dump_path);
      }
      std::exit(0);
    }
  }

  void OnPostSetup() override {
    UnlinkGuestMemoryShm();
  }
};
