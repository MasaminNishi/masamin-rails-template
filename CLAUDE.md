# プロジェクト概要

Ruby on Rails テンプレートリポジトリ。Nix Flakes で開発環境を管理する。

## 開発環境

- `nix develop` でシェルに入ってから作業すること
- Ruby, Bundler, ネイティブ拡張の依存ライブラリはすべて `flake.nix` で管理
- Gemは `GEM_HOME=$PWD/.gem` にインストールされる（プロジェクトローカル）
- Gem自体はBundlerで管理する（`flake.nix` には含めない）

## コマンド実行

シェルコマンドは必ず `nix develop -i --command bash -c '...'` 経由で実行すること。

## Nix への依存追加

Gemのネイティブ拡張ビルドに失敗した場合は、`flake.nix` の `buildInputs` に不足ライブラリを追加する。
