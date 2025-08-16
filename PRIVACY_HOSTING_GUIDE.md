# 개인정보 처리방침 호스팅 가이드

## GitHub Pages로 호스팅하기

1. GitHub에서 새 저장소 생성
   - 저장소 이름: `fingerluck-privacy`
   - Public으로 설정

2. `index.html` 파일 생성
   - 이미 만들어둔 `privacy_policy.html` 내용 복사

3. Settings > Pages에서 GitHub Pages 활성화
   - Source: Deploy from a branch
   - Branch: main

4. URL은 다음과 같이 생성됨:
   `https://[your-username].github.io/fingerluck-privacy/`

## 임시 대안 (Google Docs)

1. Google Docs에서 새 문서 생성
2. 개인정보 처리방침 내용 붙여넣기
3. 파일 > 웹에 게시
4. 게시된 URL 사용

## 무료 호스팅 서비스

1. **Netlify Drop**
   - https://app.netlify.com/drop
   - HTML 파일을 드래그 앤 드롭
   - 즉시 URL 생성

2. **Surge.sh**
   - 터미널에서: `npm install -g surge`
   - `surge` 명령 실행
   - HTML 파일 업로드

3. **Vercel**
   - https://vercel.com
   - GitHub 연동 가능
   - 무료 호스팅