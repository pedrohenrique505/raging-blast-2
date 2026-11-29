// rb2 - ReXGlue Recompiled Project
//
// Unlinks the guest memory backing file from /dev/shm right after startup so
// abnormal exits never leak 4.8 GB sparse shm objects and fill /dev/shm.

#include <sys/mman.h>
#include <unistd.h>

#include <cerrno>
#include <filesystem>
#include <string>
#include <string_view>
#include <system_error>

#include <rex/logging.h>

void UnlinkGuestMemoryShm() {
  namespace fs = std::filesystem;
  constexpr std::string_view kShmDir = "/dev/shm/";
  constexpr std::string_view kPrefix = "xenia_memory_";

  std::error_code ec;
  for (const auto& entry : fs::directory_iterator("/proc/self/fd", ec)) {
    std::error_code link_ec;
    std::string target = fs::read_symlink(entry.path(), link_ec).string();
    if (link_ec || !target.starts_with(kShmDir)) {
      continue;
    }
    std::string name = target.substr(kShmDir.size());
    if (name.ends_with(" (deleted)") || !name.starts_with(kPrefix)) {
      continue;
    }
    if (shm_unlink(("/" + name).c_str()) == 0) {
      REXLOG_INFO("Unlinked guest memory shm object /dev/shm/{} (freed on exit)", name);
    } else {
      REXLOG_WARN("shm_unlink(/{}) failed: errno {}", name, errno);
    }
  }
}
