// Privacy-First Analytics Service
// This service intentionally collects NO user data
// All metrics are local-only for app improvement

class PrivacyAnalytics {
  static const String _usageKey = 'local_usage_stats';
  
  // Local-only usage tracking (never sent anywhere)
  static Map<String, int> _localStats = {
    'app_opens': 0,
    'disaster_guides_viewed': 0,
    'emergency_tools_used': 0,
    'accessibility_enabled': 0,
  };

  static void initialize() {
    // Load local stats for app optimization only
    // No network calls, no external services
  }

  // Track local usage patterns to improve UX
  static void trackLocalEvent(String event) {
    _localStats[event] = (_localStats[event] ?? 0) + 1;
    // Store locally only - never transmitted
  }

  // Get local stats for debugging/optimization
  static Map<String, int> getLocalStats() {
    return Map.from(_localStats);
  }

  // Privacy statement methods
  static String getPrivacyStatement() {
    return '''
Privacy-First Design:
• No user accounts required
• No personal data collected
• No location tracking (unless you share it manually)
• No analytics sent to servers
• No crash reports uploaded
• All data stays on your device
• Works completely offline

We intentionally chose NOT to collect any user data.
Your privacy and safety are more important than our metrics.
''';
  }

  static List<String> getDataNotCollected() {
    return [
      'Personal information',
      'Location data',
      'Usage patterns',
      'Device information',
      'Crash reports',
      'Performance metrics',
      'Network activity',
      'Contact lists',
      'Photos or files',
      'Biometric data',
    ];
  }

  // Ethical design principles
  static List<String> getEthicalPrinciples() {
    return [
      'Privacy by design',
      'Offline-first architecture',
      'No dark patterns',
      'Accessible to all users',
      'No vendor lock-in',
      'Open source friendly',
      'Emergency-focused UX',
      'No subscription required',
    ];
  }
}

// This is what we DON'T do (and why it matters):
/*
❌ No Firebase Analytics
❌ No Crashlytics  
❌ No Google Analytics
❌ No Facebook SDK
❌ No advertising SDKs
❌ No user tracking
❌ No A/B testing on users
❌ No behavioral analytics

✅ What we DO instead:
✅ Local-only optimization
✅ Privacy-first design
✅ Offline functionality
✅ Accessible UX
✅ Emergency-focused features
✅ No data collection
✅ User control over all features
✅ Transparent about what we don't track
*/