class LocalizationService {
  constructor() {
    this.currentLanguage = 'en';
    this.fallbackLanguage = 'en';
    this.strings = new Map();
    
    // Load default English strings
    this.loadDefaultStrings();
  }

  loadDefaultStrings() {
    const defaultStrings = {
      // Navigation
      'nav.back': 'Back',
      'nav.home': 'Home',
      'nav.settings': 'Settings',
      'nav.emergency_tools': 'Emergency Tools',
      
      // Accessibility
      'accessibility.large_text': 'Large Text',
      'accessibility.high_contrast': 'High Contrast',
      'accessibility.read_aloud': 'Read Aloud',
      'accessibility.low_light': 'Low Light',
      
      // Emergency phases
      'phase.before': 'BEFORE',
      'phase.during': 'DURING',
      'phase.after': 'AFTER',
      
      // Common actions
      'action.call_911': 'Call 911',
      'action.share_location': 'Share Location',
      'action.flashlight': 'Flashlight',
      'action.sos_alarm': 'SOS Alarm',
      
      // Status messages
      'status.offline_ready': 'Works offline. Stay safe.',
      'status.loading': 'Loading...',
      'status.flashlight_on': 'ON',
      'status.flashlight_off': 'OFF',
      'status.sos_active': 'ACTIVE',
      'status.sos_inactive': 'TAP TO START',
      
      // Warnings
      'warning.important_warnings': 'Important Warnings',
      'warning.emergency_call': 'Emergency Call',
      'warning.call_emergency_services': 'Call emergency services?'
    };

    this.strings.set('en', defaultStrings);
  }

  getString(key, language = null) {
    const lang = language || this.currentLanguage;
    const langStrings = this.strings.get(lang);
    
    if (langStrings && langStrings[key]) {
      return langStrings[key];
    }
    
    // Fallback to default language
    const fallbackStrings = this.strings.get(this.fallbackLanguage);
    if (fallbackStrings && fallbackStrings[key]) {
      return fallbackStrings[key];
    }
    
    // Return key if no translation found
    return key;
  }

  setLanguage(language) {
    this.currentLanguage = language;
  }

  getCurrentLanguage() {
    return this.currentLanguage;
  }

  getSupportedLanguages() {
    return Array.from(this.strings.keys());
  }

  // Future: Load language pack from assets
  async loadLanguagePack(language) {
    try {
      // This would load from assets/lang/{language}.json
      // For now, return empty object
      return {};
    } catch (error) {
      console.warn(`Failed to load language pack for ${language}:`, error);
      return {};
    }
  }
}

export default new LocalizationService();