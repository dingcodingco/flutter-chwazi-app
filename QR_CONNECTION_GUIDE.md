# QR 코드로 Flutter 앱 연결하는 방법

## 📱 방법 1: Flutter 무선 디버깅 (Android 11+)

### Mac에서 설정
```bash
# 1. ADB tcpip 모드 활성화 (USB 연결 상태에서)
adb tcpip 5555

# 2. 무선 디버깅 대기
adb pair
```

### 갤럭시에서 QR 스캔
1. **설정** → **개발자 옵션** → **무선 디버깅**
2. **QR 코드로 기기 페어링** 선택
3. Mac 터미널에 표시된 QR 코드 스캔

## 🌐 방법 2: Flutter Web + QR (가장 간단!)

### 1단계: Flutter 웹 서버 실행
```bash
# 네트워크에서 접근 가능하도록 실행
flutter run -d chrome --web-hostname 0.0.0.0 --web-port 8080
```

### 2단계: QR 코드 생성
```bash
# Mac IP 주소 확인
ipconfig getifaddr en0

# QR 코드 생성 (Python 필요)
pip install qrcode
python -c "import qrcode; qr = qrcode.make('http://YOUR_MAC_IP:8080'); qr.save('flutter_app_qr.png'); qr.show()"
```

### 3단계: 갤럭시에서 스캔
1. 카메라 앱으로 QR 코드 스캔
2. 링크 탭하여 브라우저에서 앱 실행

## 📲 방법 3: APK 다운로드 링크 QR

### 1단계: APK 빌드 및 호스팅
```bash
# APK 빌드
flutter build apk --debug

# 간단한 HTTP 서버 실행 (Python)
cd build/app/outputs/flutter-apk/
python -m http.server 8000
```

### 2단계: QR 코드 생성
```bash
# APK 다운로드 링크로 QR 생성
python -c "import qrcode; qr = qrcode.make('http://YOUR_MAC_IP:8000/app-debug.apk'); qr.save('apk_download_qr.png'); qr.show()"
```

## 🚀 방법 4: ngrok으로 외부 접속 (인터넷 필요)

### 1단계: ngrok 설치 및 실행
```bash
# ngrok 설치 (Homebrew)
brew install ngrok

# Flutter 웹 실행
flutter run -d chrome --web-port 8080

# 다른 터미널에서 ngrok 실행
ngrok http 8080
```

### 2단계: QR 코드 생성
ngrok이 제공하는 URL (예: https://abc123.ngrok.io)로 QR 코드 생성

## 📱 방법 5: Expo 스타일 (flutter_tools 확장)

### patrol_cli 사용 (Flutter 전용 도구)
```bash
# patrol 설치
dart pub global activate patrol_cli

# QR 코드로 기기 연결
patrol connect --qr
```

## 🎯 가장 빠른 방법: 온라인 QR 생성기

1. Mac IP 확인: 
   ```bash
   ifconfig | grep "inet " | grep -v 127.0.0.1
   ```

2. Flutter 웹 실행:
   ```bash
   flutter run -d chrome --web-hostname 0.0.0.0 --web-port 8080
   ```

3. QR 생성기 사이트 방문:
   - https://qr.io
   - https://www.qr-code-generator.com
   
4. URL 입력: `http://[Mac-IP]:8080`

5. 갤럭시 카메라로 QR 스캔!

## 💡 팁
- 같은 WiFi 네트워크에 연결되어 있어야 함
- 방화벽이 포트를 막고 있을 수 있음
- 웹 버전은 멀티터치가 제한적일 수 있음