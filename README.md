# MASKD

スマートフォン縦画面を最優先に開発する、1対1心理戦カードゲームのFlutterプロジェクトです。

現在はゲームルールやカード、CPU対戦処理を実装せず、開発基盤のみを用意しています。

## 技術方針

- Flutter Webを最初の対象とし、Android/iOSへの展開を妨げない実装にする
- 状態管理にはRiverpodを使用する
- ゲームロジックをFlutter Widgetから分離する
- 画面はSafeArea内に表示し、最大幅430pxの縦画面レイアウトを使用する
- PCブラウザではプレイ領域をスマートフォン相当の幅で中央表示する
- 基本操作を1画面内で完結させ、不要なスクロールを作らない
- Flameは使用しない
- ゲームルール確定前にルールや対戦ロジックを推測して実装しない
- CPU対戦とオンライン対戦は、同じゲームロジックを利用できる境界を設けて追加する

## ディレクトリ構成

```text
lib/
├─ main.dart
├─ app/
│  ├─ app.dart
│  └─ theme/
│     └─ app_theme.dart
├─ core/
│  └─ constants/
│     └─ app_dimensions.dart
├─ features/
│  ├─ home/
│  │  └─ home_screen.dart
│  ├─ game/
│  │  ├─ models/
│  │  ├─ logic/
│  │  ├─ state/
│  │  └─ widgets/
│  ├─ tutorial/
│  └─ settings/
└─ shared/
   └─ layout/
      └─ portrait_app_frame.dart
```

`features/game/models`と`logic`はFlutterやRiverpodへ依存させず、ルールを単体テストできる形を基本とします。`state`はロジックとUIの橋渡し、`widgets`は表示に専念します。

## 画面遷移

現在はホーム1画面だけなので、ルーティングパッケージは導入していません。チュートリアルや設定など、独立した画面が実装対象になった時点で`app/router.dart`を追加し、`go_router`の導入を検討します。

## ゲーム実装の入口

ゲーム仕様確定後、次の順番で実装します。

1. `features/game/models`にルール上の値を表すモデルを定義する
2. `features/game/logic`にUI非依存のゲーム判定を実装し、単体テストを作る
3. `features/game/state`にRiverpodの状態と操作APIを定義する
4. `features/game/widgets`から状態を購読して画面を構成する

CPUやオンライン通信はゲーム判定へ直接組み込まず、プレイヤーの入力を提供する別の実装として追加します。

## 開発時の確認

```shell
flutter analyze
flutter test
flutter build web
```
