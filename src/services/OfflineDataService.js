import AsyncStorage from '@react-native-async-storage/async-storage';
import { DisasterGuide } from '../models/DisasterGuide';
import { RegionData } from '../models/RegionData';

class OfflineDataService {
  constructor() {
    this.CACHE_VERSION = '1.0.0';
    this.DISASTERS_CACHE_KEY = 'disasters_cache';
    this.REGIONS_CACHE_KEY = 'regions_cache';
    this.VERSION_KEY = 'data_version';
    
    this.disasters = new Map();
    this.regions = new Map();
    this.initialized = false;
  }

  async initialize() {
    if (this.initialized) return;

    try {
      // Check if we need to reload from assets
      const cachedVersion = await AsyncStorage.getItem(this.VERSION_KEY);
      const needsReload = cachedVersion !== this.CACHE_VERSION;

      if (needsReload) {
        await this.loadFromAssets();
        await this.saveToCache();
      } else {
        await this.loadFromCache();
      }

      this.initialized = true;
    } catch (error) {
      console.warn('Failed to initialize from cache, loading from assets:', error);
      await this.loadFromAssets();
    }
  }

  async loadFromAssets() {
    // Load disaster guides
    const disasterIds = ['flood', 'fire', 'earthquake', 'storm', 'power_outage', 'medical'];
    
    for (const id of disasterIds) {
      try {
        const data = require(`../../assets/data/disasters/${id}.json`);
        this.disasters.set(id, DisasterGuide.fromJson(data));
      } catch (error) {
        console.warn(`Failed to load disaster guide: ${id}`, error);
      }
    }

    // Load regional data
    const regionIds = ['coastal', 'urban', 'rural'];
    
    for (const id of regionIds) {
      try {
        const data = require(`../../assets/data/regions/${id}.json`);
        this.regions.set(id, RegionData.fromJson(data));
      } catch (error) {
        console.warn(`Failed to load region data: ${id}`, error);
      }
    }
  }

  async loadFromCache() {
    try {
      // Load disasters from cache
      const disastersJson = await AsyncStorage.getItem(this.DISASTERS_CACHE_KEY);
      if (disastersJson) {
        const disastersData = JSON.parse(disastersJson);
        for (const [id, data] of Object.entries(disastersData)) {
          this.disasters.set(id, DisasterGuide.fromJson(data));
        }
      }

      // Load regions from cache
      const regionsJson = await AsyncStorage.getItem(this.REGIONS_CACHE_KEY);
      if (regionsJson) {
        const regionsData = JSON.parse(regionsJson);
        for (const [id, data] of Object.entries(regionsData)) {
          this.regions.set(id, RegionData.fromJson(data));
        }
      }
    } catch (error) {
      throw new Error('Failed to load from cache');
    }
  }

  async saveToCache() {
    try {
      // Save disasters
      const disastersData = {};
      for (const [id, guide] of this.disasters) {
        disastersData[id] = guide.toJson();
      }
      await AsyncStorage.setItem(this.DISASTERS_CACHE_KEY, JSON.stringify(disastersData));

      // Save regions
      const regionsData = {};
      for (const [id, region] of this.regions) {
        regionsData[id] = region.toJson();
      }
      await AsyncStorage.setItem(this.REGIONS_CACHE_KEY, JSON.stringify(regionsData));

      // Save version
      await AsyncStorage.setItem(this.VERSION_KEY, this.CACHE_VERSION);
    } catch (error) {
      console.warn('Failed to save to cache:', error);
    }
  }

  getDisasterGuide(id) {
    return this.disasters.get(id);
  }

  getAllDisasterGuides() {
    return Array.from(this.disasters.values());
  }

  getRegionData(id) {
    return this.regions.get(id);
  }

  getAllRegions() {
    return Array.from(this.regions.values());
  }

  async clearCache() {
    try {
      await AsyncStorage.multiRemove([
        this.DISASTERS_CACHE_KEY,
        this.REGIONS_CACHE_KEY,
        this.VERSION_KEY
      ]);
      this.disasters.clear();
      this.regions.clear();
      this.initialized = false;
    } catch (error) {
      console.warn('Failed to clear cache:', error);
    }
  }
}

export default new OfflineDataService();