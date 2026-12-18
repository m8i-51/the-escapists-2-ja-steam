# The Escapists 2 日本語化ツール（Windows / Steam、Python不要）

旧日本語化パッチのファイルを丸ごと上書きせず、現行のSteam版に翻訳だけを移す非公式ツールです。Windows標準のPowerShellで動きます。Pythonや管理者権限は不要です。

**対応ビルド：Steam Windows 27474932のみ。** 違うビルドには適用しません。

## ダウンロードするものは2つ

| ファイル | 入手先 | 展開する？ |
| --- | --- | --- |
| `TE2-JA-NoPython-27474932-Guide.zip` | [このリポジトリのReleases](https://github.com/m8i-51/the-escapists-2-ja-steam/releases/latest) | **展開する** |
| `Resourse_Win.zip` | [元の日本語化パッチのリリース](https://github.com/hatosableSAN/TheEscapist2_JALocalizedFiles/releases/tag/MajorUpdate) の Assets | **展開しない** |

## 初回の手順

1. **古い日本語化を試した人は、先にSteamで元に戻す。** ゲームを終了し、Steamライブラリで **The Escapists 2 を右クリック → プロパティ → インストール済みファイル → ゲームファイルの整合性を確認**。完了するまで待ちます。以前にゲームを改変していなければこの手順は不要です。
2. **このリポジトリの配布ZIPを「すべて展開」。** 配布ZIPを右クリック → **すべて展開**。展開された普通のフォルダーで `Apply.cmd` と `TE2-JA.ps1` が並んでいることを確認します。ZIPを開いた画面から直接実行しないでください。
3. **元パッチの `Resourse_Win.zip` を、展開せず `Apply.cmd` と同じフォルダーへ。** 中身をゲームフォルダーに直接コピーしないでください。
4. **今回のスクリプトだけを確認。** 展開済みの `TE2-JA.ps1` を右クリック → **プロパティ → 全般**。配布元を確認し、下に **「許可する」または「ブロックの解除」** があればチェックして **OK**。欄がなければ次へ進みます。Windowsの実行ポリシー全体は変更しません。
5. **ゲームを終了した状態で `Apply.cmd` をダブルクリック。** **`Paste the game folder`** と出たら、Steamライブラリで **The Escapists 2 を右クリック → 管理 → ローカルファイルを閲覧**。開いたエクスプローラーで **Ctrl+L → Ctrl+C**、黒い画面に貼り付けて **Enter**。指定するのは `TheEscapists2.exe` が入ったフォルダーで、`TheEscapists2_Data` の中ではありません。表示が出なければ入力不要です。
6. **`Apply Japanese and back up the original? [y/N]` と出たら `y` → Enter。** **`Installed.`** と表示されたらSteamから起動します。日本語にならなければ、ゲーム内の言語を **English** に設定してください。この移植ツールは英語の表示枠を日本語に置き換えます。

## 途中で止まったら

| 表示 | 対応 |
| --- | --- |
| `Temp` 内の `TE2-JA.ps1` が見つからない | 手順2。ZIP内ではなく展開したフォルダーから実行。 |
| `デジタル署名されていません` | 手順4。解除欄がなければ、直下の手順を参照。 |
| `Paste the game folder` | エラーではありません。手順5で指定。 |
| `Unexpected original. Verify integrity in Steam before trying again.` | 手順1でSteam原本に戻してから、`Apply.cmd` だけを再実行。 |
| `Wrong ZIP` | 元配布先の Assets → `Resourse_Win.zip` を確認。 |
| `Unsupported Steam build` | 非対応のビルドです。ファイルを強制的に上書きしないでください。 |

### 「デジタル署名されていません」かつ、プロパティに解除欄がない場合

1. 展開済みの `TE2-JA.ps1` があるフォルダーをエクスプローラーで開きます。アドレスバーをクリックし、`powershell` と入力して Enter。管理者として起動する必要はありません。
2. 開いた **Windows PowerShell** で、次を実行します。

   ```powershell
   Get-Item -LiteralPath '.\TE2-JA.ps1' -Stream Zone.Identifier
   ```

3. **`Zone.Identifier` が表示された場合だけ**、このリリースから取得したファイルだと確認したうえで、同じ画面でこの1ファイルだけ解除します。

   ```powershell
   Unblock-File -LiteralPath '.\TE2-JA.ps1'
   ```

4. `Apply.cmd` を再実行します。**`Zone.Identifier` がない、または解除後も同じエラーなら**、`Get-ExecutionPolicy -List` で状態を確認します。会社や学校の管理ポリシーがある場合は管理者へ。PC全体の実行ポリシー変更や回避は不要です。

参考：[Microsoft Learn: Unblock-File](https://learn.microsoft.com/powershell/module/microsoft.powershell.utility/unblock-file?view=powershell-5.1)

## 元に戻す

ゲームを閉じて `Restore.cmd` を実行し、確認に `y` と入力します。初回の適用時に作ったバックアップで復元します。バックアップがなければSteamの「ゲームファイルの整合性を確認」でも戻せます。Steamの整合性確認では、ほかの改変ファイルも元に戻る場合があります。

## 何を配布しているか

PowerShellスクリプト、起動・復元用のCMD、手元の2ファイルのどこから読み取るかを記録したコピー位置表、説明書だけです。ゲーム本体・ゲーム素材・元パッチZIP・翻訳本文は収録していません。`resources.assets` を1ファイルだけ変更し、元ファイルと生成結果はSHA-256で照合します。セーブファイル、EXE、DLLには触れません。

対応Steam版の日本語メインメニューを確認し、別フォルダーで適用・復元を検証しました。全ステージやオンラインの動作までは未確認です。未翻訳の箇所も残ります。

元の日本語化パッチ：[hatosableSAN/TheEscapist2_JALocalizedFiles](https://github.com/hatosableSAN/TheEscapist2_JALocalizedFiles)。本ツールはゲーム開発元・販売元の公式パッチではありません。
