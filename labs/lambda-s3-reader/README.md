# Terraform で学ぶ Lambda 実行ロールと S3 読み取り権限

指定した S3 バケットの `reports/` 配下だけを読み取る Lambda 実行ロールを設計し、必要な権限とリソースの境界を確認する学習用コードです。リポジトリの既存の `envs/` と `modules/` を使用しない独立した構成です。

## 確認する問い

- バケットの一覧取得とオブジェクトの読み取りで、なぜ ARN と条件を分けるのか。
- `reports/` と `reports-private/` を別のパスとして扱うには、どこに境界を設けるのか。
- Lambda の信頼ポリシーと実行時のアクセス権限は、それぞれ何を制限するのか。
- ロググループの作成をインフラ側に分けると、実行ロールの権限はどう変わるのか。

## 設計範囲

```mermaid
flowchart LR
    Lambda["Lambda 関数\n概念上の利用者・作成しない"] -->|"実行ロールを使用"| Role["Lambda の信頼ポリシーを持つ IAM ロール"]
    Role -->|"ListBucket・reports/ 条件"| Bucket["サンプル S3 バケット\n作成しない"]
    Role -->|"GetObject・reports/*"| Objects["指定したプレフィックスのオブジェクト"]
    Role -->|"CreateLogStream・PutLogEvents"| Logs["事前に作成する CloudWatch ロググループ\n保持期間 14 日"]
```

ロール、インラインポリシー、ロググループの関係をコードで表現します。Lambda 関数、S3 バケット、オブジェクト、ネットワーク、コンピューティングリソースは作成しません。ポリシーでは、バケットの一覧取得とオブジェクトの読み取りを、異なるリソースと条件に分けています。

| アクセス | 許可する範囲 | 設計理由 |
|---|---|---|
| ロールの引き受け | `lambda.amazonaws.com` | Lambda 実行ロールのサービス信頼関係 |
| `s3:ListBucket` | 指定バケットとオブジェクトのプレフィックス条件 | 別のパスの一覧取得を制限 |
| `s3:GetObject` | 指定バケットの `reports/*` | 書き込み・削除権限を与えず、対象パスだけを読み取り |
| ログストリームの作成・イベントの記録 | 指定ロググループ | 実行ロールにロググループの作成権限を与えない |

プレフィックス末尾の `/` が境界になります。`reports/` を使うことで、`reports-private/` のような別のパスを同じプレフィックスとして扱わない設計にできます。このラボは IAM ポリシーの構成を検証するものであり、アプリケーションコード、実際の S3 呼び出し、AWS による権限評価はテストしません。

## 安全なデフォルト設定

- `create_resources = false`: デフォルトの構成では AWS リソースの作成数は 0 です。
- サンプル名を使用し、実際のアカウント、バケット、認証情報は入力しません。
- CI ではモックプロバイダーによる `plan` テストのみを実行します。AWS へのログイン、OIDC 接続、デプロイ処理は含めていません。
- ログの保持期間はデフォルトで 14 日です。実際にデプロイするとログの保存・取り込みに費用が発生する可能性があるため、このラボではデプロイしません。
- 任意の `permissions_boundary_arn` は、組織の権限の上限をモデル化するための入力です。境界を省略しても安全な運用環境になる、という意味ではありません。

`create_resources` を有効にして実際の AWS プロバイダーで実行すれば、リソースを作成できます。デフォルト設定は誤操作を減らすためのものであり、デプロイを技術的に不可能にする仕組みではありません。このリポジトリでの検証手順は、以下のコマンドに限定します。

## 認証情報を使わない検証

Terraform 1.7 以上、2.0 未満が必要です。CI で使用する CLI のバージョンはワークフローファイル、AWS プロバイダーのバージョンとチェックサムはこのディレクトリの `.terraform.lock.hcl` で確認します。プロバイダーのインストールにはインターネット接続が必要です。

```text
cd labs/lambda-s3-reader
terraform fmt -check -recursive
terraform init -backend=false -input=false -lockfile=readonly
terraform validate
terraform test
```

AWS の認証情報を設定していないシェルで実行することを推奨します。テストファイルの `mock_provider "aws"` と `command = plan` が、このラボの検証の要点です。テストでは、リソース作成を有効にした構成についてもモックプロバイダーで計画を作成し、ポリシーと参照関係を確認します。`terraform apply`、AWS アカウントに接続する通常の `plan`、既存の `envs/dev` の初期化は、この手順に含めていません。

検証結果はローカルの実行ログと、該当する PR の CI 結果で確認します。文書だけを根拠にテストの合格やデプロイの成功を主張しません。

## 入力

| 名前 | デフォルト値 | 用途 |
|---|---|---|
| `create_resources` | `false` | IAM とログのリソースを作成するかどうか |
| `name_prefix` | `iam-study` | ロールと関連リソース名のプレフィックス |
| `bucket_name` | `iam-study-example` | ポリシーが参照するサンプルバケット名 |
| `object_prefix` | `reports/` | 読み取りと一覧取得を許可するオブジェクトのパス |
| `account_id` | `123456789012` | ログ ARN を組み立てる架空のアカウント ID |
| `region` | `ap-northeast-2` | ログ ARN を組み立てる AWS の商用リージョン |
| `log_retention_days` | `14` | ロググループの保持期間 |
| `permissions_boundary_arn` | `null` | 任意の IAM アクセス許可の境界 |

正確な型と許容範囲は `variables.tf` を参照してください。サンプル ARN は商用の `aws` パーティションに限定し、GovCloud と中国のパーティションには対応していません。入力範囲を絞るため、ドットを含むバケット名も許可していません。実際のアカウント識別子や認証情報をサンプル値の代わりにコミットしないでください。

## 検証の限界と次の段階

モックテストでは、Terraform の式、入力検証、ポリシー JSON、リソース間の参照が意図どおりに構成されるかを確認します。AWS API がデプロイを受け付けるかどうか、信頼ポリシーの実際の動作、IAM の最終的な権限評価、他のポリシー・SCP・リソースポリシーとの相互作用は確認しません。この結果を、運用準備が完了したことの証明とは扱いません。

SSE-KMS オブジェクト、クロスアカウントアクセス、VPC エンドポイントポリシー、既存のバケットポリシーは対象外です。実環境へ移す前には、所有権、データ分類、アクセス許可の境界、暗号化、ログ、状態管理、費用、別途の統合検証を検討する必要があります。このプロジェクトには、その環境用のデプロイ認証情報やデプロイ手順を追加しません。

設計判断は [ADR](../../docs/adr/0001-offline-iam-lab.md)、検証結果と次の疑問を残す手順は[学習の進め方](../../docs/learning-workflow.md)に記録します。

## 公式ドキュメント

S3 の権限分離は [AWS のプレフィックス別ポリシー例](https://docs.aws.amazon.com/AmazonS3/latest/userguide/example-policies-s3.html)、
実行ロールは [Lambda の信頼関係](https://docs.aws.amazon.com/lambda/latest/dg/lambda-intro-execution-role.html)を基に設計しました。
ロググループはインフラ側で事前に定義し、実行ロールには[ログストリームへの記録権限](https://docs.aws.amazon.com/lambda/latest/dg/monitoring-cloudwatchlogs.html)のみを与えます。
検証方法と限界については、[Terraform のプロバイダーモックに関するドキュメント](https://developer.hashicorp.com/terraform/language/tests/mocking)を参照しました。

この個人学習用のコードと文書は、AI の支援を受けて作成・レビューしています。
