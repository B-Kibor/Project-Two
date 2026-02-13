import OfflineDataService from '../services/OfflineDataService';

// Legacy format for backward compatibility
export const disasters = {
  flood: { icon: '🌊', name: 'Flood' },
  fire: { icon: '🔥', name: 'Fire' },
  earthquake: { icon: '🌍', name: 'Earthquake' },
  storm: { icon: '⛈️', name: 'Storm' },
  powerOutage: { icon: '⚡', name: 'Power Outage' },
  medical: { icon: '🩺', name: 'Medical Emergency' }
};

// Initialize offline data service
OfflineDataService.initialize();

export { OfflineDataService };