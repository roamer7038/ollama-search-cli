# Ollama Search CLI

Ollama の Web Search および Web Fetch API を利用するための、シンプルな Bash 製 CLI ツールです。
cURL をベースにしており、UNIX の哲学に基づき、出力をそのまま標準出力に流すため、`jq` などの他のツールと容易に連携できます。

## 特徴

- **Bash スクリプトのみ**: 依存関係は `bash`, `curl`, `sed` のみです。
- **サブコマンド体系**: `search`, `fetch`, `help` のシンプルな構成。
- **パイプフレンドリー**: API からの JSON レスポンスをそのまま出力します。

## インストール

スクリプトをパスの通ったディレクトリに配置し、実行権限を付与してください。

```bash
chmod +x ollama-search.sh
# 必要に応じてリネームしてパスを通す
# mv ollama-search.sh /usr/local/bin/ollama-search
```

## 使い方

### 認証設定

API キーは環境変数またはオプション引数で指定できます。

```bash
# 環境変数で指定
export OLLAMA_API_KEY="your_api_key_here"

# またはオプション引数で指定
./ollama-search.sh -k "your_api_key_here" search "query"
```

### サブコマンド

#### Web Search
Web 検索を実行し、結果を JSON で返します。

```bash
./ollama-search.sh search <query> [max_results]
```

#### Web Fetch
指定した URL のコンテンツを取得します。

```bash
./ollama-search.sh fetch <url>
```

## 使用例

### 検索結果からタイトルのみを抽出する
```bash
./ollama-search.sh search "Ollama news" 3 | jq -r '.results[].title'
```

### ページのメインコンテンツを取得する
```bash
./ollama-search.sh fetch "https://ollama.com/blog" | jq -r '.content'
```

### ヘルプの表示
```bash
./ollama-search.sh help
```

## 仕様詳細
API の仕様については、[Ollama 公式ドキュメント](https://docs.ollama.com/capabilities/web-search) を参照してください。
