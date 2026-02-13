import React from 'react';
import { NavigationContainer } from '@react-navigation/native';
import { createStackNavigator } from '@react-navigation/stack';
import { AccessibilityProvider } from './src/context/AccessibilityContext';
import HomeScreen from './src/screens/HomeScreen';
import DisasterGuideScreen from './src/screens/DisasterGuideScreen';
import EmergencyToolkitScreen from './src/screens/EmergencyToolkitScreen';
import SettingsScreen from './src/screens/SettingsScreen';

const Stack = createStackNavigator();

export default function App() {
  return (
    <AccessibilityProvider>
      <NavigationContainer>
        <Stack.Navigator 
          initialRouteName="Home"
          screenOptions={{ headerShown: false }}
        >
          <Stack.Screen name="Home" component={HomeScreen} />
          <Stack.Screen name="DisasterGuide" component={DisasterGuideScreen} />
          <Stack.Screen name="EmergencyToolkit" component={EmergencyToolkitScreen} />
          <Stack.Screen name="Settings" component={SettingsScreen} />
        </Stack.Navigator>
      </NavigationContainer>
    </AccessibilityProvider>
  );
}