import AsyncStorage from '@react-native-async-storage/async-storage';

class DataIntegrityService {
  constructor() {
    this.INTEGRITY_KEY = 'data_integrity_check';
    this.CORRUPTION_COUNT_KEY = 'corruption_count';
    this.MAX_CORRUPTION_ATTEMPTS = 3;
  }

  async validateDataIntegrity(data, expectedVersion) {
    try {
      // Basic validation checks
      if (!data || typeof data !== 'object') {
        throw new Error('Invalid data format');
      }

      if (data.version !== expectedVersion) {
        throw new Error('Version mismatch');
      }

      // Check required fields
      const requiredFields = ['id', 'title', 'before', 'during', 'after'];
      for (const field of requiredFields) {
        if (!data[field]) {
          throw new Error(`Missing required field: ${field}`);
        }
      }

      return true;
    } catch (error) {
      await this.recordCorruption(error.message);
      return false;
    }
  }

  async recordCorruption(reason) {
    try {
      const count = await this.getCorruptionCount();
      await AsyncStorage.setItem(this.CORRUPTION_COUNT_KEY, String(count + 1));
      
      console.warn(`Data corruption detected: ${reason}. Count: ${count + 1}`);
      
      if (count + 1 >= this.MAX_CORRUPTION_ATTEMPTS) {
        await this.triggerDataReset();
      }
    } catch (error) {
      console.warn('Failed to record corruption:', error);
    }
  }

  async getCorruptionCount() {
    try {
      const count = await AsyncStorage.getItem(this.CORRUPTION_COUNT_KEY);
      return count ? parseInt(count, 10) : 0;
    } catch (error) {
      return 0;
    }
  }

  async triggerDataReset() {
    try {
      console.warn('Triggering data reset due to repeated corruption');
      await AsyncStorage.multiRemove([
        'disasters_cache',
        'regions_cache',
        'data_version',
        this.CORRUPTION_COUNT_KEY,
        this.INTEGRITY_KEY
      ]);
    } catch (error) {
      console.warn('Failed to reset data:', error);
    }
  }

  async clearCorruptionCount() {
    try {
      await AsyncStorage.removeItem(this.CORRUPTION_COUNT_KEY);
    } catch (error) {
      console.warn('Failed to clear corruption count:', error);
    }
  }

  async checkStorageSpace() {
    try {
      // Simple storage check by attempting to write test data
      const testKey = 'storage_test';
      const testData = 'test';
      
      await AsyncStorage.setItem(testKey, testData);
      await AsyncStorage.removeItem(testKey);
      
      return true;
    } catch (error) {
      console.warn('Storage space check failed:', error);
      return false;
    }
  }
}

export default new DataIntegrityService();