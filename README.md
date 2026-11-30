# Contoso Two-Tier PKI 통합 Launcher

**v2.3.55 | Windows AD CS | 고객 교육 및 실습 자동화**

Microsoft **Active Directory Certificate Services(AD CS)** 기반 **Two-Tier PKI**를 단계적으로 구축, 시연, 검증, 정리하는 PowerShell 교육용 Launcher입니다. 인증서 발급 및 신뢰 체인부터 **CDP, AIA, CRL, OCSP**, 인증서 해지와 장애 상황까지 실습할 수 있도록 구성했습니다.

> **교육 전용:** 본 데모는 도메인 컨트롤러에 **온라인 Enterprise Root CA**를 설치합니다. 운영 환경 권장 아키텍처가 아닙니다.

<img width="1536" height="1024" alt="Contoso_Two-Tier_PKI_Integrated_Launcher" src="https://github.com/user-attachments/assets/90e76a75-3fa4-41bc-a39b-daa6963d2a48" />

## 최소 구성 및 사전 준비

| 서버 | 역할 | 예시 이름 |
|---|---|---|
| 도메인 컨트롤러 #1 | Enterprise Root CA (온라인, 실습 전용) | `CONTOSO-ROOT` |
| 도메인 컨트롤러 #2 | Enterprise Subordinate/Issuing CA + Online Responder | `CONTOSO-ISSUING` |
| 도메인 가입 Member Server | IIS HTTPS 및 인증서 요청·검증 | `CONTOSO-MEMBER` |

- **Windows Server 최소 3대**, 동일한 AD DS 도메인(예: `contoso.com`) 가입. DC 2대 + Member Server 1대.
- 관리자 권한의 **Windows PowerShell 5.1**, DNS/시간 동기화, 필요한 도메인 권한, SMB 관리 공유, CA RPC, HTTP/HTTPS 연결.
- 기존 CA, 인증서, IIS, DNS, GPO와 충돌하지 않는 **격리된 신규 실습 환경** 및 사전 백업.
- `-Site`는 배포 구분용 논리 식별자로, AD Sites and Services의 사이트를 뜻하지 않습니다.

## 주요 기능

- 대화형 메뉴와 `Plan`, `Order`, `RunPhase`, `Verify`, `Status` 명령줄 모드.
- Root/Issuing CA, 인증서 템플릿, 자동 등록, IIS HTTPS, CDP/AIA, CRL, OCSP 구성.
- 별도 시연용 인증서로 **OCSP Good → Revoked**, OCSP 응답 불가 상황 시연.
- 단계별 JSON 증적, 로그, 상태 기록, 복구 스냅샷 및 정리 검증.
- **MEMBER → ISSUING → ROOT** 순서의 역할별 Cleanup.

## 빠른 시작

스크립트를 `Contoso_PKI_Integrated_Launcher_v2.3.55.ps1` 이름으로 **세 서버 모두에** 저장합니다. 각 서버의 관리자 권한 Windows PowerShell 5.1에서 아래 명령을 실행합니다. 서버명은 실제 환경에 맞게 바꾸고 **모든 서버에서 동일한 값**을 사용합니다.

```powershell
$Launcher = 'C:\Lab\Contoso_PKI_Integrated_Launcher_v2.3.55.ps1'
$Lab = @{
    Site = 'NY'
    DomainFqdn = 'contoso.com'
    NameProfile = 'Generic'
    RootServer = 'CONTOSO-ROOT'
    IssuingServer = 'CONTOSO-ISSUING'
    MemberServer = 'CONTOSO-MEMBER'
}

& $Launcher @Lab -Mode Order
& $Launcher @Lab -Mode Plan -Phase 00
& $Launcher @Lab -Mode RunPhase -Phase 00
& $Launcher @Lab -Mode Verify -Phase 00
& $Launcher @Lab -Mode Status
```

Phase `00`은 **세 서버 각각**에서 수행합니다. 이후 단계는 `Order`와 `Plan`으로 담당 서버와 선행조건을 확인하고 `RunPhase`, `Verify`를 실행합니다. 대화형 메뉴 실행:

```powershell
& $Launcher @Lab -Mode Interactive
```

### 주요 Phase

| Phase | 설명 |
|---|---|
| `00` | 세 서버 사전 점검 |
| `10`–`90` | DNS, CA 계층, CDP/AIA, 템플릿, GPO |
| `100`–`110` | Member 웹 인증서 및 IIS HTTPS 바인딩 |
| `120A`–`120E` | OCSP 구성 및 Good 검증 |
| `120F` | 전용 인증서 Good/Revoked 및 OCSP 장애 시연 |
| `130` | 120F 증적 재사용 검증 (추가 해지 없음) |
| `140` | 세 서버 종합 검증 |
| `900` | Launcher 소유 구성 정리 |

## Cleanup: 실제 삭제 작업

**Cleanup은 인증서/개인 키, CA, IIS, DNS, AD 및 GPO 구성에 영향을 줄 수 있습니다.** 사전 승인과 백업, 증적 보관이 필요합니다. 동일한 `$Lab` 설정으로 **MEMBER → ISSUING → ROOT** 순서에 따라 각 서버에서 실행합니다.

```powershell
# MEMBER에서 먼저 실행하고 영수증 확인 후 ISSUING, ROOT 순으로 진행
& $Launcher @Lab -Mode Cleanup
# 화면에 표시되는 역할별 확인 토큰을 정확하게 입력

# Cleanup 완료 및 필요한 재부팅 후 각 서버에서 실행
& $Launcher @Lab -Mode CleanupAudit
```

Cleanup 사후 조건 및 재부팅 점검이 통과하기 전에는 새 Phase `00` 재구축을 시작하지 마십시오. Launcher는 소유 객체 기준으로 정리하지만 **모든 환경에서 잔여물 0건을 보장하지 않습니다**.

## 증적 및 로그

로그와 증적은 `C:\ProgramData\ContosoPkiDemo\`, 복구 자료는 `C:\PKI-Demo\Recovery`에 저장됩니다. 실행 결과에는 실제 환경 정보가 포함될 수 있으므로 **로그, 개인 키, 백업, 고객 스크린샷을 GitHub에 업로드하지 마십시오.**

## 공개 및 운영 주의사항

- **교육용 예제**이며 Microsoft 공식 지원 배포 도구가 아닙니다. 실제 Windows Server 빌드 및 AD 환경에서 별도 검증이 필요합니다.
- 운영 PKI는 **Offline Root CA**, 역할 분리, HSM/키 보호, 고가용성, 모니터링, 백업/복구를 별도로 설계해야 합니다.
- **GitHub 공개 전 추가 익명화 검토 필수:** 제공된 v2.3.55에는 과거 환경을 연상시키는 기본 서버명과 레거시 호환 상수가 남아 있습니다. 모든 서버명, 경로, 주석 및 식별자를 다시 검토하십시오.
- 라이선스는 임의로 선언하지 않았습니다. 권리 관계를 확인한 뒤 `LICENSE` 파일을 추가하십시오.
