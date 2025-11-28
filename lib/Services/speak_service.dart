import 'package:flutter_tts/flutter_tts.dart';
import 'package:notivevoice/number_to_word.dart';

String English = "";
String Tamil = "";

String number_to_wordEnglish(String amount) {
  amount = amount.replaceAll(',', '');

  List<String> parts = amount.split('.');
  int rupees = int.parse(parts[0]);
  int paise = parts.length > 1 ? int.parse(parts[1].padRight(2, '0')) : 0;

  // English
  String english = '';
  if (rupees > 0) english += "${convertToWords(rupees)} Rupees";
  if (paise > 0) english += " and ${convertToWords(paise)} Paise";
  English = english;

  print("EnglishText: $English");

  // Speak();
  return English;
}

String number_to_wordTamil(String amount) {
  amount = amount.replaceAll(',', '');

  List<String> parts = amount.split('.');
  int rupees = int.parse(parts[0]);
  int paise = parts.length > 1 ? int.parse(parts[1].padRight(2, '0')) : 0;

  // Tamil
  String tamil = '';
  if (rupees > 0) tamil += "${convertToWordsTamil(rupees)} ரூபாய்";
  if (paise > 0) tamil += " மற்றும் ${convertToWordsTamil(paise)} பைசா";
  Tamil = tamil;

  print("TamilText: $Tamil");

  // Speak();
  return Tamil;
}

void Speak(String English) async {
  FlutterTts flutterTts = FlutterTts();

  // Speak in English first
  // await flutterTts.setLanguage('en-IN');
  await flutterTts.setVolume(1.0); // max volume
  await flutterTts.setSpeechRate(0.4); // slower speech
  await flutterTts.setPitch(1.0);
  await flutterTts.awaitSpeakCompletion(true); // wait until finish
  await flutterTts.speak(English);

  // Speak in Tamil next
  // await flutterTts.setVoice({'name': 'ta-in-x-tfa-network', 'locale': 'ta-IN'});
  await flutterTts.setLanguage('ta-IN');
  await flutterTts.setVolume(1.0);
  await flutterTts.setSpeechRate(0.4);
  await flutterTts.setPitch(1.0);
  await flutterTts.awaitSpeakCompletion(true);
  await flutterTts.speak(Tamil);
  print("Tamil");
  // await flutterTts.speak("வணக்கம்! இது தமிழ் பாடம்");
}
