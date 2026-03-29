---
name: fix-deps
description: nix develop 環境で依存不足エラーが発生したとき、flake.nix を調整して解決する
---

# Nix 依存関係の修正

コマンド実行（gem install, bundle install, ツール起動など）が依存不足で失敗したとき、
`flake.nix` にパッケージを追加して問題を解決する。

## 発動条件

以下のようなエラーが発生したときにこの Skill を適用する:

- **ヘッダ/ライブラリが見つからない**: `fatal error: xxx.h: No such file or directory`, `cannot find -lxxx`, `library not found`
- **pkg-config 失敗**: `Package xxx was not found`, `pkg-config --cflags xxx failed`
- **共有ライブラリ不足**: `error while loading shared libraries: libxxx.so`, `cannot open shared object file`
- **コマンド不在**: `command not found`, `No such file or directory`（バイナリ実行時）
- **ネイティブ拡張ビルド失敗**: `extconf.rb failed`, `mkmf.rb can't find header`, `ERROR: Failed to build gem native extension`
- **その他**: エラーメッセージに含まれるライブラリ名やパッケージ名から依存不足と判断できる場合

## 手順

### 1. エラーの分析

失敗したコマンドの出力**全体**から、不足している依存を**すべて**特定する。
最初のエラーだけでなく出力を最後までスキャンすること（複数の依存が同時に不足していることが多い）。

- エラーメッセージ内のヘッダ名（`.h`）、ライブラリ名（`-l`, `.so`）、コマンド名を抽出する
- Gem のネイティブ拡張の場合、`mkmf.log` や `extconf.rb` の出力も確認する
- `bundle install` で複数 Gem が失敗している場合、各 Gem のエラーをすべて確認する

### 2. nixpkgs パッケージの特定

不足している依存に対応する nixpkgs パッケージを特定する。

- `nix-locate` が使えない前提で、一般的な対応表と推論で特定する
- よくあるマッピング例:

| 不足している依存 | nixpkgs パッケージ |
|---|---|
| `libpq`, `pg_config` | `postgresql` |
| `libmysqlclient`, `mysql_config` | `mysql80` |
| `libcurl` | `curl` |
| `libssl`, `openssl/ssl.h` | `openssl` |
| `libxml2`, `xmllint` | `libxml2` |
| `libxslt`, `xsltproc` | `libxslt` |
| `sqlite3.h`, `libsqlite3` | `sqlite` |
| `libffi`, `ffi.h` | `libffi` |
| `libreadline` | `readline` |
| `libncurses` | `ncurses` |
| `libgmp` | `gmp` |
| `imagemagick`, `MagickWand` | `imagemagick` |
| `libvips` | `vips` |
| `libjpeg` | `libjpeg` |
| `libpng` | `libpng` |
| `libwebp` | `libwebp` |
| `libgit2` | `libgit2` |
| `cmake` | `cmake` |
| `node`, `npm` | `nodejs` |
| `yarn` | `yarn` |
| `python3` | `python3` |
| `libsass` | `libsass` |
| `shared-mime-info` | `shared-mime-info` |
| `tzdata` | `tzdata` |

- 上記にない場合は、ライブラリ名や `.pc` ファイル名から推測する
- 確信が持てない場合は `nix search nixpkgs <keyword>` で検索を試みるか、ユーザーに確認する
  - **注意**: `nix search` は `nix develop -i` の外で直接実行する（`nix` コマンド自体は `buildInputs` に含まれないため、`-i` 環境内では使えない）

### 3. `flake.nix` の修正

`flake.nix` を読み取り、適切な箇所にパッケージを追加する。

#### 3a. `buildInputs` への追加

- `buildInputs` の既存エントリを確認し、重複しないことを確認する
- 適切なセクション（コメントで分類されている場合はそのカテゴリ）に追加する
- 既存のコメント分類に合わない場合は、適切なコメントを付けて追加する

#### 3b. `NIX_LD_LIBRARY_PATH` への追加

共有ライブラリ（`.so`）を提供するパッケージは、`buildInputs` に加えて `NIX_LD_LIBRARY_PATH` の `makeLibraryPath` リストにも追加する。
Gem のネイティブ拡張は `dlopen` で共有ライブラリを実行時にロードすることが多く、`buildInputs` だけではビルドは通っても実行時に `cannot open shared object file` で失敗する場合がある。

以下のように判断する:
- **両方に追加**: 共有ライブラリを提供するパッケージ（`openssl`, `postgresql`, `libxml2`, `vips` 等）
- **`buildInputs` のみ**: ビルドツール・コマンドラインツール（`cmake`, `pkg-config`, `nodejs` 等）

### 4. 修正の検証

修正後、失敗したコマンドを再実行して成功することを確認する。

```bash
nix develop -i --command bash -c '<失敗したコマンド>'
```

- 成功した場合: 完了を報告する
- 別のエラーが出た場合: 手順 1 に戻り、追加の依存不足を解決する（連鎖的に複数パッケージが必要なことがある）

### 5. 完了報告

追加したパッケージと理由を簡潔に報告する。コミットはしない（ユーザーに委ねる）。

## 注意事項

- Gem 自体は Bundler で管理する。`flake.nix` に Gem を追加してはいけない（CLAUDE.md 参照）
- `flake.nix` に追加するのは、ネイティブ拡張のビルドや実行に必要なシステムライブラリ・ツールのみ
- シェルコマンドは `nix develop -i --command bash -c '...'` 経由で実行する
- `shellHook` の環境変数設定が既存の動作を壊さないよう注意する
