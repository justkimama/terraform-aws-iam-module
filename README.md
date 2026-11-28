# terraform-aws-iam-module

## AI 지원 개인 실습 / AI-assisted personal lab

새로 작성한 [Lambda S3 Reader IAM 실습](labs/lambda-s3-reader/README.md)은
AWS 자격 증명 없이 Terraform 모의 테스트로 검증하는 포트폴리오 프로젝트입니다.
리소스 생성은 기본적으로 꺼져 있고, CI에는 클라우드 배포 단계가 없습니다.
이 실습은 실제 업무 경험이나 운영 실적을 나타내지 않으며 아래 기존 코드와 독립적입니다.
기존 `envs/` 및 `modules/`는 이번 검증 대상에 포함하지 않습니다.

[설계 결정](docs/adr/0001-offline-iam-lab.md) · [포트폴리오 운영 방식](docs/portfolio-workflow.md)

## 기존 예제 / Existing examples

実務で使用していた AWS IAM のロール・ポリシーを Terraform モジュールとして整理したものです。
モジュール化したロール・ポリシーを環境ごとのディレクトリから呼び出してデプロイする構成にしています。

## 対応内容

- IAM ロール・ポリシーをモジュールとして定義し、環境間で再利用できる構造に整理
- `envs/{環境名}` から各モジュールを呼び出してデプロイする構成
- ロール名・ポリシー名はすべて変数で管理し、プロジェクト・環境ごとに一意になるよう統一

## 構成

```
.
├── envs/
│   └── dev/        # 環境ごとのエントリーポイント
└── modules/        # IAM ロール・ポリシーのモジュール定義
```

## 使用技術

- Terraform
- AWS IAM
