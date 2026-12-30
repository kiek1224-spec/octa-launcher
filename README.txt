옥타 런처 1.1.1  |  KDE Plasma 6 테스트판
Octa Launcher 1.1.1  |  English guide below

빈 바탕화면에서 마우스 왼쪽 버튼을 약 0.5초 누르면 커서 주변에 여덟 칸이 열립니다.
처음에는 모든 칸이 비어 있습니다. Preview.png에서 첫 화면을 볼 수 있습니다.

설치
1. 받은 ZIP을 풉니다. .plasmoid 파일은 그대로 둡니다.
2. 바탕화면을 우클릭하고 편집 모드에서 '위젯 추가'를 엽니다.
3. 새 위젯 메뉴에서 '로컬 파일에서 위젯 설치'를 선택한 뒤
   Octa-Launcher-1.1.1.plasmoid 파일을 엽니다. 메뉴 이름은 버전에 따라 다릅니다.
4. 위젯 목록에서 '옥타 런처' 또는 'Octa Launcher'를 찾아 바탕화면에 한 번만 추가합니다.
   배치는 '폴더 보기'여야 합니다. 패널에는 추가하지 마세요.
5. 편집 모드를 끝내면 파란 아이콘이 사라집니다. 정상 동작입니다.

사용
• 빈 곳을 길게 누르고 손을 뗀 뒤 ＋를 눌러 앱을 검색하고 등록합니다.
• 아이콘을 누르면 앱이 열립니다. 아이콘에 마우스를 올리고 작은 ×를 누르면
  바로가기만 지워집니다. 설치된 앱은 유지됩니다.
• 메뉴 오른쪽 위의 ×로 닫습니다. Esc는 한 단계 뒤로 갑니다.
• 숫자 1부터 8은 정오 방향 오른쪽 칸부터 시계 방향입니다.
  화살표로 고르고 Enter로 실행할 수 있습니다.

문제 해결과 제거
• 열리지 않으면 바탕화면 설정에서 배치가 '폴더 보기'인지 확인합니다.
  편집 모드가 꺼진 상태에서 아이콘과 위젯을 피해 빈 곳을 누르세요.
• KDE의 내부 기능을 사용하므로 Plasma 버전에 따라 동작이 달라질 수 있습니다.
  Arch Linux, Plasma 6.8.4 환경에서 패키지 설치·제거와 구성 요소를 검사했습니다.
  다른 배포판 및 Plasma 버전에서는 아직 확인하지 않았습니다.
• 제거하려면 편집 모드로 들어가 파란 팔각형 위젯을 제거합니다.
  설치 파일까지 제거하는 명령은 아래 영문 안내 끝에 있습니다.
• 바로가기는 현재 사용자의 Plasma 설정에 저장됩니다.
  Tela Circle 테마는 선택 사항이며, 해당 아이콘이 없으면 시스템 아이콘을 씁니다.
  원본 앱, 배경화면, 타사 아이콘 테마는 포함하지 않습니다.

────────────────────────────────────────

Octa Launcher 1.1.1  |  Test build for Plasma 6

Unzip this bundle once. Leave the .plasmoid file intact.
On a Folder View desktop, enter Edit Mode and open Add Widgets.
Choose Get New Widgets → Install Widget From Local File and select the .plasmoid.
Find Octa Launcher and add one instance to the desktop, outside any panel.
Exit Edit Mode. The blue handle is only visible while editing.

Hold the left mouse button on blank desktop space for about half a second,
then release. Choose + to search for an app. Click an app to launch it.
Hover and click its small × to clear the shortcut. The large × closes the menu.
Esc goes back. Press 1–8 clockwise from just right of twelve o'clock,
or use the arrow keys and Enter.

This widget uses private Plasma interfaces for Folder View and app discovery.
Package installation, removal and component tests were run on Arch Linux
with Plasma 6.8.4. Other versions and distributions have not been verified.
The menu uses Korean for Korean locales and English otherwise.
Slots start empty and are stored in your local Plasma configuration.
The local Tela Circle theme is optional. System icons are used as a fallback.

Optional terminal commands, run from the extracted folder without sudo

Install
kpackagetool6 -t Plasma/Applet -i ./Octa-Launcher-1.1.1.plasmoid

Upgrade an existing org.local.octa installation
kpackagetool6 -t Plasma/Applet -u ./Octa-Launcher-1.1.1.plasmoid

If the old version stays visible after upgrading, log out and back in.
To uninstall, remove the widget from the desktop in Edit Mode, then run
kpackagetool6 -t Plasma/Applet -r org.local.octa

The .plasmoid archive contains the QML source and two SVG icons.
License information is in LICENSE.txt and in the widget archive.
