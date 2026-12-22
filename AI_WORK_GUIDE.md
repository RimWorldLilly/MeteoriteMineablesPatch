# AI 작업 가이드 — Meteorite Mineables Patch

이 문서는 이 모드에만 해당하는 프로젝트 안내입니다. 공통 개발·문서·버전·빌드 규칙은 반드시 [RimWorldModBase README.MD](https://github.com/RimWorldLilly/RimWorldModBase/blob/master/README.MD)를 따릅니다.

## 프로젝트 개요

- 모드 이름: Meteorite Mineables Patch
- PackageId: Lilly.Meteorite.Mineables
- 저장소: https://github.com/RimWorldLilly/MeteoriteMineablesPatch
- About에 기재된 지원 버전: RimWorld 1.6, 1.7
- 주요 기능: 자원 운석 생성에 사용되는 광물 덩어리 개수 범위 조정
- 기본 범위: 25~100

## 실제 파일 구조

| 경로 | 역할 |
|---|---|
| About/About.xml | 게임에 표시되는 모드 이름, PackageId, 지원 버전, 설명 및 버전 |
| MeteoriteMineablesPatch/ModUI.cs | Mod 초기화, 모드 설정 화면 및 설정 카테고리 |
| MeteoriteMineablesPatch/Settings.cs | ModSettings 저장·로드 및 운석 광물 개수 범위 적용 |
| MeteoriteMineablesPatch/MyLog.cs | RimWorld 로그에 모드·클래스·메서드 정보를 붙여 출력 |
| MeteoriteMineablesPatch/MeteoriteMineablesPatch.csproj | C# 프로젝트와 참조 DLL 설정 |
| MeteoriteMineablesPatch.sln | 솔루션 |
| Build.bat | 솔루션 빌드 실행 |
| README.md | 언어별 안내 문서의 시작 페이지 |
| README.ko.md / README.en.md | 한국어 및 영어 사용자 문서 |
| CHANGELOG.txt | 변경 이력 |

## 기능 구현

### 설정 UI

ModUI 클래스가 Mod를 상속합니다. 생성자에서 GetSettings를 호출해 설정 객체를 가져온 다음 Settings.SetValue를 호출합니다.

설정 카테고리는 자원 운석 모드입니다. UI에는 Debug 체크박스와 최소·최대 개수의 숫자 입력란이 있습니다. 최소·최대의 기본값은 각각 25와 100입니다.

### 범위 적용

Settings 클래스는 RimWorld의 ModSettings를 상속합니다.

- onDebug는 onDebug 키로 저장하며 기본 저장값은 false입니다.
- 최소 개수는 RangeMin 키로 저장하며 기본값은 25입니다.
- 최대 개수는 RangeMax 키로 저장하며 기본값은 100입니다.
- 설정 저장 및 로드 과정에서 SetValue를 호출합니다.
- SetValue는 리플렉션으로 ThingSetMaker_Meteorite의 public static 필드 MineablesCountRange를 찾고, IntRange(min, max)로 값을 교체합니다.
- 대상 필드를 찾지 못하면 경고를 기록하고, 예외가 발생하면 오류를 기록합니다.

현재 구현에는 최소·최대 입력값의 유효성 검사나 자동 보정이 없습니다. UI와 설정 적용 동작을 수정할 때 min이 max보다 커지는 경우와 음수 입력을 어떻게 처리할지 명시적으로 결정해야 합니다.

### Debug 옵션

현재 코드에서 onDebug는 저장 및 로드되지만 다른 기능의 실행 여부를 제어하는 데 사용되지 않습니다. 이 체크박스를 실제 디버그 로깅 제어로 연결하려면 MyLog 호출부와 옵션 사용 위치를 함께 수정해야 합니다. 현 상태를 README에서 동작하는 디버그 필터로 설명하지 않습니다.

### 로그

MyLog는 Message, Warning, Error를 제공하며 호출 클래스·메서드·줄 번호와 어셈블리 이름을 로그 앞에 표시합니다. 각 로그 메서드의 print 기본값은 true입니다.

## 의존성 및 호환성 주의

About/About.xml의 modDependencies는 주석 처리되어 있어 명시적인 필수 모드 의존성은 선언되어 있지 않습니다. 프로젝트 파일에는 Harmony DLL 참조가 있지만 현재 확인한 소스에는 Harmony 인스턴스 생성이나 패치 등록 코드가 없습니다. 프로젝트 참조만으로 Harmony가 런타임 필수 의존성이라고 단정하지 않습니다.

About/About.xml은 RimWorld 1.6과 1.7을 지원 버전으로 표시합니다. 코드를 변경할 때는 사용자가 정한 현재 작업 대상인 RimWorld 1.7을 우선 확인하고, 1.6 호환성을 보장한다고 추측하지 않습니다.

## 기존 프로젝트의 기술적 상태

이 저장소는 공통 템플릿의 최신 구조로 아직 이전되지 않은 레거시 프로젝트입니다.

- 솔루션은 저장소 루트에 있고 C# 프로젝트는 MeteoriteMineablesPatch 폴더 아래에 있습니다.
- 프로젝트는 구형 MSBuild 형식이며 TargetFrameworkVersion은 v4.8입니다.
- 프로젝트 참조에는 게임 DLL 경로가 RimWorldWin64_Data/Managed 아래로 지정되어 있고 UnityEngine.CoreModule 참조도 남아 있습니다.
- Harmony 참조 경로도 프로젝트 파일에 상대경로로 직접 지정되어 있습니다.
- 이 경로와 참조 구조는 RimWorld 1.7 공통 템플릿 규칙과 일치하는지 별도로 재검토해야 합니다. 문서 작업만으로 프로젝트 참조를 임의 변경하지 않았습니다.

빌드 스크립트는 현재 솔루션을 호출합니다. 실제 빌드는 해당 컴퓨터의 .NET Framework 4.8 타깃 팩과 프로젝트에 지정된 게임·Harmony 참조 DLL이 존재해야 성공할 수 있습니다. 확인하지 않은 빌드 성공을 보고하지 않습니다.

## 확인이 필요한 기존 메타데이터

About/Manifest.xml과 About/ModSync.xml에는 Capture Them (Continued), CaptureThemLilly 및 emipa606/CaptureThem을 가리키는 값이 남아 있습니다. 현재 모드의 PackageId와 저장소가 아니므로 이 파일들을 이 모드의 정확한 의존성·배포 정보로 취급하지 않습니다. 해당 파일을 사용하는 외부 도구가 있는지 확인한 뒤 별도 정리해야 합니다.

## 문서 및 변경 시 주의사항

- 기능이나 옵션의 실제 구현을 확인한 후 README.ko.md와 README.en.md를 같은 범위로 갱신합니다.
- README.md는 문서 링크와 짧은 소개만 유지합니다.
- About/About.xml의 description에는 짧은 개념 설명과 언어별 README 링크만 둡니다. 상세 동작은 언어별 README에 둡니다.
- About의 modVersion PATCH는 해당 커밋까지 포함한 기본 브랜치의 누적 커밋 수와 맞춥니다. 기능 추가·제거가 없다면 기존 MAJOR.MINOR를 유지합니다.
- 모든 커밋에 CHANGELOG.txt를 함께 갱신합니다.
- Build.bat과 경로 규칙 등 공통 조건은 베이스 README를 다시 확인합니다.
