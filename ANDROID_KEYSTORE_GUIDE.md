# Android 키스토어 생성 가이드

## 1. 키스토어 생성

터미널에서 다음 명령어를 실행하세요:

```bash
keytool -genkey -v -keystore ~/fingerluck-release-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias fingerluck
```

### 입력할 정보:
1. **키 저장소 비밀번호**: 6자 이상의 안전한 비밀번호 (예: fingerluck2025)
2. **키 비밀번호**: 같은 비밀번호 사용 가능
3. **이름**: 본인 이름 또는 회사명
4. **조직 단위**: 개발팀 또는 공백
5. **조직**: 회사명 또는 개인
6. **도시**: 서울
7. **시/도**: 서울
8. **국가 코드**: KR

## 2. key.properties 파일 수정

`android/key.properties` 파일을 열어서 실제 비밀번호로 수정:

```properties
storePassword=여기에_키스토어_비밀번호
keyPassword=여기에_키_비밀번호
keyAlias=fingerluck
storeFile=/Users/hyunjoon/fingerluck-release-key.jks
```

## 3. 중요 보안 사항

⚠️ **절대 GitHub에 업로드하지 마세요!**

`.gitignore`에 다음 항목이 포함되어 있는지 확인:
- `*.jks`
- `*.keystore`
- `android/key.properties`

## 4. 키스토어 백업

키스토어 파일과 비밀번호는 안전한 곳에 백업하세요:
- 키스토어를 잃어버리면 앱 업데이트가 불가능합니다
- Google Drive, 외장하드 등에 백업 권장

## 5. Play Console에서 앱 서명 관리

Google Play Console은 "Play 앱 서명" 기능을 제공합니다:
- Google이 서명 키를 안전하게 관리
- 키를 잃어버려도 복구 가능
- 첫 APK 업로드 시 자동으로 활성화 옵션 제공