import React from 'react';
import { View, Text, TouchableOpacity, StyleSheet, SafeAreaView, ScrollView, Linking } from 'react-native';
import { useAccessibility } from '../context/AccessibilityContext';
import AccessibilityButton from '../components/AccessibilityButton';

export default function SettingsScreen({ navigation }) {
  const { settings } = useAccessibility();
  const styles = getStyles(settings);

  const emergencyNumbers = [
    { label: 'Emergency Services', number: '911' },
    { label: 'Poison Control', number: '1-800-222-1222' },
    { label: 'Red Cross', number: '1-800-733-2767' }
  ];

  const callNumber = (number) => {
    Linking.openURL(`tel:${number}`);
  };

  return (
    <SafeAreaView style={styles.container}>
      <AccessibilityButton />
      
      <View style={styles.header}>
        <TouchableOpacity
          style={styles.backButton}
          onPress={() => navigation.goBack()}
          accessibilityLabel="Go back"
        >
          <Text style={styles.backButtonText}>←</Text>
        </TouchableOpacity>
        <Text style={styles.title}>Settings</Text>
      </View>

      <ScrollView style={styles.content}>
        <View style={styles.section}>
          <Text style={styles.sectionTitle}>Emergency Numbers</Text>
          {emergencyNumbers.map((item, index) => (
            <TouchableOpacity
              key={index}
              style={styles.numberItem}
              onPress={() => callNumber(item.number)}
              accessibilityLabel={`Call ${item.label} at ${item.number}`}
            >
              <Text style={styles.numberLabel}>{item.label}</Text>
              <Text style={styles.numberText}>{item.number}</Text>
            </TouchableOpacity>
          ))}
        </View>

        <View style={styles.section}>
          <Text style={styles.sectionTitle}>Language</Text>
          <TouchableOpacity style={styles.settingItem}>
            <Text style={styles.settingLabel}>🌐 English (US)</Text>
            <Text style={styles.settingValue}>Default</Text>
          </TouchableOpacity>
        </View>

        <View style={styles.section}>
          <Text style={styles.sectionTitle}>About</Text>
          <View style={styles.aboutItem}>
            <Text style={styles.aboutLabel}>📱 Works Offline</Text>
            <Text style={styles.aboutDescription}>
              All emergency guides are stored locally on your device
            </Text>
          </View>
          <View style={styles.aboutItem}>
            <Text style={styles.aboutLabel}>🔒 Privacy First</Text>
            <Text style={styles.aboutDescription}>
              No data collection, no tracking, no login required
            </Text>
          </View>
          <View style={styles.aboutItem}>
            <Text style={styles.aboutLabel}>♿ Accessible</Text>
            <Text style={styles.aboutDescription}>
              Designed for users with disabilities and emergency situations
            </Text>
          </View>
        </View>

        <View style={styles.section}>
          <Text style={styles.versionText}>Emergency Ready v1.0.0</Text>
        </View>
      </ScrollView>
    </SafeAreaView>
  );
}

const getStyles = (settings) => StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: settings.lowLight ? '#1a1a1a' : (settings.highContrast ? '#000' : '#f5f5f5'),
  },
  header: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingHorizontal: 20,
    paddingVertical: 16,
    backgroundColor: settings.highContrast ? '#222' : '#fff',
  },
  backButton: {
    width: 40,
    height: 40,
    justifyContent: 'center',
    alignItems: 'center',
  },
  backButtonText: {
    fontSize: 24,
    color: settings.highContrast ? '#fff' : '#007AFF',
  },
  title: {
    flex: 1,
    fontSize: settings.largeText ? 24 : 20,
    fontWeight: 'bold',
    color: settings.highContrast ? '#fff' : '#333',
    textAlign: 'center',
    marginRight: 40,
  },
  content: {
    flex: 1,
    padding: 20,
  },
  section: {
    marginBottom: 32,
  },
  sectionTitle: {
    fontSize: settings.largeText ? 20 : 18,
    fontWeight: 'bold',
    color: settings.highContrast ? '#fff' : '#333',
    marginBottom: 16,
  },
  numberItem: {
    backgroundColor: settings.highContrast ? '#333' : '#fff',
    padding: 16,
    borderRadius: 12,
    marginBottom: 8,
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
  },
  numberLabel: {
    fontSize: settings.largeText ? 18 : 16,
    color: settings.highContrast ? '#fff' : '#333',
    fontWeight: '500',
  },
  numberText: {
    fontSize: settings.largeText ? 18 : 16,
    color: '#007AFF',
    fontWeight: '600',
  },
  settingItem: {
    backgroundColor: settings.highContrast ? '#333' : '#fff',
    padding: 16,
    borderRadius: 12,
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
  },
  settingLabel: {
    fontSize: settings.largeText ? 18 : 16,
    color: settings.highContrast ? '#fff' : '#333',
    fontWeight: '500',
  },
  settingValue: {
    fontSize: settings.largeText ? 16 : 14,
    color: settings.highContrast ? '#ccc' : '#666',
  },
  aboutItem: {
    backgroundColor: settings.highContrast ? '#333' : '#fff',
    padding: 16,
    borderRadius: 12,
    marginBottom: 8,
  },
  aboutLabel: {
    fontSize: settings.largeText ? 18 : 16,
    color: settings.highContrast ? '#fff' : '#333',
    fontWeight: '600',
    marginBottom: 4,
  },
  aboutDescription: {
    fontSize: settings.largeText ? 16 : 14,
    color: settings.highContrast ? '#ccc' : '#666',
    lineHeight: settings.largeText ? 22 : 20,
  },
  versionText: {
    fontSize: settings.largeText ? 16 : 14,
    color: settings.highContrast ? '#666' : '#999',
    textAlign: 'center',
    fontStyle: 'italic',
  },
});