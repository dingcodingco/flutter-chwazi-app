import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;
  
  AppLocalizations(this.locale);
  
  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }
  
  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();
  
  static const List<Locale> supportedLocales = [
    Locale('en', 'US'),
    Locale('ko', 'KR'),
  ];
  
  // Translations
  String get appTitle {
    switch (locale.languageCode) {
      case 'ko':
        return '뽑기왕';
      default:
        return 'PickMaster';
    }
  }
  
  String get touchInstruction {
    switch (locale.languageCode) {
      case 'ko':
        return '여러 손가락으로 화면을 터치하세요';
      default:
        return 'Touch the screen with multiple fingers';
    }
  }
  
  String get minimumTouches {
    switch (locale.languageCode) {
      case 'ko':
        return '최소 2개 이상의 터치가 필요합니다';
      default:
        return 'Minimum 2 touches required';
    }
  }
  
  String get selectButton {
    switch (locale.languageCode) {
      case 'ko':
        return '선택';
      default:
        return 'SELECT';
    }
  }
  
  String get settings {
    switch (locale.languageCode) {
      case 'ko':
        return '설정';
      default:
        return 'Settings';
    }
  }
  
  String get soundEffects {
    switch (locale.languageCode) {
      case 'ko':
        return '효과음';
      default:
        return 'Sound Effects';
    }
  }
  
  String get soundEffectsDesc {
    switch (locale.languageCode) {
      case 'ko':
        return '터치 및 선택 시 효과음 재생';
      default:
        return 'Enable touch and selection sounds';
    }
  }
  
  String get hapticFeedback {
    switch (locale.languageCode) {
      case 'ko':
        return '진동 피드백';
      default:
        return 'Haptic Feedback';
    }
  }
  
  String get hapticFeedbackDesc {
    switch (locale.languageCode) {
      case 'ko':
        return '터치 시 진동 피드백';
      default:
        return 'Enable vibration on touch';
    }
  }
  
  String get animationSpeed {
    switch (locale.languageCode) {
      case 'ko':
        return '애니메이션 속도';
      default:
        return 'Animation Speed';
    }
  }
  
  String get animationSpeedDesc {
    switch (locale.languageCode) {
      case 'ko':
        return '애니메이션 속도 조절';
      default:
        return 'Adjust the speed of animations';
    }
  }
  
  String get slow {
    switch (locale.languageCode) {
      case 'ko':
        return '느림';
      default:
        return 'Slow';
    }
  }
  
  String get fast {
    switch (locale.languageCode) {
      case 'ko':
        return '빠름';
      default:
        return 'Fast';
    }
  }
  
  String get recentSelections {
    switch (locale.languageCode) {
      case 'ko':
        return '최근 선택 기록';
      default:
        return 'Recent Selections';
    }
  }
  
  String touchPoint(int id) {
    switch (locale.languageCode) {
      case 'ko':
        return '터치 포인트 #$id';
      default:
        return 'Touch Point #$id';
    }
  }
  
  String get about {
    switch (locale.languageCode) {
      case 'ko':
        return '정보';
      default:
        return 'About';
    }
  }
  
  String get aboutDesc {
    switch (locale.languageCode) {
      case 'ko':
        return '터치 선택기는 게임이나 활동에서 누가 먼저 할지 결정하는 멀티터치 그룹 선택 도구입니다.';
      default:
        return 'Touch Selector is a multi-touch group selection tool for deciding who goes first in games or activities.';
    }
  }
  
  String get version {
    switch (locale.languageCode) {
      case 'ko':
        return '버전';
      default:
        return 'Version';
    }
  }
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();
  
  @override
  bool isSupported(Locale locale) {
    return ['en', 'ko'].contains(locale.languageCode);
  }
  
  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }
  
  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}