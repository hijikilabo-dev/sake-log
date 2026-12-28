# HANDOFF — 缶ログ・酒ログ
更新：2026-12-28 JST（版 2026-12-28-own：同梱の商品データと自動収集を外した。未コミット・未公開・実機未反映）
引渡し元：Claude Code／次の担当：未指定
編集状態：2026-12-28-own は未コミット。実機・公開（新旧URL）は 2026-12-24-easy のまま
作業ルート：.（ローカル保存先は導入一覧を参照）
Gitブランチ：claude/canned-alcohol-app-review-jo7w7y
HEAD：b3144926b129918f7d37798b320ed369d0efe7f9（2026-12-28-own の変更は未コミット）。公開中の gh-pages は ded99fd82e183e2ffe52c3e6f8a0299eb2f35ee8（2026-12-24-easy）

## 現在の作業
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
- 商品辞書は廃止。`tools/catalog` は停止中の記録として残置。公開中の版には、反映するまで辞書と月2回の自動収集（次回 2027-01-01）が残る。git の履歴にも旧データは残る。
- iOS のアップロード済みビルドは1（審査は未申請。申請はユーザーの指示があるまでしない）。
## 次の具体的作業
1. 版 2026-12-28-own：ユーザー確認後にコミット・push・gh-pages 公開（gh-pages の beer-catalog.json・旧 beer-catalog.js・update-catalog.yml も削除）。旧URL側の `sync-sake-log.py` は beer-catalog.json を必須にしているため、hijikilabo.github.io の修正と旧ファイル削除が必要（要確認）。
2. 実機で未確認：削除ボタン、通知のボタン2つ、文字の見え方、カメラの読み取り。
3. iOS版へ入れるときはビルド番号を上げて再アーカイブする。
4. 公開元は hijikilabo-dev/sake-log。旧URL hijikilabo.github.io/sake-log は hijikilabo.github.io 側の sync-sake-log（定期・手動）でコピーされる。2026-12-22 は手動実行して両URLの版を確認。
5. 旧 beer-catalog.js の削除は上の1に含める。
## 変更ファイル（35a9794 との差）
- beer-save：index.html・log.html（同一）、kanlog-app.js、beer-core.js、kanlog.css、sw.js、kanlog-maintenance.js、kanlog-release.json
- ios：KanLogApp.swift、WebViewController.swift
## 検証（今回・2026-12-22）
- Web（Chrome・幅320/393）：横はみ出しなし、最小12px、44px未満のボタンなし、追加・終了・二重追加の確認を確認。
- iOS シミュレーター（iOS 27.3・iPhone 17 Pro）：通知の到着とボタン2つの表示、「もう1本」で本数増、を確認（当時の長押し機能はその後削除）（通知は90秒に縮めた一時コピー）。
- 未確認：通知の「終わった」を押す操作、実機、版 2026-12-13 系の過去の検証は上記 git 履歴を参照。
## 必要な参照先
- `tools/catalog/README.md`、`ios/README.md` の関連節。
