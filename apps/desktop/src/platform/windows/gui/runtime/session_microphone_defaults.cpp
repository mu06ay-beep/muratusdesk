#include "session_microphone_defaults.h"

// MuratusDesk: this program never changes the Windows default audio devices
// (neither playback nor recording). The original CrossDesk code selected the
// VB-CABLE as the default recording device while connected; it was removed.
// There is no use of IPolicyConfig / SetDefaultEndpoint anywhere in the app.

namespace crossdesk {

void SessionMicrophoneDefaults::Recover() {}

void SessionMicrophoneDefaults::SetConnected(bool connected) { connected_ = connected; }

void SessionMicrophoneDefaults::Refresh() {}

}  // namespace crossdesk
