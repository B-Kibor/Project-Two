import React from 'react';
import { View, Text, TouchableOpacity, StyleSheet, SafeAreaView } from 'react-native';
import { useAccessibility } from '../context/AccessibilityContext';
import { disasters } from '../data/disasters';
import AccessibilityButton from '../components/AccessibilityButton';

export default function HomeScreen({ navigation }) {
  const { settings } = useAccessibility();

  const disasterKeys = ['flood', 'fire', 'earthquake', 'storm', 'powerOutage', 'medical'];

  const styles = getStyles(settings);

  return (
    <SafeAreaView style={styles.container}>
      <AccessibilityButton />
      
      <View style={styles.header}>
        <Text style={styles.title}>Emergency Ready</Text>
        <Text style={styles.subtitle}>Works offline. Stay safe.</Text>
      </View>

      <View style={styles.disasterGrid}>
        {disasterKeys.map(key => (
          <TouchableOpacity
            key={key}
            style={styles.disasterButton}
            onPress={() => navigation.navigate('DisasterGuide', { disaster: key })}
            accessibilityLabel={`${disasters[key].name} emergency guide`}
          >
            <Text style={styles.disasterIcon}>{disasters[key].icon}</Text>
            <Text style={styles.disasterText}>{disasters[key].name}</Text>
          </TouchableOpacity>
        ))}
      </View>

      <View style={styles.bottomBar}>
        <TouchableOpacity
          style={styles.bottomButton}
          onPress={() => navigation.navigate('EmergencyToolkit')}
          accessibilityLabel="Emergency tools"
        >
          <Text style={styles.bottomIcon}>🧰</Text>
          <Text style={styles.bottomText}>Emergency Tools</Text>
        </TouchableOpacity>
        
        <TouchableOpacity
          style={styles.bottomButton}
          onPress={() => navigation.navigate('Settings')}
          accessibilityLabel="Settings"
        >
          <Text style={styles.bottomIcon}>⚙️</Text>
          <Text style={styles.bottomText}>Settings</Text>
        </TouchableOpacity>
      </View>
    </SafeAreaView>
  );
}

const getStyles = (settings) => StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: settings.lowLight ? '#1a1a1a' : (settings.highContrast ? '#000' : '#f5f5f5'),
  },
  header: {
    alignItems: 'center',
    paddingVertical: 40,
  },
  title: {
    fontSize: settings.largeText ? 36 : 28,
    fontWeight: 'bold',
    color: settings.highContrast ? '#fff' : '#333',
    marginBottom: 8,
  },
  subtitle: {
    fontSize: settings.largeText ? 20 : 16,
    color: settings.highContrast ? '#ccc' : '#666',
  },
  disasterGrid: {
    flex: 1,
    flexDirection: 'row',
    flexWrap: 'wrap',
    justifyContent: 'space-around',
    paddingHorizontal: 20,
  },
  disasterButton: {
    width: '45%',
    aspectRatio: 1,
    backgroundColor: settings.highContrast ? '#333' : '#fff',
    borderRadius: 16,
    justifyContent: 'center',
    alignItems: 'center',
    marginBottom: 16,
    elevation: 3,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.1,
    shadowRadius: 4,
  },
  disasterIcon: {
    fontSize: settings.largeText ? 48 : 40,
    marginBottom: 8,
  },
  disasterText: {
    fontSize: settings.largeText ? 18 : 14,
    fontWeight: '600',
    color: settings.highContrast ? '#fff' : '#333',
    textAlign: 'center',
  },
  bottomBar: {
    flexDirection: 'row',
    justifyContent: 'space-around',
    paddingVertical: 20,
    backgroundColor: settings.highContrast ? '#222' : '#fff',
    borderTopWidth: 1,
    borderTopColor: settings.highContrast ? '#444' : '#eee',
  },
  bottomButton: {
    alignItems: 'center',
    flex: 1,
  },
  bottomIcon: {
    fontSize: settings.largeText ? 28 : 24,
    marginBottom: 4,
  },
  bottomText: {
    fontSize: settings.largeText ? 16 : 12,
    color: settings.highContrast ? '#fff' : '#666',
    fontWeight: '500',
  },
});