// Web implementation: directly accesses browser localStorage
// ignore: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:html' as html;

void saveToLocalStorage(String key, String value) {
  try {
    html.window.localStorage[key] = value;
  } catch (_) {}
}

String? readFromLocalStorage(String key) {
  try {
    return html.window.localStorage[key];
  } catch (_) {
    return null;
  }
}

void removeFromLocalStorage(String key) {
  try {
    html.window.localStorage.remove(key);
  } catch (_) {}
}
