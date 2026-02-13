import React, { useState } from 'react';
import { View, TouchableOpacity, Text, StyleSheet, Modal } from 'react-native';
import { useAccessibility } from '../context/AccessibilityContext';

export default function AccessibilityButton() {
  const [showModal, setShowModal] = useState(false);
  const { settings, updateSetting } = useAccessibility();

  const toggleSetting = (key) => {
    updateSetting(key, !settings[key]);
  };

  return (
    <>
      <TouchableOpacity
        style={styles.floatingButton}
        onPress={() => setShowModal(true)}
        accessibilityLabel="Accessibility options"
      >
        <Text style={styles.floatingButtonText}>♿</Text>
      </TouchableOpacity>

      <Modal
        visible={showModal}
        transparent
        animationType="fade"
        onRequestClose={() => setShowModal(false)}
      >
        <View style={styles.modalOverlay}>
          <View style={[styles.modalContent, settings.highContrast && styles.highContrastModal]}>
            <Text style={[styles.modalTitle, settings.highContrast && styles.highContrastText]}>
              Accessibility
            </Text>
            
            {[
              { key: 'largeText', icon: '🔠', label: 'Large Text' },
              { key: 'highContrast', icon: '🎨', label: 'High Contrast' },
              { key: 'readAloud', icon: '🔊', label: 'Read Aloud' },
              { key: 'lowLight', icon: '🌙', label: 'Low Light' }
            ].map(({ key, icon, label }) => (
              <TouchableOpacity
                key={key}
                style={[
                  styles.optionButton,
                  settings[key] && styles.optionButtonActive,
                  settings.highContrast && styles.highContrastButton
                ]}
                onPress={() => toggleSetting(key)}
              >
                <Text style={styles.optionIcon}>{icon}</Text>
                <Text style={[
                  styles.optionText,
                  settings.highContrast && styles.highContrastText
                ]}>
                  {label}
                </Text>
              </TouchableOpacity>
            ))}
            
            <TouchableOpacity
              style={[styles.closeButton, settings.highContrast && styles.highContrastButton]}
              onPress={() => setShowModal(false)}
            >
              <Text style={[styles.closeButtonText, settings.highContrast && styles.highContrastText]}>
                Close
              </Text>
            </TouchableOpacity>
          </View>
        </View>
      </Modal>
    </>
  );
}

const styles = StyleSheet.create({
  floatingButton: {
    position: 'absolute',
    top: 50,
    right: 20,
    width: 50,
    height: 50,
    borderRadius: 25,
    backgroundColor: '#007AFF',
    justifyContent: 'center',
    alignItems: 'center',
    zIndex: 1000,
    elevation: 5,
  },
  floatingButtonText: {
    fontSize: 24,
    color: '#fff',
  },
  modalOverlay: {
    flex: 1,
    backgroundColor: 'rgba(0,0,0,0.5)',
    justifyContent: 'center',
    alignItems: 'center',
  },
  modalContent: {
    backgroundColor: '#fff',
    borderRadius: 16,
    padding: 24,
    width: '80%',
    maxWidth: 300,
  },
  highContrastModal: {
    backgroundColor: '#000',
    borderColor: '#fff',
    borderWidth: 2,
  },
  modalTitle: {
    fontSize: 20,
    fontWeight: 'bold',
    textAlign: 'center',
    marginBottom: 20,
    color: '#333',
  },
  highContrastText: {
    color: '#fff',
  },
  optionButton: {
    flexDirection: 'row',
    alignItems: 'center',
    padding: 12,
    borderRadius: 8,
    marginBottom: 8,
    backgroundColor: '#f5f5f5',
  },
  optionButtonActive: {
    backgroundColor: '#007AFF',
  },
  highContrastButton: {
    backgroundColor: '#333',
    borderColor: '#fff',
    borderWidth: 1,
  },
  optionIcon: {
    fontSize: 20,
    marginRight: 12,
  },
  optionText: {
    fontSize: 16,
    color: '#333',
  },
  closeButton: {
    backgroundColor: '#007AFF',
    padding: 12,
    borderRadius: 8,
    marginTop: 16,
  },
  closeButtonText: {
    color: '#fff',
    textAlign: 'center',
    fontSize: 16,
    fontWeight: '600',
  },
});