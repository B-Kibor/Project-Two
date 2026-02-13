export class DisasterGuide {
  constructor(data) {
    this.id = data.id;
    this.title = data.title;
    this.icon = data.icon;
    this.version = data.version || 1;
    this.before = data.before || [];
    this.during = data.during || [];
    this.after = data.after || [];
    this.warnings = data.warnings || [];
  }

  static fromJson(json) {
    return new DisasterGuide(json);
  }

  toJson() {
    return {
      id: this.id,
      title: this.title,
      icon: this.icon,
      version: this.version,
      before: this.before,
      during: this.during,
      after: this.after,
      warnings: this.warnings
    };
  }

  getStepsByPhase(phase) {
    switch (phase) {
      case 'before': return this.before;
      case 'during': return this.during;
      case 'after': return this.after;
      default: return [];
    }
  }
}