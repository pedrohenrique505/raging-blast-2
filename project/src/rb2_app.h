// rb2 - ReXGlue Recompiled Project
//
// Customize your app by overriding virtual hooks from rex::ReXApp.

#pragma once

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

  void OnPostSetup() override {
    UnlinkGuestMemoryShm();
  }
};
