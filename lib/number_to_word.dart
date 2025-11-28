// English lists
final List<String> units = [
  "",
  "One",
  "Two",
  "Three",
  "Four",
  "Five",
  "Six",
  "Seven",
  "Eight",
  "Nine",
];

final List<String> teens = [
  "Ten",
  "Eleven",
  "Twelve",
  "Thirteen",
  "Fourteen",
  "Fifteen",
  "Sixteen",
  "Seventeen",
  "Eighteen",
  "Nineteen",
];

final List<String> tens = [
  "",
  "",
  "Twenty",
  "Thirty",
  "Forty",
  "Fifty",
  "Sixty",
  "Seventy",
  "Eighty",
  "Ninety",
];

// Tamil lists
final List<String> unitsTamil = [
  "",
  "ஒன்று",
  "இரண்டு",
  "மூன்று",
  "நான்கு",
  "ஐந்து",
  "ஆறு",
  "ஏழு",
  "எட்டு",
  "ஒன்பது",
];

final List<String> teensTamil = [
  "பத்து",
  "பதினொன்று",
  "பனிரண்டு",
  "பதிமூன்று",
  "பதிநான்கு",
  "பதினைந்து",
  "பதினாறு",
  "பதினேழு",
  "பதினெட்டு",
  "பதினொன்பது",
];

final List<String> tensTamil = [
  "",
  "",
  "இருபது",
  "முப்பது",
  "நாற்பது",
  "ஐம்பது",
  "அறுபது",
  "எழுபது",
  "எண்பது",
  "தொன்பது",
];

// English conversion
String convertToWords(int n) {
  if (n == 0) return "Zero";
  if (n < 10) return units[n];
  if (n < 20) return teens[n - 10];
  if (n < 100) return tens[n ~/ 10] + (n % 10 != 0 ? " " + units[n % 10] : "");
  if (n < 1000)
    return units[n ~/ 100] +
        " Hundred" +
        (n % 100 != 0 ? " " + convertToWords(n % 100) : "");
  if (n < 100000)
    return convertToWords(n ~/ 1000) +
        " Thousand" +
        (n % 1000 != 0 ? " " + convertToWords(n % 1000) : "");
  if (n < 10000000)
    return convertToWords(n ~/ 100000) +
        " Lakh" +
        (n % 100000 != 0 ? " " + convertToWords(n % 100000) : "");
  return convertToWords(n ~/ 10000000) +
      " Crore" +
      (n % 10000000 != 0 ? " " + convertToWords(n % 10000000) : "");
}

// Tamil conversion
String convertToWordsTamil(int n) {
  if (n == 0) return "பூஜ்யம்";
  if (n < 10) return unitsTamil[n];
  if (n < 20) return teensTamil[n - 10];
  if (n < 100)
    return tensTamil[n ~/ 10] + (n % 10 != 0 ? " " + unitsTamil[n % 10] : "");
  if (n < 1000)
    return unitsTamil[n ~/ 100] +
        " நூறு" +
        (n % 100 != 0 ? " " + convertToWordsTamil(n % 100) : "");
  if (n < 100000)
    return convertToWordsTamil(n ~/ 1000) +
        " ஆயிரம்" +
        (n % 1000 != 0 ? " " + convertToWordsTamil(n % 1000) : "");
  if (n < 10000000)
    return convertToWordsTamil(n ~/ 100000) +
        " லட்சம்" +
        (n % 100000 != 0 ? " " + convertToWordsTamil(n % 100000) : "");
  return convertToWordsTamil(n ~/ 10000000) +
      " கோடி" +
      (n % 10000000 != 0 ? " " + convertToWordsTamil(n % 10000000) : "");
}
