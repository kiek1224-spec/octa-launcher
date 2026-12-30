# Octa Launcher · 옥타 런처

Hold the left mouse button on a blank part of your KDE Plasma desktop for about half a second. Eight shortcuts appear around the pointer. Release the button, then click an app or press a number from 1 to 8.

![Octa Launcher with six example shortcuts and two empty slots](images/preview.png)

*Example using a local Tela Circle icon theme. Your first menu starts with [eight empty slots](images/empty.png).*

## Install on Plasma 6

1. Download `Octa-Launcher-1.1.1.plasmoid` from [Releases](https://github.com/kiek1224-spec/octa-launcher/releases) or build it from the source below.
2. In desktop Edit Mode, open **Add Widgets → Get New Widgets → Install Widget From Local File** and choose the file.
3. Add **Octa Launcher** once to the **Folder View** desktop. Exit Edit Mode. The blue handle disappears until you edit the desktop again.

Click **+** to search installed apps. Hover over an icon and click its small **×** to remove the shortcut. The large **×** closes the menu. **Esc** goes back. Numbering runs clockwise, starting just to the right of twelve o’clock. You can also use the arrow keys and Enter.

## Compatibility

This is a test build for Plasma 6 on Linux. The widget uses internal Folder View input handling and the private Kicker app model. Compatibility may change between Plasma releases. Packaging and component tests were run on Arch Linux with Plasma 6.8.4. Other versions and distributions remain unverified. Place the widget on the desktop, not in a panel.

The widget keeps shortcut IDs in the local Plasma configuration. It uses system icons when the optional Tela Circle Blue app theme is absent. No icon theme, wallpaper or third-party applications are bundled.

## 한국어 안내

바탕화면 배치를 **폴더 보기**로 설정해 주세요. 편집 모드에서 **위젯 추가 → 새 위젯 → 로컬 파일에서 위젯 설치**로 `.plasmoid` 파일을 열고 바탕화면에 옥타 런처를 하나 추가하세요. 편집을 마치면 파란 로고가 숨겨집니다.

빈 곳에서 왼쪽 버튼을 약 0.5초간 누른 뒤 손을 떼세요. **＋**로 앱을 등록하고, 아이콘 위의 작은 **×**로 바로가기만 지울 수 있습니다. 제거하려면 편집 모드에서 파란 로고를 찾아 위젯을 삭제하세요. [설치 및 문제 해결 안내](README.txt)

## Build and test

Run `python3 build.py` at the repository root. It creates a widget package and a ZIP with the bilingual guide in `dist/`. No compilation is needed. To install the built widget for the current user, run

```sh
kpackagetool6 -t Plasma/Applet -i ./dist/Octa-Launcher-1.1.1.plasmoid
```

Use `-u` instead of `-i` to update. To uninstall, first remove the widget in Edit Mode and then run `kpackagetool6 -t Plasma/Applet -r org.local.octa`.

Run `qmltestrunner -input tests` in a Plasma 6 test environment with Qt Quick Test, Kirigami, KQuickControlsAddons and Kicker. The integration fixtures expect a fresh profile without Tela Circle, at least eleven visible apps, Firefox, and either an English or Korean locale.

## Credits

Concept and interaction design by **kiek1224-spec**. Developed with assistance from OpenAI Codex. [MIT license](LICENSE).
