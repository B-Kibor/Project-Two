import React from 'react';
import { View, Text, TouchableOpacity, StyleSheet, SafeAreaView, Alert, Linking, Platform } from 'react-native';
import { useAccessibility } from '../context/AccessibilityContext';
import AccessibilityButton from '../components/AccessibilityButton';

export default function EmergencyToolkitScreen({ navigation }) {
  const [flashlightOn, setFlashlightOn] = React.useState(false);
  const [sosActive, setSosActive] = React.useState(false);
  const { settings } = useAccessibility();

  const styles = getStyles(settings);

  const toggleFlashlight = async () => {
    if (Platform.OS === 'web') {
      Alert.alert('Web Demo', 'Flashlight not available in web browser');
      return;
    }
    
    try {
      // Camera flash logic would go here for mobile
      setFlashlightOn(!flashlightOn);
    } catch (error) {
      Alert.alert('Error', 'Could not access camera flash');
    }
  };

  const toggleSOS = async () => {
    if (Platform.OS === 'web') {
      Alert.alert('Web Demo', 'SOS alarm not available in web browser');
      setSosActive(!sosActive);
      return;
    }
    
    setSosActive(!sosActive);
  };

  const callEmergency = () => {
    if (Platform.OS === 'web') {
      Alert.alert('Web Demo', 'Would call 911 on mobile device');
      return;
    }
    
    Alert.alert(
      'Emergency Call',
      'Call emergency services?',
      [
        { text: 'Cancel', style: 'cancel' },
        { text: 'Call 911', onPress: () => Linking.openURL('tel:911') }
      ]
    );
  };

  const shareLocation = async () => {
    if (Platform.OS === 'web') {
      Alert.alert('Web Demo', 'Location sharing not available in web browser');
      return;
    }
    
    const message = 'Emergency! I need help. Please send assistance.';
    Linking.openURL(`sms:?body=${encodeURIComponent(message)}`);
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
        <Text style={styles.title}>Emergency Tools</Text>
      </View>

      <View style={styles.toolsContainer}>
        <TouchableOpacity
          style={[styles.toolButton, flashlightOn && styles.activeButton]}
          onPress={toggleFlashlight}
          accessibilityLabel={`Flashlight ${flashlightOn ? 'on' : 'off'}`}
        >
          <Text style={styles.toolIcon}>🔦</Text>
          <Text style={styles.toolText}>Flashlight</Text>
          <Text style={styles.toolStatus}>
            {flashlightOn ? 'ON' : 'OFF'}
          </Text>
        </TouchableOpacity>

        <TouchableOpacity
          style={[styles.toolButton, sosActive && styles.activeButton]}
          onPress={toggleSOS}
          accessibilityLabel={`SOS Alarm ${sosActive ? 'active' : 'inactive'}`}
        >
          <Text style={styles.toolIcon}>📢</Text>
          <Text style={styles.toolText}>SOS Alarm</Text>
          <Text style={styles.toolStatus}>
            {sosActive ? 'ACTIVE' : 'TAP TO START'}
          </Text>
        </TouchableOpacity>

        <TouchableOpacity
          style={styles.toolButton}
          onPress={callEmergency}
          accessibilityLabel="Call emergency services"
        >
          <Text style={styles.toolIcon}>📞</Text>
          <Text style={styles.toolText}>Emergency Call</Text>
          <Text style={styles.toolStatus}>911</Text>
        </TouchableOpacity>

        <TouchableOpacity
          style={styles.toolButton}
          onPress={shareLocation}
          accessibilityLabel="Share your location"
        >
          <Text style={styles.toolIcon}>📍</Text>
          <Text style={styles.toolText}>Share Location</Text>
          <Text style={styles.toolStatus}>SMS</Text>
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
  toolsContainer: {
    flex: 1,
    padding: 20,
    justifyContent: 'space-around',
  },
  toolButton: {
    backgroundColor: settings.highContrast ? '#333' : '#fff',
    borderRadius: 16,
    padding: 24,
    alignItems: 'center',
    elevation: 3,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.1,
    shadowRadius: 4,
    minHeight: 120,
  },
  activeButton: {
    backgroundColor: '#007AFF',
  },
  toolIcon: {
    fontSize: settings.largeText ? 48 : 40,
    marginBottom: 8,
  },
  toolText: {
    fontSize: settings.largeText ? 20 : 18,
    fontWeight: '600',
    color: settings.highContrast ? '#fff' : '#333',
    marginBottom: 4,
  },
  toolStatus: {
    fontSize: settings.largeText ? 16 : 14,
    color: settings.highContrast ? '#ccc' : '#666',
    fontWeight: '500',
  },
});