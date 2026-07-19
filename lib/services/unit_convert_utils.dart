class UnitConvertUtils {
  static String convertMetersToKilometers(double value) {
    if (value > 1000) {
      return " ${value.round() / 1000} km";
    }
    return " ${value.round()} mètres";
  }
}
