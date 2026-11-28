# Lambda S3 Reader — AI 지원 개인 IAM 실습

지정한 S3 버킷의 `reports/` 경로만 읽는 Lambda 실행 역할을 설계하는 Terraform 실습입니다. 새로 작성한 개인 포트폴리오 코드이며, 실제 업무 수행·고객 환경·운영 실적을 나타내지 않습니다. AI의 도움을 받아 작성하고 검토합니다. 저장소의 기존 `envs/`와 `modules/` 코드를 사용하지 않는 독립 구성입니다.

## 설계 범위

```mermaid
flowchart LR
    Lambda["Lambda 함수\n개념상 소비자 · 생성하지 않음"] -->|"실행 역할 사용"| Role["Lambda 신뢰 정책의 IAM 역할"]
    Role -->|"ListBucket · reports/ 조건"| Bucket["예시 S3 버킷\n생성하지 않음"]
    Role -->|"GetObject · reports/*"| Objects["지정 접두사의 객체"]
    Role -->|"CreateLogStream · PutLogEvents"| Logs["사전 생성 CloudWatch 로그 그룹\n보존 14일"]
```

역할·인라인 정책·로그 그룹의 관계를 코드로 표현합니다. Lambda 함수, S3 버킷, 객체, 네트워크와 컴퓨팅 자원은 만들지 않습니다. 정책은 버킷 목록 조회와 객체 읽기를 서로 다른 리소스 및 조건으로 분리합니다.

| 접근 | 허용 범위 | 설계 이유 |
|---|---|---|
| 역할 수임 | `lambda.amazonaws.com` | Lambda 실행 역할의 서비스 신뢰 관계 |
| `s3:ListBucket` | 지정 버킷과 객체 접두사 조건 | 다른 경로의 목록 조회 제한 |
| `s3:GetObject` | 지정 버킷의 `reports/*` | 쓰기·삭제 권한 없이 해당 경로 읽기 |
| 로그 스트림 생성·이벤트 기록 | 지정 로그 그룹 | 로그 그룹 생성 권한을 실행 역할에서 제외 |

접두사 끝의 `/`는 경계입니다. `reports/`를 사용하면 `reports-private/`와 같은 다른 경로를 같은 접두사로 취급하지 않도록 설계할 수 있습니다. 이 실습은 IAM 정책 구성 검증이며, 애플리케이션 코드·실제 S3 호출·AWS의 권한 평가를 시험하지는 않습니다.

## 안전한 기본값

- `create_resources = false`: 기본 구성에서 AWS 리소스 생성 수는 0입니다.
- 예시 이름을 사용하며 실제 계정·버킷·자격 증명을 넣지 않습니다.
- CI는 모의 공급자의 `plan` 테스트만 수행합니다. AWS 로그인, OIDC 연결, 배포 작업을 포함하지 않습니다.
- 로그 보존 기간의 기본값은 14일입니다. 실제로 배포하면 로그 저장·수집에 비용이 생길 수 있으므로 이 실습에서는 배포하지 않습니다.
- 선택적인 `permissions_boundary_arn`은 조직의 권한 상한을 모델링하기 위한 입력입니다. 경계를 생략해도 안전한 운영 환경이 된다는 뜻은 아닙니다.

`create_resources`를 켜고 실제 AWS 공급자로 실행하면 리소스를 만들 수 있습니다. 기본값은 실수 방지 장치이며 배포를 기술적으로 불가능하게 만드는 장치는 아닙니다. 이 저장소의 검증 경로는 아래 명령으로 한정합니다.

## 자격 증명 없는 검증

Terraform 1.7 이상, 2.0 미만이 필요합니다. CI에서 선택한 CLI 버전은 워크플로 파일을, AWS 공급자 버전과 체크섬은 이 디렉터리의 `.terraform.lock.hcl`을 기준으로 확인합니다. 공급자 설치를 위한 인터넷 연결은 필요합니다.

