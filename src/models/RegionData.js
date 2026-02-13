export class RegionData {
  constructor(data) {
    this.id = data.id;
    this.name = data.name;
    this.priorityDisasters = data.priority_disasters || [];
    this.specificRisks = data.specific_risks || [];
    this.emergencyContacts = data.emergency_contacts || {};
    this.evacuationZones = data.evacuation_zones || [];
  }

  static fromJson(json) {
    return new RegionData(json);
  }

  toJson() {
    return {
      id: this.id,
      name: this.name,
      priority_disasters: this.priorityDisasters,
      specific_risks: this.specificRisks,
      emergency_contacts: this.emergencyContacts,
      evacuation_zones: this.evacuationZones
    };
  }
}