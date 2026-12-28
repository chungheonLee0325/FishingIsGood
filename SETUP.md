# 낚시 프로젝트 · Windows

공개 데모 버전입니다. 추가 아트 비교 브랜치나 별도 비공개 파일 없이 기본 게임을 실행합니다.

Unity Hub에서 6000.3.23f1을 설치하고 에디터 라이선스를 활성화합니다. PowerShell 7에서 저장소 루트의 다음 명령을 실행합니다.

~~~powershell
pwsh -NoProfile -File .\Setup.ps1
~~~

최초 실행은 패키지를 복원하고 스크립트를 컴파일한 뒤 FishingV2Prototype.unity를 엽니다. 설치 경로가 다르면 -UnityPath "D:\Unity\6000.3.23f1\Editor\Unity.exe"를 추가합니다. -CheckOnly는 설치와 파일을 검사하고 -NoOpen은 임포트 후 에디터를 열지 않습니다. -PrepareOnly는 프로젝트 구성 파일만 확인합니다. 첫 패키지 복원에는 인터넷이 필요할 수 있습니다.
