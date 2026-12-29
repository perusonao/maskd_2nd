# MASKD Ver.1.9.0

スマートフォン縦画面向けの1対1心理戦カードゲームです。Flutter Webを最初の対象とし、Android/iOSへ展開できる構造で実装しています。

## スマホで遊ぶ

[MASKDをブラウザで起動する](https://perusonao.github.io/maskd_2nd/)

スマートフォンでは縦向きで開いてください。ホーム画面へ追加すると、PWAとしてアプリに近い表示で起動できます。

## 実装モード

- チュートリアル：操作→結果→1つの学びで進む全7 Lesson
- CPU初級：高い数字を温存し、弱い札では撤退しがちな（時々ゆらぐ）読みやすいCPU
- CPU中級：公開履歴を読み、高数字の早出し、ブラフ、撤退、奇襲を組み合わせるCPU
- オンライン対戦：準備中の導線

## Ver.1.9.0ルール

- 各プレイヤーは数字0〜5を1枚ずつ持つ。手札はSUN / MOON / DARK / AIR / KAOSを1枚ずつ＋基本属性（SUN / MOON / DARK）を1枚で、数字への割り当てはランダム
- 両者の間で、同じ属性・数字のカードは存在しない
- 両者がカードを出すと、決戦／撤退を選ぶ前に相手カードの数字が公開される（属性は伏せたまま）
- 看破：使用済みカードと自分の手札から相手の属性候補を表示し、1つに絞れたら「看破」になる
- 最後の1枚どうしの最終ラウンドは、決戦の得点が2倍
- 試合終了時にラウンドごとの勝敗・得点の内訳を表示する
- 山札とカード補充はなく、両者が同時にカードと「決戦 / 撤退」を選ぶ
- 決戦の勝者は、敗者カードの数字を得点として獲得する
- 両者撤退では双方が撤退カードを消費し、場のカードを非公開のまま手札へ戻す
- 片方だけ撤退した場合、決戦側は奇襲を使って強制決戦するか、カードを場に残して相手に再選択させる
- 撤退カードは各2枚、奇襲カードは各1枚。回復しない
- 双方が手札を使い切った時点で得点を比較する

### 属性相性

- MOON > DARK > SUN > MOON
- 同じ属性は大きい数字が勝つ
- AIRは自分の数字が相手以上なら引き分け、下回れば負け（AIR同士も同じ）
- KAOSはAIRに数字を問わず勝つ
- KAOSが絡むAIR以外の対戦は数字勝負
- KAOS 0/1は数字5に勝ち、KAOS 5は数字1に負ける
- 同じ数字でKAOS対非KAOSの場合は非KAOSが勝つ。ただしKAOS 5は非KAOS 5に勝つ

属性判定は旧MASKDリポジトリの`judge()`をVer.1.9.0用の純粋なDartロジックとして移植しています。親/子、山札、補充、入替、終盤2倍、残り手札ボーナスは採用していません。

## 構成

```text
lib/
├─ app/                         # アプリとTheme
├─ core/
│  ├─ analytics/               # 計測イベントと差し替え可能なサービス
│  └─ constants/
├─ features/
│  ├─ home/                    # モード選択
│  ├─ game/
│  │  ├─ models/               # UI非依存のゲーム状態
│  │  ├─ logic/                # 勝敗、状態遷移、CPU戦略
│  │  │  └─ cpu/
│  │  ├─ state/                # Riverpodコントローラー
│  │  └─ widgets/              # カード、情報表示
│  ├─ tutorial/                # 7 Lessonの状態と画面
│  └─ settings/
└─ shared/
   └─ layout/                  # スマートフォン縦画面フレーム
```

## 設計方針

- `GameEngine`と`BattleRules`はFlutter Widgetから独立させ、単体テスト可能にする
- ラウンド進行は`GamePhase`による状態機械として管理する
- CPUは`CpuStrategy`を実装し、難易度と将来のキャラクター性を差し替え可能にする
- CPUの入力には公開済みカードと行動履歴だけを渡し、プレイヤーの現在の裏向きカードを渡さない
- Analyticsは`AnalyticsService`を差し替える構造とし、現在は外部送信しないno-op実装を使用する
- SafeAreaと最大幅430pxのフレームを使い、PCではスマートフォン幅で中央表示する
- 現在は画面数が少ないため`go_router`を導入せず、Flutter標準のNavigatorを使用する

## Analyticsイベント

以下のイベント名を定義済みです。

- `tutorial_started`
- `tutorial_lesson_started`
- `tutorial_lesson_completed`
- `tutorial_completed`
- `cpu_beginner_started` / `cpu_beginner_completed`
- `cpu_intermediate_started` / `cpu_intermediate_completed`
- `retreat_used`
- `ambush_used`
- `battle_started`
- `battle_result`

Firebaseなどを導入する場合は`analyticsServiceProvider`をoverrideします。

## 検証

```shell
flutter analyze
flutter test
flutter build web
```

`main`へpushすると、GitHub Actionsが`/maskd_2nd/`をベースパスとしてWeb版をビルドし、GitHub Pagesへ自動デプロイします。