```text
cd labs/lambda-s3-reader
terraform fmt -check -recursive
terraform init -backend=false -input=false -lockfile=readonly
terraform validate
terraform test
```

처음부터 AWS 자격 증명이 없는 셸에서 실행하는 것을 권장합니다. 테스트 파일의 `mock_provider "aws"`와 `command = plan`이 이 실습의 핵심입니다. 테스트에서는 리소스 생성을 켠 구성도 모의 공급자로 계획하여 정책과 연결 관계를 확인합니다. `terraform apply`, AWS 계정에 연결하는 일반 `plan`, 기존 `envs/dev`의 초기화는 이 절차에 포함하지 않습니다.

검증 결과는 로컬 실행 로그와 해당 PR의 CI 결과를 확인합니다. 문서만으로 테스트 통과나 배포 성공을 주장하지 않습니다.

## 입력

| 이름 | 기본값 | 용도 |
|---|---|---|
| `create_resources` | `false` | IAM 및 로그 리소스 생성 여부 |
| `name_prefix` | `portfolio-lab` | 역할과 관련 리소스 이름의 접두사 |
| `bucket_name` | `portfolio-lab-example` | 정책이 참조하는 예시 버킷 이름 |
| `object_prefix` | `reports/` | 읽기와 목록 조회를 허용할 객체 경로 |
| `account_id` | `123456789012` | 로그 ARN을 구성할 가상의 계정 ID |
| `region` | `ap-northeast-2` | 로그 ARN을 구성할 AWS 상용 리전 |
| `log_retention_days` | `14` | 로그 그룹 보존 기간 |
| `permissions_boundary_arn` | `null` | 선택적인 IAM 권한 경계 |

정확한 타입과 허용 범위는 `variables.tf`를 참조합니다. 예시 ARN은 `aws` 상용 파티션으로 한정하며 GovCloud와 중국 파티션은 지원하지 않습니다. 입력 범위를 작게 유지하기 위해 점이 포함된 버킷 이름도 허용하지 않습니다. 실제 계정 식별자나 자격 증명을 예시 값 대신 커밋하지 않습니다.

## 검증의 한계와 다음 단계

모의 테스트는 Terraform 표현식, 입력 검증, 정책 JSON, 리소스 간 참조가 의도대로 구성되는지 확인합니다. AWS API의 배포 수락 여부, 신뢰 정책의 실제 동작, IAM의 최종 권한 평가, 다른 정책·SCP·리소스 정책과의 상호 작용은 확인하지 않습니다. 이 결과를 운영 준비 완료로 해석하지 않습니다.

SSE-KMS 객체, 교차 계정 접근, VPC 엔드포인트 정책, 기존 버킷 정책은 범위 밖입니다. 실제 환경으로 옮기기 전에는 소유권·데이터 분류·권한 경계·암호화·로그·상태 관리·비용과 별도 통합 검증을 검토해야 합니다. 이 프로젝트에는 그 환경을 위한 배포 자격 증명이나 배포 절차를 추가하지 않습니다.

설계 판단은 [ADR](../../docs/adr/0001-offline-iam-lab.md), 지속적인 포트폴리오 운영 방식은 [운영 문서](../../docs/portfolio-workflow.md)에 기록합니다.

## 공식 문서

S3 권한 분리는 [AWS의 접두사별 정책 예시](https://docs.aws.amazon.com/AmazonS3/latest/userguide/example-policies-s3.html)를,
실행 역할은 [Lambda 신뢰 관계](https://docs.aws.amazon.com/lambda/latest/dg/lambda-intro-execution-role.html)를 기준으로 설계했습니다.
로그 그룹은 인프라가 미리 정의하며 실행 역할에는 [로그 스트림 기록 권한](https://docs.aws.amazon.com/lambda/latest/dg/monitoring-cloudwatchlogs.html)만 부여합니다.
검증 방법과 한계는 [Terraform 공급자 모킹 문서](https://developer.hashicorp.com/terraform/language/tests/mocking)를 참고했습니다.
