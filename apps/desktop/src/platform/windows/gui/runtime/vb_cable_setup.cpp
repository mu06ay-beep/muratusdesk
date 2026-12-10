#include "vb_cable_setup.h"

#include <windows.h>

// MuratusDesk: VB-CABLE is never installed, started or enabled.
// Every entry point below is a deliberate no-op. It does not run any
// installer, does not start PowerShell, does not touch drivers and does not
// change Windows audio devices. (CrossDesk's original code lived here.)

namespace crossdesk {

bool VbCableRestartPending() { return false; }

DWORD InstallVbCableDriver() {
  // Nothing is installed. Report "not supported" so callers do not retry.
  return ERROR_CALL_NOT_IMPLEMENTED;
}

VbCableSetup PrepareVbCable() { return VbCableSetup::idle; }

}  // namespace crossdesk
