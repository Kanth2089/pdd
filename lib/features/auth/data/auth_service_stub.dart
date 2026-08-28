// Native (non-web) stub: localStorage is not available; these are no-ops.
void saveToLocalStorage(String key, String value) {
  // No-op on native platforms — SharedPreferences handles persistence.
}

String? readFromLocalStorage(String key) {
  // No-op on native platforms.
  return null;
}

void removeFromLocalStorage(String key) {
  // No-op on native platforms.
}
