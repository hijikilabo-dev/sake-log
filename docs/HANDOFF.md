# HANDOFF — 缶ログ・酒ログ
更新：2026-12-13 JST（外観ごとの全画面配色を公開後）
引渡し元：Claude Code／次の担当：未指定
編集状態：版 2026-12-13-color を開発ブランチと gh-pages に公開済み。実機（iPhone 16 Pro）にも上書きインストール済み
作業ルート：.（ローカル保存先は導入一覧を参照）
Gitブランチ：claude/canned-alcohol-app-review-jo7w7y
HEAD：このコミット（配色の変更は c57e04c）。公開中の gh-pages：cfe7207（版 2026-12-13-color・辞書599件。旧 beer-catalog.js は残置）

## 現在の作業
- 深緑と金・生成りと緑の2テーマ。設定で切り替え、画面内とタブのアイコン、iOS はホーム画面アイコンも連動（`kanlog-theme.js`、`WebViewController.swift` の `AppearanceBridge`）。
- アイコンは新デザインが正。icon-192/512.png・icon.svg（PNG埋め込み）・旧 AppIcon も深緑版に置き換え済み。maskable の丸型では右上の泡の端が少し欠ける可能性。
- 版 2026-12-13-color：外観ごとに全画面の色を変更（深緑は暗い画面＋金、生成りは黄なり＋緑・茶）。iOS はステータスバー等の明暗も連動。色は `kanlog.css` 末尾の変数。
- 版 2026-12-13-icon（未コミット・未公開・実機未反映）：アイコンの缶を大きくし文字を下端へ（案A、ユーザー選択）。Android 用に余白つきの icon-maskable-512.png を追加（泡が欠ける件は解消）。上の公開情報は 2026-12-13-color のもの。
## 既存の状態（公開済み）
- 名前「缶ログ。」。書き出しファイル名・コード内の説明・README は「缶ログ」のまま（ユーザー承認）。
- 飲酒終了の確認：最後の1本から1時間で、Webはホームに表示、iOSはローカル通知（`FinishReminder`）。
- 商品辞書は `beer-catalog.json` と `kanlog-catalog.js`。1日・15日に `.github/workflows/update-catalog.yml` が収集し、開発ブランチと gh-pages へ反映（承認済み）。
- iOS のアップロード済みビルドは1（審査は未申請。申請はユーザーの指示があるまでしない）。
## 次の具体的作業
1. このコピーの origin は移転前の URL（移転先 hijikilabo/sake-log。push は転送される）。変更はユーザーに確認。
2. 実機で、アイコン切り替え、1時間後の通知（缶追加で付け替え、終了で取り消し）、カメラの読み取り、辞書の取得を確認。
3. iOS版へ入れるときはビルド番号を上げて再アーカイブする。
4. 12/15 の定期実行の結果を確認（Actions「Update barcode catalog」）。
5. gh-pages の旧 beer-catalog.js は、前の版の利用者がいなくなった頃に削除してよいか確認。
## 変更ファイル（cb2b006 との差）
- beer-save：kanlog-theme.js・icon-forest.png・icon-linen.png（新規）、index.html・log.html（同一）、kanlog.css、sw.js、manifest.webmanifest、icon.svg・icon-192/512.png、kanlog-maintenance.js、kanlog-release.json
- ios：WebViewController.swift、project.pbxproj、Assets（AppIconForest・AppIconLinen 追加、AppIcon 差し替え）
## 検証（今回）
- Web（Playwright・Chrome・スマホ幅・手元）：辞書599件、JAN 4901004006714→アサヒスーパードライ、30分で非表示・61分で確認表示、外観の切り替えと再読み込み・log.html・オフラインでの保持、保存対象21件。
- iOS（シミュレーター iPhone 18 Pro Max・iOS 27.2）：ビルド成功、深緑→生成り→深緑の切り替え、再起動後の保持、ホーム画面の名前「缶ログ。」とアイコン、JAN照合。
- 通知：待ち時間だけ90秒に縮めた一時ビルドで受信を確認（本体は1時間のまま）。付け替え・取り消し、実機は未確認。
- 公開版（Playwright・Chrome）：版 2026-12-13-theme で上の Web の項目がすべて同じ結果。旧版からの更新のお知らせ表示は未確認。
- 実機（iPhone 16 Pro）：既存アプリへ a03c55e の版を上書きし起動。以前の記録が残ることをユーザーが確認。外観切り替え・通知・カメラは未確認。
- 版 2026-12-13-color：Chrome で全画面を撮影、シミュレーターで両テーマ、公開版で辞書599件・JAN・61分の確認表示・外観の保持を確認。実機の見え方はユーザー確認（詳細な指摘なし）。
## 必要な参照先
- `tools/catalog/README.md`、`ios/README.md` の関連節。
