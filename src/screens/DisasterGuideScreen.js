import React, { useEffect } from 'react';
import { View, Text, TouchableOpacity, StyleSheet, SafeAreaView, ScrollView, Platform } from 'react-native';
import * as Speech from 'expo-speech';
import { useAccessibility } from '../context/AccessibilityContext';
import { OfflineDataService } from '../data/disasters';
import AccessibilityButton from '../components/AccessibilityButton';

export default function DisasterGuideScreen({ route, navigation }) {
  const { disaster } = route.params;
  const [activeTab, setActiveTab] = React.useState('before');
  const [disasterData, setDisasterData] = React.useState(null);
  const { settings } = useAccessibility();
  
  const styles = getStyles(settings);

  useEffect(() => {
    const loadDisasterData = async () => {
      if (Platform.OS === 'web') {
        // Web fallback data
        const webData = {
          id: disaster,
          title: disaster.charAt(0).toUpperCase() + disaster.slice(1),
          icon: getDisasterIcon(disaster),
          before: ['Prepare emergency kit', 'Know evacuation routes', 'Stay informed'],
          during: ['Follow emergency instructions', 'Stay calm', 'Seek safe shelter'],
          after: ['Check for injuries', 'Assess damage', 'Contact authorities if needed'],
          warnings: ['Follow official guidance', 'Avoid unnecessary risks']
        };
        setDisasterData({ getStepsByPhase: (phase) => webData[phase] || [], ...webData });
      } else {
        await OfflineDataService.initialize();
        const guide = OfflineDataService.getDisasterGuide(disaster === 'powerOutage' ? 'power_outage' : disaster);
        setDisasterData(guide);
      }
    };
    loadDisasterData();
  }, [disaster]);

  const getDisasterIcon = (type) => {
    const icons = {
      flood: '🌊', fire: '🔥', earthquake: '🌍', 
      storm: '⛈️', powerOutage: '⚡', medical: '🩺'
    };
    return icons[type] || '⚠️';
  };

  const speakText = (text) => {
    if (settings.readAloud && Platform.OS !== 'web') {
      Speech.speak(text.replace(/[✅❌]/g, ''));
    }
  };

  useEffect(() => {
    if (settings.readAloud && disasterData && Platform.OS !== 'web') {
      Speech.speak(`${disasterData.title} emergency guide. Currently showing ${activeTab} section.`);
    }
  }, [activeTab, settings.readAloud, disasterData]);

  if (!disasterData) {
    return (
      <SafeAreaView style={styles.container}>
        <Text style={styles.loadingText}>Loading...</Text>
      </SafeAreaView>
    );
  }

  const formatStep = (step) => {
    if (step.toLowerCase().includes('do not') || step.toLowerCase().includes('don\'t') || step.toLowerCase().includes('avoid')) {
      return `❌ ${step}`;
    }
    return `✅ ${step}`;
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
        
        <View style={styles.titleContainer}>
          <Text style={styles.disasterIcon}>{disasterData.icon}</Text>
          <Text style={styles.title}>{disasterData.title}</Text>
        </View>
      </View>

      <View style={styles.tabContainer}>
        {['before', 'during', 'after'].map(tab => (
          <TouchableOpacity
            key={tab}
            style={[styles.tab, activeTab === tab && styles.activeTab]}
            onPress={() => setActiveTab(tab)}
            accessibilityLabel={`${tab} section`}
          >
            <Text style={[
              styles.tabText,
              activeTab === tab && styles.activeTabText,
              settings.highContrast && styles.highContrastText
            ]}>
              {tab.toUpperCase()}
            </Text>
          </TouchableOpacity>
        ))}
      </View>

      <ScrollView style={styles.content}>
        {disasterData.getStepsByPhase(activeTab).map((item, index) => (
          <TouchableOpacity
            key={index}
            style={[
              styles.guideItem,
              item.toLowerCase().includes('do not') && styles.dangerItem
            ]}
            onPress={() => speakText(formatStep(item))}
            accessibilityLabel={formatStep(item)}
          >
            <Text style={[
              styles.guideText,
              settings.highContrast && styles.highContrastText
            ]}>
              {formatStep(item)}
            </Text>
          </TouchableOpacity>
        ))}
        
        {activeTab === 'during' && disasterData.warnings && disasterData.warnings.length > 0 && (
          <View style={styles.warningsSection}>
            <Text style={[styles.warningsTitle, settings.highContrast && styles.highContrastText]}>
              ⚠️ Important Warnings
            </Text>
            {disasterData.warnings.map((warning, index) => (
              <View key={index} style={styles.warningItem}>
                <Text style={[styles.warningText, settings.highContrast && styles.highContrastText]}>
                  {warning}
                </Text>
              </View>
            ))}
          </View>
        )}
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
  titleContainer: {
    flex: 1,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
  },
  disasterIcon: {
    fontSize: settings.largeText ? 32 : 28,
    marginRight: 8,
  },
  title: {
    fontSize: settings.largeText ? 24 : 20,
    fontWeight: 'bold',
    color: settings.highContrast ? '#fff' : '#333',
  },
  tabContainer: {
    flexDirection: 'row',
    backgroundColor: settings.highContrast ? '#222' : '#fff',
    borderBottomWidth: 1,
    borderBottomColor: settings.highContrast ? '#444' : '#eee',
  },
  tab: {
    flex: 1,
    paddingVertical: 16,
    alignItems: 'center',
  },
  activeTab: {
    borderBottomWidth: 3,
    borderBottomColor: '#007AFF',
  },
  tabText: {
    fontSize: settings.largeText ? 18 : 14,
    fontWeight: '600',
    color: settings.highContrast ? '#ccc' : '#666',
  },
  activeTabText: {
    color: '#007AFF',
  },
  highContrastText: {
    color: '#fff',
  },
  content: {
    flex: 1,
    padding: 20,
  },
  guideItem: {
    backgroundColor: settings.highContrast ? '#333' : '#fff',
    padding: 16,
    borderRadius: 12,
    marginBottom: 12,
    elevation: 2,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 1 },
    shadowOpacity: 0.1,
    shadowRadius: 2,
  },
  dangerItem: {
    backgroundColor: settings.highContrast ? '#4a0000' : '#ffebee',
    borderLeftWidth: 4,
    borderLeftColor: '#f44336',
  },
  guideText: {
    fontSize: settings.largeText ? 18 : 16,
    lineHeight: settings.largeText ? 26 : 22,
    color: settings.highContrast ? '#fff' : '#333',
  },
  loadingText: {
    fontSize: settings.largeText ? 20 : 18,
    color: settings.highContrast ? '#fff' : '#333',
    textAlign: 'center',
    marginTop: 50,
  },
  warningsSection: {
    marginTop: 20,
    padding: 16,
    backgroundColor: settings.highContrast ? '#4a0000' : '#fff3cd',
    borderRadius: 12,
    borderLeftWidth: 4,
    borderLeftColor: '#ff9800',
  },
  warningsTitle: {
    fontSize: settings.largeText ? 18 : 16,
    fontWeight: 'bold',
    color: settings.highContrast ? '#fff' : '#333',
    marginBottom: 8,
  },
  warningItem: {
    marginBottom: 8,
  },
  warningText: {
    fontSize: settings.largeText ? 16 : 14,
    color: settings.highContrast ? '#fff' : '#333',
    lineHeight: settings.largeText ? 22 : 20,
  },
});