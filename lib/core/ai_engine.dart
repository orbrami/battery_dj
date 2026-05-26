class AiEngine {
  double _degradationMultiplier = 1.0;

  void setManualSpecs(int monthsOwned, bool isBrandVerified) {
    if (monthsOwned > 24) {
      _degradationMultiplier = 1.4; 
    } else if (monthsOwned > 12) {
      _degradationMultiplier = 1.2;
    } else {
      _degradationMultiplier = 1.0;
    }
    if (!isBrandVerified) {
      _degradationMultiplier *= 1.3;
    }
  }

  double calculateCeiling(int currentBattery, int minutesLeft) {
    if (minutesLeft <= 0) return 1.0;
    
        double allowedBurnRate = (currentBattery - 2.0) / minutesLeft;
    double criticalMetric = allowedBurnRate / _degradationMultiplier;

    if (criticalMetric < 0.4) {
      return 0.30; 
    } else if (criticalMetric < 0.8) {
      return 0.55; 
    } else {
      return 0.85; 
    }
  }
}