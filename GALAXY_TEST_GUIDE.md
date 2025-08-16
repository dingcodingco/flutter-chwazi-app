# 갤럭시 폰에서 Flutter 앱 테스트하는 방법

## 📱 방법 1: USB 디버깅 (권장)

### 1단계: 갤럭시 개발자 모드 활성화
1. **설정** 앱 열기
2. **휴대전화 정보** → **소프트웨어 정보** 이동
3. **빌드 번호**를 7번 연속 탭
4. "개발자 모드가 활성화되었습니다" 메시지 확인

### 2단계: USB 디버깅 켜기
1. **설정** → **개발자 옵션** 이동
2. **USB 디버깅** 활성화
3. USB 케이블로 Mac과 갤럭시 연결
4. 갤럭시에서 "USB 디버깅 허용" 팝업 → **확인**

### 3단계: Flutter에서 실행
```bash
# 연결된 기기 확인
flutter devices

# 갤럭시에서 실행
flutter run -d <device-id>
# 또는 기기가 하나만 연결되어 있으면
flutter run
```

## 🌐 방법 2: 무선 디버깅 (같은 WiFi 필요)

### 1단계: 무선 디버깅 설정
1. **개발자 옵션** → **무선 디버깅** 활성화
2. **페어링 코드로 기기 페어링** 탭
3. 표시된 IP 주소와 포트 번호 확인

### 2단계: Mac에서 연결
```bash
# ADB 페어링
adb pair <IP주소>:<포트>
# 페어링 코드 입력

# 연결
adb connect <IP주소>:5555

# Flutter 실행
flutter run
```

## 📦 방법 3: APK 파일 직접 설치

### 1단계: APK 빌드
```bash
# 디버그 APK 생성
flutter build apk --debug

# 또는 릴리즈 APK (더 작은 크기)
flutter build apk --release
```

### 2단계: APK 전송 및 설치
1. APK 위치: `build/app/outputs/flutter-apk/app-debug.apk`
2. 갤럭시로 전송 방법:
   - 이메일로 전송
   - Google Drive 업로드 후 다운로드
   - USB로 직접 복사
   - AirDrop 대신 Nearby Share 사용

3. 갤럭시에서:
   - **설정** → **보안** → **출처를 알 수 없는 앱** 허용
   - APK 파일 탭하여 설치

## 🚀 방법 4: 웹 버전으로 접근 (임시)

### Flutter 웹 서버 실행
```bash
# 웹 버전으로 빌드 및 실행
flutter run -d chrome --web-hostname 0.0.0.0 --web-port 8080
```

### 갤럭시에서 접근
1. Mac과 갤럭시가 같은 WiFi에 연결되어 있는지 확인
2. Mac의 IP 주소 확인:
   ```bash
   ifconfig | grep "inet " | grep -v 127.0.0.1
   ```
3. 갤럭시 브라우저에서 접속: `http://<Mac-IP>:8080`

## ⚡ 빠른 방법: 즉시 실행

```bash
# 1. USB로 연결 후
flutter devices

# 2. 기기가 보이면
flutter run

# 3. 또는 APK 생성 후 전송
flutter build apk --debug
# build/app/outputs/flutter-apk/app-debug.apk 파일을 갤럭시로 전송
```

## 🔧 문제 해결

### 기기가 인식되지 않을 때
1. USB 케이블 변경 (데이터 전송 가능한 케이블 사용)
2. USB 설정을 "파일 전송" 모드로 변경
3. 개발자 옵션에서 "USB 디버깅" 다시 껐다 켜기
4. Mac에서: `flutter doctor` 실행하여 문제 확인

### APK 설치가 안 될 때
1. **설정** → **앱** → **특별한 액세스** → **출처를 알 수 없는 앱 설치** 
2. Chrome 또는 파일 관리자 앱 허용
3. 기존 앱이 있다면 삭제 후 재설치

## 📱 현재 앱 정보
- 앱 이름: 뽑기왕 (PickMaster)
- 패키지명: com.touchselector.app
- 멀티터치 게임이므로 실제 기기에서 테스트 권장!