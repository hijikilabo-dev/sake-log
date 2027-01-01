# HANDOFF — 缶ログ・酒ログ
更新：2027-01-01 JST（ホームの取り消し表示）
引渡し元：Claude Code／次の担当：未指定
編集状態：開始時は変更なし。今回のbeer-saveと本記録を同じコミットに含める。Web公開版は 2026-12-30-cans。
作業ルート：.（ローカル保存先は導入一覧を参照）
Gitブランチ：claude/canned-alcohol-app-review-jo7w7y
作業開始時のHEAD：7da0e799b7ce7357849cc3d4d0b6b9d388c13658。公開中の gh-pages は f52037865c18691ea70f86ea97916002ddce02cc

## 現在の作業
- 2027-01-01-undo：ホームの取り消し欄で、説明が消えた後も「1本を削除しました」等を残す（kanlog.css）。欄が画面より上にあるときだけそこへ戻す（kanlog-app.js の `note`）。版番号5ファイルを更新。Chromeで深緑393px・生成り320pxの記録・削除・キーボードでの取り消しを確認。iPhone・シミュレーターは未反映。
- 2027-01-01 動作確認（2026-12-31-review、コード変更なし）：シミュレーターで比較画面からの追加、1本削除と取り消し、まるごと削除、ロック画面の2ボタン、1時間後の通知の到着、通知の2ボタン（試験用通知。「終わった」はアプリ終了状態から）を確認。Chromeでオフラインの再読み込み・記録・保存と、公開版 2026-12-30-cans からの更新表示を確認。
- 2026-12-31-review：beer-save/beer-core.js の sessionReview で今回の本数・純アルコール・入力済み金額と前回との差を集計。kanlog-app.js、kanlog.css、index.html、log.html、sw.js、kanlog-maintenance.js、kanlog-release.json を更新。
- Chromeで終了・ロック画面と同じ finish 操作・終了確認からの振り返り、初回・未入力・0円・取り消しを検証。iPhone 16 Proに上書きし起動済み。本人がiPhone 16 Proで終了時の振り返り画面の表示を確認。
- 2026-12-31-pace：beer-save/beer-core.js の sessionPace で同じ本数に達した終了済みの直近10回までを比較。3回以上なら中央値と今回の差、履歴不足なら最後の1本からの経過時間を表示。kanlog-app.js、版番号5ファイル、ios/KanLog/DrinkingActivity.swift・DrinkingAttributes.swift・ios/KanLogWidget/KanLogWidgetBundle.swift を更新。計算テストで履歴不足、同じペース、直近10回と本数の違いを確認。シミュレーターの別画面で早い・遅い・経過時間を確認。iPhone 16 Proへの上書きとアプリ・ウィジェット起動済み。本人がiPhoneのロック画面で飲酒ペースの表示を確認。
- 2026-12-31-compare：飲酒中の「次の1本を比較」でピン留め優先の銘柄一覧に各缶の純アルコール量と追加後の合計を表示。beer-save の kanlog-app.js・kanlog.css・index.html・log.html・sw.js・kanlog-maintenance.js・kanlog-release.json を更新。Chromeで深緑393px・生成り320pxの検索、選択のみで記録が増えないこと、1本追加で14g→50g、終了後の非表示を確認。iPhone 16 Proの上書きと起動済み。本人が実機で比較画面の表示を確認。実機の追加操作は未確認。
- 2026-12-31-grams：beer-save/kanlog-app.js の syncSession から今回の純アルコール合計と最後の銘柄の追加量を渡す。ios/KanLog/DrinkingActivity.swift・DrinkingAttributes.swift・ios/KanLogWidget/KanLogWidgetBundle.swift を更新。テストで14g→50g（次は＋36g）→86g、短時間の重複防止、削除済み銘柄の再選択、終了を確認。シミュレーターの別画面で幅310・360ptを確認。iPhone 16 Proへの上書きとアプリ・ウィジェット起動済み。本人が実機のロック画面で合計と追加量の表示を確認。実機での追加操作は未確認。iOS：CanSymbolに起こしたプルタブと泡を追加。黒地に金色で実寸プレビューを確認。iPhone 16 Proへの上書きインストールとアプリ・ウィジェット起動を確認。本人が実機で新しい缶の表示を確認。ロック画面表示（iOS）：飲酒中に本数・経過時間と「もう1本」「終わった」を表示（ライブアクティビティ、`ios/KanLogWidget`、`DrinkingActivity.swift`、`kanlog-app.js` の `syncSession`）。銘柄名は出さない。シミュレーター（iPhone Air）で表示・2本への更新・終了で消えることを確認。実機は本人が動作確認済み。
- 2026-12-30-cans：ホームに当日の本数分の小さな缶を表示。銘柄のピン留め・検索、中央のバーコードボタン、外観切り替えを配置。
- 2026-12-28-own：各社の利用規約を確認し、ユーザー判断で `beer-catalog.json`・`kanlog-catalog.js`・`update-catalog.yml` を削除。バーコードは登録済みの銘柄を呼び出す。端末の旧辞書の控えは起動時に削除。内蔵ブラウザで登録→照合を確認（Service Worker の登録はこのブラウザで失敗したため、オフライン動作は未確認）。
- 2026-12-24-easy：いつもの値段（`referencePriceYen`）を記録に自動入力し、未設定なら最初の入力値を覚える。ホームのカードに直近3銘柄。履歴は直近7日＋月ごと折りたたみ。値段の一括消去は設定へ。内蔵ブラウザ（幅375/320）で確認。実機はインストールと起動まで確認、画面操作はユーザー未確認。
- 値段：入力欄5か所は9999円まで（保存データ側の上限は変えない）。履歴の購入価格に「登録した値段をすべて消す」（`clearPrices`、基準価格は対象外）。Chrome系の内蔵ブラウザで確認。
- 版 2026-12-22-action：文字は最小12px・補足13px、ボタンは44px以上、日付は「12月22日（火）」表示。
- iOS：通知に「もう1本」「終わった（最後の1本の時刻）」。アイコン長押しの「＋1本」はユーザー判断で削除（`ios/Info.plist` も削除）。`window.kanlogAction`（`kanlog-app.js`）を呼ぶ。
- 削除：今日のログ・履歴の各行に「削除」、飲酒セッション（一覧と日時修正画面）に「まるごと削除」（`removeSession`）。確認あり・取り消し可。Chrome で確認、シミュレーター・実機は未確認。
- バックアップの自動保存はユーザー判断で保留（未実装）。
## 既存の状態（公開済み）
- 名前「缶ログ。」。書き出しファイル名・コード内の説明・README は「缶ログ」のまま（ユーザー承認）。
- 飲酒終了の確認：最後の1本から1時間で、Webはホームに表示、iOSはローカル通知（`FinishReminder`）。
- 商品辞書は廃止。`tools/catalog` は停止中の記録として残置。公開中の新旧URLから商品データは削除済み、自動収集のワークフローもなし。git の履歴には旧データが残る。
- iOS のアップロード済みビルドは1（審査は未申請。申請はユーザーの指示があるまでしない）。
## 次の具体的作業
0. 次の Web 公開時は版番号を上げる（ロック画面表示の `kanlog-app.js` 変更は未公開）。
1. iPhone実機で、カメラの読み取り、削除、通知とロック画面のボタンを確認する。iPhoneのSafariでのオフライン動作も未確認。
2. App Store 用の次回提出時はビルド番号を上げて再アーカイブする。
3. 公開元は hijikilabo-dev/sake-log。旧URL は hijikilabo.github.io 側の sync-sake-log（定期・手動）で同期。
## 変更ファイル（5a0bff1 との差）
- beer-save：index.html・log.html（同一）、kanlog-app.js、kanlog-theme.js、kanlog.css、sw.js、kanlog-maintenance.js、kanlog-release.json。引き継ぎは docs/HANDOFF.md。
## 検証（2026-12-30）
- 試用版でワインの登録、缶からの編集画面表示、再読み込み後の記録・ピン留め・外観の保持を確認。iPhoneへの上書き前後で保存内容が一致。本人がデザインを確認。
- 公開時に構文・版・キャッシュ対象を確認。旧URLへの同期成功。新旧URLとも変更8ファイルが実機版と一致し、新URLでホーム表示を確認。
- 過去（12/22）にシミュレーターで通知の到着・ボタン表示・「もう1本」を確認（90秒の一時設定）。
## 必要な参照先
- `tools/catalog/README.md`、`ios/README.md` の関連節。
