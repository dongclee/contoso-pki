#requires -Version 5.1
<#
.SYNOPSIS
    CONTOSO AD CS Enterprise Root Two-Tier PKI Integrated Launcher v2.3.55

.DESCRIPTION
    교육/데모 전용 2-Tier PKI 구축 런처입니다.

    교육 설명 순서(모든 Phase에 동일 적용):
      1. Why                  : 왜 이 기능이 필요한가
      2. How                  : 어떤 구성요소가 어떻게 동작하는가
      3. GUI Verification     : Windows UI에서 어디를 확인하는가
      4. Evidence             : 정상 동작을 입증하는 기술 증거는 무엇인가
      5. Failure Phenomena    : 기능이 동작하지 않을 때 실제 장애가 무엇인가
      6. Troubleshooting      : 어디서 원인을 찾고 어떻게 복구하는가

    v2.3.55 통합 방향:
      - 교육 시작 시 ROOT / ISSUING / MEMBER 서버명을 역할별 입력 또는 명명된 매개 변수로 받음
      - 모든 메뉴, Plan, UI 검증, 실행 오류에 정확한 실행 역할과 실제 서버명을 표시
      - 세 서버명은 짧은 컴퓨터 이름으로 정규화하고, 중복/부분 입력/잘못된 이름을 실행 전에 차단
      - v2.3.40의 Menu 130 B 방식과 기존 PKI/OCSP 안전 기능을 그대로 유지
      - v2.3.3의 교육형 Interactive Launcher, UI 검증, 상세 상태/증적 기능을 유지
      - v2.3.4의 명령줄 Mode, Cleanup 순서, 정확한 이름 기반 정리, 전체 보관을 통합
      - Schema 8: Schema 4/5/6/7 자동 정규화, Running 중단 감지, 원자적 저장/백업/재독출
      - 모든 Phase의 성공/실패 JSON 증적과 실행 로그, 정확한 재실행/강제 실행 게이트
      - Menu 20은 구성되지 않은 과거 Root CA의 정확한 기존 CNG 개인 키를 삭제하고,
        매 설치 시 고유한 새 CNG 머신 키 컨테이너와 자체 서명 Root CA 인증서를 생성
      - Menu 20 재시도 시 State에 기록된 이전 v2.3.6 CNG 컨테이너를 먼저 제거하여
        Cleanup 실패 후에도 이전 키를 재사용하지 않으며, 설치 후 컨테이너/키 길이를 검증
      - Cleanup은 MEMBER -> ISSUING -> ROOT 순서, 역할별 확인 토큰 및 사후 검증 적용
      - v2.3.3에서 이미 검증한 다음 안전 기능을 그대로 포함:

      - CRL 파일에 잘못 사용하던 certutil -verify 호출을 제거
      - CryptVerifyCertificateSignatureEx(CryptoAPI)로 CRL 서명을 발급 Root 인증서에 대해 검증
      - CRL Issuer/ThisUpdate/NextUpdate를 언어 비종속 방식으로 읽고 현재 유효성을 검증
      - v2.3.1 State/UI 기록과 Menu 900 안전 범위를 보존
      - Menu 50 전에 Root CertSvc/RPC, CRL 서명·유효성·발급자, AIA Root 인증서 검증
      - Phase 30 과거 실패는 History에 보존하고 Recovered/Validated를 별도 기록
      - Menu 30의 실제 복구 명령을 통합: 절대 CertEnroll 경로, Base/Delta CRL, CA 인증서,
        폴더 범위 web.config, IIS 404 substatus 진단, HTTP 200, CryptoAPI 서명 검증
      - Schema 8: Menu 30 세부 StageResults, LastKnownGoodValidation, RecoveryCount를 추가
      - v2.3.10: IIS 로컬 변수 $site가 Launcher -Site 값을 가리는 동적 scope 충돌을 제거
      - v2.3.10: State identity를 InMemory/Temporary/Committed 세 단계에서 상세 검증
      - v2.3.11: Generic List를 Object[]/String[]으로 명시 변환하여 Windows PowerShell 5.1의
        “인수 형식이 일치하지 않습니다.” 컬렉션 바인딩 오류를 제거
      - v2.3.12: CRYPT_VERIFY_CERT_SIGN_SUBJECT_CRL에 PCRL_INFO가 아닌 PCCRL_CONTEXT를 전달하여
        CryptoAPI CRL 서명 검증의 NTE_BAD_SIGNATURE 오진을 제거하고 이전 세션의 구형 형식 재사용을 차단
      - v2.3.13: Menu 40에서 기존 CA 이름의 잔여 키를 삭제/덮어쓰지 않고 고유한 Launcher 소유
        CNG RSA 4096 머신 키로 PKCS#10을 생성하며, Menu 60에서 발급 인증서를 해당 키와 결합한 뒤
        CertificateID 기반 Enterprise Subordinate CA 설치를 완료하도록 분리
      - Issuing CA 요청 파일을 해시 비교 후 안전 전송하며 충돌 파일은 덮어쓰지 않음
      - PKCS#10 Subject/SubCA/RSA 4096/CA=True/Key Usage/요청 서명 검증
      - CA 데이터베이스의 동일 CA 이름 또는 동일 공개 키 후보를 검색하여 중복 발급 차단
      - Menu 50의 Why/How/GUI/Evidence와 장애 현상/복구 증적을 파일 및 State에 저장
      - v2.3.14: Menu 50이 Issuing 서버의 canonical State에서 Menu 40 Completed/UI Confirmed를
        먼저 검증하고, State Evidence에 기록된 요청 SHA-256/PublicKeyId와 실제 원본을 결합 검증
      - 요청과 발급 인증서는 임시 파일 -> SHA-256 비교 -> 동일 볼륨 rename 순서로 양방향 자동 전송하며,
        관리 공유/State/Evidence에 접근하지 못하면 수동 경로 입력 없이 안전 중단
      - Root와 Issuing 양쪽 Exchange 폴더에 불변 Handoff Receipt를 남기고 Menu 60이 이를 다시 검증하여
        교육 중 Launcher 밖의 별도 복사/해시 명령 없이 40 -> 50 -> 60을 이어서 진행
      - v2.3.15: Root Exchange의 같은 이름 .req가 현재 Issuing Phase 40 State/Evidence와 다르면
        덮어쓰거나 신뢰하지 않고 Recovery에 SHA-256 증적과 함께 보존한 뒤, 검증된 현재 요청만 원자적으로 게시
      - v2.3.16: Menu 80은 표시 이름 Computer 대신 AD CS 내부 템플릿 이름 Machine을 사용하고,
        WebServer/Machine이 이미 게시된 경우 재사용한 뒤 내부 이름 기준으로 다시 검증
      - v2.3.17: Menu 90의 AD와 Group Policy 작업을 PDC Emulator 한 서버에 고정하고,
        새 OU의 디렉터리 가시성을 기다린 뒤 GPO 링크/컴퓨터 이동을 수행하여 교차 DC 복제 경합을 제거
      - v2.3.18: Menu 90은 존재하지 않는 OU/GPO/컴퓨터를 Identity 조회 예외로 처리하지 않고
        LDAP/목록 검색 결과 0건으로 처리하여 최초 실행과 멱등 재실행을 모두 안전하게 지원
      - v2.3.19: 기존 Menu 120을 120A~120F로 분해하여 역할/엔드포인트, OCSP 서명 템플릿,
        Issuing CA OCSP AIA, ocsp.msc Revocation Configuration, 신규 웹 인증서 Good 검증,
        Good -> Revoked 및 OCSP 접근 불가 고객 데모를 단계별 State/StageResults/Evidence/UI 경로로 관리
      - v2.3.20: Menu 120D를 운영자 GUI 게이트에서 명령줄 전용 구성으로 변경. 정확한 해지 구성만
        .reg 백업 후 CertAdm.OCSPAdmin COM으로 삭제/재생성하여 기존 MMC 정보를 덮어쓰고 실패 시 자동 롤백.
        CA 인증서/CAConfig/SHA256/OCSPResponseSigning/SigningFlags 0x25D/CRL Provider와 서비스 ErrorCode=0 검증
      - v2.3.21: OCSPPropertyCollection의 null 초기화를 제거하고 GetAllProperties() SAFEARRAY를
        ProviderProperties에 전달하도록 수정. 각 COM 단계/HRESULT 기록 및 reg.exe 롤백 실행을
        Start-Process 기반으로 분리하여 한국어 성공 메시지가 예외로 오인되지 않도록 수정
      - v2.3.22: 비어 있는 OCSPPropertyCollection COM 객체가 PowerShell 함수 출력 파이프라인에서
        열거되어 $null로 소실되는 문제를 수정. OCSPAdmin/CAConfiguration/PropertyCollection을
        PSCustomObject 스칼라 봉투로 전달하고 null 사후 검증 후 CreateProperty를 호출
      - v2.3.23: Menu 120B가 OCSPResponseSigning 템플릿 ACL을 SDDL로 백업하고 Responder 컴퓨터
        계정에 Read/Enroll/Autoenroll 최소 권한을 멱등 부여한 뒤 게시/EKU/ACL을 재검증. Menu 120D는
        ACL 준비 상태를 사전 차단 조건으로 사용하고 자동 등록된 OCSP Signing 인증서(EKU/개인 키/
        Issuing CA 발급)와 Event ID 23/34 미재발, COM ErrorCode=0을 함께 검증
      - v2.3.25: 기존 SchemaVersion/레거시 Schema를 속성 존재 여부에 안전하게 정규화하고,
        Menu 120B의 ACL 읽기/쓰기/롤백을 한 쓰기 가능한 DC의 명시적 LDAP 바인딩으로 고정
      - v2.3.26: DirectoryEntry에 존재하지 않는 SecurityMasks 속성을 직접 설정하지 않고
        DirectoryEntry.Options.SecurityMasks를 Dacl로 지정. ObjectSecurity/CommitChanges로 ACL을 저장하고
        같은 LDAP/DC에서 재독출 검증하며 실패 시 원래 SDDL을 복원하고 복원 결과까지 검증
      - v2.3.27: DirectoryEntry.Options의 런타임별 SecurityMasks 노출 차이를 제거하고
        System.DirectoryServices.Protocols의 LDAP_SERVER_SD_FLAGS_OID(DACL) 제어로 nTSecurityDescriptor를
        같은 쓰기 가능 DC에서 읽고/교체/재독출. 기존 SDDL 백업과 검증된 자동 롤백을 그대로 유지
      - v2.3.28: Menu 120D가 SigningFlags 0x25D 자동 등록을 먼저 기다린 뒤 signer가 없으면
        certreq -enroll -machine으로 OCSPResponseSigning 인증서를 명시 등록하고, OCSPSvc를 재시작하여
        COM ErrorCode=0/유효 signer/안정화 이후 Event 23·34 미재발을 다시 검증. 복구 전 이벤트는
        실패로 오인하지 않고 증적에 보존하며, 최종 실패 시 certreq 출력과 인증서 inventory를 기록
      - v2.3.29: Menu 120E 재실행 시 이전 실패에서 이미 발급된 정상 웹 인증서를 먼저 재사용하고,
        신규 발급이 필요한 경우 실행별 고유 작업 폴더를 사용하여 .inf/.req/.cer/.rsp 충돌을 제거.
        IIS SNI 바인딩은 기존 SSL provider 항목을 삭제/재생성하지 않고 AddSslCertificate로 멱등 교체하며,
        후속 Good 검증 실패 시 이전 Thumbprint로 자동 롤백하고 재사용/발급/바인딩/롤백 증적을 기록
      - v2.3.30: 기존 PKI/인증서/Responder 구성은 유지하고 Menu 120A만 OCSP IIS 엔드포인트 복구로 강화.
        /ocsp 응용 프로그램, OCSP ISAPI handler/restriction, DLL, 사이트/서비스 및 HTTP 404를 결합 진단하고,
        비정상일 때만 Install-AdcsOnlineResponder -Force로 Microsoft 역할 구성을 다시 적용. 변경 전 IIS/OCSPSvc
        백업과 실패 시 롤백, 기존 120D COM ErrorCode/signer 보존 검증, 실제 120E 인증서 OCSP 404 차단을 추가
      - v2.3.31: ADCS-Online-Cert가 Installed인데 ocspisapi.dll이 사라진 구성 요소 payload 손상을 별도 진단.
        Install-AdcsOnlineResponder 재호출 전에 DISM RestoreHealth와 SFC를 Microsoft 권장 순서로 실행하고,
        필요 시 -WindowsRepairSource로 일치하는 Windows Server 원본을 사용. DLL 복구 후에만 IIS/OCSP 구성을
        재적용하며 기존 IIS/OCSPSvc 백업, 120D COM ErrorCode/signer 보존 검증 및 실패 롤백을 유지
      - v2.3.32: Windows Server 2022의 실제 OCSP ISAPI 위치(System32\ocspisapi.dll)를 우선 탐지하고
        호환 경로를 순서대로 확인. /ocsp 응용 프로그램·AppPool·handler/restriction 누락 시 certutil -vocsproot로
        Microsoft OCSP 가상 루트를 먼저 멱등 재구성하고, 미복구 시에만 Install-AdcsOnlineResponder -Force를
        fallback으로 실행. 기존 IIS/OCSPSvc 백업, 120D 구성/서명자 보존 검증 및 실패 롤백을 유지
      - v2.3.33: Get-WebConfiguration의 실제 add 컬렉션을 사용하여 OCSP handler와 서버 수준
        ISAPI/CGI restriction을 정확히 판독. certutil -vocsproot 성공 뒤 존재하는 Online Responder에
        Install-AdcsOnlineResponder를 재호출하지 않고 서비스/AppPool만 재기동한 뒤 구조를 재검증합니다.
        1회 안전 재시도 후에도 누락된 항목은 정확히 기록하고 IIS/OCSPSvc를 자동 롤백합니다.
      - v2.3.34: Phase 120A가 120D 보존 검증에서 존재하지 않는 revocation-definition 함수명을
        호출하던 결함을 수정. 기존 120D와 동일한 Get-OcspRevocationConfigurationDefinition을 사용하여
        COM ErrorCode=0 및 OCSP Signing signer를 검증하고, Schema 8 State/Evidence와 성공한 PKI/OCSP
        구성은 변경하지 않습니다.
      - v2.3.35: certutil 출력의 정상적인 빈 줄이 Mandatory string[] Output 매개 변수 바인딩에서
        거부되어 Phase 120E가 성공적인 OCSP 조회 뒤 실패하던 결함을 수정. AllowNull,
        AllowEmptyCollection, AllowEmptyString으로 원본 transcript의 빈 줄을 그대로 보존하면서
        기존 OCSP URL 의미 검증, 인증서 재사용, IIS 바인딩 및 롤백 동작을 유지합니다.
      - v2.3.36: Menu 120F가 Phase 120E의 실제 IIS 인증서를 해지하지 않도록 실행마다 고유한
        전용 데모 인증서를 Issuing CA에서 새로 발급하고, Member HTTPS가 현재 제공하는 TLS 인증서를
        네트워크에서 직접 읽어 Serial/Thumbprint가 다름을 확인한 뒤에만 해지를 허용합니다. 전용 Subject,
        CA DB Issued 상태, OCSP AIA, 미바인딩 상태, 해지 전 Good을 모두 검증하며 해지/장애 토큰을 변경 전에
        함께 확인합니다. 해지 후 CA DB Revoked, OCSP Revoked, OCSPSvc 중지 중 오류, finally 복구 및 복구 후
        Revoked 재검증을 증적으로 저장하고 전용 개인 키를 자동 제거합니다.
      - v2.3.37: Menu 120F의 AD CS View COM 결과에서 Disposition 열이 정규 이름
        Request.Disposition으로 반환되는 경우를 우선 처리하고, 호환 별칭 Disposition도 fallback으로 허용합니다.
        숫자/16진수/설명 포함 값을 단일 정수로 엄격히 정규화하며, CA DB CertificateHash를 전용 인증서
        Thumbprint와 교차 검증합니다. 이로써 Issued(20)/Revoked(21)가 0으로 오인되는 결함을 수정합니다.
      - v2.3.38: 실패 재실행 시 가장 최근의 안전한 120F 전용 공개 인증서와 해지 전 Good Transcript를
        검증하여 재사용합니다. CA DB가 이미 Revoked(21)이면 인증서를 추가 발급/해지하지 않고 OCSP 전파 대기,
        장애, finally 복구부터 재개합니다. Revocation Provider의 예약 갱신을 고려해 기본 15분 동안 대기하며,
        certutil의 영문/한국어 Revoked "OCSP" 상태를 대상 URL 문맥과 함께 판정합니다.
      - v2.3.39: 신규 해지와 기존 Revoked(21) 재개 경로 모두에서 CRL을 다시 발행/동기화하고,
        게시된 Base/Delta CRL 중 하나에 대상 Serial이 실제 포함되었는지와 CertEnroll/IIS 파일 해시 일치를
        검증합니다. 이후 OCSPSvc와 /ocsp 전용 IIS AppPool을 한 번만 순서대로 갱신하고 클라이언트 Cryptnet
        캐시 세대를 전환한 뒤, CRL 성공이 아닌 명시적 Revoked "OCSP" 결과만 통과시킵니다.
      - v2.3.40: Menu 130을 파괴적 별도 해지 방식에서 B 방식(120F 증적 재사용)으로 변경합니다.
        Phase 120F의 Completed/UI Confirmed/DedicatedDemoValidated와 원본 Evidence JSON을 먼저 검증한 뒤,
        같은 전용 인증서의 Request ID/CA DB Revoked(21), 게시 Base/Delta CRL의 Serial·CRL Number·해시,
        현재 OCSP Revoked 응답 및 보호된 Member TLS 인증서의 Issued(20)를 읽기 중심으로 재검증합니다.
        Menu 130은 신규 인증서 발급/해지, certutil -crl, CRL 게시 동기화를 수행하지 않습니다.
      - v2.3.41: ROOT/ISSUING/MEMBER 서버명을 -RootServer/-IssuingServer/-MemberServer로 입력받고,
        Interactive 기본 실행에서는 역할별 이름을 확인합니다. 모든 메뉴/Plan/UI 검증/오류에 실제 실행 서버를
        표시하며, 부분 입력·중복 이름·현재 호스트와 역할 불일치를 실행 전에 차단합니다.
      - v2.3.42: Menu 900을 재구축 준비형 Cleanup으로 강화합니다. MEMBER -> ISSUING -> ROOT 순서를
        서버 간 영수증으로 강제하고, 변경 전 전체 archive, OCSP 템플릿 DACL 복원, 해지 구성/Signing 인증서 제거,
        인증서 개인 키 삭제, IIS/AD/DNS/GPO/OU/CA/CNG 키 사후 검증, 재부팅 후 CleanupAudit 및 Phase 00 진입
        게이트를 추가합니다. Cleanup 실패 시 원본 State/WorkRoot를 보존합니다.
      - v2.3.43: AD Site에 의존하지 않는 단일 도메인 교육 모델을 명시하고 DomainFqdn/DNS alias/CA 이름을
        실행 매개 변수로 분리합니다. 시작 화면에 2 DC + 1 Member Server 사전 요구 사항을 표시하고 Phase 00에서
        실제 도메인 및 로컬 서버 역할을 검증합니다. Schema 9의 DomainFqdn/ConfigurationFingerprint로 서로 다른
        고객 환경의 State 혼용을 차단하며, 기존 v2.3.42 State는 정확한 LegacyNy 구성에서만 안전 승격합니다.
      - v2.3.44 MAX_PATH fix: Cleanup archive를 긴 대상 폴더 트리로 재복사하지 않고 짧은 이름의
        verified ZIP package로 스트리밍 저장합니다. 각 ZIP entry를 다시 열어 SHA-256 검증한 후에만 원본을 제거하며,
        변경 전/후 manifest와 Cleanup 영수증/순서/감사 게이트를 그대로 유지합니다.
      - v2.3.45 Cleanup resume fix: 빈 CNG 소유 목록도 유효한 MEMBER Cleanup 결과로 영수증에 저장하고,
        완료 영수증 또는 검증된 after-cleanup archive를 먼저 탐지하여 삭제 작업을 반복하지 않습니다. Cleanup 제어 저널을
        삭제 대상 밖에 원자적으로 남기며, Phase 900이 이미 Completed인 뒤 후처리가 실패해도 Completed -> Failed 전이를
        시도하지 않고 외부 실패 증적과 저널로 복구 지점을 보존합니다.
      - v2.3.46 ISSUING Cleanup SDDL recovery fix: 120B Evidence, State 리소스, 엄격한 Recovery 폴더를 순서대로
        교차 검증하여 원본 DACL 백업을 찾습니다. 도메인/구성 fingerprint/템플릿 DN/Responder SID/ExecutionId/SDDL/DACL/SID를
        검증하고, 서로 다른 유효 백업이 있으면 변경 전에 중단합니다. 복원 전후 의미 해시와 게시 상태를 외부 Cleanup Evidence에
        기록하고 LDAP 재조회 및 certutil 재검증이 일치한 경우에만 ISSUING Cleanup을 계속합니다.
      - v2.3.47 Schema 8 Legacy Evidence compatibility: DomainFqdn/ConfigurationFingerprint가 없는 기존 120B
        Evidence는 정확한 LegacyNy 구성에서만 허용하고, TemplateDn의 DC 구성요소로 현재 도메인을 검증합니다. Site/Host/Role/
        ExecutionId/Responder SID/백업 폴더를 교차 검증한 뒤 실제 SDDL만 복원하며, PublishedBefore=True를 포함한 기존 게시 상태를
        그대로 보존합니다. Schema 9 State의 History/Evidence 및 MEMBER -> ISSUING -> ROOT Cleanup 순서는 유지합니다.
      - v2.3.48 partial Cleanup receipt recovery: v2.3.47 ISSUING Cleanup이 IIS 기능 제거 직후 stale /pki provider
        상태로 중단된 경우, 기존 Failed Journal/변경 전 Archive/패키지 SHA-256/실패 Evidence/OCSP DACL 복원 Evidence와
        현재 서버의 CA·OCSP·CNG·IIS·Windows Feature 사후 조건을 교차 검증합니다. 검증된 경우에만 기존 CA/OCSP/CNG 삭제를
        반복하지 않고 after-cleanup archive, 복구 Evidence, Receipt를 생성하여 CleanupAudit로 이어갑니다. Schema 9는 유지합니다.
      - v2.3.49 ROOT partial Cleanup recovery: v2.3.48 ROOT Cleanup이 Root CA 제거 직후 빈 web.config backup
        경로를 LiteralPath에 전달하여 중단된 경우, Failed Journal/변경 전 Archive와 ZIP SHA-256/실패 Evidence/State 소유 기록/
        정확한 stack/현재 CA 제거 상태를 교차 검증합니다. 검증된 경우에만 CA 제거를 반복하지 않고 Web 게시, AD PKI/NTAuth,
        인증서·CNG·Windows Feature, Member 원위치, GPO/OU/DNS의 남은 작업을 멱등 재개한 뒤 Receipt와 CleanupAudit로 이어갑니다.
        빈 web.config backup 경로는 현재 파일을 보존하고 명시적으로 경고하며, Schema 9와 Menu 00~140은 그대로 유지합니다.
      - v2.3.50 NTAuth empty-attribute / nested ROOT recovery fix: NTAuthCertificates의 cACertificate가 없거나
        마지막 대상 값을 제거한 직후 속성이 사라지는 정상 상태를 빈 컬렉션으로 처리합니다. 삭제 전 인증서 값을 byte[]로 완전히
        복제하고, 정확한 대상 CN만 제거한 뒤 실시간 재조회로 대상 부재와 다른 값 보존을 검증합니다. v2.3.49 복구 중 AD PKI와
        NTAuth 정리가 이미 완료된 뒤 중단된 경우에는 v2.3.48 원본 journal/archive, v2.3.49 중첩 복구 실패/사전검증 Evidence,
        stack과 현재 AD 상태를 교차 검증하여 AD PKI/NTAuth 삭제를 반복하지 않고 남은 ROOT Cleanup만 재개합니다.
        Schema 9와 Menu 00~140은 그대로 유지합니다.
      - v2.3.51 exact NTAuth thumbprint / ROOT recovery fix: CA 이름(CN)이 아니라 State와 변경 전
        Cleanup Archive에 함께 기록된 단일 SHA-1 Thumbprint를 소유 경계로 사용합니다. NTAuthCertificates에서는 그 Thumbprint의
        byte[] 값만 제거하고 동일 CN의 다른 Thumbprint는 보존하며, 쓰기 DC에서 비대상 값 해시 불변을 재검증합니다. v2.3.49
        중첩 ROOT 복구는 ROOT/ISSUING DC 양쪽에서 정확한 대상 Thumbprint 부재를 교차 검증한 경우에만 AD PKI/NTAuth 삭제를
        반복하지 않습니다. 로컬 CA 인증서 Cleanup과 사후 조건도 동일한 소유 Thumbprint 기준으로 제한합니다.
        Schema 9와 Menu 00~140은 그대로 유지합니다.
      - v2.3.52 ROOT IIS/AD postcondition fix: ROOT 부분 Cleanup 재개 시 State가 소유한 정확한 Default Web Site/pki
        가상 디렉터리를 applicationHost.config 기준으로 판정하고, WebAdministration 제거 뒤에도 남으면 Microsoft.Web.Administration으로
        같은 physicalPath만 직접 제거한 후 원본 구성을 재검증합니다. stale IIS provider 결과는 성공을 실패로 오인하지 않습니다.
        ROOT GPO와 도메인 루트 OU의 제거/사후 검증은 예외를 발생시키는 -Identity/-Name 조회 대신 PDC 고정 전체 GPO 목록과
        OneLevel LDAP 0건을 정상 부재로 처리하여 DC02 복구와 동일한 멱등성을 적용합니다. Schema 9와 Menu 00~140은 유지합니다.
      - v2.3.53 CleanupAudit postcondition state-retirement fix: Test-CleanupPostconditions의 expectedThumbprint를
        보호된 조회 전에 명시적으로 초기화하고, 해석에 실패한 값은 인증서 저장소 비교에 사용하지 않습니다. 정상 Cleanup으로
        canonical State가 퇴역한 뒤에는 Cleanup Receipt가 가리키는 after-cleanup manifest와 ZIP SHA-256을 검증하고,
        검증된 ProgramData after snapshot의 State에서 단일 Launcher 소유 CA Thumbprint를 복구하여 AD PKI, NTAuth 및
        로컬 My/Root/CA 저장소를 정확히 감사합니다. 삭제 작업은 반복하지 않고 동일 CN의 다른 인증서는 보존하며,
        Schema 9와 Menu 00~140 및 900은 그대로 유지합니다.
      - v2.3.54 Build Generation separation: Schema 9의 기존 Phase 필드는 유지하면서 Generation 메타데이터를 추가합니다.
        검증된 CleanupAudit 영수증(RebuildReady=True, pending reboot 없음)이 현재 호스트에 남아 있을 때만 이전 canonical
        State/ProgramData/WorkRoot를 외부 Generation archive와 SHA-256 manifest로 먼저 보존한 뒤 현재 Phase 00~140/900,
        Resources, Evidence 참조를 새 Generation으로 초기화합니다. 이전 History/Evidence는 삭제하지 않고 archive와
        GenerationHistory 요약으로 연결하며, 새 Generation에서는 legacy import를 봉인하여 과거 Completed 재유입을 차단합니다.
        Cleanup 영수증이 이미 소비된 ROOT/ISSUING의 진행 중 State는 회전하지 않고 그대로 유지합니다.
      - v2.3.55 Menu 110 idempotent binding fix: 기존 IIS SNI HTTPS 바인딩을 삭제/재생성하지 않고
        AddSslCertificate로 대상 인증서만 원자적으로 교체합니다. 현재 바인딩과 대상 Thumbprint가 같으면
        변경 없이 검증만 수행하고, 변경 후 HTTPS 200 또는 실제 제공 TLS 인증서 검증이 실패하면 이전
        Thumbprint를 자동 복원합니다. Schema 9와 현재 Generation/Phase 기록은 회전하거나 초기화하지 않습니다.
      - 최종 고객용 PPT 필수 항목(CRL vs OCSP, Good -> Revoked Before/After, OCSP 접근 불가 시 현상)은
        Phase 120F의 영구 Evidence/교육 체크리스트에도 기록하여 대화 기억에 의존하지 않음

    중요 안전 경고:
      - Enterprise Root CA를 Online으로 두고 DC에 CA를 설치하는 본 구성은 교육/데모용입니다.
      - 운영 환경에서는 Offline Root, 역할 분리, HSM/키 보호, 변경 승인, 백업/복구,
        CRL/AIA 고가용성, 모니터링, 감사 정책을 별도로 설계해야 합니다.
      - Menu 900은 이 런처가 만든 이름과 기록에 한정하여 제거합니다.
        다른 CA, 다른 GPO, 다른 IIS 사이트 또는 기존 인증서는 제거하지 않습니다.

.NOTES
    Target: Windows Server / Windows PowerShell 5.1
    Encoding recommendation: UTF-8 with BOM, CRLF
#>

[CmdletBinding()]
param(
    # Interactive가 기본값이므로 인수 없이 실행하면 v2.3.3 교육형 메뉴가 열립니다.
    [ValidateSet('Interactive','Status','Order','Plan','RunPhase','Verify','Snapshot','Cleanup','CleanupAudit')]
    [string]$Mode = 'Interactive',

    # 이 값은 State/영수증 호환용 논리 배포 식별자입니다. Active Directory Site가 아닙니다.
    # 기존 v2.3.42 Ny State/Cleanup 호환을 위해 기본값을 유지합니다. -Site는 호환 별칭입니다.
    [Alias('Site')]
    [ValidatePattern('^[A-Za-z0-9][A-Za-z0-9_-]{0,31}$')]
    [string]$DeploymentId = 'Ny',

    # 고객 AD DNS 도메인과 PKI 서비스 이름을 실행 시 변수로 지정합니다.
    # LegacyNy은 현재 구축을 Cleanup/재구축할 수 있도록 기존 이름을 유지합니다.
    # Generic은 AD Site 구분 없는 고객 교육용 기본 이름(pki-root/pki-issuing/web)을 사용합니다.
    [string]$DomainFqdn = 'contoso.com',
    [ValidateSet('LegacyNy','Generic')]
    [string]$NameProfile = 'LegacyNy',
    [string]$RootPkiAlias = '',
    [string]$IssuingPkiAlias = '',
    [string]$MemberWebAlias = '',
    [string]$RootCAName = '',
    [string]$IssuingCAName = '',
    [string]$OcspConfigurationName = '',

    # 문자열로 유지하여 Phase 00의 선행 0을 보존합니다.
    [ValidateSet('0','00','10','20','30','40','50','60','70','80','90','100','110','120','120A','120B','120C','120D','120E','120F','130','140','900')]
    [string]$Phase = '00',

    [string[]]$LegacyStatePath = @(),
    [switch]$NoAutoReconcile,
    [switch]$PlanOnly,
    [switch]$Force,
    [switch]$SkipUiPrompt,

    # 교육 환경의 세 서버를 역할별로 지정합니다. 세 값을 모두 생략하면 기존 Ny 기본값을 사용합니다.
    # Interactive 기본 실행에서는 세 이름을 한 번 확인하며 Enter를 누르면 표시된 기본값을 사용합니다.
    [string]$RootServer = '',
    [string]$IssuingServer = '',
    [string]$MemberServer = '',
    [switch]$PromptForServerNames,

    # DISM 기본 복구 원본(Windows Update/WSUS)으로 누락된 OCSP ISAPI payload를 복구할 수 없을 때만 사용합니다.
    # 예: WIM:D:\sources\install.wim:4 (대상 서버와 같은 빌드/에디션/언어의 올바른 index)
    [string]$WindowsRepairSource = '',

    # Online Responder의 CRL 기반 Revocation Provider 갱신 주기를 기다리는 최대 시간입니다.
    [ValidateRange(1,60)]
    [int]$OcspRevocationWaitMinutes = 15,

    # 비대화형 Cleanup에서만 사용합니다. Interactive에서는 화면에 표시된 토큰을 직접 입력합니다.
    [string]$CleanupToken
)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'

$script:Version = '2.3.55'
$script:SchemaVersion = 9
$script:State = $null
$script:CurrentForce = $false
$script:CleanupCompleted = $false
$script:ExecutionId = [guid]::NewGuid().ToString('N')
$script:LogFile = $null

# v2.3.10 FIX: pin deployment identity in Script scope.
# PowerShell variable names are case-insensitive and functions use dynamic parent scopes.
# Menu 30 has local IIS objects named $site; an unqualified $Site in Save-State could therefore
# resolve to that IIS object instead of the launcher parameter 'Ny'.  Never use an unqualified
# deployment identity inside functions; use these Script-scope values instead.
# DeploymentSite is retained as an internal compatibility name only; it is not an AD Site.
$script:DeploymentSite = [string]$DeploymentId
$script:DeploymentHost = $env:COMPUTERNAME.ToUpperInvariant()
$script:StateMutexName = ('Global\ContosoPkiDemo-State-{0}-{1}' -f $script:DeploymentSite,$script:DeploymentHost).Replace(' ','-')

# -----------------------------------------------------------------------------
# Educational role-to-server input
# -----------------------------------------------------------------------------
$script:DefaultRoleServers = [ordered]@{
    ROOT    = 'DC01'
    ISSUING = 'DC02'
    MEMBER  = 'NY-ROOT-DC01'
}
$script:LegacyDomainFqdn = 'contoso.com'

function ConvertTo-NormalizedDomainFqdn {
    param([Parameter(Mandatory=$true)][string]$Value)
    $candidate = $Value.Trim().TrimEnd('.').ToLowerInvariant()
    if ($candidate.Length -gt 253 -or $candidate -notmatch '^(?=.{1,253}$)(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?$') {
        throw "DomainFqdn '$Value' 형식이 올바르지 않습니다. 예: contoso.com"
    }
    return $candidate
}

function ConvertTo-DnsAliasLabel {
    param([Parameter(Mandatory=$true)][string]$Name,[AllowEmptyString()][string]$Value,[Parameter(Mandatory=$true)][string]$DefaultValue)
    $candidate = if ([string]::IsNullOrWhiteSpace($Value)) {$DefaultValue} else {$Value.Trim().TrimEnd('.').ToLowerInvariant()}
    if ($candidate -notmatch '^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?$') {
        throw "$Name '$candidate' 형식이 올바르지 않습니다. 점(.) 없는 단일 DNS label을 입력하십시오."
    }
    return $candidate
}

function ConvertTo-CaDisplayName {
    param([Parameter(Mandatory=$true)][string]$Name,[AllowEmptyString()][string]$Value,[Parameter(Mandatory=$true)][string]$DefaultValue)
    $candidate = if ([string]::IsNullOrWhiteSpace($Value)) {$DefaultValue} else {$Value.Trim()}
    if ($candidate.Length -gt 64 -or $candidate -notmatch '^[A-Za-z0-9][A-Za-z0-9._ -]{0,63}$') {
        throw "$Name '$candidate' 형식이 올바르지 않습니다. 1~64자의 영문자/숫자/공백/점/하이픈/밑줄만 사용하십시오."
    }
    return $candidate
}

Write-Host ('='*88) -ForegroundColor Cyan
Write-Host '  실행 전 사전 요구 사항 - 3대 Active Directory 교육 환경' -ForegroundColor Cyan
Write-Host ('='*88) -ForegroundColor Cyan
Write-Host '  [1] ROOT    : Domain Controller #1 + Enterprise Root CA (교육/데모 전용 Online Root)' -ForegroundColor Yellow
Write-Host '  [2] ISSUING : Domain Controller #2 + Enterprise Subordinate CA + Online Responder' -ForegroundColor Yellow
Write-Host '  [3] MEMBER  : Domain-joined Member Server + IIS' -ForegroundColor Yellow
Write-Host '  - 세 서버는 동일한 AD DNS 도메인에 가입되어야 하며, 별도의 AD Site 구분을 요구하지 않습니다.'
Write-Host '  - 관리자 Windows PowerShell 5.1, DNS, 시간 동기화, C$ 관리 공유/SMB, CA RPC, HTTP/HTTPS가 필요합니다.'
Write-Host '  - 운영 환경용 설계가 아니며 Offline Root/역할 분리/HSM/HA는 별도로 설계해야 합니다.' -ForegroundColor Yellow
Write-Host ('='*88) -ForegroundColor Cyan

if (($Mode -eq 'Interactive') -and (-not $PSBoundParameters.ContainsKey('DomainFqdn'))) {
    $enteredDomain = Read-Host "AD DNS 도메인 [$DomainFqdn]"
    if (-not [string]::IsNullOrWhiteSpace($enteredDomain)) { $DomainFqdn = $enteredDomain }
}
$script:ResolvedDomainFqdn = ConvertTo-NormalizedDomainFqdn -Value $DomainFqdn
if ($script:ResolvedDomainFqdn -ine $script:LegacyDomainFqdn -and -not $PSBoundParameters.ContainsKey('NameProfile')) {
    # A domain-only customer input defaults to names without a site suffix. Legacy naming remains an explicit opt-in.
    $NameProfile = 'Generic'
}

$profileDefaults = if ($NameProfile -eq 'Generic') {
    [ordered]@{RootPkiAlias='pki-root';IssuingPkiAlias='pki-issuing';MemberWebAlias='web';RootCAName='CONTOSO-ENTERPRISE-ROOT-CA';IssuingCAName='CONTOSO-ENTERPRISE-ISSUING-CA'}
} else {
    [ordered]@{RootPkiAlias='pki-root-ny';IssuingPkiAlias='pki-issuing-ny';MemberWebAlias='web-ny';RootCAName='CONTOSO-NY-ENTERPRISE-ROOT-CA';IssuingCAName='CONTOSO-NY-ENTERPRISE-ISSUING-CA'}
}
$script:ResolvedRootPkiAlias = ConvertTo-DnsAliasLabel -Name 'RootPkiAlias' -Value $RootPkiAlias -DefaultValue $profileDefaults.RootPkiAlias
$script:ResolvedIssuingPkiAlias = ConvertTo-DnsAliasLabel -Name 'IssuingPkiAlias' -Value $IssuingPkiAlias -DefaultValue $profileDefaults.IssuingPkiAlias
$script:ResolvedMemberWebAlias = ConvertTo-DnsAliasLabel -Name 'MemberWebAlias' -Value $MemberWebAlias -DefaultValue $profileDefaults.MemberWebAlias
$script:ResolvedRootCAName = ConvertTo-CaDisplayName -Name 'RootCAName' -Value $RootCAName -DefaultValue $profileDefaults.RootCAName
$script:ResolvedIssuingCAName = ConvertTo-CaDisplayName -Name 'IssuingCAName' -Value $IssuingCAName -DefaultValue $profileDefaults.IssuingCAName
$script:ResolvedOcspConfigurationName = ConvertTo-CaDisplayName -Name 'OcspConfigurationName' -Value $OcspConfigurationName -DefaultValue $script:ResolvedIssuingCAName
if (@(@($script:ResolvedRootPkiAlias,$script:ResolvedIssuingPkiAlias,$script:ResolvedMemberWebAlias) | Sort-Object -Unique).Count -ne 3) {
    throw 'RootPkiAlias, IssuingPkiAlias, MemberWebAlias는 서로 달라야 합니다.'
}
if ($script:ResolvedRootCAName -ieq $script:ResolvedIssuingCAName) { throw 'RootCAName과 IssuingCAName은 서로 달라야 합니다.' }

function ConvertTo-RoleServerName {
    param(
        [Parameter(Mandatory=$true)][string]$Role,
        [AllowEmptyString()][string]$Value,
        [Parameter(Mandatory=$true)][string]$DefaultValue
    )
    $candidate = if ([string]::IsNullOrWhiteSpace($Value)) { $DefaultValue } else { $Value.Trim() }
    # $env:COMPUTERNAME is a short name, so an entered FQDN is safely reduced to its host label.
    $shortName = @(($candidate -split '\.',2))[0].Trim().ToUpperInvariant()
    if ($shortName -notmatch '^[A-Z0-9][A-Z0-9-]{0,62}$') {
        throw "$Role 서버명 '$candidate' 형식이 올바르지 않습니다. 영문자/숫자/하이픈의 컴퓨터 이름을 입력하십시오."
    }
    return $shortName
}

$providedServerCount = @(@($RootServer,$IssuingServer,$MemberServer) | Where-Object { -not [string]::IsNullOrWhiteSpace([string]$_) }).Count
if ($providedServerCount -gt 0 -and $providedServerCount -lt 3) {
    throw '서버명을 매개 변수로 지정할 때는 -RootServer, -IssuingServer, -MemberServer를 모두 입력하십시오.'
}

$promptForRoleServers = [bool]$PromptForServerNames -or (($Mode -eq 'Interactive') -and ($providedServerCount -eq 0))
if ($promptForRoleServers) {
    Write-Host ('='*78) -ForegroundColor Cyan
    Write-Host '  교육 환경 서버명 입력 (Enter = 표시된 기본값)' -ForegroundColor Cyan
    Write-Host ('='*78) -ForegroundColor Cyan
    $entered = Read-Host "ROOT 서버 [$($script:DefaultRoleServers.ROOT)]"
    if (-not [string]::IsNullOrWhiteSpace($entered)) { $RootServer = $entered }
    $entered = Read-Host "ISSUING 서버 [$($script:DefaultRoleServers.ISSUING)]"
    if (-not [string]::IsNullOrWhiteSpace($entered)) { $IssuingServer = $entered }
    $entered = Read-Host "MEMBER 서버 [$($script:DefaultRoleServers.MEMBER)]"
    if (-not [string]::IsNullOrWhiteSpace($entered)) { $MemberServer = $entered }
}

$script:RoleServers = [ordered]@{
    ROOT    = ConvertTo-RoleServerName -Role 'ROOT' -Value $RootServer -DefaultValue $script:DefaultRoleServers.ROOT
    ISSUING = ConvertTo-RoleServerName -Role 'ISSUING' -Value $IssuingServer -DefaultValue $script:DefaultRoleServers.ISSUING
    MEMBER  = ConvertTo-RoleServerName -Role 'MEMBER' -Value $MemberServer -DefaultValue $script:DefaultRoleServers.MEMBER
}
$distinctRoleServers = @($script:RoleServers.Values | Sort-Object -Unique)
if ($distinctRoleServers.Count -ne 3) {
    throw "ROOT/ISSUING/MEMBER 서버명은 서로 달라야 합니다: ROOT=$($script:RoleServers.ROOT), ISSUING=$($script:RoleServers.ISSUING), MEMBER=$($script:RoleServers.MEMBER)"
}

# -----------------------------------------------------------------------------
# Site configuration
# Edit only this block when cloning the demo for another site.
# -----------------------------------------------------------------------------
$script:Config = [ordered]@{
    Site                 = $script:DeploymentSite # Compatibility/state scope only; not an AD Site.
    DeploymentId         = $script:DeploymentSite
    DomainFqdn           = $script:ResolvedDomainFqdn
    NameProfile          = $NameProfile
    RootHost             = $script:RoleServers.ROOT
    IssuingHost          = $script:RoleServers.ISSUING
    MemberHost           = $script:RoleServers.MEMBER
    RootCAName           = $script:ResolvedRootCAName
    IssuingCAName        = $script:ResolvedIssuingCAName
    RootPkiAlias         = $script:ResolvedRootPkiAlias
    IssuingPkiAlias      = $script:ResolvedIssuingPkiAlias
    MemberWebAlias       = $script:ResolvedMemberWebAlias
    RootPkiFqdn          = "$($script:ResolvedRootPkiAlias).$($script:ResolvedDomainFqdn)"
    IssuingPkiFqdn       = "$($script:ResolvedIssuingPkiAlias).$($script:ResolvedDomainFqdn)"
    OcspUrl               = "http://$($script:ResolvedIssuingPkiAlias).$($script:ResolvedDomainFqdn)/ocsp"
    OcspConfigurationName = $script:ResolvedOcspConfigurationName
    OcspSigningTemplate   = 'OCSPResponseSigning'
    OcspEnrollRightGuid    = '0e10c968-78fb-11d2-90d4-00c04f79dc55'
    OcspAutoEnrollRightGuid = 'a05b8cc2-17bc-4802-a710-e7c15ab866a2'
    OcspProviderClsid     = '{4956d17f-88fd-4198-b287-1e6e65883b19}' # Microsoft CRL-based provider
    OcspSigningFlags      = 605 # 0x25D: silent + autorenew + issuer-is-CA + autodiscover + keyhash + autoenroll
    OcspReminderPercent   = 90
    OcspRefreshTimeoutMs  = 300000
    MemberWebFqdn        = "$($script:ResolvedMemberWebAlias).$($script:ResolvedDomainFqdn)"
    WorkRoot             = 'C:\PKI-Demo'
    ExchangeRoot         = 'C:\PKI-Demo\Exchange'
    RecoveryRoot         = 'C:\PKI-Demo\Recovery'
    ProgramDataRoot      = 'C:\ProgramData\ContosoPkiDemo'
    WebPublishRoot       = 'C:\inetpub\wwwroot\pki'
    IisSiteName          = 'Default Web Site'
    IisVirtualPath       = '/pki'
    IisLogRoot           = 'C:\inetpub\logs\LogFiles'
    RootBaseCrlDays      = 7
    RootDeltaCrlHours    = 24
    CrlOverlapHours      = 12
    EnableRootDeltaCrl   = $true
    RpcRetryCount        = 24
    RpcRetrySeconds      = 5
    HttpRetryCount       = 4
    HttpRetrySeconds     = 3
    EvidenceRoot         = 'C:\ProgramData\ContosoPkiDemo\Evidence'
    LogRoot              = 'C:\ProgramData\ContosoPkiDemo\Logs'
    ArchiveRoot          = 'C:\ProgramData\ContosoPkiDemo-Archive'
    CleanupControlRoot   = 'C:\ProgramData\ContosoPkiDemo-Cleanup'
    GpoName              = 'CONTOSO PKI Autoenrollment Demo'
    DemoOuName           = 'PKI-Demo'
    WebSiteName          = 'Contoso PKI Demo'
    WebSiteRoot          = 'C:\inetpub\ContosoPkiDemo'
    RootValidityYears    = 20
    IssuingValidityYears = 10
    RootKeyProvider      = 'Microsoft Software Key Storage Provider'
    RootKeyContainerTag  = 'CNG-v239' # Preserve existing v2.3.9 ownership namespace; do not rotate the Root key.
    IssuingKeyContainerTag = 'CNG-v2313' # Unique Launcher-owned key namespace; legacy CA-name key is preserved.
}

function Get-ConfigurationFingerprint {
    $parts = @(
        "DeploymentId=$($script:Config.DeploymentId)","DomainFqdn=$($script:Config.DomainFqdn)","NameProfile=$($script:Config.NameProfile)",
        "RootHost=$($script:Config.RootHost)","IssuingHost=$($script:Config.IssuingHost)","MemberHost=$($script:Config.MemberHost)",
        "RootCAName=$($script:Config.RootCAName)","IssuingCAName=$($script:Config.IssuingCAName)","OcspConfigurationName=$($script:Config.OcspConfigurationName)",
        "RootPkiFqdn=$($script:Config.RootPkiFqdn)","IssuingPkiFqdn=$($script:Config.IssuingPkiFqdn)","MemberWebFqdn=$($script:Config.MemberWebFqdn)"
    )
    $sha = [Security.Cryptography.SHA256]::Create()
    try { return ([BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes(($parts -join "`n"))))).Replace('-','') }
    finally { $sha.Dispose() }
}
$script:ConfigurationFingerprint = Get-ConfigurationFingerprint

function Test-IsExactLegacyNyConfiguration {
    return ($script:Config.DeploymentId -ieq 'Ny' -and $script:Config.DomainFqdn -ieq $script:LegacyDomainFqdn -and
        $script:Config.NameProfile -eq 'LegacyNy' -and $script:Config.RootCAName -eq 'CONTOSO-NY-ENTERPRISE-ROOT-CA' -and
        $script:Config.IssuingCAName -eq 'CONTOSO-NY-ENTERPRISE-ISSUING-CA' -and
        $script:Config.RootPkiFqdn -ieq 'pki-root-ny.contoso.com' -and
        $script:Config.IssuingPkiFqdn -ieq 'pki-issuing-ny.contoso.com' -and
        $script:Config.MemberWebFqdn -ieq 'web-ny.contoso.com')
}

# Compatibility alias for existing functions. State identity checks never depend on this unqualified name.
$hostName = $script:DeploymentHost
$stateDirectory = Join-Path $script:Config.ProgramDataRoot 'State'
$script:StatePath = Join-Path $stateDirectory ("state-{0}-{1}.json" -f $script:DeploymentSite.ToLowerInvariant(), $script:DeploymentHost)

# -----------------------------------------------------------------------------
# Phase catalog: Why와 Failure는 메뉴/계획/UI 검증에서 재사용합니다.
# -----------------------------------------------------------------------------
$script:PhaseCatalog = [ordered]@{
    '00' = [ordered]@{
        Title = '사전 점검 (각 서버)'; Hosts = @('ROOT','ISSUING','MEMBER')
        Why = '권한, 도메인, 이름 해석, 시간, 필수 모듈이 잘못되면 이후 단계의 실패 원인이 PKI 자체 문제처럼 보일 수 있습니다.'
        Failure = 'DNS/시간/권한 오류는 CA RPC 실패, 인증서 체인 오류, Kerberos 오류, 잘못된 서버에 대한 구성 변경으로 이어질 수 있습니다.'
    }
    '10' = [ordered]@{
        Title = 'PKI 및 Member Web DNS 레코드 생성'; Hosts = @('ROOT')
        Why = '인증서에 기록되는 CDP/AIA/웹 이름은 클라이언트가 일관되게 해석할 수 있어야 합니다.'
        Failure = '이름이 해석되지 않으면 CRL/AIA HTTP URL이 살아 있어도 클라이언트는 접근하지 못하며, 해지 확인 또는 체인 구성이 실패할 수 있습니다.'
    }
    '20' = [ordered]@{
        Title = 'Enterprise Root CA 설치'; Hosts = @('ROOT')
        Why = 'Root CA는 전체 신뢰 체인의 시작점이며 Issuing CA 인증서에 서명합니다.'
        Failure = 'Root 개인 키 손실 또는 CA 오구성 시 신규 인증서 발급과 하위 CA 갱신이 중단되고, 최악의 경우 전체 PKI를 재구축해야 합니다.'
    }
    '30' = [ordered]@{
        Title = 'Root CA CDP/AIA + HTTP 게시 구성'; Hosts = @('ROOT')
        Why = 'CDP는 CRL 검색 위치, AIA는 누락된 발급 CA 인증서 검색 위치입니다. 두 기능은 목적과 캐시 동작이 다르므로 별도 검증해야 합니다.'
        Failure = 'CDP 장애는 CRYPT_E_REVOCATION_OFFLINE 및 TLS/인증 실패를, AIA 장애는 중간 CA가 캐시에 없을 때 CERT_E_CHAINING 및 체인 구성 실패를 일으킬 수 있습니다.'
    }
    '40' = [ordered]@{
        Title = 'Enterprise Subordinate CA 요청 파일 생성'; Hosts = @('ISSUING')
        Why = 'Issuing CA의 개인 키는 Issuing 서버에서 생성하고, 공개키 요청만 Root CA에 전달해야 키가 서버 밖으로 나가지 않습니다.'
        Failure = '요청 파일이 없거나 0바이트/오래된 파일이면 Root가 다른 키에 인증서를 발급하거나 Phase 50을 진행할 수 없습니다.'
    }
    '50' = [ordered]@{
        Title = '하위 CA 요청 제출/발급'; Hosts = @('ROOT')
        Why = 'Root CA가 Issuing CA 요청의 신원과 정책을 확인하고 CA 인증서에 서명하는 신뢰 위임 단계입니다.'
        Failure = '잘못된 요청 승인 또는 잘못된 템플릿 발급은 의도하지 않은 CA 권한을 부여할 수 있고, 미발급 상태이면 Issuing CA 서비스가 시작되지 않습니다.'
    }
    '60' = [ordered]@{
        Title = '하위 CA 인증서 설치 및 CA 서비스 시작'; Hosts = @('ISSUING')
        Why = 'Root가 서명한 인증서를 원래 개인 키와 결합해야 Issuing CA가 완성됩니다.'
        Failure = '인증서와 개인 키가 일치하지 않거나 체인이 없으면 CertSvc가 시작되지 않고 모든 하위 인증서 발급이 중단됩니다.'
    }
    '70' = [ordered]@{
        Title = 'Issuing CA CDP/AIA + HTTP 게시 구성'; Hosts = @('ISSUING')
        Why = '실제 서버/사용자 인증서는 Issuing CA의 CDP/AIA를 참조하므로 Root 게시보다 더 자주 사용됩니다.'
        Failure = 'Issuing CRL 게시 지연은 대량 TLS/로그온/802.1X 장애로 번질 수 있고, AIA 장애는 중간 CA가 없는 클라이언트의 체인 구성을 실패시킵니다.'
    }
    '80' = [ordered]@{
        Title = '인증서 템플릿 게시'; Hosts = @('ISSUING')
        Why = '템플릿은 발급 대상, EKU, 키 사용, 권한 및 자동 등록 정책을 정의합니다.'
        Failure = '잘못된 ACL/EKU/템플릿 게시 누락은 CERTSRV_E_TEMPLATE_DENIED 또는 목적에 맞지 않는 인증서 발급으로 이어집니다.'
    }
    '90' = [ordered]@{
        Title = 'GPO 자동 등록 및 데모 OU 구성'; Hosts = @('ROOT')
        Why = '도메인 장비가 수동 작업 없이 갱신 가능한 컴퓨터 인증서를 받도록 정책을 배포합니다.'
        Failure = 'GPO 링크/보안 필터/템플릿 권한 오류 시 인증서가 자동 발급·갱신되지 않아 만료 시점에 서비스 장애가 발생합니다.'
    }
    '100' = [ordered]@{
        Title = '사이트 Member Server 웹 인증서 요청'; Hosts = @('MEMBER')
        Why = '웹 서버 이름과 일치하는 SAN 및 Server Authentication EKU를 가진 인증서가 필요합니다.'
        Failure = 'SAN 불일치, 개인 키 누락, 템플릿 거부 시 브라우저 이름 오류 또는 IIS 바인딩 실패가 발생합니다.'
    }
    '110' = [ordered]@{
        Title = '사이트 Member Server IIS HTTPS 바인딩'; Hosts = @('MEMBER')
        Why = '발급된 인증서를 실제 서비스 엔드포인트와 연결해야 TLS가 사용됩니다.'
        Failure = '잘못된 바인딩/인증서/SNI 설정은 연결 거부, 기본 인증서 노출, 이름 불일치 또는 TLS 핸드셰이크 실패를 일으킵니다.'
    }
    '120A' = [ordered]@{
        Title = 'OCSP 역할/서비스/IIS 엔드포인트 점검/자동 복구'; Hosts = @('ISSUING')
        Why = 'Online Responder 서비스와 IIS /ocsp의 Microsoft OCSP ISAPI 경로가 정확해야 실제 인증서의 OCSP 요청이 404 없이 Responder로 전달됩니다.'
        Failure = 'IIS /ocsp 응용 프로그램·OCSP ISAPI handler/restriction이 누락되거나 깨지면 OCSPSvc와 해지 구성이 정상이어도 실제 OCSP 요청은 HTTP 404로 실패합니다.'
    }
    '120B' = [ordered]@{
        Title = 'OCSP Response Signing 템플릿 게시/컴퓨터 ACL 자동 복구'; Hosts = @('ISSUING')
        Why = 'OCSP 응답은 Issuing CA가 직접 발급한 OCSP Signing EKU 전용 인증서로 서명되어야 클라이언트가 위임된 응답을 신뢰할 수 있습니다.'
        Failure = '템플릿 미게시 또는 Responder 컴퓨터의 Read/Enroll/Autoenroll 권한 누락 시 CERTSRV_E_TEMPLATE_DENIED/Event 34가 발생하고 Signing Certificate가 없어 Event 23과 OCSP 응답 실패가 이어집니다.'
    }
    '120C' = [ordered]@{
        Title = 'Issuing CA OCSP AIA URL 구성'; Hosts = @('ISSUING')
        Why = '클라이언트는 발급된 인증서의 AIA OCSP 항목에서 Responder URL을 발견하므로 CA가 새 인증서에 정확한 URL을 넣어야 합니다.'
        Failure = 'URL이 없거나 틀리면 Responder가 정상이어도 클라이언트는 OCSP를 사용하지 않으며 기존 인증서는 CA 설정 변경 후에도 자동으로 갱신되지 않습니다.'
    }
    '120D' = [ordered]@{
        Title = '명령줄 OCSP Revocation Configuration 재구성/덮어쓰기'; Hosts = @('ISSUING')
        Why = 'Responder의 CA·서명 템플릿·CRL 공급자 값을 정확한 레지스트리 구조로 원자적으로 다시 써야 현재 MMC의 잘못되거나 불완전한 수동 구성을 제거하고 재현 가능한 상태를 만들 수 있습니다.'
        Failure = 'Revocation Configuration 또는 Signing Certificate 상태가 정상이 아니면 HTTP 엔드포인트가 열려 있어도 Unknown/Unauthorized 또는 응답 생성 실패가 발생합니다.'
    }
    '120E' = [ordered]@{
        Title = '신규 웹 인증서 OCSP AIA + Good 검증'; Hosts = @('MEMBER')
        Why = 'OCSP URL은 새로 발급한 인증서에만 반영되므로 Member 인증서를 재발급·재바인딩하고 실제 클라이언트 경로에서 Good 증적을 수집해야 합니다.'
        Failure = '기존 인증서를 계속 사용하면 OCSP URL이 없어 CRL만 검증되거나, IIS가 이전 인증서를 제공하여 Responder 구성 성공을 잘못 판단할 수 있습니다.'
    }
    '120F' = [ordered]@{
        Title = '고객 데모: Good→Revoked + OCSP 접근 불가'; Hosts = @('ISSUING')
        Why = '고객은 정상 응답, 해지 반영, Responder 장애를 순서대로 비교해야 CRL과 OCSP의 역할·캐시·실패 동작을 정확히 이해할 수 있습니다.'
        Failure = '운영 IIS 인증서를 전용 데모 인증서와 분리하지 않거나 Serial/Thumbprint/현재 TLS 바인딩을 교차 검증하지 않으면 되돌릴 수 없는 서비스 인증서 해지가 발생할 수 있고, finally 복구가 없으면 OCSPSvc가 중지된 채 남을 수 있습니다.'
    }
    '130' = [ordered]@{
        Title = '120F 해지/CRL/OCSP 증적 재사용 검증'; Hosts = @('ISSUING')
        Why = '이미 120F에서 안전하게 해지·게시·OCSP 검증을 완료했으므로 새 인증서를 해지하지 않고, 보존된 증적과 현재 CA/CRL/OCSP/IIS 상태를 교차 검증하여 같은 수명주기를 입증합니다.'
        Failure = '120F 증적의 식별자와 현재 CA DB·게시 CRL·OCSP 응답·Member TLS가 하나라도 다르면 증적 재사용을 중단해야 하며, 운영 IIS 인증서를 새 해지 대상으로 사용해서는 안 됩니다.'
    }
    '140' = [ordered]@{
        Title = '체인/CDP/AIA/서비스/Member Web 종합 검증'; Hosts = @('ROOT','ISSUING','MEMBER')
        Why = '각 구성요소의 단위 성공만으로 종단 간 PKI 성공을 보장할 수 없으므로 체인·검색·서비스를 함께 검증합니다.'
        Failure = '종합 검증을 생략하면 CRL 생성 성공을 HTTP 게시 성공으로 오판하거나, 서버 캐시 때문에 숨겨진 AIA/CDP 장애를 놓칠 수 있습니다.'
    }
    '900' = [ordered]@{
        Title = 'Launcher 소유 구성 안전 정리'; Hosts = @('ROOT','ISSUING','MEMBER')
        Why = '신규 데모를 같은 이름으로 다시 구축하기 전에 이전 CA, DNS, IIS, GPO, OU, 인증서 및 게시 객체를 역할별로 정확히 제거합니다.'
        Failure = '범위가 넓은 삭제는 업무 PKI를 훼손할 수 있고, 반대로 불완전한 정리는 같은 이름의 CA/인증서/게시 객체와 충돌합니다.'
    }
}

function Write-Log {
    param([ValidateSet('INFO','PLAN','PASS','WARN','FAIL')][string]$Level, [string]$Message)
    $color = 'Gray'
    switch ($Level) {
        'PASS' { $color = 'Green' }
        'WARN' { $color = 'Yellow' }
        'FAIL' { $color = 'Red' }
        'PLAN' { $color = 'Cyan' }
    }
    $line = "[{0}] [{1}] [{2}] {3}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'),$Level,$script:ExecutionId,$Message
    Write-Host $line -ForegroundColor $color
    if (-not [string]::IsNullOrWhiteSpace($script:LogFile)) {
        try { Add-Content -LiteralPath $script:LogFile -Value $line -Encoding UTF8 } catch { Write-Host "[WARN] 로그 파일 기록 실패: $($_.Exception.Message)" -ForegroundColor Yellow }
    }
}

function Ensure-Directory {
    param([Parameter(Mandatory=$true)][string]$Path)
    if (-not (Test-Path -LiteralPath $Path)) { New-Item -ItemType Directory -Path $Path -Force | Out-Null }
}

function Test-IsAdministrator {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Get-HostRole {
    if ($hostName -eq $script:Config.RootHost.ToUpperInvariant()) { return 'ROOT' }
    if ($hostName -eq $script:Config.IssuingHost.ToUpperInvariant()) { return 'ISSUING' }
    if ($hostName -eq $script:Config.MemberHost.ToUpperInvariant()) { return 'MEMBER' }
    return 'UNKNOWN'
}

function Get-RoleServerName {
    param([Parameter(Mandatory=$true)][ValidateSet('ROOT','ISSUING','MEMBER')][string]$Role)
    switch ($Role) {
        'ROOT'    { return $script:Config.RootHost }
        'ISSUING' { return $script:Config.IssuingHost }
        'MEMBER'  { return $script:Config.MemberHost }
    }
}

function Get-PhaseExecutionTargetText {
    param([Parameter(Mandatory=$true)][string]$PhaseId)
    $targets = @()
    foreach ($role in @($script:PhaseCatalog[$PhaseId].Hosts)) {
        $targets += ("{0}={1}" -f $role,(Get-RoleServerName -Role $role))
    }
    if ($targets.Count -gt 1) { return ('각 역할 서버에서 실행: ' + ($targets -join ' | ')) }
    return $targets[0]
}

function Get-PhaseExecutionTargetShortText {
    param([Parameter(Mandatory=$true)][string]$PhaseId)
    $roles = @($script:PhaseCatalog[$PhaseId].Hosts)
    if ($roles.Count -gt 1) { return 'EACH:ROOT/ISSUING/MEMBER' }
    $role = [string]$roles[0]
    return ("{0}:{1}" -f $role,(Get-RoleServerName -Role $role))
}

function Assert-PhaseHost {
    param([Parameter(Mandatory=$true)][string]$PhaseId)
    $role = Get-HostRole
    $allowed = @($script:PhaseCatalog[$PhaseId].Hosts)
    if ($allowed -notcontains $role) {
        $target = Get-PhaseExecutionTargetText -PhaseId $PhaseId
        throw "Phase $PhaseId 실행 서버 불일치. 대상: $target. 현재: role=$role, host=$hostName. 역할별 서버 입력값을 확인하십시오."
    }
}

function Get-ObjectPropertyValue {
    param($Object, [string]$Name, $Default = $null)
    if ($null -eq $Object) { return $Default }
    if ($Object -is [System.Collections.IDictionary]) {
        if ($Object.Contains($Name)) { return $Object[$Name] }
        return $Default
    }
    $property = $Object.PSObject.Properties[$Name]
    if ($null -ne $property) { return $property.Value }
    return $Default
}

function ConvertTo-PhaseId {
    param([Parameter(Mandatory=$true)]$Value)
    $id = ([string]$Value).Trim().ToUpperInvariant()
    if ($id -eq '0') { return '00' }
    # v2.3.18 이하의 Menu 120 호출/State는 첫 세부 단계 120A로 안전하게 이관합니다.
    if ($id -eq '120') { return '120A' }
    return $id
}

function Get-CurrentOperator {
    if ($env:USERDOMAIN -and $env:USERNAME) { return "$env:USERDOMAIN\$env:USERNAME" }
    return [Security.Principal.WindowsIdentity]::GetCurrent().Name
}

function Invoke-WithStateMutex {
    param([Parameter(Mandatory=$true)][scriptblock]$ScriptBlock)
    $created = $false
    $mutex = [System.Threading.Mutex]::new($false,$script:StateMutexName,[ref]$created)
    $taken = $false
    try {
        try { $taken = $mutex.WaitOne([TimeSpan]::FromSeconds(30)) }
        catch [Threading.AbandonedMutexException] { $taken = $true; Write-Log WARN '이전 실행이 State mutex를 해제하지 못했습니다. 잠금을 인계합니다.' }
        if (-not $taken) { throw 'State 파일 잠금 대기 시간이 30초를 초과했습니다. 다른 Launcher 실행을 확인하십시오.' }
        & $ScriptBlock
    } finally {
        if ($taken) { try { $mutex.ReleaseMutex() } catch { } }
        $mutex.Dispose()
    }
}

function New-PhaseRecord {
    param([string]$Id,[AllowEmptyString()][string]$GenerationId='')
    return [ordered]@{
        Id                 = $Id
        GenerationId       = $GenerationId
        Status             = 'NotRun'
        UIStatus           = 'N/A'
        Attempts           = 0
        Started            = $null
        Completed          = $null
        Updated            = $null
        LastError          = $null
        LastResult         = $null
        Evidence           = @()
        EvidenceFiles      = @()
        ConfirmedBy        = $null
        ConfirmedAt        = $null
        ValidationStatus   = 'NotValidated'
        ValidationUpdated  = $null
        ValidationEvidence = @()
        ExecutionId        = $null
        LastOperator       = $null
        LastHost           = $null
        History            = @()
        StageResults       = @()
        RecoveryCount      = 0
        LastRecoveredAt    = $null
        LastKnownGoodValidation = $null
    }
}

function New-GenerationMetadata {
    param(
        [ValidateRange(1,2147483647)][int]$Number = 1,
        [string]$Source = 'Initial',
        [AllowEmptyString()][string]$ReceiptPath = '',
        [AllowEmptyString()][string]$ReceiptSHA256 = '',
        [AllowEmptyString()][string]$CleanupExecutionId = '',
        [AllowEmptyString()][string]$PriorGenerationId = '',
        [bool]$LegacyMigrationAllowed = $true
    )
    $generationId = "GEN-{0:D4}-{1}-{2}" -f $Number,(Get-Date).ToUniversalTime().ToString('yyyyMMddTHHmmssZ'),$script:ExecutionId.Substring(0,8)
    return [ordered]@{
        GenerationNumber      = $Number
        GenerationId          = $generationId
        StartedUtc            = (Get-Date).ToUniversalTime().ToString('o')
        Source                = $Source
        ReceiptPath           = $ReceiptPath
        ReceiptSHA256         = $ReceiptSHA256
        CleanupExecutionId    = $CleanupExecutionId
        PriorGenerationId     = $PriorGenerationId
        LegacyMigrationAllowed = $LegacyMigrationAllowed
        LastExecutionId       = $script:ExecutionId
        ReceiptConsumedUtc    = $null
        ReceiptConsumedPath   = $null
    }
}

function New-State {
    param(
        [ValidateRange(1,2147483647)][int]$GenerationNumber = 1,
        [string]$GenerationSource = 'Initial',
        [AllowEmptyString()][string]$GenerationReceiptPath = '',
        [AllowEmptyString()][string]$GenerationReceiptSHA256 = '',
        [AllowEmptyString()][string]$CleanupExecutionId = '',
        [AllowEmptyString()][string]$PriorGenerationId = '',
        [bool]$LegacyMigrationAllowed = $true
    )
    $generation = New-GenerationMetadata -Number $GenerationNumber -Source $GenerationSource -ReceiptPath $GenerationReceiptPath -ReceiptSHA256 $GenerationReceiptSHA256 -CleanupExecutionId $CleanupExecutionId -PriorGenerationId $PriorGenerationId -LegacyMigrationAllowed $LegacyMigrationAllowed
    $phases = [ordered]@{}
    foreach ($id in $script:PhaseCatalog.Keys) { $phases[$id] = New-PhaseRecord -Id $id -GenerationId $generation.GenerationId }
    return [ordered]@{
        SchemaVersion        = $script:SchemaVersion
        ScriptVersion        = $script:Version
        Generation           = $generation
        GenerationHistory    = @()
        Site                 = $script:DeploymentSite # Legacy JSON field name; logical DeploymentId, not AD Site.
        DeploymentId         = $script:DeploymentSite
        DomainFqdn           = $script:Config.DomainFqdn
        NameProfile          = $script:Config.NameProfile
        ConfigurationFingerprint = $script:ConfigurationFingerprint
        RoleServers          = [ordered]@{ROOT=$script:Config.RootHost;ISSUING=$script:Config.IssuingHost;MEMBER=$script:Config.MemberHost}
        Host                 = $script:DeploymentHost
        Role                 = (Get-HostRole)
        Created              = (Get-Date).ToUniversalTime().ToString('o')
        LastUpdated          = (Get-Date).ToUniversalTime().ToString('o')
        StateRevision        = 0
        LastExecutionId      = $script:ExecutionId
        Phases               = $phases
        Resources            = @()
        MigrationSources     = @()
        MigrationDiagnostics = @()
    }
}

function ConvertTo-NormalizedState {
    param([Parameter(Mandatory=$true)]$Raw)
    $normalized = New-State

    foreach ($name in @('Created','LastUpdated','StateRevision')) {
        $value = Get-ObjectPropertyValue -Object $Raw -Name $name
        if ($null -ne $value) { $normalized[$name] = $value }
    }

    $rawGeneration = Get-ObjectPropertyValue -Object $Raw -Name 'Generation'
    if ($null -ne $rawGeneration) {
        $generationNumber = [int](Get-ObjectPropertyValue -Object $rawGeneration -Name 'GenerationNumber' 1)
        if ($generationNumber -lt 1) { $generationNumber = 1 }
        $generationId = [string](Get-ObjectPropertyValue -Object $rawGeneration -Name 'GenerationId' '')
        if ([string]::IsNullOrWhiteSpace($generationId)) { $generationId = "GEN-{0:D4}-LEGACY-{1}" -f $generationNumber,$script:DeploymentHost }
        $normalized.Generation = [ordered]@{
            GenerationNumber=$generationNumber;GenerationId=$generationId
            StartedUtc=[string](Get-ObjectPropertyValue -Object $rawGeneration -Name 'StartedUtc' (Get-ObjectPropertyValue -Object $Raw -Name 'Created' ''))
            Source=[string](Get-ObjectPropertyValue -Object $rawGeneration -Name 'Source' 'ExistingSchema9')
            ReceiptPath=[string](Get-ObjectPropertyValue -Object $rawGeneration -Name 'ReceiptPath' '')
            ReceiptSHA256=[string](Get-ObjectPropertyValue -Object $rawGeneration -Name 'ReceiptSHA256' '')
            CleanupExecutionId=[string](Get-ObjectPropertyValue -Object $rawGeneration -Name 'CleanupExecutionId' '')
            PriorGenerationId=[string](Get-ObjectPropertyValue -Object $rawGeneration -Name 'PriorGenerationId' '')
            LegacyMigrationAllowed=[bool](Get-ObjectPropertyValue -Object $rawGeneration -Name 'LegacyMigrationAllowed' $true)
            LastExecutionId=[string](Get-ObjectPropertyValue -Object $rawGeneration -Name 'LastExecutionId' '')
            ReceiptConsumedUtc=(Get-ObjectPropertyValue -Object $rawGeneration -Name 'ReceiptConsumedUtc')
            ReceiptConsumedPath=(Get-ObjectPropertyValue -Object $rawGeneration -Name 'ReceiptConsumedPath')
        }
    } else {
        $legacyCreated = [string](Get-ObjectPropertyValue -Object $Raw -Name 'Created' '')
        $normalized.Generation = [ordered]@{GenerationNumber=1;GenerationId=("GEN-0001-LEGACY-{0}" -f $script:DeploymentHost);StartedUtc=$legacyCreated;Source='ExistingSchema9';ReceiptPath='';ReceiptSHA256='';CleanupExecutionId='';PriorGenerationId='';LegacyMigrationAllowed=$true;LastExecutionId='';ReceiptConsumedUtc=$null;ReceiptConsumedPath=$null}
    }
    $rawGenerationHistory = Get-ObjectPropertyValue -Object $Raw -Name 'GenerationHistory' @()
    $normalized.GenerationHistory = @($rawGenerationHistory)

    $rawSchema = [int](Get-ObjectPropertyValue -Object $Raw -Name 'SchemaVersion' (Get-ObjectPropertyValue -Object $Raw -Name 'Schema' 0))
    $rawVersion = Get-ObjectPropertyValue -Object $Raw -Name 'ScriptVersion' (Get-ObjectPropertyValue -Object $Raw -Name 'Version' 'Unknown')
    $rawDomain = [string](Get-ObjectPropertyValue -Object $Raw -Name 'DomainFqdn' '')
    $rawFingerprint = [string](Get-ObjectPropertyValue -Object $Raw -Name 'ConfigurationFingerprint' '')
    if ($rawSchema -ge 9) {
        if ($rawDomain -ine $script:Config.DomainFqdn -or $rawFingerprint -cne $script:ConfigurationFingerprint) {
            throw "CONFIG_IDENTITY_MISMATCH: State의 도메인/구성 fingerprint가 현재 입력과 다릅니다. 기존 State=$rawDomain/$rawFingerprint; 현재=$($script:Config.DomainFqdn)/$($script:ConfigurationFingerprint)"
        }
    } elseif (-not (Test-IsExactLegacyNyConfiguration)) {
        throw "CONFIG_IDENTITY_MISMATCH: Schema 8 이하 State는 정확한 LegacyNy 구성에서만 v2.3.47 Schema 9로 승격할 수 있습니다. 먼저 LegacyNy 값으로 Cleanup하거나 State를 별도 보관하십시오."
    }
    $normalized.MigrationDiagnostics += [pscustomobject]@{Status='CanonicalNormalized';Records=0;Path=$script:StatePath;Message="Source schema/version=$rawSchema/$rawVersion; Domain=$($script:Config.DomainFqdn); Fingerprint=$($script:ConfigurationFingerprint)"}

    $rawPhases = Get-ObjectPropertyValue -Object $Raw -Name 'Phases'
    if ($null -ne $rawPhases) {
        $properties = @()
        if ($rawPhases -is [System.Collections.IDictionary]) {
            foreach ($key in $rawPhases.Keys) { $properties += [pscustomobject]@{ Name=[string]$key; Value=$rawPhases[$key] } }
        } else { $properties = @($rawPhases.PSObject.Properties) }

        foreach ($property in $properties) {
            $id = ConvertTo-PhaseId -Value $property.Name
            if (-not $normalized.Phases.Contains($id)) { continue }
            $source = $property.Value
            $target = $normalized.Phases[$id]
            foreach ($field in @('GenerationId','UIStatus','Attempts','Started','Completed','LastError','LastResult','ConfirmedBy','ConfirmedAt','ValidationStatus','ValidationUpdated','ValidationEvidence','ExecutionId','LastOperator','LastHost','History','EvidenceFiles','StageResults','RecoveryCount','LastRecoveredAt','LastKnownGoodValidation')) {
                $value = Get-ObjectPropertyValue -Object $source -Name $field
                if ($null -ne $value) { $target[$field] = $value }
            }
            $sourceGenerationId = [string](Get-ObjectPropertyValue -Object $source -Name 'GenerationId' '')
            if (-not [string]::IsNullOrWhiteSpace($sourceGenerationId) -and $sourceGenerationId -cne [string]$normalized.Generation.GenerationId) {
                throw "State Generation 불일치: Phase $id source=$sourceGenerationId current=$($normalized.Generation.GenerationId)"
            }
            $target.GenerationId = [string]$normalized.Generation.GenerationId
            $status = Get-ObjectPropertyValue -Object $source -Name 'Status' 'NotRun'
            $target.Status = Normalize-LegacyStatus -Status ([string]$status)
            $updated = Get-ObjectPropertyValue -Object $source -Name 'Updated' (Get-ObjectPropertyValue -Object $source -Name 'UpdatedUtc' $null)
            if ($null -ne $updated) { $target.Updated = [string]$updated }
            $evidence = Get-ObjectPropertyValue -Object $source -Name 'Evidence' @()
            $target.Evidence = @($evidence)
            if (-not $target.UIStatus) { $target.UIStatus = if ($target.Status -eq 'Completed') {'Pending'} else {'N/A'} }
        }
    }

    foreach ($field in @('Resources','MigrationSources')) {
        $value = Get-ObjectPropertyValue -Object $Raw -Name $field
        if ($null -ne $value) { $normalized[$field] = @($value) }
    }
    $normalized.SchemaVersion = $script:SchemaVersion
    $normalized.ScriptVersion = $script:Version
    $normalized.Site = $script:DeploymentSite
    $normalized.DeploymentId = $script:DeploymentSite
    $normalized.DomainFqdn = $script:Config.DomainFqdn
    $normalized.NameProfile = $script:Config.NameProfile
    $normalized.ConfigurationFingerprint = $script:ConfigurationFingerprint
    $normalized.RoleServers = [ordered]@{ROOT=$script:Config.RootHost;ISSUING=$script:Config.IssuingHost;MEMBER=$script:Config.MemberHost}
    $normalized.Host = $script:DeploymentHost
    $normalized.Role = Get-HostRole
    $normalized.LastExecutionId = $script:ExecutionId
    $normalized.Generation.LastExecutionId = $script:ExecutionId
    foreach ($phaseId in $script:PhaseCatalog.Keys) {
        if ([string]::IsNullOrWhiteSpace([string]$normalized.Phases[$phaseId].GenerationId)) { $normalized.Phases[$phaseId].GenerationId = [string]$normalized.Generation.GenerationId }
    }
    return $normalized
}

function Read-StateFile {
    param([Parameter(Mandatory=$true)][string]$Path)
    if (-not (Test-Path -LiteralPath $Path)) { return $null }
    $rawText = Get-Content -LiteralPath $Path -Raw -Encoding UTF8
    if ([string]::IsNullOrWhiteSpace($rawText)) { throw "State 파일이 비어 있습니다: $Path" }
    return ($rawText | ConvertFrom-Json)
}

function Assert-StateIdentity {
    <#
      v2.3.10 FIX:
        State identity is compared only with Script-scope deployment constants. This prevents a local
        IIS variable named $site from shadowing the launcher's -Site parameter through dynamic scope.
        The expected and actual values are included in the exception so future failures are diagnosable.
    #>
    param(
        [Parameter(Mandatory=$true)]$StateObject,
        [Parameter(Mandatory=$true)][string]$Checkpoint
    )

    $actualHostValue = Get-ObjectPropertyValue -Object $StateObject -Name 'Host'
    $actualSiteValue = Get-ObjectPropertyValue -Object $StateObject -Name 'Site'
    $actualDomain = [string](Get-ObjectPropertyValue -Object $StateObject -Name 'DomainFqdn' -Default '')
    $actualFingerprint = [string](Get-ObjectPropertyValue -Object $StateObject -Name 'ConfigurationFingerprint' -Default '')
    $actualSchema = [int](Get-ObjectPropertyValue -Object $StateObject -Name 'SchemaVersion' -Default 0)
    $actualHost = [string]$actualHostValue
    $actualSite = [string]$actualSiteValue
    $expectedHost = [string]$script:DeploymentHost
    $expectedSite = [string]$script:DeploymentSite

    if (-not [string]::Equals($actualHost,$expectedHost,[System.StringComparison]::OrdinalIgnoreCase)) {
        $actualType = if ($null -eq $actualHostValue) {'<null>'} else {$actualHostValue.GetType().FullName}
        throw "State Host mismatch at '$Checkpoint'. Expected='$expectedHost'; Actual='$actualHost'; ActualType='$actualType'."
    }
    if (-not [string]::Equals($actualSite,$expectedSite,[System.StringComparison]::OrdinalIgnoreCase)) {
        $actualType = if ($null -eq $actualSiteValue) {'<null>'} else {$actualSiteValue.GetType().FullName}
        throw "State Site mismatch at '$Checkpoint'. Expected='$expectedSite'; Actual='$actualSite'; ActualType='$actualType'."
    }
    if ($actualSchema -ne [int]$script:SchemaVersion) {
        throw "State Schema mismatch at '$Checkpoint'. Expected='$($script:SchemaVersion)'; Actual='$actualSchema'."
    }
    if ($actualDomain -ine $script:Config.DomainFqdn -or $actualFingerprint -cne $script:ConfigurationFingerprint) {
        throw "CONFIG_IDENTITY_MISMATCH: State configuration mismatch at '$Checkpoint'. ExpectedDomain='$($script:Config.DomainFqdn)'; ActualDomain='$actualDomain'; ExpectedFingerprint='$($script:ConfigurationFingerprint)'; ActualFingerprint='$actualFingerprint'."
    }
    $generation = Get-ObjectPropertyValue -Object $StateObject -Name 'Generation'
    $generationId = [string](Get-ObjectPropertyValue -Object $generation -Name 'GenerationId' '')
    if ([string]::IsNullOrWhiteSpace($generationId)) { throw "State GenerationId가 없습니다: checkpoint=$Checkpoint" }
    $statePhases = Get-ObjectPropertyValue -Object $StateObject -Name 'Phases'
    foreach ($phaseId in $script:PhaseCatalog.Keys) {
        $phaseRecord = Get-ObjectPropertyValue -Object $statePhases -Name $phaseId
        if ($null -eq $phaseRecord) { throw "State Generation 검증 실패: Phase $phaseId 없음; checkpoint=$Checkpoint" }
        $phaseGenerationId = [string](Get-ObjectPropertyValue -Object $phaseRecord -Name 'GenerationId' '')
        if ($phaseGenerationId -cne $generationId) { throw "State Generation 검증 실패: Phase $phaseId generation='$phaseGenerationId'; current='$generationId'; checkpoint=$Checkpoint" }
    }
}

function Save-State {
    <#
      State는 실제 구성보다 신뢰할 수 있어야 합니다. 따라서 동일 호스트의 동시 저장을 mutex로
      직렬화하고, 임시 파일을 JSON으로 재독출한 뒤 원자적으로 교체하며 직전 파일을 .bak으로 남깁니다.
      v2.3.10은 InMemory -> Temporary -> Committed 세 체크포인트에서 동일 Site/Host/Schema를 검증합니다.
    #>
    Invoke-WithStateMutex {
        Ensure-Directory -Path $stateDirectory
        $script:State.LastUpdated = (Get-Date).ToUniversalTime().ToString('o')
        $script:State.ScriptVersion = $script:Version
        $script:State.SchemaVersion = $script:SchemaVersion
        $script:State.LastExecutionId = $script:ExecutionId
        $script:State.Generation.LastExecutionId = $script:ExecutionId
        Assert-StateIdentity -StateObject $script:State -Checkpoint 'InMemory'
        $script:State.StateRevision = [int](Get-ObjectPropertyValue $script:State 'StateRevision' 0) + 1

        $tempPath = "$($script:StatePath).tmp-$PID-$($script:ExecutionId)"
        $backupPath = "$($script:StatePath).bak"
        $json = $script:State | ConvertTo-Json -Depth 30
        [System.IO.File]::WriteAllText($tempPath,$json,(New-Object System.Text.UTF8Encoding($true)))
        try {
            $verified = Read-StateFile -Path $tempPath
            Assert-StateIdentity -StateObject $verified -Checkpoint 'Temporary'

            if (Test-Path -LiteralPath $script:StatePath) {
                try { [IO.File]::Replace($tempPath,$script:StatePath,$backupPath,$true) }
                catch {
                    Copy-Item -LiteralPath $script:StatePath -Destination $backupPath -Force
                    Move-Item -LiteralPath $tempPath -Destination $script:StatePath -Force
                }
            } else { Move-Item -LiteralPath $tempPath -Destination $script:StatePath -Force }

            $disk = Read-StateFile -Path $script:StatePath
            Assert-StateIdentity -StateObject $disk -Checkpoint 'Committed'
            $actualRevision = [int](Get-ObjectPropertyValue $disk 'StateRevision' -1)
            $expectedRevision = [int]$script:State.StateRevision
            if ($actualRevision -ne $expectedRevision) {
                throw "Final State revision mismatch. Expected='$expectedRevision'; Actual='$actualRevision'."
            }
        } finally {
            if (Test-Path -LiteralPath $tempPath) { Remove-Item -LiteralPath $tempPath -Force -ErrorAction SilentlyContinue }
        }
    }
}

function Assert-StateCheckpoint {
    param([Parameter(Mandatory=$true)][string]$PhaseId, [string]$ExpectedStatus, [string]$ExpectedUIStatus)
    $disk = Read-StateFile -Path $script:StatePath
    $diskPhases = Get-ObjectPropertyValue $disk 'Phases'
    $record = Get-ObjectPropertyValue $diskPhases $PhaseId
    if ($null -eq $record) { throw "State 재독출 검증 실패: Phase $PhaseId 레코드가 없습니다." }
    if ($ExpectedStatus -and ([string](Get-ObjectPropertyValue $record 'Status')) -ne $ExpectedStatus) {
        throw "State 재독출 검증 실패: Phase $PhaseId Status가 '$ExpectedStatus'가 아닙니다."
    }
    if ($ExpectedUIStatus -and ([string](Get-ObjectPropertyValue $record 'UIStatus')) -ne $ExpectedUIStatus) {
        throw "State 재독출 검증 실패: Phase $PhaseId UIStatus가 '$ExpectedUIStatus'가 아닙니다."
    }
}

function Set-PhaseState {
    param(
        [Parameter(Mandatory=$true)][string]$PhaseId,
        [Parameter(Mandatory=$true)][ValidateSet('NotRun','Running','Completed','Failed','Interrupted','Skipped')][string]$Status,
        [string]$UIStatus,
        [string]$ErrorText,
        [string]$ResultText,
        [string[]]$Evidence,
        [switch]$IncrementAttempt,
        [switch]$AllowRestart
    )
    $PhaseId = ConvertTo-PhaseId -Value $PhaseId
    $record = $script:State.Phases[$PhaseId]
    if ($null -eq $record) { throw "State에 Phase $PhaseId 레코드가 없습니다." }
    $currentGenerationId = [string]$script:State.Generation.GenerationId
    if ([string]$record.GenerationId -cne $currentGenerationId) { throw "Generation 소유권 불일치: Phase $PhaseId=$($record.GenerationId); current=$currentGenerationId" }
    $old = [string]$record.Status
    $allowed = @{
        NotRun=@('Running','Skipped'); Running=@('Completed','Failed','Interrupted');
        Failed=@('Running','Failed'); Interrupted=@('Running','Failed'); Completed=@('Completed'); Skipped=@('Running','Skipped')
    }
    if ($AllowRestart -and $Status -eq 'Running') { $allowed.Completed = @('Running','Completed') }
    if ($old -ne $Status -and @($allowed[$old]) -notcontains $Status) { throw "허용되지 않은 State 전이: Phase $PhaseId $old -> $Status" }

    if ($old -ne $Status) { Add-PhaseHistory -PhaseId $PhaseId -Event 'StateTransition' -Message "$old -> $Status; execution=$($script:ExecutionId)" }
    if ($IncrementAttempt) { $record.Attempts = [int]$record.Attempts + 1 }
    $record.Status = $Status
    if ($PSBoundParameters.ContainsKey('UIStatus')) { $record.UIStatus = $UIStatus }
    $record.Updated = (Get-Date).ToUniversalTime().ToString('o')
    $record.LastError = $ErrorText
    if ($PSBoundParameters.ContainsKey('ResultText')) { $record.LastResult = $ResultText }
    if ($null -ne $Evidence) { $record.Evidence = @($Evidence) }
    $record.ExecutionId = $script:ExecutionId
    $record.LastOperator = Get-CurrentOperator
    $record.LastHost = $hostName
    if ($Status -eq 'Running') { $record.Started = $record.Updated; $record.Completed = $null }
    if ($Status -in @('Completed','Failed','Interrupted','Skipped')) { $record.Completed = $record.Updated }
    Save-State
    Assert-StateCheckpoint -PhaseId $PhaseId -ExpectedStatus $Status -ExpectedUIStatus $UIStatus
}

function Add-ResourceRecord {
    param([string]$Type, [string]$Name, [string]$Args)
    $existing = @($script:State.Resources | Where-Object {
        (Get-ObjectPropertyValue $_ 'Type') -eq $Type -and (Get-ObjectPropertyValue $_ 'Name') -eq $Name
    } | Select-Object -First 1)
    if ($existing.Count -gt 0) {
        $existing[0].Args = $Args
        $existing[0].LastSeen = (Get-Date).ToUniversalTime().ToString('o')
    } else {
        $script:State.Resources += [pscustomobject]@{Type=$Type;Name=$Name;Args=$Args;Owner='ContosoPkiDemo';Added=(Get-Date).ToUniversalTime().ToString('o');LastSeen=(Get-Date).ToUniversalTime().ToString('o')}
    }
    Save-State
}

function Normalize-LegacyStatus {
    param([string]$Status)
    switch -Regex ($Status) {
        '^(Completed|Complete|Passed|Pass|Success|Succeeded)$' { return 'Completed' }
        '^(Failed|Fail|Error)$' { return 'Failed' }
        '^(Running|InProgress)$' { return 'Interrupted' }
        '^(Interrupted)$' { return 'Interrupted' }
        '^(Skipped)$' { return 'Skipped' }
        default { return 'NotRun' }
    }
}

function Convert-LegacyStateRecords {
    param([Parameter(Mandatory=$true)]$Legacy)
    $nameMap = @{
        'Preflight'='00'; 'ConfigureDNS'='10'; 'InstallEnterpriseRootCA'='20';
        'ConfigureRootPublication'='30'; 'CreateSubordinateRequest'='40';
        'IssueSubordinateCA'='50'; 'InstallSubordinateCA'='60';
        'ConfigureIssuingPublication'='70'; 'PublishTemplates'='80';
        'ConfigureAutoEnrollment'='90'; 'RequestMemberWebCertificate'='100';
        'BindMemberIisHttps'='110'; 'ConfigureOnlineResponder'='120A';
        'RevokeAndRepublish'='130'; 'ValidateAll'='140'
    }
    $legacyPhases = Get-ObjectPropertyValue $Legacy 'Phases'
    if ($null -eq $legacyPhases) { return }

    $properties = @()
    if ($legacyPhases -is [System.Collections.IDictionary]) {
        foreach ($key in $legacyPhases.Keys) { $properties += [pscustomobject]@{Name=[string]$key;Value=$legacyPhases[$key]} }
    } else {
        $properties = @($legacyPhases.PSObject.Properties)
    }

    foreach ($property in $properties) {
        $key = [string]$property.Name
        $id = $null
        if ($script:PhaseCatalog.Contains($key)) { $id = $key }
        elseif ($key -eq '120') { $id = '120A' }
        elseif ($nameMap.ContainsKey($key)) { $id = $nameMap[$key] }
        if (-not $id) { continue }
        $value = $property.Value
        $status = Normalize-LegacyStatus -Status ([string](Get-ObjectPropertyValue $value 'Status' 'NotRun'))
        [pscustomobject]@{
            Id        = $id
            Status    = $status
            Attempts  = [int](Get-ObjectPropertyValue $value 'Attempt' (Get-ObjectPropertyValue $value 'Attempts' 0))
            Updated   = [string](Get-ObjectPropertyValue $value 'UpdatedUtc' (Get-ObjectPropertyValue $value 'Updated' $null))
            LastError = [string](Get-ObjectPropertyValue $value 'Error' (Get-ObjectPropertyValue $value 'LastError' $null))
        }
    }
}

function Merge-LegacyRecords {
    param([Parameter()][AllowEmptyCollection()][object[]]$Source = @())
    # v2.3.1 FIX: 빈 컬렉션을 허용하고 호출부도 Count > 0일 때만 실행합니다.
    foreach ($item in @($Source)) {
        if ($null -eq $item) { continue }
        $target = $script:State.Phases[[string]$item.Id]
        if ($target.Status -eq 'Completed') { continue }
        if ($item.Status -in @('Completed','Failed','Interrupted')) {
            $target.Status = $item.Status
            $target.Attempts = [Math]::Max([int]$target.Attempts, [int]$item.Attempts)
            $target.Updated = $item.Updated
            $target.LastError = $item.LastError
            if ($item.Status -eq 'Completed' -and $target.UIStatus -eq 'N/A') { $target.UIStatus = 'Pending' }
        }
    }
}

function Get-LegacyCandidatePaths {
    $candidates = New-Object System.Collections.Generic.List[string]
    foreach ($path in @($LegacyStatePath)) {
        if (-not [string]::IsNullOrWhiteSpace($path)) { $candidates.Add($path) }
    }
    $candidates.Add((Join-Path $PSScriptRoot ("State\{0}.json" -f $script:DeploymentHost)))
    $candidates.Add((Join-Path $script:Config.WorkRoot ("State\{0}-{1}-state.json" -f $script:DeploymentSite, $script:DeploymentHost)))
    $candidates.Add((Join-Path $script:Config.WorkRoot ("State\{0}.json" -f $script:DeploymentHost)))

    $canonicalFull = [IO.Path]::GetFullPath($script:StatePath)
    $seen = @{}
    foreach ($candidate in $candidates) {
        try { $full = [IO.Path]::GetFullPath([Environment]::ExpandEnvironmentVariables($candidate)) } catch { continue }
        if ($full -eq $canonicalFull) { continue }
        if (-not $seen.ContainsKey($full)) { $seen[$full] = $true; Write-Output $full }
    }
}

function Invoke-StateMigration {
    foreach ($candidate in @(Get-LegacyCandidatePaths)) {
        if (-not (Test-Path -LiteralPath $candidate)) { continue }
        try {
            $legacy = Read-StateFile -Path $candidate
            $legacySchema = [int](Get-ObjectPropertyValue -Object $legacy -Name 'SchemaVersion' (Get-ObjectPropertyValue -Object $legacy -Name 'Schema' 0))
            $legacyDomain = [string](Get-ObjectPropertyValue -Object $legacy -Name 'DomainFqdn' '')
            $legacyFingerprint = [string](Get-ObjectPropertyValue -Object $legacy -Name 'ConfigurationFingerprint' '')
            if ($legacySchema -ge 9) {
                if ($legacyDomain -ine $script:Config.DomainFqdn -or $legacyFingerprint -cne $script:ConfigurationFingerprint) { throw 'CONFIG_IDENTITY_MISMATCH: Legacy candidate configuration mismatch' }
            } elseif (-not (Test-IsExactLegacyNyConfiguration)) { throw 'CONFIG_IDENTITY_MISMATCH: Pre-Schema9 legacy import is allowed only for exact LegacyNy configuration' }
            $records = @(Convert-LegacyStateRecords -Legacy $legacy)
            if ($records.Count -gt 0) {
                Merge-LegacyRecords -Source $records
                if (@($script:State.MigrationSources) -notcontains $candidate) { $script:State.MigrationSources += $candidate }
                $script:State.MigrationDiagnostics += [pscustomobject]@{ Status='Imported'; Records=$records.Count; Path=$candidate; Message=$null }
            } else {
                # 빈 결과는 오류가 아닙니다. 이 파일에 변환 가능한 Phase가 없다는 진단 정보만 남깁니다.
                $script:State.MigrationDiagnostics += [pscustomobject]@{ Status='NoConvertibleRecords'; Records=0; Path=$candidate; Message='변환 가능한 Phase 레코드가 없음' }
            }
        } catch {
            $script:State.MigrationDiagnostics += [pscustomobject]@{ Status='Error'; Records=0; Path=$candidate; Message=$_.Exception.Message }
        }
    }
}

function Add-PhaseHistory {
    param([Parameter(Mandatory=$true)][string]$PhaseId,[Parameter(Mandatory=$true)][string]$Event,[string]$Message)
    $record = $script:State.Phases[$PhaseId]
    $history = @($record.History)
    $history += [pscustomobject]@{
        Time             = (Get-Date).ToString('o')
        GenerationId     = [string]$script:State.Generation.GenerationId
        Event            = $Event
        Message          = $Message
        Status           = $record.Status
        UIStatus         = $record.UIStatus
        LastError        = $record.LastError
        ValidationStatus = $record.ValidationStatus
    }
    $record.History = @($history)
}

function Set-PhaseValidation {
    param([Parameter(Mandatory=$true)][string]$PhaseId,[Parameter(Mandatory=$true)][string]$ValidationStatus,[string[]]$Evidence,[string]$Message)
    $record = $script:State.Phases[$PhaseId]
    $previous = [string]$record.ValidationStatus
    if ($previous -ne $ValidationStatus) {
        Add-PhaseHistory -PhaseId $PhaseId -Event 'ValidationTransition' -Message "$previous -> $ValidationStatus; $Message"
    }
    $record.ValidationStatus = $ValidationStatus
    $record.ValidationUpdated = (Get-Date).ToUniversalTime().ToString('o')
    $record.ValidationEvidence = @($Evidence)

    # Recovered means an earlier execution failed, but the current live configuration passed a
    # read-only technical validation. We never erase the old Failed event; History remains immutable.
    if ($ValidationStatus -eq 'Recovered') {
        if ($previous -ne 'Recovered') { $record.RecoveryCount = [int]$record.RecoveryCount + 1 }
        $record.LastRecoveredAt = $record.ValidationUpdated
    }
    if ($ValidationStatus -in @('Recovered','Validated')) {
        $record.LastKnownGoodValidation = [pscustomobject]@{
            TimeUtc     = $record.ValidationUpdated
            ExecutionId = $script:ExecutionId
            Status      = $ValidationStatus
            Message     = $Message
            Evidence    = @($Evidence)
        }
    }
}

function Set-PhaseStageResult {
    <#
      StageResults는 전체 Phase 성공/실패보다 더 세밀한 재시작 증적입니다.
      예: Menu 30에서 Registry는 PASS했지만 Delta CRL HTTP가 404.11이면 두 사실을 모두 보존합니다.
      항목 수는 200개로 제한하여 State JSON이 무한히 커지지 않게 합니다.
    #>
    param(
        [Parameter(Mandatory=$true)][string]$PhaseId,
        [Parameter(Mandatory=$true)][string]$Stage,
        [Parameter(Mandatory=$true)][ValidateSet('Started','Passed','Failed','Skipped')][string]$Status,
        [string]$Message,
        [string[]]$Evidence = @()
    )
    $record = $script:State.Phases[$PhaseId]
    if ($null -eq $record) { throw "State에 Phase $PhaseId 레코드가 없습니다." }
    $entry = [pscustomobject]@{
        TimeUtc     = (Get-Date).ToUniversalTime().ToString('o')
        ExecutionId = $script:ExecutionId
        Attempt     = [int]$record.Attempts
        Stage       = $Stage
        Status      = $Status
        Message     = $Message
        Evidence    = @($Evidence)
    }
    $journal = @($record.StageResults) + @($entry)
    if ($journal.Count -gt 200) { $journal = @($journal | Select-Object -Last 200) }
    $record.StageResults = $journal
    Add-PhaseHistory -PhaseId $PhaseId -Event ("Stage:{0}:{1}" -f $Stage,$Status) -Message $Message
    Save-State
}

function Invoke-SafeReconciliation {
    <#
      실제 기술 증거로만 상태를 조정합니다. UI 확인과 과거 실행 Status는 추정하거나 삭제하지 않습니다.
      Phase 30은 현재 Root CA/CRL/AIA 증거를 별도 ValidationStatus에 기록하고,
      Phase 40은 기존 요청 파일을 근거로 중복 키/요청 생성을 막습니다.
    #>
    if ($NoAutoReconcile) { return }
    $role = Get-HostRole
    if ($role -eq 'ISSUING') {
        $requestPath = Join-Path $script:Config.ExchangeRoot ($script:Config.IssuingCAName + '.req')
        if (Test-Path -LiteralPath $requestPath) {
            $item = Get-Item -LiteralPath $requestPath
            if ($item.Length -gt 0 -and $script:State.Phases['40'].Status -ne 'Completed') {
                try {
                    $validation = Test-SubordinateRequest -Path $requestPath
                    $active = Get-CaConfigurationName
                    $ownedExistingKeys = @(Get-OwnedIssuingCngContainerNames | Where-Object { Test-CngMachineKeyExact -Name $_ })
                    if (-not $active -and $ownedExistingKeys.Count -eq 0) { throw '검증된 요청과 연결할 Launcher 소유 CNG 키 또는 기존 CA 구성이 없습니다.' }
                    Add-PhaseHistory -PhaseId '40' -Event 'ReconcileExistingRequest' -Message $requestPath
                    $script:State.Phases['40'].Status = 'Completed'
                    $script:State.Phases['40'].UIStatus = 'Pending'
                    $script:State.Phases['40'].Updated = (Get-Date).ToString('o')
                    $script:State.Phases['40'].Evidence = @("Reconciled validated request: $requestPath", "Length=$($item.Length)", "SHA256=$($validation.SHA256)", "PublicKeyId=$($validation.PublicKeyId)", "LastWriteTime=$($item.LastWriteTime.ToString('o'))")
                    $script:State.Phases['40'].LastError = $null
                    Write-Log WARN "엄격 검증된 기존 요청 파일을 근거로 Phase 40 기술 상태를 Completed로 조정했습니다. UI 확인은 Pending입니다."
                } catch {
                    Write-Log WARN "기존 요청 파일이 엄격 검증을 통과하지 못해 Phase 40 상태를 자동 완료하지 않습니다: $($_.Exception.Message)"
                }
            }
        }
    }
    elseif ($role -eq 'ROOT' -and (Get-CaConfigurationName) -eq $script:Config.RootCAName) {
        $result = Test-RootCaReadiness
        $phase30 = $script:State.Phases['30']
        if ($result.Passed) {
            $validation = if ($phase30.Status -eq 'Failed') { 'Recovered' } else { 'Validated' }
            Set-PhaseValidation -PhaseId '30' -ValidationStatus $validation -Evidence $result.Evidence -Message 'Read-only Root CA/CRL/AIA validation passed.'
            if ($phase30.Status -eq 'Failed') {
                Write-Log WARN 'Phase 30의 과거 Failed는 보존했습니다. 현재 구성은 Recovered로 별도 검증되었습니다.'
            }
        } else {
            Set-PhaseValidation -PhaseId '30' -ValidationStatus 'ValidationFailed' -Evidence $result.Evidence -Message $result.Error
            Write-Log WARN "Root CA 읽기 전용 검증 실패: $($result.Error)"
        }
    }
}

function Get-ActiveCleanupReceiptForGeneration {
    $role = Get-HostRole
    if ($role -eq 'UNKNOWN') { return $null }
    $path = Get-CleanupReceiptPath -Role $role
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { return $null }
    $receipt = Get-CleanupReceipt -Path $path -ExpectedRole $role -ExpectedHost $hostName
    $pendingFromReceipt = @((Get-ObjectPropertyValue -Object $receipt -Name 'PendingRebootReasons' -Default @()))
    $pendingLive = @(Get-PendingRebootReasons)
    $ready = ([bool](Get-ObjectPropertyValue -Object $receipt -Name 'RebuildReady' -Default $false) -and
        [string](Get-ObjectPropertyValue -Object $receipt -Name 'Postconditions' -Default '') -eq 'PASS' -and
        $pendingFromReceipt.Count -eq 0 -and $pendingLive.Count -eq 0 -and
        -not [string]::IsNullOrWhiteSpace([string](Get-ObjectPropertyValue -Object $receipt -Name 'LastAuditUtc' -Default '')))
    return [pscustomobject]@{
        Path=$path;Receipt=$receipt;Ready=$ready;PendingFromReceipt=@($pendingFromReceipt);PendingLive=@($pendingLive)
        SHA256=(Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash
        CleanupExecutionId=[string](Get-ObjectPropertyValue -Object $receipt -Name 'CleanupExecutionId' -Default '')
    }
}

function New-GenerationArchive {
    param([Parameter(Mandatory=$true)]$ReceiptInfo)
    $role = Get-HostRole
    $oldGenerationId = [string]$script:State.Generation.GenerationId
    $oldGenerationNumber = [int]$script:State.Generation.GenerationNumber
    $safeGenerationId = $oldGenerationId -replace '[^A-Za-z0-9._-]','_'
    $root = Join-Path $script:Config.CleanupControlRoot 'Generations'
    Ensure-Directory -Path $root
    $archive = Join-Path $root ("{0}-{1}-{2}-G{3:D4}-{4}" -f (Get-Date -Format 'yyyyMMdd-HHmmss'),$role,$hostName,$oldGenerationNumber,$safeGenerationId)
    Ensure-Directory -Path $archive

    $stateCopy = Join-Path $archive 'state-before-generation.json'
    Copy-Item -LiteralPath $script:StatePath -Destination $stateCopy -Force -ErrorAction Stop
    $backupCopy = $null
    if (Test-Path -LiteralPath ("$($script:StatePath).bak") -PathType Leaf) {
        $backupCopy = Join-Path $archive 'state-before-generation.previous.json'
        Copy-Item -LiteralPath ("$($script:StatePath).bak") -Destination $backupCopy -Force -ErrorAction Stop
    }
    $receiptCopy = Join-Path $archive 'cleanup-receipt.json'
    Copy-Item -LiteralPath $ReceiptInfo.Path -Destination $receiptCopy -Force -ErrorAction Stop

    $packages = New-Object System.Collections.Generic.List[object]
    if (Test-Path -LiteralPath $script:Config.ProgramDataRoot -PathType Container) {
        $packages.Add((New-VerifiedDirectoryZipArchive -Source $script:Config.ProgramDataRoot -Destination (Join-Path $archive 'PD-prior-generation.zip') -Label 'ProgramData-PriorGeneration'))
    }
    if (Test-Path -LiteralPath $script:Config.WorkRoot -PathType Container) {
        $packages.Add((New-VerifiedDirectoryZipArchive -Source $script:Config.WorkRoot -Destination (Join-Path $archive 'WR-prior-generation.zip') -Label 'WorkRoot-PriorGeneration'))
    }

    $phaseSummary = @()
    foreach ($phaseId in $script:PhaseCatalog.Keys) {
        $record = $script:State.Phases[$phaseId]
        $phaseSummary += [pscustomobject]@{Id=$phaseId;Status=$record.Status;UIStatus=$record.UIStatus;Attempts=$record.Attempts;Updated=$record.Updated;ExecutionId=$record.ExecutionId;EvidenceFiles=@($record.EvidenceFiles).Count;History=@($record.History).Count}
    }
    $manifest = [ordered]@{
        ManifestSchema=1;ScriptVersion=$script:Version;StateSchema=$script:SchemaVersion
        ConfigurationFingerprint=$script:ConfigurationFingerprint;Host=$hostName;Role=$role
        PriorGenerationId=$oldGenerationId;PriorGenerationNumber=$oldGenerationNumber
        ClosedUtc=(Get-Date).ToUniversalTime().ToString('o');CloseReason='VerifiedCleanupAuditReceipt'
        ReceiptPath=$ReceiptInfo.Path;ReceiptSHA256=$ReceiptInfo.SHA256;CleanupExecutionId=$ReceiptInfo.CleanupExecutionId
        StateCopy=$stateCopy;StateSHA256=(Get-FileHash -LiteralPath $stateCopy -Algorithm SHA256).Hash
        StateBackupCopy=$backupCopy;Packages=@($packages.ToArray());PhaseSummary=@($phaseSummary)
        ResourceCount=@($script:State.Resources).Count;MigrationSources=@($script:State.MigrationSources)
    }
    $manifestPath = Join-Path $archive 'generation-manifest.json'
    [IO.File]::WriteAllText($manifestPath,($manifest | ConvertTo-Json -Depth 20),(New-Object Text.UTF8Encoding($true)))
    $verifiedManifest = Get-Content -LiteralPath $manifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
    if ([string](Get-ObjectPropertyValue -Object $verifiedManifest -Name 'PriorGenerationId' -Default '') -cne $oldGenerationId) { throw 'Generation manifest 재독출 검증 실패' }
    return [pscustomobject]@{Archive=$archive;Manifest=$manifestPath;StateCopy=$stateCopy;StateSHA256=$manifest.StateSHA256;PhaseSummary=@($phaseSummary)}
}

function Initialize-GenerationBoundary {
    param([Parameter(Mandatory=$true)][bool]$CanonicalStateExisted)
    $receiptInfo = Get-ActiveCleanupReceiptForGeneration
    if ($null -eq $receiptInfo) { return $false }
    if (-not $receiptInfo.Ready) {
        Write-Log WARN "Cleanup 영수증은 있으나 Generation 전환 조건이 아직 충족되지 않았습니다. CleanupAudit/reboot gate를 유지합니다: receipt=$($receiptInfo.Path); receiptPending=$($receiptInfo.PendingFromReceipt -join ','); livePending=$($receiptInfo.PendingLive -join ',')"
        return $false
    }

    $currentCleanupExecutionId = [string](Get-ObjectPropertyValue -Object $script:State.Generation -Name 'CleanupExecutionId' -Default '')
    $currentReceiptSHA256 = [string](Get-ObjectPropertyValue -Object $script:State.Generation -Name 'ReceiptSHA256' -Default '')
    if ((-not [string]::IsNullOrWhiteSpace($currentCleanupExecutionId) -and $currentCleanupExecutionId -ceq $receiptInfo.CleanupExecutionId) -or
        ([string]::IsNullOrWhiteSpace($currentCleanupExecutionId) -and $currentReceiptSHA256 -ceq $receiptInfo.SHA256)) {
        return $false
    }

    if (-not $CanonicalStateExisted) {
        $script:State = New-State -GenerationNumber 1 -GenerationSource 'PostCleanupReceipt' -GenerationReceiptPath $receiptInfo.Path -GenerationReceiptSHA256 $receiptInfo.SHA256 -CleanupExecutionId $receiptInfo.CleanupExecutionId -LegacyMigrationAllowed $false
        $script:State.MigrationDiagnostics += [pscustomobject]@{Status='GenerationCreated';Records=0;Path=$receiptInfo.Path;Message='Canonical State가 퇴역된 상태에서 검증된 CleanupAudit 영수증으로 새 Generation을 생성함'}
        Write-Log PASS "새 canonical State를 Cleanup 영수증 기반 Generation으로 생성했습니다: generation=$($script:State.Generation.GenerationId)"
        return $true
    }

    $archive = New-GenerationArchive -ReceiptInfo $receiptInfo
    $priorGeneration = $script:State.Generation
    $priorHistory = @($script:State.GenerationHistory)
    $priorNumber = [int](Get-ObjectPropertyValue -Object $priorGeneration -Name 'GenerationNumber' -Default 1)
    if ($priorNumber -lt 1) { $priorNumber = 1 }
    $historyEntry = [pscustomobject]@{
        GenerationNumber=$priorNumber;GenerationId=[string]$priorGeneration.GenerationId
        StartedUtc=[string]$priorGeneration.StartedUtc;ClosedUtc=(Get-Date).ToUniversalTime().ToString('o')
        CloseReason='VerifiedCleanupAuditReceipt';Archive=$archive.Archive;Manifest=$archive.Manifest
        StateSnapshot=$archive.StateCopy;StateSHA256=$archive.StateSHA256;CleanupReceipt=$receiptInfo.Path
        CleanupExecutionId=$receiptInfo.CleanupExecutionId;PhaseSummary=@($archive.PhaseSummary)
    }
    $newState = New-State -GenerationNumber ($priorNumber + 1) -GenerationSource 'PostCleanupReceipt' -GenerationReceiptPath $receiptInfo.Path -GenerationReceiptSHA256 $receiptInfo.SHA256 -CleanupExecutionId $receiptInfo.CleanupExecutionId -PriorGenerationId ([string]$priorGeneration.GenerationId) -LegacyMigrationAllowed $false
    $newState.GenerationHistory = @($priorHistory + @($historyEntry))
    $newState.MigrationDiagnostics = @($script:State.MigrationDiagnostics) + @([pscustomobject]@{Status='GenerationRotated';Records=0;Path=$archive.Manifest;Message="Prior generation archived; current=$($newState.Generation.GenerationId); legacy migration sealed"})
    $script:State = $newState
    Write-Log PASS "Build Generation을 안전하게 분리했습니다: prior=$($priorGeneration.GenerationId); current=$($newState.Generation.GenerationId); archive=$($archive.Archive)"
    return $true
}

function Initialize-State {
    $canonicalStateExisted = Test-Path -LiteralPath $script:StatePath -PathType Leaf
    if ($canonicalStateExisted) {
        try { $script:State = ConvertTo-NormalizedState -Raw (Read-StateFile -Path $script:StatePath) }
        catch {
            if ($_.Exception.Message -like 'CONFIG_IDENTITY_MISMATCH:*') { throw }
            Ensure-Directory -Path $script:Config.RecoveryRoot
            $bad = Join-Path $script:Config.RecoveryRoot ("corrupt-state-{0}-{1}.json" -f $hostName,(Get-Date -Format 'yyyyMMdd-HHmmss'))
            Copy-Item -LiteralPath $script:StatePath -Destination $bad -Force
            $script:State = New-State
            $script:State.MigrationDiagnostics += [pscustomobject]@{Status='CorruptPreserved';Records=0;Path=$bad;Message=$_.Exception.Message}
            Write-Log WARN "손상된 canonical State를 $bad 로 보존하고 새 State를 생성했습니다."
        }
    } else { $script:State = New-State }

    $generationChanged = [bool](Initialize-GenerationBoundary -CanonicalStateExisted:$canonicalStateExisted)

    # 비정상 종료 당시 Running이던 Phase는 성공/실패를 추정하지 않고 Interrupted로 명시합니다.
    foreach ($id in $script:PhaseCatalog.Keys) {
        $record = $script:State.Phases[$id]
        if ($record.Status -eq 'Running') {
            Add-PhaseHistory -PhaseId $id -Event 'InterruptedDetected' -Message '새 실행 시작 시 이전 Running 상태를 발견함'
            $record.Status = 'Interrupted'
            $record.LastError = '이전 Launcher 실행이 완료 상태를 저장하기 전에 중단되었습니다. 실제 구성 확인 후 R 또는 F를 사용하십시오.'
            $record.Updated = (Get-Date).ToUniversalTime().ToString('o')
        }
    }

    if ([bool](Get-ObjectPropertyValue -Object $script:State.Generation -Name 'LegacyMigrationAllowed' -Default $true)) {
        Invoke-StateMigration
    } else {
        Write-Log INFO "현재 Generation은 legacy State import가 봉인되어 있습니다: $($script:State.Generation.GenerationId)"
    }
    if (-not $generationChanged) { Invoke-SafeReconciliation }
    else { Write-Log INFO 'Generation 전환 직후에는 과거 파일 기반 자동 reconciliation을 생략합니다.' }
    Save-State
}

function Invoke-Native {
    param([Parameter(Mandatory=$true)][string]$FilePath, [Parameter()][string[]]$Arguments=@(), [switch]$IgnoreExitCode)
    Write-Log INFO ("{0} {1}" -f $FilePath, ($Arguments -join ' '))
    $output = & $FilePath @Arguments 2>&1
    $exitCode = $LASTEXITCODE
    foreach ($line in @($output)) { if ($null -ne $line) { Write-Host ([string]$line) } }
    if (-not $IgnoreExitCode -and $exitCode -ne 0) { throw "$FilePath 종료 코드: $exitCode" }
    return @($output)
}

function ConvertTo-NativeArgumentLine {
    param([Parameter(Mandatory=$true)][string[]]$Arguments)
    # Start-Process -ArgumentList는 단일 명령줄로 결합되므로 공백/따옴표가 있는 인수만
    # Windows 명령줄 규칙에 맞게 인용합니다. Phase 120D의 reg.exe 경로도 안전하게 보존합니다.
    $quoted = foreach ($argument in $Arguments) {
        if ($null -eq $argument -or $argument.Length -eq 0) { '""'; continue }
        if ($argument -notmatch '[\s"]') { $argument; continue }
        $builder = New-Object Text.StringBuilder
        [void]$builder.Append('"')
        $slashes = 0
        foreach ($character in $argument.ToCharArray()) {
            if ($character -eq '\') { $slashes++; continue }
            if ($character -eq '"') {
                [void]$builder.Append(((('\' * (($slashes * 2) + 1))) -join ''))
                [void]$builder.Append('"')
                $slashes = 0
                continue
            }
            if ($slashes -gt 0) { [void]$builder.Append(((('\' * $slashes)) -join '')); $slashes = 0 }
            [void]$builder.Append($character)
        }
        if ($slashes -gt 0) { [void]$builder.Append(((('\' * ($slashes * 2))) -join '')) }
        [void]$builder.Append('"')
        $builder.ToString()
    }
    return ($quoted -join ' ')
}

function Invoke-RegExeCaptured {
    param([Parameter(Mandatory=$true)][string[]]$Arguments)
    # Windows PowerShell 5.1에서 native stderr가 ErrorRecord로 승격되어 한국어 성공 메시지가
    # terminating error처럼 보이는 문제를 피합니다. 성공/실패 판정은 오직 실제 ExitCode로 합니다.
    $token = [guid]::NewGuid().ToString('N')
    $stdoutPath = Join-Path ([IO.Path]::GetTempPath()) ("contoso-reg-$token.out")
    $stderrPath = Join-Path ([IO.Path]::GetTempPath()) ("contoso-reg-$token.err")
    $argumentLine = ConvertTo-NativeArgumentLine -Arguments $Arguments
    Write-Log INFO ("reg.exe {0}" -f $argumentLine)
    try {
        $process = Start-Process -FilePath (Join-Path $env:SystemRoot 'System32\reg.exe') -ArgumentList $argumentLine -Wait -PassThru -NoNewWindow -RedirectStandardOutput $stdoutPath -RedirectStandardError $stderrPath -ErrorAction Stop
        $stdout = if (Test-Path -LiteralPath $stdoutPath) { [string](Get-Content -LiteralPath $stdoutPath -Raw -ErrorAction SilentlyContinue) } else { '' }
        $stderr = if (Test-Path -LiteralPath $stderrPath) { [string](Get-Content -LiteralPath $stderrPath -Raw -ErrorAction SilentlyContinue) } else { '' }
        foreach ($line in @(($stdout -split '\r?\n') + ($stderr -split '\r?\n'))) {
            if (-not [string]::IsNullOrWhiteSpace($line)) { Write-Host $line }
        }
        $exitCode = [int]$process.ExitCode
        if ($exitCode -ne 0) {
            $detail = (@($stdout,$stderr) | Where-Object { -not [string]::IsNullOrWhiteSpace($_) }) -join ' | '
            throw "reg.exe 종료 코드: $exitCode; $detail"
        }
        return [pscustomobject]@{ExitCode=$exitCode;StdOut=$stdout;StdErr=$stderr;Arguments=@($Arguments)}
    } finally {
        Remove-Item -LiteralPath $stdoutPath,$stderrPath -Force -ErrorAction SilentlyContinue
    }
}

function Ensure-WindowsFeature {
    param([Parameter(Mandatory=$true)][string]$Name)
    Import-Module ServerManager
    $feature = Get-WindowsFeature -Name $Name
    if (-not $feature.Installed) {
        Install-WindowsFeature -Name $Name -IncludeManagementTools | Out-Null
        Add-ResourceRecord -Type 'WindowsFeatureInstalledByLauncher' -Name $Name -Args $Name
    }
}

function New-RecoverySnapshot {
    param([string]$Reason)
    Ensure-Directory -Path $script:Config.RecoveryRoot
    $folder = Join-Path $script:Config.RecoveryRoot ("{0}-{1}-{2}" -f (Get-Date -Format 'yyyyMMdd-HHmmss'),$hostName,$Reason)
    Ensure-Directory -Path $folder

    foreach ($item in @(
        @{Path=$script:StatePath;Name='launcher-state.json'},
        @{Path=("$($script:StatePath).bak");Name='launcher-state.previous.json'},
        @{Path=$script:Config.ExchangeRoot;Name='Exchange'},
        @{Path=$script:Config.EvidenceRoot;Name='Evidence'},
        @{Path=$script:Config.LogRoot;Name='Logs'}
    )) {
        if (Test-Path -LiteralPath $item.Path) { Copy-Item -LiteralPath $item.Path -Destination (Join-Path $folder $item.Name) -Recurse -Force }
    }
    $regPath = 'HKLM:\SYSTEM\CurrentControlSet\Services\CertSvc\Configuration'
    if (Test-Path $regPath) { Invoke-Native -FilePath 'reg.exe' -Arguments @('export','HKLM\SYSTEM\CurrentControlSet\Services\CertSvc\Configuration',(Join-Path $folder 'CertSvc-Configuration.reg'),'/y') -IgnoreExitCode | Out-Null }

    $manifest = [ordered]@{Version=$script:Version;Schema=$script:SchemaVersion;GenerationId=[string]$script:State.Generation.GenerationId;GenerationNumber=[int]$script:State.Generation.GenerationNumber;ExecutionId=$script:ExecutionId;DeploymentId=$script:Config.DeploymentId;DomainFqdn=$script:Config.DomainFqdn;ConfigurationFingerprint=$script:ConfigurationFingerprint;Host=$hostName;Role=(Get-HostRole);Reason=$Reason;CreatedUtc=(Get-Date).ToUniversalTime().ToString('o');Files=@()}
    $manifest.Files = @(Get-ChildItem -LiteralPath $folder -File -Recurse | ForEach-Object {[pscustomobject]@{RelativePath=$_.FullName.Substring($folder.Length).TrimStart('\\');Length=$_.Length;SHA256=(Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash}})
    [IO.File]::WriteAllText((Join-Path $folder 'manifest.json'),($manifest|ConvertTo-Json -Depth 10),(New-Object Text.UTF8Encoding($true)))
    Write-Log PASS "Recovery snapshot: $folder"
    return $folder
}

function Get-CaConfigurationName {
    $active = Get-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Services\CertSvc\Configuration' -Name Active -ErrorAction SilentlyContinue
    if ($null -ne $active) { return [string]$active.Active }
    return $null
}

function Get-CngMachineKeyProvider {
    return (New-Object System.Security.Cryptography.CngProvider -ArgumentList $script:Config.RootKeyProvider)
}

function Test-CngMachineKeyExact {
    param([Parameter(Mandatory=$true)][string]$Name)
    $provider = Get-CngMachineKeyProvider
    return [System.Security.Cryptography.CngKey]::Exists(
        $Name,
        $provider,
        [System.Security.Cryptography.CngKeyOpenOptions]::MachineKey
    )
}

function Remove-CngMachineKeyExact {
    param([Parameter(Mandatory=$true)][string]$Name)
    if (-not (Test-CngMachineKeyExact -Name $Name)) {
        Write-Log INFO "CNG 머신 키 컨테이너 없음(삭제 생략): $Name"
        return $false
    }

    $provider = Get-CngMachineKeyProvider
    $key = $null
    try {
        $key = [System.Security.Cryptography.CngKey]::Open(
            $Name,
            $provider,
            [System.Security.Cryptography.CngKeyOpenOptions]::MachineKey
        )
        $key.Delete()
    } finally {
        if ($null -ne $key) { $key.Dispose() }
    }

    if (Test-CngMachineKeyExact -Name $Name) { throw "CNG 머신 키 컨테이너 삭제 후에도 남아 있습니다: $Name" }
    Write-Log PASS "CNG 머신 키 컨테이너 삭제: $Name"
    return $true
}

function New-UniqueRootCngContainerName {
    for ($attempt = 0; $attempt -lt 10; $attempt++) {
        $stamp = (Get-Date).ToUniversalTime().ToString('yyyyMMddTHHmmssfffZ')
        $suffix = [guid]::NewGuid().ToString('N').Substring(0,12)
        $name = '{0}-{1}-{2}-{3}' -f $script:Config.RootCAName,$script:Config.RootKeyContainerTag,$stamp,$suffix
        if (-not (Test-CngMachineKeyExact -Name $name)) { return $name }
    }
    throw '10회 시도 후에도 고유한 Root CA CNG 키 컨테이너 이름을 만들지 못했습니다.'
}

function New-CngRsaMachineKeyExact {
    param([Parameter(Mandatory=$true)][string]$Name,[int]$KeyLength=4096)
    if (Test-CngMachineKeyExact -Name $Name) { throw "새 CNG 키 이름이 이미 존재합니다: $Name" }

    $parameters = New-Object System.Security.Cryptography.CngKeyCreationParameters
    $parameters.Provider = Get-CngMachineKeyProvider
    $parameters.KeyCreationOptions = [System.Security.Cryptography.CngKeyCreationOptions]::MachineKey
    $parameters.KeyUsage = [System.Security.Cryptography.CngKeyUsages]::Signing
    $parameters.ExportPolicy = [System.Security.Cryptography.CngExportPolicies]::None
    $lengthProperty = [System.Security.Cryptography.CngProperty]::new(
        'Length',
        [BitConverter]::GetBytes([int]$KeyLength),
        [System.Security.Cryptography.CngPropertyOptions]::None
    )
    $parameters.Parameters.Add($lengthProperty)

    $key = $null
    try {
        $key = [System.Security.Cryptography.CngKey]::Create(
            [System.Security.Cryptography.CngAlgorithm]::Rsa,
            $Name,
            $parameters
        )
        if (-not $key.IsMachineKey) { throw "생성된 CNG 키가 머신 키가 아닙니다: $Name" }
        if ($key.KeySize -ne $KeyLength) { throw "생성된 CNG 키 길이 불일치: actual=$($key.KeySize), expected=$KeyLength" }
        if ($key.Provider.Provider -ne $script:Config.RootKeyProvider) { throw "생성된 CNG Provider 불일치: $($key.Provider.Provider)" }
    } finally {
        if ($null -ne $key) { $key.Dispose() }
    }
    Write-Log PASS "고유 CNG RSA 머신 키 생성: $Name ($KeyLength bits)"
}

function Remove-LocalMachineCaCertificatesExact {
    param(
        [Parameter(Mandatory=$true)][string]$CaName,
        [Parameter(Mandatory=$true)][string]$ArchiveDirectory
    )
    Ensure-Directory -Path $ArchiveDirectory
    $removed = New-Object System.Collections.Generic.List[string]
    $store = New-Object System.Security.Cryptography.X509Certificates.X509Store -ArgumentList @(
        [System.Security.Cryptography.X509Certificates.StoreName]::My,
        [System.Security.Cryptography.X509Certificates.StoreLocation]::LocalMachine
    )
    try {
        $store.Open([System.Security.Cryptography.X509Certificates.OpenFlags]::ReadWrite)
        foreach ($cert in @($store.Certificates)) {
            if ($cert.GetNameInfo([System.Security.Cryptography.X509Certificates.X509NameType]::SimpleName,$false) -cne $CaName) { continue }
            $archivePath = Join-Path $ArchiveDirectory ("{0}-{1}.cer" -f $CaName,$cert.Thumbprint)
            [IO.File]::WriteAllBytes($archivePath,$cert.Export([System.Security.Cryptography.X509Certificates.X509ContentType]::Cert))
            $store.Remove($cert)
            $removed.Add($cert.Thumbprint)
            Write-Log PASS "기존 LocalMachine\\My CA 인증서 공개본 보관 후 제거: $($cert.Thumbprint)"
        }
    } finally {
        $store.Close()
    }
    return $removed.ToArray()
}

function New-RootCaCertificateForCngContainer {
    param(
        [Parameter(Mandatory=$true)][string]$CaName,
        [Parameter(Mandatory=$true)][string]$KeyContainerName,
        [Parameter(Mandatory=$true)][int]$ValidityYears
    )
    New-CngRsaMachineKeyExact -Name $KeyContainerName -KeyLength 4096
    Add-ResourceRecord -Type 'CngKeyContainer' -Name $KeyContainerName -Args $script:Config.RootKeyProvider

    $provider = Get-CngMachineKeyProvider
    $key = $null
    $rsa = $null
    $certificate = $null
    $store = $null
    try {
        $key = [System.Security.Cryptography.CngKey]::Open(
            $KeyContainerName,
            $provider,
            [System.Security.Cryptography.CngKeyOpenOptions]::MachineKey
        )
        $rsa = New-Object System.Security.Cryptography.RSACng -ArgumentList $key
        $subject = New-Object System.Security.Cryptography.X509Certificates.X500DistinguishedName -ArgumentList "CN=$CaName"
        $request = New-Object System.Security.Cryptography.X509Certificates.CertificateRequest -ArgumentList @(
            $subject,
            $rsa,
            [System.Security.Cryptography.HashAlgorithmName]::SHA256,
            [System.Security.Cryptography.RSASignaturePadding]::Pkcs1
        )
        $request.CertificateExtensions.Add((New-Object System.Security.Cryptography.X509Certificates.X509BasicConstraintsExtension -ArgumentList @($true,$true,1,$true)))
        $keyUsage = [System.Security.Cryptography.X509Certificates.X509KeyUsageFlags]::DigitalSignature `
            -bor [System.Security.Cryptography.X509Certificates.X509KeyUsageFlags]::KeyCertSign `
            -bor [System.Security.Cryptography.X509Certificates.X509KeyUsageFlags]::CrlSign
        $request.CertificateExtensions.Add((New-Object System.Security.Cryptography.X509Certificates.X509KeyUsageExtension -ArgumentList @($keyUsage,$true)))
        $request.CertificateExtensions.Add((New-Object System.Security.Cryptography.X509Certificates.X509SubjectKeyIdentifierExtension -ArgumentList @($request.PublicKey,$false)))

        $notBefore = [DateTimeOffset]::UtcNow.AddMinutes(-5)
        $notAfter = $notBefore.AddYears($ValidityYears).AddMinutes(5)
        $certificate = $request.CreateSelfSigned($notBefore,$notAfter)
        $certificate.FriendlyName = "$CaName Root CA"

        $store = New-Object System.Security.Cryptography.X509Certificates.X509Store -ArgumentList @(
            [System.Security.Cryptography.X509Certificates.StoreName]::My,
            [System.Security.Cryptography.X509Certificates.StoreLocation]::LocalMachine
        )
        $store.Open([System.Security.Cryptography.X509Certificates.OpenFlags]::ReadWrite)
        $store.Add($certificate)
        $thumbprint = $certificate.Thumbprint
    } finally {
        if ($null -ne $store) { $store.Close() }
        if ($null -ne $certificate) { $certificate.Dispose() }
        if ($null -ne $rsa) { $rsa.Dispose() }
        if ($null -ne $key) { $key.Dispose() }
    }

    $stored = Get-Item -LiteralPath "Cert:\\LocalMachine\\My\\$thumbprint" -ErrorAction Stop
    if (-not $stored.HasPrivateKey) { throw "새 Root CA 인증서가 개인 키와 연결되지 않았습니다: $thumbprint" }
    # CA 인증서는 Cleanup에서 Uninstall-AdcsCertificationAuthority 뒤에 제거해야 하므로 일반 인증서와 구분합니다.
    Add-ResourceRecord -Type 'CaCertificateThumbprint' -Name $thumbprint -Args 'Root CA certificate created for unique CNG container'
    Write-Log PASS "고유 CNG 컨테이너 기반 Root CA 인증서 생성: thumbprint=$thumbprint"
    return $stored
}

function Assert-RootCaUsesCngContainer {
    param(
        [Parameter(Mandatory=$true)][string]$Thumbprint,
        [Parameter(Mandatory=$true)][string]$ExpectedContainerName
    )
    $cert = Get-Item -LiteralPath "Cert:\\LocalMachine\\My\\$Thumbprint" -ErrorAction Stop
    $rsa = $null
    try {
        $rsa = [System.Security.Cryptography.X509Certificates.RSACertificateExtensions]::GetRSAPrivateKey($cert)
        if ($null -eq $rsa -or $rsa -isnot [System.Security.Cryptography.RSACng]) { throw 'Root CA 개인 키가 RSACng가 아닙니다.' }
        if ($rsa.Key.KeyName -cne $ExpectedContainerName) { throw "Root CA CNG 컨테이너 불일치: actual=$($rsa.Key.KeyName), expected=$ExpectedContainerName" }
        if ($rsa.Key.KeySize -ne 4096) { throw "Root CA CNG 키 길이 불일치: $($rsa.Key.KeySize)" }
        if ($rsa.Key.Provider.Provider -cne $script:Config.RootKeyProvider) { throw "Root CA CNG Provider 불일치: $($rsa.Key.Provider.Provider)" }
    } finally {
        if ($null -ne $rsa) { $rsa.Dispose() }
    }
}

function New-UniqueIssuingCngContainerName {
    for ($attempt = 0; $attempt -lt 10; $attempt++) {
        $stamp = (Get-Date).ToUniversalTime().ToString('yyyyMMddTHHmmssfffZ')
        $suffix = [guid]::NewGuid().ToString('N').Substring(0,12)
        $name = '{0}-{1}-{2}-{3}' -f $script:Config.IssuingCAName,$script:Config.IssuingKeyContainerTag,$stamp,$suffix
        if (-not (Test-CngMachineKeyExact -Name $name)) { return $name }
    }
    throw '10회 시도 후에도 고유한 Issuing CA CNG 키 컨테이너 이름을 만들지 못했습니다.'
}

function Get-OwnedIssuingCngContainerNames {
    $prefix = "$($script:Config.IssuingCAName)-$($script:Config.IssuingKeyContainerTag)-"
    return @($script:State.Resources | Where-Object {
        (Get-ObjectPropertyValue $_ 'Type') -eq 'CngKeyContainer' -and
        ([string](Get-ObjectPropertyValue $_ 'Name')).StartsWith($prefix,[StringComparison]::Ordinal)
    } | ForEach-Object {[string](Get-ObjectPropertyValue $_ 'Name')} | Select-Object -Unique)
}

function Assert-IssuingCertificateUsesOwnedCngContainer {
    param([Parameter(Mandatory=$true)][string]$Thumbprint)
    $cert = Get-Item -LiteralPath "Cert:\LocalMachine\My\$Thumbprint" -ErrorAction Stop
    if (-not $cert.HasPrivateKey) { throw "Issuing CA 인증서가 개인 키와 결합되지 않았습니다: $Thumbprint" }

    $rsa = $null
    try {
        $rsa = [System.Security.Cryptography.X509Certificates.RSACertificateExtensions]::GetRSAPrivateKey($cert)
        if ($null -eq $rsa -or $rsa -isnot [System.Security.Cryptography.RSACng]) { throw 'Issuing CA 개인 키가 RSACng가 아닙니다.' }
        $containerName = [string]$rsa.Key.KeyName
        if ($rsa.Key.KeySize -ne 4096) { throw "Issuing CA CNG 키 길이 불일치: $($rsa.Key.KeySize)" }
        if ($rsa.Key.Provider.Provider -cne $script:Config.RootKeyProvider) { throw "Issuing CA CNG Provider 불일치: $($rsa.Key.Provider.Provider)" }
        if ($containerName -notin @(Get-OwnedIssuingCngContainerNames)) { throw "Issuing CA 인증서의 개인 키가 Launcher 소유 컨테이너가 아닙니다: $containerName" }
        return $containerName
    } finally {
        if ($null -ne $rsa) { $rsa.Dispose() }
    }
}

function Wait-CertSvcRpc {
    param([string]$CAName)
    $attempts = [Math]::Max(1,[int]$script:Config.RpcRetryCount)
    $delay = [Math]::Max(1,[int]$script:Config.RpcRetrySeconds)
    $lastError = $null
    for ($i=1; $i -le $attempts; $i++) {
        try {
            Invoke-Native -FilePath 'certutil.exe' -Arguments @('-config',"localhost\$CAName",'-ping') | Out-Null
            Write-Log PASS "CA RPC endpoint ready (attempt $i): localhost\$CAName"
            return
        } catch {
            $lastError = $_.Exception.Message
            if ($i -lt $attempts) {
                Write-Log WARN "CertSvc 서비스는 시작되었지만 CA RPC가 아직 준비되지 않았습니다 (attempt $i/$attempts). $delay 초 후 재시도합니다."
                Start-Sleep -Seconds $delay
            }
        }
    }
    throw "CertSvc RPC 준비 시간 초과: localhost\$CAName; attempts=$attempts; lastError=$lastError"
}

function Write-PhaseEvidenceFile {
    param([Parameter(Mandatory=$true)][string]$PhaseId,[Parameter(Mandatory=$true)][string]$Name,[Parameter(Mandatory=$true)]$Data)
    Ensure-Directory -Path $script:Config.EvidenceRoot
    $safeName = ($Name -replace '[^A-Za-z0-9._-]','-')
    $stamp = Get-Date -Format 'yyyyMMdd-HHmmssfff'
    $path = Join-Path $script:Config.EvidenceRoot ("Phase-{0}-{1}-{2}-{3}.json" -f $PhaseId,$safeName,$stamp,$script:ExecutionId)
    $envelope = [ordered]@{ScriptVersion=$script:Version;SchemaVersion=$script:SchemaVersion;GenerationId=[string]$script:State.Generation.GenerationId;GenerationNumber=[int]$script:State.Generation.GenerationNumber;ExecutionId=$script:ExecutionId;Site=$script:DeploymentSite;DeploymentId=$script:Config.DeploymentId;DomainFqdn=$script:Config.DomainFqdn;ConfigurationFingerprint=$script:ConfigurationFingerprint;Host=$script:DeploymentHost;Role=(Get-HostRole);Operator=(Get-CurrentOperator);Phase=$PhaseId;CapturedUtc=(Get-Date).ToUniversalTime().ToString('o');Data=$Data}
    [IO.File]::WriteAllText($path,($envelope|ConvertTo-Json -Depth 20),(New-Object Text.UTF8Encoding($true)))
    $record = $script:State.Phases[$PhaseId]
    $record.Evidence = @($record.Evidence) + @("EvidenceFile=$path")
    $record.EvidenceFiles = @($record.EvidenceFiles) + @($path) | Select-Object -Unique
    Save-State
    return $path
}

function Get-CertutilText {
    param([Parameter(Mandatory=$true)][string[]]$Arguments)
    $output = Invoke-Native -FilePath 'certutil.exe' -Arguments $Arguments
    return ($output -join "`n")
}

function Get-CrlSignatureAndValidityInfo {
    param(
        [Parameter(Mandatory=$true)][string]$CrlPath,
        [Parameter(Mandatory=$true)][System.Security.Cryptography.X509Certificates.X509Certificate2]$IssuerCertificate
    )

    if (-not (Test-Path -LiteralPath $CrlPath)) { throw "CRL 파일이 없습니다: $CrlPath" }
    if ($null -eq $IssuerCertificate) { throw 'CRL 서명 검증용 발급자 인증서가 없습니다.' }

    if (-not ('ContosoPkiDemo.CrlSignatureVerifierV2312' -as [type])) {
        $source = @'
using System;
using System.ComponentModel;
using System.IO;
using System.Runtime.InteropServices;
using System.Security.Cryptography.X509Certificates;

namespace ContosoPkiDemo
{
    [StructLayout(LayoutKind.Sequential)]
    internal struct CRYPTOAPI_BLOB
    {
        internal uint cbData;
        internal IntPtr pbData;
    }

    [StructLayout(LayoutKind.Sequential)]
    internal struct CRYPT_ALGORITHM_IDENTIFIER
    {
        internal IntPtr pszObjId;
        internal CRYPTOAPI_BLOB Parameters;
    }

    [StructLayout(LayoutKind.Sequential)]
    internal struct CRL_INFO
    {
        internal uint dwVersion;
        internal CRYPT_ALGORITHM_IDENTIFIER SignatureAlgorithm;
        internal CRYPTOAPI_BLOB Issuer;
        internal System.Runtime.InteropServices.ComTypes.FILETIME ThisUpdate;
        internal System.Runtime.InteropServices.ComTypes.FILETIME NextUpdate;
        internal uint cCRLEntry;
        internal IntPtr rgCRLEntry;
        internal uint cExtension;
        internal IntPtr rgExtension;
    }

    [StructLayout(LayoutKind.Sequential)]
    internal struct CRL_CONTEXT
    {
        internal uint dwCertEncodingType;
        internal IntPtr pbCrlEncoded;
        internal uint cbCrlEncoded;
        internal IntPtr pCrlInfo;
        internal IntPtr hCertStore;
    }

    public sealed class CrlValidationResult
    {
        public string Issuer { get; internal set; }
        public DateTime ThisUpdateUtc { get; internal set; }
        public DateTime NextUpdateUtc { get; internal set; }
        public bool SignatureValid { get; internal set; }
    }

    public static class CrlSignatureVerifierV2312
    {
        private const uint X509_ASN_ENCODING = 0x00000001;
        private const uint PKCS_7_ASN_ENCODING = 0x00010000;
        private const uint CRYPT_VERIFY_CERT_SIGN_SUBJECT_CRL = 3;
        private const uint CRYPT_VERIFY_CERT_SIGN_ISSUER_CERT = 2;

        [DllImport("crypt32.dll", SetLastError = true)]
        private static extern IntPtr CertCreateCRLContext(
            uint dwCertEncodingType,
            byte[] pbCrlEncoded,
            uint cbCrlEncoded);

        [DllImport("crypt32.dll", SetLastError = true)]
        [return: MarshalAs(UnmanagedType.Bool)]
        private static extern bool CertFreeCRLContext(IntPtr pCrlContext);

        [DllImport("crypt32.dll", SetLastError = true)]
        [return: MarshalAs(UnmanagedType.Bool)]
        private static extern bool CryptVerifyCertificateSignatureEx(
            IntPtr hCryptProv,
            uint dwCertEncodingType,
            uint dwSubjectType,
            IntPtr pvSubject,
            uint dwIssuerType,
            IntPtr pvIssuer,
            uint dwFlags,
            IntPtr pvExtra);

        private static DateTime FileTimeToUtc(System.Runtime.InteropServices.ComTypes.FILETIME value)
        {
            long fileTime = ((long)value.dwHighDateTime << 32) | (uint)value.dwLowDateTime;
            if (fileTime <= 0) { throw new InvalidDataException("CRL FILETIME is empty or invalid."); }
            return DateTime.FromFileTimeUtc(fileTime);
        }

        public static CrlValidationResult Validate(string crlPath, X509Certificate2 issuerCertificate)
        {
            if (String.IsNullOrWhiteSpace(crlPath)) { throw new ArgumentNullException("crlPath"); }
            if (issuerCertificate == null) { throw new ArgumentNullException("issuerCertificate"); }

            byte[] encoded = File.ReadAllBytes(crlPath);
            if (encoded.Length == 0) { throw new InvalidDataException("CRL file is empty."); }

            IntPtr crlContext = CertCreateCRLContext(
                X509_ASN_ENCODING | PKCS_7_ASN_ENCODING,
                encoded,
                (uint)encoded.Length);

            if (crlContext == IntPtr.Zero)
            {
                throw new Win32Exception(Marshal.GetLastWin32Error(), "CertCreateCRLContext failed.");
            }

            try
            {
                CRL_CONTEXT context = (CRL_CONTEXT)Marshal.PtrToStructure(crlContext, typeof(CRL_CONTEXT));
                CRL_INFO info = (CRL_INFO)Marshal.PtrToStructure(context.pCrlInfo, typeof(CRL_INFO));

                byte[] issuerBytes = new byte[info.Issuer.cbData];
                Marshal.Copy(info.Issuer.pbData, issuerBytes, 0, issuerBytes.Length);
                string issuer = new X500DistinguishedName(issuerBytes).Name;

                bool signatureValid = CryptVerifyCertificateSignatureEx(
                    IntPtr.Zero,
                    X509_ASN_ENCODING | PKCS_7_ASN_ENCODING,
                    CRYPT_VERIFY_CERT_SIGN_SUBJECT_CRL,
                    crlContext,
                    CRYPT_VERIFY_CERT_SIGN_ISSUER_CERT,
                    issuerCertificate.Handle,
                    0,
                    IntPtr.Zero);

                if (!signatureValid)
                {
                    throw new Win32Exception(Marshal.GetLastWin32Error(), "CRL signature verification failed.");
                }

                return new CrlValidationResult
                {
                    Issuer = issuer,
                    ThisUpdateUtc = FileTimeToUtc(info.ThisUpdate),
                    NextUpdateUtc = FileTimeToUtc(info.NextUpdate),
                    SignatureValid = true
                };
            }
            finally
            {
                CertFreeCRLContext(crlContext);
            }
        }
    }
}
'@
        Add-Type -TypeDefinition $source -Language CSharp -ErrorAction Stop
    }

    return [ContosoPkiDemo.CrlSignatureVerifierV2312]::Validate($CrlPath,$IssuerCertificate)
}

function Get-RequestPublicKeyId {
    param([Parameter(Mandatory=$true)][string]$Path)
    $text = Get-CertutilText -Arguments @('-dump',$Path)
    $match = [regex]::Match($text,'(?im)(?:Key\s*ID\s*Hash|Key\s+Id\s+Hash|키\s*ID\s*해시)\s*\(rfc-sha1\)\s*:\s*([0-9a-f]{40})')
    if (-not $match.Success) { throw "PKCS#10 공개 키 식별자(rfc-sha1)를 찾지 못했습니다: $Path" }
    return $match.Groups[1].Value.ToLowerInvariant()
}

function Test-SubordinateRequest {
    param([Parameter(Mandatory=$true)][string]$Path)
    if (-not (Test-Path -LiteralPath $Path)) { throw "요청 파일이 없습니다: $Path" }
    $item = Get-Item -LiteralPath $Path
    if ($item.Length -le 0) { throw "요청 파일이 0바이트입니다: $Path" }
    $text = Get-CertutilText -Arguments @('-dump',$Path)
    $checks = New-Object System.Collections.Generic.List[string]
    if ($text -notmatch '(?im)PKCS\s*#?\s*10') { throw '요청 형식이 PKCS#10으로 확인되지 않습니다.' }
    $checks.Add('Format=PKCS#10')
    if ($text -notmatch ('(?im)CN\s*=\s*' + [regex]::Escape($script:Config.IssuingCAName) + '(?:\s|,|$)')) { throw "Subject CN이 기대값과 다릅니다: $($script:Config.IssuingCAName)" }
    $checks.Add("SubjectCN=$($script:Config.IssuingCAName)")
    if ($text -notmatch '(?im)(?:1\.2\.840\.113549\.1\.1\.1|\bRSA\b)') { throw '공개 키 알고리즘이 RSA로 확인되지 않습니다.' }
    if ($text -notmatch '(?im)4096\s*(?:bits?|비트)') { throw '공개 키 길이가 RSA 4096비트로 확인되지 않습니다.' }
    $checks.Add('PublicKey=RSA4096')
    if ($text -notmatch '(?im)(?:Certificate\s+Template.*SubCA|인증서\s*템플릿.*SubCA|\bSubCA\b)') { throw 'SubCA 요청 특성이 없습니다.' }
    $checks.Add('Template=SubCA')
    if ($text -notmatch '(?im)(?:Subject\s*Type\s*=\s*CA|CA\s*=\s*TRUE|CA=True|주체\s*유형\s*=\s*CA)') { throw 'Basic Constraints CA=True가 확인되지 않습니다.' }
    $checks.Add('BasicConstraints=CA-True')
    if ($text -notmatch '(?im)Certificate\s+Signing' -or $text -notmatch '(?im)CRL\s+Signing') { throw 'Certificate Signing/CRL Signing Key Usage가 모두 확인되지 않습니다.' }
    $checks.Add('KeyUsage=CertificateSigning-CRLSigning')
    if ($text -notmatch '(?im)(?:Signature\s+(?:matches|valid).*Public\s+Key|서명이\s*공개\s*키와\s*일치)') { throw '요청 서명이 공개 키와 일치한다는 certutil 검증 결과가 없습니다.' }
    $checks.Add('RequestSignature=Valid')
    $keyId = Get-RequestPublicKeyId -Path $Path
    $checks.Add("PublicKeyId=$keyId")
    return [pscustomobject]@{
        Path          = $Path
        Length        = $item.Length
        LastWriteTime = $item.LastWriteTime.ToString('o')
        SHA256        = (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash
        PublicKeyId   = $keyId
        Checks        = $checks.ToArray()
    }
}

function ConvertTo-AdminSharePath {
    <#
      교육 흐름에서 별도 robocopy/Copy-Item 명령을 요구하지 않도록 로컬 절대 경로를
      대상 서버의 관리 공유 UNC로 일관되게 변환합니다. 상대 경로나 UNC 재입력은 허용하지 않습니다.
    #>
    param(
        [Parameter(Mandatory=$true)][string]$ComputerName,
        [Parameter(Mandatory=$true)][string]$LocalPath
    )
    $expanded = [Environment]::ExpandEnvironmentVariables($LocalPath)
    if ($expanded -notmatch '^(?<Drive>[A-Za-z]):\\(?<Tail>.*)$') {
        throw "관리 공유로 변환할 수 없는 로컬 절대 경로입니다: $LocalPath"
    }
    $share = $matches.Drive.ToUpperInvariant() + '$'
    $tail = $matches.Tail
    if ([string]::IsNullOrWhiteSpace($tail)) { return "\\$ComputerName\$share" }
    return "\\$ComputerName\$share\$tail"
}

function Get-RemoteIssuingStateSnapshot {
    <#
      Menu 50은 단순히 .req 파일이 보인다는 이유만으로 발급하지 않습니다.
      Issuing 서버가 기록한 canonical State를 원격에서 읽어 Site/Host/Role/Schema와
      Phase 40의 기술 완료 및 운영자 UI 확인을 모두 검증합니다. 원격 State는 절대 수정하지 않습니다.
    #>
    $stateFileName = 'state-{0}-{1}.json' -f $script:DeploymentSite.ToLowerInvariant(),$script:Config.IssuingHost.ToUpperInvariant()
    $issuingStateLocalPath = Join-Path (Join-Path $script:Config.ProgramDataRoot 'State') $stateFileName
    $issuingStatePath = ConvertTo-AdminSharePath -ComputerName $script:Config.IssuingHost -LocalPath $issuingStateLocalPath

    try {
        if (-not (Test-Path -LiteralPath $issuingStatePath -ErrorAction Stop)) {
            throw "Issuing canonical State가 없습니다: $issuingStatePath"
        }
        $stateHash = (Get-FileHash -LiteralPath $issuingStatePath -Algorithm SHA256 -ErrorAction Stop).Hash
        $remoteState = Read-StateFile -Path $issuingStatePath
    } catch {
        throw "Menu 50 자동 State 연동 실패. $($script:Config.IssuingHost)의 관리 공유/방화벽/권한과 Launcher State를 확인하십시오. 세부 오류: $($_.Exception.Message)"
    }

    $actualSite = [string](Get-ObjectPropertyValue $remoteState 'Site')
    $actualHost = [string](Get-ObjectPropertyValue $remoteState 'Host')
    $actualRole = [string](Get-ObjectPropertyValue $remoteState 'Role')
    $actualDomain = [string](Get-ObjectPropertyValue $remoteState 'DomainFqdn' '')
    $actualFingerprint = [string](Get-ObjectPropertyValue $remoteState 'ConfigurationFingerprint' '')
    $actualSchema = [int](Get-ObjectPropertyValue $remoteState 'SchemaVersion' 0)
    if (-not [string]::Equals($actualSite,$script:DeploymentSite,[StringComparison]::OrdinalIgnoreCase)) { throw "Issuing State Site 불일치: actual=$actualSite expected=$($script:DeploymentSite)" }
    if (-not [string]::Equals($actualHost,$script:Config.IssuingHost,[StringComparison]::OrdinalIgnoreCase)) { throw "Issuing State Host 불일치: actual=$actualHost expected=$($script:Config.IssuingHost)" }
    if ($actualRole -cne 'ISSUING') { throw "Issuing State Role 불일치: actual=$actualRole expected=ISSUING" }
    if ($actualSchema -ne [int]$script:SchemaVersion) { throw "Issuing State Schema 불일치: actual=$actualSchema expected=$($script:SchemaVersion)" }
    if ($actualDomain -ine $script:Config.DomainFqdn -or $actualFingerprint -cne $script:ConfigurationFingerprint) { throw "Issuing State configuration 불일치: domain=$actualDomain; fingerprint=$actualFingerprint" }

    $phases = Get-ObjectPropertyValue $remoteState 'Phases'
    $phase40 = Get-ObjectPropertyValue $phases '40'
    if ($null -eq $phase40) { throw 'Issuing canonical State에 Phase 40 레코드가 없습니다.' }
    $status = [string](Get-ObjectPropertyValue $phase40 'Status')
    $uiStatus = [string](Get-ObjectPropertyValue $phase40 'UIStatus')
    if ($status -cne 'Completed') { throw "Menu 50 안전 중단: Issuing Phase 40 Status가 Completed가 아닙니다: $status" }
    if ($uiStatus -cne 'Confirmed') { throw "Menu 50 안전 중단: Issuing Phase 40 UIStatus가 Confirmed가 아닙니다: $uiStatus" }

    return [pscustomobject]@{
        Path            = $issuingStatePath
        SHA256          = $stateHash
        Site            = $actualSite
        Host            = $actualHost
        Role            = $actualRole
        SchemaVersion   = $actualSchema
        DomainFqdn       = $actualDomain
        ConfigurationFingerprint = $actualFingerprint
        ScriptVersion   = [string](Get-ObjectPropertyValue $remoteState 'ScriptVersion')
        StateRevision   = [int](Get-ObjectPropertyValue $remoteState 'StateRevision' 0)
        LastExecutionId = [string](Get-ObjectPropertyValue $remoteState 'LastExecutionId')
        Phase40         = $phase40
    }
}

function Get-Phase40RecordedRequestBinding {
    <#
      Phase 40이 만든 Evidence JSON에서 요청의 SHA-256과 공개 키 ID를 다시 읽습니다.
      즉, 현재 보이는 파일뿐 아니라 "Phase 40이 완료할 때 State에 묶어 둔 파일"과 동일한지 확인합니다.
    #>
    param([Parameter(Mandatory=$true)]$StateSnapshot)
    $evidenceFiles = @((Get-ObjectPropertyValue $StateSnapshot.Phase40 'EvidenceFiles' @()))
    [array]::Reverse($evidenceFiles)
    foreach ($localEvidencePath in $evidenceFiles) {
        if ([string]::IsNullOrWhiteSpace([string]$localEvidencePath)) { continue }
        try {
            $remoteEvidencePath = ConvertTo-AdminSharePath -ComputerName $script:Config.IssuingHost -LocalPath ([string]$localEvidencePath)
            if (-not (Test-Path -LiteralPath $remoteEvidencePath -ErrorAction Stop)) { continue }
            $envelope = Read-StateFile -Path $remoteEvidencePath
            $data = Get-ObjectPropertyValue $envelope 'Data'
            $candidateRequests = New-Object System.Collections.Generic.List[object]
            $direct = Get-ObjectPropertyValue $data 'Request'
            if ($null -ne $direct) { $candidateRequests.Add($direct) }
            foreach ($resultItem in @((Get-ObjectPropertyValue $data 'Result' @()))) {
                $nested = Get-ObjectPropertyValue $resultItem 'Request'
                if ($null -ne $nested) { $candidateRequests.Add($nested) }
            }
            foreach ($candidate in $candidateRequests) {
                $sha = [string](Get-ObjectPropertyValue $candidate 'SHA256')
                $keyId = [string](Get-ObjectPropertyValue $candidate 'PublicKeyId')
                if ($sha -match '^[0-9A-Fa-f]{64}$' -and $keyId -match '^[0-9A-Fa-f]{40}$') {
                    return [pscustomobject]@{
                        SHA256      = $sha.ToUpperInvariant()
                        PublicKeyId  = $keyId.ToLowerInvariant()
                        EvidencePath = $remoteEvidencePath
                        EvidenceSHA256 = (Get-FileHash -LiteralPath $remoteEvidencePath -Algorithm SHA256).Hash
                    }
                }
            }
        } catch {
            Write-Log WARN "Phase 40 Evidence 후보를 읽지 못해 다음 후보를 확인합니다: $localEvidencePath; $($_.Exception.Message)"
        }
    }
    throw 'Issuing Phase 40 State가 참조하는 Evidence에서 요청 SHA-256/PublicKeyId 바인딩을 찾지 못했습니다.'
}

function Get-Menu50IssuingContext {
    $stateSnapshot = Get-RemoteIssuingStateSnapshot
    $recorded = Get-Phase40RecordedRequestBinding -StateSnapshot $stateSnapshot
    $requestLocalPath = Join-Path $script:Config.ExchangeRoot ($script:Config.IssuingCAName + '.req')
    $remoteRequestPath = ConvertTo-AdminSharePath -ComputerName $script:Config.IssuingHost -LocalPath $requestLocalPath
    try {
        if (-not (Test-Path -LiteralPath $remoteRequestPath -ErrorAction Stop)) { throw "요청 원본이 없습니다: $remoteRequestPath" }
        $remoteHash = (Get-FileHash -LiteralPath $remoteRequestPath -Algorithm SHA256 -ErrorAction Stop).Hash
    } catch {
        throw "Menu 50 자동 요청 수집 실패. Issuing Exchange 원본에 접근할 수 없습니다: $($_.Exception.Message)"
    }
    if ($remoteHash -cne $recorded.SHA256) {
        throw "Issuing 요청 파일이 Phase 40 Evidence와 다릅니다. current=$remoteHash recorded=$($recorded.SHA256). 어느 파일도 덮어쓰지 않았습니다."
    }
    return [pscustomobject]@{
        SourceState = [pscustomobject]@{
            Path=$stateSnapshot.Path;SHA256=$stateSnapshot.SHA256;Revision=$stateSnapshot.StateRevision
            ScriptVersion=$stateSnapshot.ScriptVersion;LastExecutionId=$stateSnapshot.LastExecutionId
            Phase40ExecutionId=[string](Get-ObjectPropertyValue $stateSnapshot.Phase40 'ExecutionId')
            Phase40ConfirmedBy=[string](Get-ObjectPropertyValue $stateSnapshot.Phase40 'ConfirmedBy')
            Phase40ConfirmedAt=[string](Get-ObjectPropertyValue $stateSnapshot.Phase40 'ConfirmedAt')
            Phase40Evidence=$recorded.EvidencePath;Phase40EvidenceSHA256=$recorded.EvidenceSHA256
        }
        RemoteRequestPath = $remoteRequestPath
        RecordedSHA256    = $recorded.SHA256
        RecordedPublicKeyId = $recorded.PublicKeyId
    }
}

function Move-Menu50StaleRequestToRecovery {
    <#
      Root Exchange에 같은 이름의 과거 .req가 남아 있어도 현재 Issuing 요청을 그 위에 덮어쓰지 않습니다.
      먼저 과거 파일을 Recovery에 복사하고 SHA-256을 재검증한 다음에만 원래 위치에서 제거합니다.
      따라서 바이트 보존과 감사 증적을 유지하면서 Menu 50을 한 번의 메뉴 실행으로 계속할 수 있습니다.
    #>
    param(
        [Parameter(Mandatory=$true)][string]$LocalPath,
        [Parameter(Mandatory=$true)][string]$LocalSHA256,
        [Parameter(Mandatory=$true)][string]$SourceSHA256,
        [Parameter(Mandatory=$true)][string]$SourcePath
    )

    if (-not (Test-Path -LiteralPath $LocalPath)) { throw "보존할 Root 요청 파일이 없습니다: $LocalPath" }
    $currentHash = (Get-FileHash -LiteralPath $LocalPath -Algorithm SHA256).Hash
    if ($currentHash -cne $LocalSHA256) {
        throw "Root 요청을 보존하기 전에 파일이 변경되었습니다. expected=$LocalSHA256 actual=$currentHash"
    }
    if ($currentHash -ceq $SourceSHA256) { throw '동일한 요청을 stale 파일로 보존하려는 내부 오류입니다.' }

    $archiveFolder = Join-Path $script:Config.RecoveryRoot 'Menu50-StaleRequests'
    Ensure-Directory -Path $archiveFolder
    $baseName = [IO.Path]::GetFileNameWithoutExtension($LocalPath)
    $extension = [IO.Path]::GetExtension($LocalPath)
    $archiveName = '{0}.stale-{1}-{2}-{3}{4}' -f $baseName,(Get-Date -Format 'yyyyMMdd-HHmmssfff'),$LocalSHA256.Substring(0,12),$script:ExecutionId,$extension
    $archivePath = Join-Path $archiveFolder $archiveName
    $staging = "$archivePath.copy-$PID"

    try {
        Copy-Item -LiteralPath $LocalPath -Destination $staging -ErrorAction Stop
        $stagingHash = (Get-FileHash -LiteralPath $staging -Algorithm SHA256).Hash
        $localHashAfterCopy = (Get-FileHash -LiteralPath $LocalPath -Algorithm SHA256).Hash
        if ($stagingHash -cne $LocalSHA256 -or $localHashAfterCopy -cne $LocalSHA256) {
            throw "stale 요청 보존 전후 SHA-256 검증 실패: staging=$stagingHash local=$localHashAfterCopy expected=$LocalSHA256"
        }
        Move-Item -LiteralPath $staging -Destination $archivePath -ErrorAction Stop
        $archiveHash = (Get-FileHash -LiteralPath $archivePath -Algorithm SHA256).Hash
        if ($archiveHash -cne $LocalSHA256) { throw "stale 요청 최종 보존 해시 불일치: archive=$archiveHash expected=$LocalSHA256" }
        Remove-Item -LiteralPath $LocalPath -Force -ErrorAction Stop
        if (Test-Path -LiteralPath $LocalPath) { throw "stale 요청을 보존했지만 원래 경로에서 제거하지 못했습니다: $LocalPath" }
    } finally {
        if (Test-Path -LiteralPath $staging) { Remove-Item -LiteralPath $staging -Force -ErrorAction SilentlyContinue }
    }

    $record = [pscustomobject]@{
        Reason='RootLocalRequestDoesNotMatchCurrentIssuingPhase40Binding'
        OriginalPath=$LocalPath
        ArchivePath=$archivePath
        ArchivedSHA256=$LocalSHA256
        CurrentSourcePath=$SourcePath
        CurrentSourceSHA256=$SourceSHA256
        ArchivedUtc=(Get-Date).ToUniversalTime().ToString('o')
        ExecutionId=$script:ExecutionId
    }
    $evidencePath = Write-PhaseEvidenceFile -PhaseId '50' -Name 'Stale-Root-Request-Archived' -Data $record
    $record | Add-Member -NotePropertyName EvidenceFile -NotePropertyValue $evidencePath
    Add-ResourceRecord -Type 'File' -Name $archivePath -Args 'Menu 50 stale Root request preserved before current request transfer'
    Write-Log WARN "Root의 과거 요청을 덮어쓰지 않고 Recovery에 보존했습니다: old=$LocalSHA256 current=$SourceSHA256 archive=$archivePath evidence=$evidencePath"
    return $record
}

function Resolve-Menu50RequestFile {
    <#
      FAIL-CLOSED 전송 규칙:
        1) 원격 Phase 40 State/Evidence/원본 요청을 결합 검증
        2) Root의 같은 이름 파일이 현재 요청과 같으면 재사용
        3) 다르면 이전 파일을 Recovery에 SHA-256 증적과 함께 보존한 후 원래 경로에서 제거
        4) 검증된 현재 요청은 임시 파일로 복사하고 원격/임시 SHA-256이 일치할 때만 원자적 rename
        5) 관리 공유가 안 되면 로컬의 오래된 파일이나 수동 경로로 우회하지 않고 중단
    #>
    $context = Get-Menu50IssuingContext
    $local = Join-Path $script:Config.ExchangeRoot ($script:Config.IssuingCAName + '.req')
    Ensure-Directory -Path $script:Config.ExchangeRoot
    $archivedConflict = $null

    if (Test-Path -LiteralPath $local) {
        $localHash = (Get-FileHash -LiteralPath $local -Algorithm SHA256).Hash
        if ($localHash -cne $context.RecordedSHA256) {
            $archivedConflict = Move-Menu50StaleRequestToRecovery -LocalPath $local -LocalSHA256 $localHash -SourceSHA256 $context.RecordedSHA256 -SourcePath $context.RemoteRequestPath
        } else {
            Write-Log PASS "Root 로컬 요청은 Issuing Phase 40 State/Evidence와 동일합니다: $localHash"
        }
    }

    if (-not (Test-Path -LiteralPath $local)) {
        $staging = "$local.copy-$PID-$($script:ExecutionId)"
        try {
            Copy-Item -LiteralPath $context.RemoteRequestPath -Destination $staging -ErrorAction Stop
            $stagingHash = (Get-FileHash -LiteralPath $staging -Algorithm SHA256).Hash
            $remoteHashAfterCopy = (Get-FileHash -LiteralPath $context.RemoteRequestPath -Algorithm SHA256).Hash
            if ($stagingHash -cne $context.RecordedSHA256 -or $remoteHashAfterCopy -cne $context.RecordedSHA256) {
                throw "요청 복사 전후 SHA-256 안정성 검증 실패: staging=$stagingHash remote=$remoteHashAfterCopy recorded=$($context.RecordedSHA256)"
            }
            Move-Item -LiteralPath $staging -Destination $local -ErrorAction Stop
            $localFinalHash = (Get-FileHash -LiteralPath $local -Algorithm SHA256).Hash
            if ($localFinalHash -cne $context.RecordedSHA256) { throw "Root 최종 요청 SHA-256 검증 실패: final=$localFinalHash recorded=$($context.RecordedSHA256)" }
            Write-Log PASS "Issuing 공개키 요청을 Root로 자동 전송했습니다. 개인 키는 전송하지 않았습니다: $local"
        } finally {
            if (Test-Path -LiteralPath $staging) { Remove-Item -LiteralPath $staging -Force -ErrorAction SilentlyContinue }
        }
    }

    $validation = Test-SubordinateRequest -Path $local
    if ($validation.SHA256 -cne $context.RecordedSHA256) { throw 'Root 요청 검증 해시가 Source State/Evidence와 다릅니다.' }
    if ($validation.PublicKeyId -cne $context.RecordedPublicKeyId) { throw "Root 요청 공개 키 ID가 Phase 40 Evidence와 다릅니다: root=$($validation.PublicKeyId) source=$($context.RecordedPublicKeyId)" }
    return [pscustomobject]@{Path=$local;Validation=$validation;Source=$context.SourceState;RemotePath=$context.RemoteRequestPath;ArchivedRootRequest=$archivedConflict}
}

function Publish-Menu50CertificateToIssuing {
    <#
      발급 인증서는 Root -> Issuing으로 자동 역전송합니다. 원격에 다른 바이트가 있으면 덮어쓰지 않고,
      동일 인증서면 재사용합니다. 이어서 요청/인증서/양쪽 State 실행을 연결하는 불변 Receipt를 남깁니다.
    #>
    param(
        [Parameter(Mandatory=$true)][string]$CertificatePath,
        [Parameter(Mandatory=$true)]$RequestContext,
        [Parameter(Mandatory=$true)]$CertificateValidation
    )
    $latestSource = Get-Menu50IssuingContext
    if ($latestSource.RecordedSHA256 -cne $RequestContext.Validation.SHA256 -or $latestSource.RecordedPublicKeyId -cne $RequestContext.Validation.PublicKeyId) {
        throw '발급 중 Issuing Phase 40 요청/State 바인딩이 변경되었습니다. 인증서 전달을 중단합니다.'
    }

    $cerName = Split-Path -Leaf $CertificatePath
    $remoteFolder = ConvertTo-AdminSharePath -ComputerName $script:Config.IssuingHost -LocalPath $script:Config.ExchangeRoot
    try {
        if (-not (Test-Path -LiteralPath $remoteFolder -ErrorAction Stop)) { throw "Issuing Exchange 폴더가 없습니다: $remoteFolder" }
    } catch {
        throw "발급 인증서 자동 전달 실패. Issuing 관리 공유/방화벽/권한을 확인하십시오: $($_.Exception.Message)"
    }

    $remoteCert = Join-Path $remoteFolder $cerName
    $localCertHash = (Get-FileHash -LiteralPath $CertificatePath -Algorithm SHA256).Hash
    if (Test-Path -LiteralPath $remoteCert) {
        $remoteCertHash = (Get-FileHash -LiteralPath $remoteCert -Algorithm SHA256).Hash
        if ($localCertHash -cne $remoteCertHash) { throw "Issuing 서버에 다른 인증서 파일이 있어 덮어쓰지 않았습니다: $remoteCert; local=$localCertHash remote=$remoteCertHash" }
        Write-Log PASS "Issuing 서버의 기존 인증서가 Root 발급본과 동일합니다: $remoteCertHash"
    } else {
        $remoteStaging = "$remoteCert.copy-$PID-$($script:ExecutionId)"
        try {
            Copy-Item -LiteralPath $CertificatePath -Destination $remoteStaging -ErrorAction Stop
            $remoteStagingHash = (Get-FileHash -LiteralPath $remoteStaging -Algorithm SHA256).Hash
            if ($remoteStagingHash -cne $localCertHash) { throw "인증서 역전송 SHA-256 불일치: root=$localCertHash staging=$remoteStagingHash" }
            Move-Item -LiteralPath $remoteStaging -Destination $remoteCert -ErrorAction Stop
        } finally {
            if (Test-Path -LiteralPath $remoteStaging) { Remove-Item -LiteralPath $remoteStaging -Force -ErrorAction SilentlyContinue }
        }
        $remoteFinalHash = (Get-FileHash -LiteralPath $remoteCert -Algorithm SHA256).Hash
        if ($remoteFinalHash -cne $localCertHash) { throw '인증서 역전송 후 최종 SHA-256 검증 실패' }
        Write-Log PASS "Root 발급 인증서를 Issuing Exchange로 자동 전달했습니다: $remoteCert"
    }

    $receipt = [ordered]@{
        ReceiptSchema=1;LauncherVersion=$script:Version;Site=$script:DeploymentSite
        RootHost=$script:Config.RootHost;IssuingHost=$script:Config.IssuingHost
        RootExecutionId=$script:ExecutionId;CreatedUtc=(Get-Date).ToUniversalTime().ToString('o')
        SourceIssuingState=$RequestContext.Source
        Request=[ordered]@{RootPath=$RequestContext.Path;IssuingPath=$RequestContext.RemotePath;SHA256=$RequestContext.Validation.SHA256;PublicKeyId=$RequestContext.Validation.PublicKeyId}
        Certificate=[ordered]@{RootPath=$CertificatePath;IssuingPath=$remoteCert;SHA256=$localCertHash;Thumbprint=$CertificateValidation.Thumbprint;Serial=$CertificateValidation.Serial;PublicKeyId=$CertificateValidation.PublicKeyId}
        Transfer=[ordered]@{RequestDirection='ISSUING->ROOT';CertificateDirection='ROOT->ISSUING';AtomicStaging=$true;HashAlgorithm='SHA256';Verification='PASS'}
    }
    $receiptName = 'Menu50-Handoff-{0}.json' -f $CertificateValidation.Thumbprint
    $localReceipt = Join-Path $script:Config.ExchangeRoot $receiptName
    $remoteReceipt = Join-Path $remoteFolder $receiptName

    # Thumbprint 기반 Receipt는 불변입니다. 기존 Receipt가 있으면 요청/인증서 바인딩을 확인한 뒤
    # 그대로 재사용하며, 실행 시각이나 ExecutionId가 달라졌다는 이유로 덮어쓰지 않습니다.
    if (Test-Path -LiteralPath $remoteReceipt) {
        $remoteExisting = Read-StateFile -Path $remoteReceipt
        $oldRequest = Get-ObjectPropertyValue $remoteExisting 'Request'
        $oldCertificate = Get-ObjectPropertyValue $remoteExisting 'Certificate'
        if ([string](Get-ObjectPropertyValue $oldRequest 'SHA256') -cne $RequestContext.Validation.SHA256 -or
            [string](Get-ObjectPropertyValue $oldRequest 'PublicKeyId') -cne $RequestContext.Validation.PublicKeyId -or
            [string](Get-ObjectPropertyValue $oldCertificate 'SHA256') -cne $localCertHash -or
            [string](Get-ObjectPropertyValue $oldCertificate 'Thumbprint') -cne $CertificateValidation.Thumbprint) {
            throw "Issuing 서버의 기존 Handoff Receipt가 현재 요청/인증서와 달라 덮어쓰지 않았습니다: $remoteReceipt"
        }
        if (Test-Path -LiteralPath $localReceipt) {
            if ((Get-FileHash -LiteralPath $localReceipt -Algorithm SHA256).Hash -cne (Get-FileHash -LiteralPath $remoteReceipt -Algorithm SHA256).Hash) {
                throw "Root/Issuing Handoff Receipt 바이트가 다릅니다. 어느 쪽도 덮어쓰지 않았습니다: $receiptName"
            }
        } else {
            Copy-Item -LiteralPath $remoteReceipt -Destination $localReceipt -ErrorAction Stop
        }
        $receipt = $remoteExisting
    } else {
        if (Test-Path -LiteralPath $localReceipt) {
            $localExisting = Read-StateFile -Path $localReceipt
            $oldRequest = Get-ObjectPropertyValue $localExisting 'Request'
            $oldCertificate = Get-ObjectPropertyValue $localExisting 'Certificate'
            if ([string](Get-ObjectPropertyValue $oldRequest 'SHA256') -cne $RequestContext.Validation.SHA256 -or
                [string](Get-ObjectPropertyValue $oldCertificate 'SHA256') -cne $localCertHash) {
                throw "Root의 기존 Handoff Receipt가 현재 요청/인증서와 달라 덮어쓰지 않았습니다: $localReceipt"
            }
            $receipt = $localExisting
        } else {
            [IO.File]::WriteAllText($localReceipt,($receipt|ConvertTo-Json -Depth 20),(New-Object Text.UTF8Encoding($true)))
        }
        $receiptStaging = "$remoteReceipt.copy-$PID-$($script:ExecutionId)"
        try {
            Copy-Item -LiteralPath $localReceipt -Destination $receiptStaging -ErrorAction Stop
            if ((Get-FileHash -LiteralPath $localReceipt -Algorithm SHA256).Hash -cne (Get-FileHash -LiteralPath $receiptStaging -Algorithm SHA256).Hash) { throw 'Handoff Receipt 전송 해시 불일치' }
            Move-Item -LiteralPath $receiptStaging -Destination $remoteReceipt -ErrorAction Stop
        } finally {
            if (Test-Path -LiteralPath $receiptStaging) { Remove-Item -LiteralPath $receiptStaging -Force -ErrorAction SilentlyContinue }
        }
    }
    Add-ResourceRecord -Type 'File' -Name $localReceipt -Args 'Menu 50 immutable cross-host handoff receipt'
    return [pscustomobject]@{Receipt=$receipt;LocalReceipt=$localReceipt;RemoteReceipt=$remoteReceipt;ReceiptSHA256=(Get-FileHash -LiteralPath $localReceipt -Algorithm SHA256).Hash;CertificateSHA256=$localCertHash;RemoteCertificate=$remoteCert}
}

function Get-Menu50HandoffReceipt {
    <# Menu 60은 Menu 50이 자동 전달한 Receipt와 실제 .req/.cer를 다시 묶어 검증합니다. #>
    param(
        [Parameter(Mandatory=$true)]$RequestValidation,
        [Parameter(Mandatory=$true)]$CertificateValidation,
        [Parameter(Mandatory=$true)][string]$CertificatePath
    )
    $pattern = 'Menu50-Handoff-{0}.json' -f $CertificateValidation.Thumbprint
    $path = Join-Path $script:Config.ExchangeRoot $pattern
    if (-not (Test-Path -LiteralPath $path)) { throw "Menu 50 자동 Handoff Receipt가 없습니다. 별도 복사로 우회하지 말고 Root의 Menu 50을 완료하십시오: $path" }
    $receipt = Read-StateFile -Path $path
    if ([int](Get-ObjectPropertyValue $receipt 'ReceiptSchema' 0) -ne 1) { throw 'Menu 50 Handoff Receipt schema가 올바르지 않습니다.' }
    if ([string](Get-ObjectPropertyValue $receipt 'Site') -cne $script:DeploymentSite) { throw 'Menu 50 Handoff Receipt Site 불일치' }
    if ([string](Get-ObjectPropertyValue $receipt 'RootHost') -cne $script:Config.RootHost -or [string](Get-ObjectPropertyValue $receipt 'IssuingHost') -cne $script:Config.IssuingHost) { throw 'Menu 50 Handoff Receipt 호스트 불일치' }
    $request = Get-ObjectPropertyValue $receipt 'Request'
    $certificate = Get-ObjectPropertyValue $receipt 'Certificate'
    $actualCertificateHash = (Get-FileHash -LiteralPath $CertificatePath -Algorithm SHA256).Hash
    if ([string](Get-ObjectPropertyValue $request 'SHA256') -cne $RequestValidation.SHA256) { throw 'Menu 60 요청 해시가 Menu 50 Receipt와 다릅니다.' }
    if ([string](Get-ObjectPropertyValue $request 'PublicKeyId') -cne $RequestValidation.PublicKeyId) { throw 'Menu 60 요청 공개 키 ID가 Menu 50 Receipt와 다릅니다.' }
    if ([string](Get-ObjectPropertyValue $certificate 'SHA256') -cne $actualCertificateHash) { throw 'Menu 60 인증서 해시가 Menu 50 Receipt와 다릅니다.' }
    if ([string](Get-ObjectPropertyValue $certificate 'Thumbprint') -cne $CertificateValidation.Thumbprint) { throw 'Menu 60 인증서 Thumbprint가 Menu 50 Receipt와 다릅니다.' }
    if ([string](Get-ObjectPropertyValue $certificate 'PublicKeyId') -cne $RequestValidation.PublicKeyId) { throw 'Menu 50 Receipt의 인증서 공개 키가 요청과 다릅니다.' }
    return [pscustomobject]@{Path=$path;SHA256=(Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash;Receipt=$receipt;Verification='PASS'}
}

function ConvertTo-NormalizedFullPath {
    param([Parameter(Mandatory=$true)][string]$Path)
    $expanded = [Environment]::ExpandEnvironmentVariables($Path)
    return [IO.Path]::GetFullPath($expanded).TrimEnd([char]'\')
}

function Test-SameFileSystemPath {
    param([Parameter(Mandatory=$true)][string]$Left,[Parameter(Mandatory=$true)][string]$Right)
    return (ConvertTo-NormalizedFullPath -Path $Left) -ieq (ConvertTo-NormalizedFullPath -Path $Right)
}

function Get-PkiSiteContext {
    param([switch]$ReadOnly)
    <#
      /pki가 IIS Virtual Directory인지, Default Web Site의 실제 하위 폴더인지 구분합니다.
      과거에는 Location에만 allowDoubleEscaping을 기록했지만 실제 물리 폴더 요청에 반영되지 않아
      Delta CRL(파일명에 + 포함)이 404.11로 차단되었습니다. 이 함수는 실제 매핑을 먼저 확정합니다.
    #>
    Import-Module WebAdministration -ErrorAction Stop
    $site = Get-Website -Name $script:Config.IisSiteName -ErrorAction Stop
    $siteRoot = ConvertTo-NormalizedFullPath -Path ([string]$site.PhysicalPath)
    $publishRoot = ConvertTo-NormalizedFullPath -Path $script:Config.WebPublishRoot
    $relative = $script:Config.IisVirtualPath.Trim('/')
    $naturalPath = ConvertTo-NormalizedFullPath -Path (Join-Path $siteRoot $relative)
    $providerPath = "IIS:\Sites\$($script:Config.IisSiteName)\$relative"
    $mappingType = 'PhysicalSubfolder'
    $createdVirtualDirectory = $false

    if (Test-Path $providerPath) {
        $mapped = Get-Item $providerPath -ErrorAction Stop
        if ($mapped.PSObject.Properties['PhysicalPath']) {
            if (-not (Test-SameFileSystemPath -Left ([string]$mapped.PhysicalPath) -Right $publishRoot)) {
                throw "IIS /$relative 매핑이 예상 게시 경로와 다릅니다: actual=$($mapped.PhysicalPath), expected=$publishRoot"
            }
            $mappingType = 'ExistingVirtualDirectory'
        } elseif (-not (Test-SameFileSystemPath -Left $naturalPath -Right $publishRoot)) {
            throw "IIS /$relative 실제 하위 경로와 게시 경로가 다릅니다: natural=$naturalPath, expected=$publishRoot"
        }
    } elseif (-not (Test-SameFileSystemPath -Left $naturalPath -Right $publishRoot)) {
        if ($ReadOnly) { throw "IIS /$relative 매핑이 없고 게시 경로가 사이트의 자연 하위 폴더가 아닙니다: natural=$naturalPath, expected=$publishRoot" }
        New-WebVirtualDirectory -Site $script:Config.IisSiteName -Name $relative -PhysicalPath $publishRoot | Out-Null
        Add-ResourceRecord -Type 'IisVirtualDirectory' -Name "$($script:Config.IisSiteName)/$relative" -Args $publishRoot
        $mappingType = 'LauncherVirtualDirectory'
        $createdVirtualDirectory = $true
    }

    [pscustomobject]@{
        SiteName                = $script:Config.IisSiteName
        SiteId                  = [int]$site.Id
        SiteState               = [string]$site.State
        SitePhysicalPath        = $siteRoot
        PublishPhysicalPath     = $publishRoot
        RelativePath            = $relative
        Location                = "$($script:Config.IisSiteName)/$relative"
        ProviderPath            = $providerPath
        MappingType             = $mappingType
        CreatedVirtualDirectory = $createdVirtualDirectory
    }
}

function Ensure-PkiFolderWebConfig {
    param([Parameter(Mandatory=$true)]$SiteContext)
    <#
      SECURITY SCOPE:
      allowDoubleEscaping은 사이트 전체가 아니라 PKI 게시 폴더의 web.config에만 기록합니다.
      AD CS Delta CRL 파일명의 '+'는 IIS Request Filtering에서 404.11로 오인될 수 있습니다.
      기존 web.config가 있으면 타임스탬프 백업 후 XML 노드만 수정하며 다른 설정은 보존합니다.
    #>
    $pkiPath = [string]$SiteContext.PublishPhysicalPath
    Ensure-Directory -Path $pkiPath
    $webConfig = Join-Path $pkiPath 'web.config'
    $existed = Test-Path -LiteralPath $webConfig
    $backup = $null

    $xml = New-Object System.Xml.XmlDocument
    $xml.PreserveWhitespace = $true
    if ($existed) {
        $stamp = Get-Date -Format 'yyyyMMdd-HHmmssfff'
        $backup = "$webConfig.$stamp.$($script:ExecutionId).bak"
        Copy-Item -LiteralPath $webConfig -Destination $backup -ErrorAction Stop
        $xml.Load($webConfig)
    } else {
        $xml.LoadXml('<?xml version="1.0" encoding="utf-8"?><configuration><system.webServer><security><requestFiltering /></security></system.webServer></configuration>')
    }

    $configuration = $xml.SelectSingleNode('/configuration')
    if ($null -eq $configuration) { throw "web.config에 /configuration 루트가 없습니다: $webConfig" }
    $systemWebServer = $configuration.SelectSingleNode('system.webServer')
    if ($null -eq $systemWebServer) { $systemWebServer = $configuration.AppendChild($xml.CreateElement('system.webServer')) }
    $security = $systemWebServer.SelectSingleNode('security')
    if ($null -eq $security) { $security = $systemWebServer.AppendChild($xml.CreateElement('security')) }
    $requestFiltering = $security.SelectSingleNode('requestFiltering')
    if ($null -eq $requestFiltering) { $requestFiltering = $security.AppendChild($xml.CreateElement('requestFiltering')) }
    $requestFiltering.SetAttribute('allowDoubleEscaping','true')

    $temp = "$webConfig.tmp-$PID-$($script:ExecutionId)"
    $settings = New-Object System.Xml.XmlWriterSettings
    $settings.Encoding = New-Object System.Text.UTF8Encoding($true)
    $settings.Indent = $true
    $settings.NewLineChars = "`r`n"
    try {
        $writer = [System.Xml.XmlWriter]::Create($temp,$settings)
        try { $xml.Save($writer) } finally { $writer.Close() }
        $verifyXml = New-Object System.Xml.XmlDocument
        $verifyXml.Load($temp)
        $value = $verifyXml.SelectSingleNode('/configuration/system.webServer/security/requestFiltering').GetAttribute('allowDoubleEscaping')
        if ($value -ne 'true') { throw '임시 web.config XML 재검증 실패: allowDoubleEscaping=true가 아닙니다.' }
        Move-Item -LiteralPath $temp -Destination $webConfig -Force
    } finally {
        if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp -Force -ErrorAction SilentlyContinue }
    }

    # 물리 파일과 IIS effective configuration을 모두 검증합니다.
    $effectiveObject = Get-WebConfigurationProperty -PSPath 'IIS:\' -Location $SiteContext.Location -Filter 'system.webServer/security/requestFiltering' -Name 'allowDoubleEscaping' -ErrorAction Stop
    $effective = if ($effectiveObject.PSObject.Properties['Value']) {[bool]$effectiveObject.Value} else {[bool]$effectiveObject}
    if (-not $effective) { throw "IIS effective allowDoubleEscaping이 False입니다: $($SiteContext.Location)" }

    # 최초 소유권을 보존합니다. Launcher가 새로 만든 파일을 다음 재실행에서 '기존 파일'로
    # 오인해 Modified로 바꾸면 Cleanup이 원래 없던 파일을 복원하는 문제가 생길 수 있습니다.
    $createdOwnership = @($script:State.Resources | Where-Object {
        (Get-ObjectPropertyValue $_ 'Type') -eq 'PkiWebConfigCreated' -and (Get-ObjectPropertyValue $_ 'Name') -eq $webConfig
    } | Select-Object -First 1)
    $modifiedOwnership = @($script:State.Resources | Where-Object {
        (Get-ObjectPropertyValue $_ 'Type') -eq 'PkiWebConfigModified' -and (Get-ObjectPropertyValue $_ 'Name') -eq $webConfig
    } | Select-Object -First 1)
    if (-not $existed -or $createdOwnership.Count -gt 0) {
        Add-ResourceRecord -Type 'PkiWebConfigCreated' -Name $webConfig -Args ((Get-FileHash -LiteralPath $webConfig -Algorithm SHA256).Hash)
    } elseif ($modifiedOwnership.Count -eq 0) {
        # 첫 수정 때의 원본 백업만 소유권 레코드에 고정합니다. 이후 실행의 백업은 복구용 증적입니다.
        Add-ResourceRecord -Type 'PkiWebConfigModified' -Name $webConfig -Args $backup
    }
    [pscustomobject]@{
        Path                    = $webConfig
        ExistedBefore           = $existed
        BackupPath              = $backup
        AllowDoubleEscapingFile = $true
        AllowDoubleEscapingIis  = $effective
        SHA256                  = (Get-FileHash -LiteralPath $webConfig -Algorithm SHA256).Hash
    }
}

function Ensure-IisMimeMap {
    param([Parameter(Mandatory=$true)][string]$Location,[Parameter(Mandatory=$true)][string]$Extension,[Parameter(Mandatory=$true)][string]$MimeType)
    $filter = "system.webServer/staticContent/mimeMap[@fileExtension='$Extension']"
    $current = @(Get-WebConfigurationProperty -PSPath 'IIS:\' -Location $Location -Filter $filter -Name '.' -ErrorAction SilentlyContinue)
    if ($current.Count -eq 0) {
        Add-WebConfigurationProperty -PSPath 'IIS:\' -Location $Location -Filter 'system.webServer/staticContent' -Name '.' -Value @{fileExtension=$Extension;mimeType=$MimeType}
    } else {
        $actual = [string](Get-ObjectPropertyValue $current[0] 'mimeType')
        if ($actual -and $actual -ine $MimeType) { throw "IIS MIME map 충돌: $Extension actual=$actual expected=$MimeType" }
    }
}

function Get-LatestIisLogEntryForUri {
    param([Parameter(Mandatory=$true)][int]$SiteId,[Parameter(Mandatory=$true)][string]$UriStem)
    $folder = Join-Path $script:Config.IisLogRoot ("W3SVC{0}" -f $SiteId)
    if (-not (Test-Path -LiteralPath $folder)) { return $null }
    foreach ($file in @(Get-ChildItem -LiteralPath $folder -Filter '*.log' -File | Sort-Object LastWriteTime -Descending | Select-Object -First 4)) {
        $fieldLine = Get-Content -LiteralPath $file.FullName -TotalCount 80 | Where-Object { $_ -like '#Fields:*' } | Select-Object -Last 1
        if (-not $fieldLine) { continue }
        $fields = @($fieldLine.Substring(8).Trim() -split '\s+')
        foreach ($line in @(Get-Content -LiteralPath $file.FullName -Tail 800 | Where-Object { $_ -and -not $_.StartsWith('#') } | Select-Object -Last 800 | Sort-Object -Descending)) {
            $values = @($line -split '\s+')
            if ($values.Count -lt $fields.Count) { continue }
            $row = [ordered]@{}
            for ($i=0; $i -lt $fields.Count; $i++) { $row[$fields[$i]] = $values[$i] }
            if ([string]$row['cs-uri-stem'] -eq $UriStem) {
                return [pscustomobject]@{
                    LogFile       = $file.FullName
                    Date           = [string]$row['date']
                    Time           = [string]$row['time']
                    UriStem        = [string]$row['cs-uri-stem']
                    ScStatus       = [string]$row['sc-status']
                    ScSubStatus    = [string]$row['sc-substatus']
                    ScWin32Status  = [string]$row['sc-win32-status']
                    Raw            = $line
                }
            }
        }
    }
    return $null
}

function Invoke-HttpPublicationCheck {
    param([Parameter(Mandatory=$true)][string]$Uri,[Parameter(Mandatory=$true)]$SiteContext,[string]$OutFile)
    $temporary = $false
    if ([string]::IsNullOrWhiteSpace($OutFile)) {
        $OutFile = Join-Path $env:TEMP ("ContosoPki-Http-{0}.bin" -f ([guid]::NewGuid().ToString('N')))
        $temporary = $true
    }
    $lastError = $null
    try {
        for ($attempt=1; $attempt -le [int]$script:Config.HttpRetryCount; $attempt++) {
            try {
                $response = Invoke-WebRequest -Uri $Uri -UseBasicParsing -TimeoutSec 20 -OutFile $OutFile -PassThru -ErrorAction Stop
                $item = Get-Item -LiteralPath $OutFile -ErrorAction Stop
                if ([int]$response.StatusCode -ne 200 -or $item.Length -le 0) { throw "HTTP 응답 또는 파일 길이가 올바르지 않습니다: status=$($response.StatusCode), length=$($item.Length)" }
                return [pscustomobject]@{Uri=$Uri;StatusCode=[int]$response.StatusCode;Length=$item.Length;SHA256=(Get-FileHash -LiteralPath $OutFile -Algorithm SHA256).Hash;Path=$OutFile;Attempt=$attempt}
            } catch {
                $lastError = $_.Exception.Message
                if ($attempt -lt [int]$script:Config.HttpRetryCount) { Start-Sleep -Seconds ([int]$script:Config.HttpRetrySeconds) }
            }
        }
        $uriObject = New-Object System.Uri -ArgumentList $Uri
        $iis = Get-LatestIisLogEntryForUri -SiteId $SiteContext.SiteId -UriStem $uriObject.AbsolutePath
        $detail = if ($iis) { "IIS=$($iis.ScStatus).$($iis.ScSubStatus); Win32=$($iis.ScWin32Status); Log=$($iis.LogFile)" } else { 'IIS substatus를 로그에서 찾지 못했습니다.' }
        if ($iis -and $iis.ScStatus -eq '404' -and $iis.ScSubStatus -eq '11') { $detail += '; 원인=Double Escaping 차단(+ 포함 Delta CRL)' }
        elseif ($iis -and $iis.ScStatus -eq '500' -and $iis.ScSubStatus -eq '19') { $detail += '; 원인 후보=web.config 잠금/중복/잘못된 XML' }
        throw "HTTP 게시 검증 실패: $Uri; $lastError; $detail"
    } finally {
        if ($temporary -and (Test-Path -LiteralPath $OutFile)) { Remove-Item -LiteralPath $OutFile -Force -ErrorAction SilentlyContinue }
    }
}

function Get-ActiveCaCertificate {
    param([Parameter(Mandatory=$true)][string]$CAName)
    $matches = @(Get-ChildItem Cert:\LocalMachine\My -ErrorAction Stop | Where-Object {
        $_.HasPrivateKey -and $_.GetNameInfo([System.Security.Cryptography.X509Certificates.X509NameType]::SimpleName,$false) -ceq $CAName
    } | Sort-Object NotBefore -Descending)
    if ($matches.Count -eq 0) { throw "LocalMachine\\My에서 개인 키가 연결된 CA 인증서를 찾지 못했습니다: $CAName" }
    return $matches[0]
}

function Get-PublishedCaCertificateFile {
    param([Parameter(Mandatory=$true)][string]$Folder,[Parameter(Mandatory=$true)][string]$CAName,[string]$ExpectedThumbprint)
    $candidates = New-Object System.Collections.Generic.List[object]
    foreach ($file in @(Get-ChildItem -LiteralPath $Folder -File -ErrorAction Stop | Where-Object { $_.Extension -in '.crt','.cer' })) {
        try {
            $cert = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2 -ArgumentList $file.FullName
            if ($cert.GetNameInfo([System.Security.Cryptography.X509Certificates.X509NameType]::SimpleName,$false) -eq $CAName -and
                ([string]::IsNullOrWhiteSpace($ExpectedThumbprint) -or $cert.Thumbprint -eq $ExpectedThumbprint)) {
                $candidates.Add([pscustomobject]@{File=$file;NotBefore=$cert.NotBefore;Thumbprint=$cert.Thumbprint})
            }
            $cert.Dispose()
        } catch { }
    }
    if ($candidates.Count -eq 0) { throw "게시 폴더에서 CA 인증서 파일을 찾지 못했습니다: folder=$Folder, CA=$CAName, thumbprint=$ExpectedThumbprint" }
    return ($candidates | Sort-Object NotBefore -Descending | Select-Object -First 1)
}

function Get-PublicationArtifacts {
    param([Parameter(Mandatory=$true)][string]$CAName,[switch]$RequireDelta)
    $certEnroll = ConvertTo-NormalizedFullPath -Path (Join-Path $env:SystemRoot 'System32\CertSrv\CertEnroll')
    $webRoot = ConvertTo-NormalizedFullPath -Path $script:Config.WebPublishRoot
    $baseName = "$CAName.crl"
    $deltaName = "$CAName+.crl"
    $sourceBase = Join-Path $certEnroll $baseName
    $webBase = Join-Path $webRoot $baseName
    if (-not (Test-Path -LiteralPath $sourceBase)) { throw "로컬 Base CRL이 없습니다: $sourceBase" }
    if (-not (Test-Path -LiteralPath $webBase)) { throw "IIS Base CRL이 없습니다: $webBase" }
    $sourceDelta = Join-Path $certEnroll $deltaName
    $webDelta = Join-Path $webRoot $deltaName
    if ($RequireDelta -and -not (Test-Path -LiteralPath $sourceDelta)) { throw "로컬 Delta CRL이 없습니다: $sourceDelta" }
    if ($RequireDelta -and -not (Test-Path -LiteralPath $webDelta)) { throw "IIS Delta CRL이 없습니다: $webDelta" }
    $activeCertificate = Get-ActiveCaCertificate -CAName $CAName
    $sourceCert = Get-PublishedCaCertificateFile -Folder $certEnroll -CAName $CAName -ExpectedThumbprint $activeCertificate.Thumbprint
    $webCertPath = Join-Path $webRoot $sourceCert.File.Name
    if (-not (Test-Path -LiteralPath $webCertPath)) { throw "IIS CA 인증서가 없습니다: $webCertPath" }
    [pscustomobject]@{
        CertEnroll = $certEnroll
        WebRoot = $webRoot
        SourceBaseCrl = $sourceBase
        WebBaseCrl = $webBase
        SourceDeltaCrl = if ($RequireDelta) {$sourceDelta} else {$null}
        WebDeltaCrl = if ($RequireDelta) {$webDelta} else {$null}
        SourceCaCertificate = $sourceCert.File.FullName
        WebCaCertificate = $webCertPath
    }
}

function Test-CrlArtifact {
    param(
        [Parameter(Mandatory=$true)][string]$Path,
        [Parameter(Mandatory=$true)][System.Security.Cryptography.X509Certificates.X509Certificate2]$IssuerCertificate,
        [Parameter(Mandatory=$true)][string]$CAName,
        [switch]$ExpectDelta,
        [switch]$ExpectFreshestCrl
    )
    # certutil -dump는 사람이 읽을 구조/OID 증적을 제공하지만 암호학적 서명 검증은 하지 않습니다.
    $dump = Get-CertutilText -Arguments @('-dump',$Path)
    $hasDeltaIndicator = $dump -match '(?im)2\.5\.29\.27'
    $hasFreshest = $dump -match '(?im)2\.5\.29\.46'
    if ($ExpectDelta -and -not $hasDeltaIndicator) { throw "Delta CRL Indicator(2.5.29.27)가 없습니다: $Path" }
    if (-not $ExpectDelta -and $hasDeltaIndicator) { throw "Base CRL에 Delta CRL Indicator가 있습니다: $Path" }
    if ($ExpectFreshestCrl -and -not $hasFreshest) { throw "Base CRL에 Freshest CRL(2.5.29.46)이 없습니다: $Path" }

    $info = Get-CrlSignatureAndValidityInfo -CrlPath $Path -IssuerCertificate $IssuerCertificate
    if ($info.Issuer -notmatch ('(?i)(?:^|,\s*)CN=' + [regex]::Escape($CAName) + '(?:,|$)')) { throw "CRL Issuer 불일치: $($info.Issuer)" }
    $nowUtc = [DateTime]::UtcNow
    $clockSkew = [TimeSpan]::FromMinutes(5)
    if ($info.ThisUpdateUtc -gt $nowUtc.Add($clockSkew)) { throw "CRL ThisUpdate가 미래입니다: $($info.ThisUpdateUtc.ToString('o'))" }
    if ($info.NextUpdateUtc -le $nowUtc.Subtract($clockSkew)) { throw "CRL이 만료되었습니다: $($info.NextUpdateUtc.ToString('o'))" }
    if ($info.NextUpdateUtc -le $info.ThisUpdateUtc) { throw 'CRL NextUpdate가 ThisUpdate보다 늦지 않습니다.' }
    [pscustomobject]@{
        Path = $Path
        Type = if ($ExpectDelta) {'Delta'} else {'Base'}
        Length = (Get-Item -LiteralPath $Path).Length
        SHA256 = (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash
        Issuer = $info.Issuer
        Signature = 'VerifiedByCryptoAPI'
        ThisUpdateUtc = $info.ThisUpdateUtc.ToString('o')
        NextUpdateUtc = $info.NextUpdateUtc.ToString('o')
        HasDeltaIndicator = $hasDeltaIndicator
        HasFreshestCrl = $hasFreshest
    }
}

function Test-RootCaReadiness {
    param([switch]$ThrowOnFailure)
    $evidence = New-Object System.Collections.Generic.List[string]
    $details = [ordered]@{}
    $errorMessage = $null
    $tempFolder = Join-Path $env:TEMP ("ContosoPki-RootValidation-{0}" -f ([guid]::NewGuid().ToString('N')))
    try {
        Ensure-Directory -Path $tempFolder
        $active = Get-CaConfigurationName
        if ($active -ne $script:Config.RootCAName) { throw "활성 CA가 기대 Root CA와 다릅니다: $active" }
        $evidence.Add("ActiveCA=$active")
        $service = Get-Service CertSvc -ErrorAction Stop
        if ($service.Status -ne 'Running') { throw "CertSvc가 Running이 아닙니다: $($service.Status)" }
        $evidence.Add('CertSvc=Running')
        Wait-CertSvcRpc -CAName $script:Config.RootCAName
        $evidence.Add('CA-RPC=Ready')

        $site = Get-PkiSiteContext -ReadOnly
        $details.Site = $site
        if ($site.SiteState -ne 'Started') { throw "IIS 사이트가 Started가 아닙니다: $($site.SiteState)" }
        $effectiveObject = Get-WebConfigurationProperty -PSPath 'IIS:\' -Location $site.Location -Filter 'system.webServer/security/requestFiltering' -Name 'allowDoubleEscaping' -ErrorAction Stop
        $effective = if ($effectiveObject.PSObject.Properties['Value']) {[bool]$effectiveObject.Value} else {[bool]$effectiveObject}
        if (-not $effective) { throw "IIS /pki allowDoubleEscaping이 False입니다. Delta CRL의 '+'가 404.11로 차단될 수 있습니다." }
        $webConfigPath = Join-Path $site.PublishPhysicalPath 'web.config'
        if (-not (Test-Path -LiteralPath $webConfigPath)) { throw "폴더 범위 web.config가 없습니다: $webConfigPath" }
        $evidence.Add("IIS-Pki-AllowDoubleEscaping=True;$webConfigPath")

        $registryPath = "HKLM:\SYSTEM\CurrentControlSet\Services\CertSvc\Configuration\$($script:Config.RootCAName)"
        $registry = Get-ItemProperty -Path $registryPath -ErrorAction Stop
        $expectedCdp = "http://$($script:Config.RootPkiFqdn)/pki/%3%8%9.crl"
        $expectedAia = "http://$($script:Config.RootPkiFqdn)/pki/%1_%3%4.crt"
        if (@($registry.CRLPublicationURLs) -notcontains "6:$expectedCdp") { throw "Root HTTP CDP 레지스트리 값이 없습니다: $expectedCdp" }
        if (@($registry.CACertPublicationURLs) -notcontains "2:$expectedAia") { throw "Root HTTP AIA 레지스트리 값이 없습니다: $expectedAia" }
        foreach ($entry in @($registry.CRLPublicationURLs)+@($registry.CACertPublicationURLs)) {
            if ([string]$entry -match '<|href=|target=|class=') { throw "CDP/AIA 값에 HTML 조각이 포함되어 있습니다: $entry" }
        }
        $evidence.Add('CDP-AIA-Registry=ExpectedHttpEntriesPresent')

        $artifacts = Get-PublicationArtifacts -CAName $script:Config.RootCAName -RequireDelta:$script:Config.EnableRootDeltaCrl
        $details.Artifacts = $artifacts
        $activeCertificate = Get-ActiveCaCertificate -CAName $script:Config.RootCAName

        $downloadedCert = Join-Path $tempFolder (Split-Path $artifacts.WebCaCertificate -Leaf)
        $certUrl = "http://$($script:Config.RootPkiFqdn)/pki/$(Split-Path $artifacts.WebCaCertificate -Leaf)"
        $certHttp = Invoke-HttpPublicationCheck -Uri $certUrl -SiteContext $site -OutFile $downloadedCert
        $rootCert = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2 -ArgumentList $downloadedCert
        if ($rootCert.Thumbprint -ne $activeCertificate.Thumbprint) { throw "HTTP AIA 인증서 Thumbprint가 활성 Root CA와 다릅니다: http=$($rootCert.Thumbprint), active=$($activeCertificate.Thumbprint)" }
        if ($rootCert.Subject -ne $rootCert.Issuer) { throw 'HTTP AIA Root 인증서가 self-issued가 아닙니다.' }
        $rsa = [System.Security.Cryptography.X509Certificates.RSACertificateExtensions]::GetRSAPublicKey($rootCert)
        try { if ($null -eq $rsa -or $rsa.KeySize -ne 4096) { throw "Root CA 공개 키가 RSA 4096이 아닙니다." } } finally { if ($null -ne $rsa) { $rsa.Dispose() } }
        $bcSource = @($rootCert.Extensions | Where-Object { $_.Oid.Value -eq '2.5.29.19' } | Select-Object -First 1)
        if ($bcSource.Count -eq 0) { throw 'Root CA 인증서에 Basic Constraints가 없습니다.' }
        $bc = New-Object System.Security.Cryptography.X509Certificates.X509BasicConstraintsExtension
        $bc.CopyFrom($bcSource[0])
        if (-not $bc.CertificateAuthority) { throw 'Root CA 인증서가 CA=True가 아닙니다.' }
        $kuSource = @($rootCert.Extensions | Where-Object { $_.Oid.Value -eq '2.5.29.15' } | Select-Object -First 1)
        if ($kuSource.Count -eq 0) { throw 'Root CA 인증서에 Key Usage가 없습니다.' }
        $ku = New-Object System.Security.Cryptography.X509Certificates.X509KeyUsageExtension
        $ku.CopyFrom($kuSource[0])
        $requiredUsage = [System.Security.Cryptography.X509Certificates.X509KeyUsageFlags]::KeyCertSign -bor [System.Security.Cryptography.X509Certificates.X509KeyUsageFlags]::CrlSign
        if (($ku.KeyUsages -band $requiredUsage) -ne $requiredUsage) { throw 'Root CA 인증서에 Certificate Signing/CRL Signing이 모두 없습니다.' }
        Get-CertutilText -Arguments @('-dump',$downloadedCert) | Out-Null
        Get-CertutilText -Arguments @('-verify',$downloadedCert) | Out-Null
        $details.Certificate = [pscustomobject]@{Url=$certUrl;Http=$certHttp;Thumbprint=$rootCert.Thumbprint;Subject=$rootCert.Subject;NotAfter=$rootCert.NotAfter.ToString('o');KeySize=4096}
        $evidence.Add("RootAIA-HTTP=200;$certUrl")
        $evidence.Add("RootCertificate-Thumbprint=$($rootCert.Thumbprint)")

        $downloadedBase = Join-Path $tempFolder (Split-Path $artifacts.WebBaseCrl -Leaf)
        $baseUrl = "http://$($script:Config.RootPkiFqdn)/pki/$(Split-Path $artifacts.WebBaseCrl -Leaf)"
        $baseHttp = Invoke-HttpPublicationCheck -Uri $baseUrl -SiteContext $site -OutFile $downloadedBase
        $baseValidation = Test-CrlArtifact -Path $downloadedBase -IssuerCertificate $rootCert -CAName $script:Config.RootCAName -ExpectFreshestCrl:$script:Config.EnableRootDeltaCrl
        $details.BaseCrl = [pscustomobject]@{Url=$baseUrl;Http=$baseHttp;Validation=$baseValidation}
        $evidence.Add("BaseCRL-HTTP=200;$baseUrl")
        $evidence.Add("BaseCRL-Signature=VerifiedByCryptoAPI;NextUpdateUtc=$($baseValidation.NextUpdateUtc)")

        if ($script:Config.EnableRootDeltaCrl) {
            $downloadedDelta = Join-Path $tempFolder (Split-Path $artifacts.WebDeltaCrl -Leaf)
            $deltaUrl = "http://$($script:Config.RootPkiFqdn)/pki/$(Split-Path $artifacts.WebDeltaCrl -Leaf)"
            $deltaHttp = Invoke-HttpPublicationCheck -Uri $deltaUrl -SiteContext $site -OutFile $downloadedDelta
            $deltaValidation = Test-CrlArtifact -Path $downloadedDelta -IssuerCertificate $rootCert -CAName $script:Config.RootCAName -ExpectDelta
            $details.DeltaCrl = [pscustomobject]@{Url=$deltaUrl;Http=$deltaHttp;Validation=$deltaValidation}
            $evidence.Add("DeltaCRL-HTTP=200;$deltaUrl")
            $evidence.Add("DeltaCRL-Signature=VerifiedByCryptoAPI;NextUpdateUtc=$($deltaValidation.NextUpdateUtc)")
        }
        $rootCert.Dispose()
    } catch {
        $errorMessage = $_.Exception.Message
        $evidence.Add("ValidationError=$errorMessage")
    } finally {
        if (Test-Path -LiteralPath $tempFolder) { Remove-Item -LiteralPath $tempFolder -Recurse -Force -ErrorAction SilentlyContinue }
    }
    if ($errorMessage) {
        if ($ThrowOnFailure) { throw "Root CA 사전 검증 실패: $errorMessage" }
        return [pscustomobject]@{Passed=$false;Error=$errorMessage;Evidence=$evidence.ToArray();Details=[pscustomobject]$details}
    }
    return [pscustomobject]@{Passed=$true;Error=$null;Evidence=$evidence.ToArray();Details=[pscustomobject]$details}
}

function Get-CaColumnIndexSafe {
    param([Parameter(Mandatory=$true)]$View,[Parameter(Mandatory=$true)][string[]]$Names)
    foreach ($name in $Names) {
        try { return [pscustomobject]@{Name=$name;Index=$View.GetColumnIndex($false,$name)} } catch { }
    }
    throw "CA 데이터베이스 열을 찾지 못했습니다: $($Names -join ', ')"
}

function Get-CaRowsByDisposition {
    param([Parameter(Mandatory=$true)][string]$CaConfig,[Parameter(Mandatory=$true)][int]$Disposition)
    $view = $null; $rows = $null
    try {
        $view = New-Object -ComObject CertificateAuthority.View
        [void]$view.OpenConnection($CaConfig)
        $requestId = Get-CaColumnIndexSafe -View $view -Names @('RequestID')
        $dispositionColumn = Get-CaColumnIndexSafe -View $view -Names @('Request.Disposition','Disposition')
        $commonName = Get-CaColumnIndexSafe -View $view -Names @('Request.CommonName','CommonName')
        $rawRequest = Get-CaColumnIndexSafe -View $view -Names @('Request.RawRequest','RawRequest')
        $rawCertificate = Get-CaColumnIndexSafe -View $view -Names @('RawCertificate')
        $columns = @($requestId,$dispositionColumn,$commonName,$rawRequest,$rawCertificate)
        [void]$view.SetRestriction($dispositionColumn.Index,1,0,$Disposition)
        [void]$view.SetResultColumnCount($columns.Count)
        foreach ($column in $columns) { [void]$view.SetResultColumn($column.Index) }
        $rows = $view.OpenView()
        while ($rows.Next() -ne -1) {
            $enum = $rows.EnumCertViewColumn()
            $record = [ordered]@{}
            try {
                while ($enum.Next() -ne -1) {
                    $name = $enum.GetName()
                    $value = $null
                    if ($name -match 'RawRequest|RawCertificate') {
                        try { $value = $enum.GetValue(1) } catch { $value = $enum.GetValue(0) }
                    } else { $value = $enum.GetValue(0) }
                    $record[$name] = $value
                }
            } finally { if ($enum) { [void][Runtime.InteropServices.Marshal]::ReleaseComObject($enum) } }
            [pscustomobject]$record
        }
    } finally {
        if ($rows) { [void][Runtime.InteropServices.Marshal]::ReleaseComObject($rows) }
        if ($view) { [void][Runtime.InteropServices.Marshal]::ReleaseComObject($view) }
    }
}

function Get-RowValue {
    param([Parameter(Mandatory=$true)]$Row,[Parameter(Mandatory=$true)][string[]]$Names)
    foreach ($name in $Names) {
        $property = $Row.PSObject.Properties[$name]
        if ($null -ne $property) { return $property.Value }
    }
    return $null
}

function ConvertTo-CaDispositionNumber {
    param([Parameter(Mandatory=$false)][AllowNull()]$Value)
    if ($null -eq $Value) { throw 'CA DB Disposition 값이 없습니다.' }
    if ($Value -is [byte] -or $Value -is [sbyte] -or $Value -is [int16] -or $Value -is [uint16] -or $Value -is [int32] -or $Value -is [uint32] -or $Value -is [int64] -or $Value -is [uint64]) {
        try { return [Convert]::ToInt32($Value,[Globalization.CultureInfo]::InvariantCulture) }
        catch { throw "CA DB Disposition 숫자 범위가 잘못되었습니다: $Value" }
    }
    $text = ([string]$Value).Trim()
    if ([string]::IsNullOrWhiteSpace($text)) { throw 'CA DB Disposition 값이 비어 있습니다.' }
    $number = 0
    if ([int]::TryParse($text,[Globalization.NumberStyles]::Integer,[Globalization.CultureInfo]::InvariantCulture,[ref]$number)) { return $number }
    if ($text -match '(?i)0x(?<Hex>[0-9a-f]+)') {
        try { return [Convert]::ToInt32($Matches['Hex'],16) }
        catch { throw "CA DB Disposition 16진수 값을 해석할 수 없습니다: $text" }
    }
    if ($text -match '\((?<Decimal>[0-9]+)\)') {
        if ([int]::TryParse($Matches['Decimal'],[Globalization.NumberStyles]::Integer,[Globalization.CultureInfo]::InvariantCulture,[ref]$number)) { return $number }
    }
    throw "CA DB Disposition 값을 해석할 수 없습니다: $text"
}

function Write-CaBinaryValue {
    param([Parameter(Mandatory=$true)]$Value,[Parameter(Mandatory=$true)][string]$Path)
    if ($Value -is [byte[]]) { [IO.File]::WriteAllBytes($Path,$Value); return }
    $base64 = ([string]$Value) -replace '-----BEGIN[^-]+-----','' -replace '-----END[^-]+-----','' -replace '\s',''
    [IO.File]::WriteAllBytes($Path,[Convert]::FromBase64String($base64))
}

function Get-CertificatePublicKeyId {
    param([Parameter(Mandatory=$true)][string]$Path)
    $cert = New-Object -TypeName System.Security.Cryptography.X509Certificates.X509Certificate2 -ArgumentList $Path
    $skiSource = @($cert.Extensions | Where-Object { $_.Oid.Value -eq '2.5.29.14' } | Select-Object -First 1)
    if ($skiSource.Count -gt 0) {
        $ski = New-Object System.Security.Cryptography.X509Certificates.X509SubjectKeyIdentifierExtension
        $ski.CopyFrom($skiSource[0])
        return $ski.SubjectKeyIdentifier.Replace(' ','').ToLowerInvariant()
    }
    $sha1 = [Security.Cryptography.SHA1]::Create()
    try { return (($sha1.ComputeHash($cert.GetPublicKey()) | ForEach-Object { $_.ToString('x2') }) -join '') }
    finally { $sha1.Dispose() }
}

function Find-CaDuplicateRequest {
    param([Parameter(Mandatory=$true)][string]$RequestPath,[Parameter(Mandatory=$true)][string]$PublicKeyId)
    $caConfig = "$($script:Config.RootHost)\$($script:Config.RootCAName)"
    $tempFolder = Join-Path $env:TEMP ("ContosoPki-DuplicateScan-{0}" -f ([guid]::NewGuid().ToString('N')))
    Ensure-Directory -Path $tempFolder
    $matches = New-Object System.Collections.Generic.List[object]
    try {
        foreach ($disposition in @(9,20)) {
            foreach ($row in @(Get-CaRowsByDisposition -CaConfig $caConfig -Disposition $disposition)) {
                $requestId = [string](Get-RowValue -Row $row -Names @('RequestID'))
                $commonName = [string](Get-RowValue -Row $row -Names @('Request.CommonName','CommonName'))
                $sameName = $commonName -eq $script:Config.IssuingCAName
                $sameKey = $false
                try {
                    if ($disposition -eq 20) {
                        $raw = Get-RowValue -Row $row -Names @('RawCertificate')
                        if ($null -ne $raw) {
                            $path = Join-Path $tempFolder ("issued-{0}.cer" -f $requestId)
                            Write-CaBinaryValue -Value $raw -Path $path
                            $sameKey = (Get-CertificatePublicKeyId -Path $path) -eq $PublicKeyId
                        }
                    } else {
                        $raw = Get-RowValue -Row $row -Names @('Request.RawRequest','RawRequest')
                        if ($null -ne $raw) {
                            $path = Join-Path $tempFolder ("pending-{0}.req" -f $requestId)
                            Write-CaBinaryValue -Value $raw -Path $path
                            $sameKey = (Get-RequestPublicKeyId -Path $path) -eq $PublicKeyId
                        }
                    }
                } catch { throw "CA DB RequestID=$requestId 공개 키 비교 실패: $($_.Exception.Message)" }
                if ($sameName -or $sameKey) {
                    $matches.Add([pscustomobject]@{
                        RequestID   = $requestId
                        Disposition = if ($disposition -eq 20) { 'Issued' } else { 'Pending' }
                        CommonName  = $commonName
                        SameName    = $sameName
                        SameKey     = $sameKey
                    })
                }
            }
        }
    } finally {
        if (Test-Path -LiteralPath $tempFolder) { Remove-Item -LiteralPath $tempFolder -Recurse -Force -ErrorAction SilentlyContinue }
    }
    return $matches.ToArray()
}

function Test-IssuedSubordinateCertificate {
    param([Parameter(Mandatory=$true)][string]$Path,[Parameter(Mandatory=$true)][string]$RequestPublicKeyId)
    if (-not (Test-Path -LiteralPath $Path) -or (Get-Item -LiteralPath $Path).Length -le 0) { throw "발급 인증서가 없습니다: $Path" }
    $cert = New-Object -TypeName System.Security.Cryptography.X509Certificates.X509Certificate2 -ArgumentList $Path
    if ($cert.Subject -notmatch ('(?i)CN=' + [regex]::Escape($script:Config.IssuingCAName) + '(?:,|$)')) { throw "발급 인증서 Subject 불일치: $($cert.Subject)" }
    if ($cert.Issuer -notmatch ('(?i)CN=' + [regex]::Escape($script:Config.RootCAName) + '(?:,|$)')) { throw "발급 인증서 Issuer 불일치: $($cert.Issuer)" }
    $bcSource = @($cert.Extensions | Where-Object { $_.Oid.Value -eq '2.5.29.19' } | Select-Object -First 1)
    if ($bcSource.Count -eq 0) { throw '발급 인증서 Basic Constraints가 없습니다.' }
    $bc = New-Object System.Security.Cryptography.X509Certificates.X509BasicConstraintsExtension
    $bc.CopyFrom($bcSource[0])
    if (-not $bc.CertificateAuthority) { throw '발급 인증서가 CA=True가 아닙니다.' }
    $kuSource = @($cert.Extensions | Where-Object { $_.Oid.Value -eq '2.5.29.15' } | Select-Object -First 1)
    if ($kuSource.Count -eq 0) { throw '발급 인증서 Key Usage가 없습니다.' }
    $ku = New-Object System.Security.Cryptography.X509Certificates.X509KeyUsageExtension
    $ku.CopyFrom($kuSource[0])
    $required = [System.Security.Cryptography.X509Certificates.X509KeyUsageFlags]::KeyCertSign -bor [System.Security.Cryptography.X509Certificates.X509KeyUsageFlags]::CrlSign
    if (($ku.KeyUsages -band $required) -ne $required) { throw '발급 인증서에 Certificate Signing/CRL Signing이 모두 없습니다.' }
    if (@($cert.Extensions | Where-Object { $_.Oid.Value -eq '2.5.29.31' }).Count -eq 0) { throw '발급 인증서에 CDP 확장이 없습니다.' }
    if (@($cert.Extensions | Where-Object { $_.Oid.Value -eq '1.3.6.1.5.5.7.1.1' }).Count -eq 0) { throw '발급 인증서에 AIA 확장이 없습니다.' }
    $certificateKeyId = Get-CertificatePublicKeyId -Path $Path
    if ($certificateKeyId -ne $RequestPublicKeyId) { throw "발급 인증서 공개 키가 요청과 다릅니다. request=$RequestPublicKeyId cert=$certificateKeyId" }
    Get-CertutilText -Arguments @('-verify','-urlfetch',$Path) | Out-Null
    return [pscustomobject]@{
        Path        = $Path
        Subject     = $cert.Subject
        Issuer      = $cert.Issuer
        Serial      = $cert.SerialNumber
        Thumbprint  = $cert.Thumbprint
        NotBefore   = $cert.NotBefore.ToString('o')
        NotAfter    = $cert.NotAfter.ToString('o')
        PublicKeyId = $certificateKeyId
        CDP         = 'Present'
        AIA         = 'Present'
        ChainVerify = 'certutil -verify -urlfetch PASS'
    }
}

function Ensure-PkiWebPublication {
    param([Parameter(Mandatory=$true)][string]$CAName, [Parameter(Mandatory=$true)][string]$PkiFqdn, [Parameter(Mandatory=$true)][string]$TaskSuffix)
    <#
      WHY / FAILURE PHENOMENA:
        certutil -crl 성공은 로컬 CertEnroll 생성만 뜻합니다. 다음 네 경계를 독립 검증합니다.
        1) CertSvc RPC, 2) 로컬 Base/Delta CRL, 3) IIS 물리 파일, 4) DNS 이름을 통한 HTTP 200.
        Delta CRL의 '+'가 IIS 404.11로 차단되면 클라이언트는 CRYPT_E_REVOCATION_OFFLINE을
        경험할 수 있으므로 /pki 물리 폴더 web.config에만 allowDoubleEscaping=true를 적용합니다.
    #>
    Ensure-WindowsFeature -Name 'Web-Server'
    Ensure-Directory -Path $script:Config.WebPublishRoot
    $site = Get-PkiSiteContext
    if ($site.SiteState -ne 'Started') { Start-Website -Name $site.SiteName }
    $webConfig = Ensure-PkiFolderWebConfig -SiteContext $site
    foreach ($mime in @(
        @{Ext='.crl';Type='application/pkix-crl'},
        @{Ext='.crt';Type='application/x-x509-ca-cert'},
        @{Ext='.cer';Type='application/pkix-cert'}
    )) { Ensure-IisMimeMap -Location $site.Location -Extension $mime.Ext -MimeType $mime.Type }

    $certEnroll = ConvertTo-NormalizedFullPath -Path (Join-Path $env:SystemRoot 'System32\CertSrv\CertEnroll')
    Ensure-Directory -Path $certEnroll
    $scriptFolder = Join-Path $script:Config.ProgramDataRoot 'Scripts'
    Ensure-Directory -Path $scriptFolder
    $syncScript = Join-Path $scriptFolder ("Sync-{0}-Publication.ps1" -f $TaskSuffix)
    $syncContent = @"
# Auto-generated by Contoso PKI Launcher v$($script:Version).
# Copy through a temporary file so IIS clients never observe a partially written CRL/certificate.
`$ErrorActionPreference = 'Stop'
`$source = '$certEnroll'
`$destination = '$($script:Config.WebPublishRoot)'
if (-not (Test-Path -LiteralPath `$destination)) { New-Item -ItemType Directory -Path `$destination -Force | Out-Null }
Get-ChildItem -LiteralPath `$source -File | Where-Object { `$_.Extension -in '.crl','.crt','.cer' } | ForEach-Object {
    `$target = Join-Path `$destination `$_.Name
    `$staging = "`$target.tmp-`$PID"
    Copy-Item -LiteralPath `$_.FullName -Destination `$staging -Force
    if ((Get-FileHash -LiteralPath `$_.FullName -Algorithm SHA256).Hash -ne (Get-FileHash -LiteralPath `$staging -Algorithm SHA256).Hash) {
        Remove-Item -LiteralPath `$staging -Force -ErrorAction SilentlyContinue
        throw "Publication copy hash mismatch: `$(`$_.FullName)"
    }
    Move-Item -LiteralPath `$staging -Destination `$target -Force
}
"@
    [IO.File]::WriteAllText($syncScript,$syncContent,(New-Object Text.UTF8Encoding($true)))
    Add-ResourceRecord -Type 'File' -Name $syncScript -Args $syncScript

    $taskName = "ContosoPkiDemo-Sync-$TaskSuffix"
    $action = New-ScheduledTaskAction -Execute 'PowerShell.exe' -Argument ("-NoProfile -NonInteractive -ExecutionPolicy Bypass -File `"{0}`"" -f $syncScript)
    $trigger = New-ScheduledTaskTrigger -Once -At ((Get-Date).AddMinutes(1)) -RepetitionInterval (New-TimeSpan -Minutes 5) -RepetitionDuration (New-TimeSpan -Days 3650)
    Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger -User 'SYSTEM' -RunLevel Highest -Force | Out-Null
    Add-ResourceRecord -Type 'ScheduledTask' -Name $taskName -Args $taskName

    # Base/Delta CRL을 새로 발행한 뒤 CertEnroll의 현재 파일을 게시합니다.
    Invoke-Native -FilePath 'certutil.exe' -Arguments @('-crl') | Out-Null
    Wait-CertSvcRpc -CAName $CAName

    # AD CS가 표준 %1_%3%4 이름의 CA 인증서를 아직 내보내지 않았다면 동일 패턴으로 생성합니다.
    $activeCertificate = Get-ActiveCaCertificate -CAName $CAName
    try { $sourceCertificate = Get-PublishedCaCertificateFile -Folder $certEnroll -CAName $CAName -ExpectedThumbprint $activeCertificate.Thumbprint }
    catch {
        $exportName = ("{0}.{1}_{2}.crt" -f $env:COMPUTERNAME,$script:Config.DomainFqdn,$CAName)
        $exportPath = Join-Path $certEnroll $exportName
        Invoke-Native -FilePath 'certutil.exe' -Arguments @('-ca.cert',$exportPath) | Out-Null
        $sourceCertificate = Get-PublishedCaCertificateFile -Folder $certEnroll -CAName $CAName -ExpectedThumbprint $activeCertificate.Thumbprint
    }

    & PowerShell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File $syncScript
    if ($LASTEXITCODE -ne 0) { throw "게시 동기화 스크립트 실행 실패: exit=$LASTEXITCODE" }

    $artifacts = Get-PublicationArtifacts -CAName $CAName -RequireDelta:$script:Config.EnableRootDeltaCrl
    foreach ($pair in @(
        @($artifacts.SourceBaseCrl,$artifacts.WebBaseCrl),
        @($artifacts.SourceCaCertificate,$artifacts.WebCaCertificate),
        @($artifacts.SourceDeltaCrl,$artifacts.WebDeltaCrl)
    )) {
        if (-not $pair[0]) { continue }
        $sourceHash = (Get-FileHash -LiteralPath $pair[0] -Algorithm SHA256).Hash
        $webHash = (Get-FileHash -LiteralPath $pair[1] -Algorithm SHA256).Hash
        if ($sourceHash -ne $webHash) { throw "CertEnroll/IIS 게시 파일 SHA-256 불일치: source=$($pair[0]), web=$($pair[1])" }
    }

    $checks = New-Object System.Collections.Generic.List[object]
    foreach ($path in @($artifacts.WebBaseCrl,$artifacts.WebDeltaCrl,$artifacts.WebCaCertificate)) {
        if (-not $path) { continue }
        $url = "http://$PkiFqdn/pki/$(Split-Path $path -Leaf)"
        $check = Invoke-HttpPublicationCheck -Uri $url -SiteContext $site
        $checks.Add($check)
        Write-Log PASS "HTTP 200: $url; length=$($check.Length); sha256=$($check.SHA256)"
        Add-ResourceRecord -Type 'External' -Name $url -Args $url
    }

    [pscustomobject]@{
        Site=$site
        WebConfig=$webConfig
        CertEnroll=$certEnroll
        SyncScript=$syncScript
        ScheduledTask=$taskName
        Artifacts=$artifacts
        # Windows PowerShell 5.1 can throw Argument types do not match for @($genericList).
        HttpChecks=$checks.ToArray()
    }
}

function Set-CaCrlPolicy {
    param([Parameter(Mandatory=$true)][string]$CAName)
    <#
      Base CRL은 전체 해지 목록, Delta CRL은 Base 이후 변경분입니다.
      Overlap은 배포 지연/캐시 교체 중에도 이전 CRL이 유효하도록 하는 안전 여유입니다.
    #>
    $path = "HKLM:\SYSTEM\CurrentControlSet\Services\CertSvc\Configuration\$CAName"
    $before = Get-ItemProperty -Path $path -ErrorAction Stop
    New-ItemProperty -Path $path -Name 'CRLPeriod' -PropertyType String -Value 'Days' -Force | Out-Null
    New-ItemProperty -Path $path -Name 'CRLPeriodUnits' -PropertyType DWord -Value ([int]$script:Config.RootBaseCrlDays) -Force | Out-Null
    New-ItemProperty -Path $path -Name 'CRLOverlapPeriod' -PropertyType String -Value 'Hours' -Force | Out-Null
    New-ItemProperty -Path $path -Name 'CRLOverlapUnits' -PropertyType DWord -Value ([int]$script:Config.CrlOverlapHours) -Force | Out-Null
    if ($script:Config.EnableRootDeltaCrl) {
        New-ItemProperty -Path $path -Name 'CRLDeltaPeriod' -PropertyType String -Value 'Hours' -Force | Out-Null
        New-ItemProperty -Path $path -Name 'CRLDeltaPeriodUnits' -PropertyType DWord -Value ([int]$script:Config.RootDeltaCrlHours) -Force | Out-Null
    } else {
        New-ItemProperty -Path $path -Name 'CRLDeltaPeriodUnits' -PropertyType DWord -Value 0 -Force | Out-Null
    }
    $after = Get-ItemProperty -Path $path -ErrorAction Stop
    if ([int]$after.CRLPeriodUnits -ne [int]$script:Config.RootBaseCrlDays -or [string]$after.CRLPeriod -ne 'Days') { throw 'Base CRL 기간 레지스트리 검증 실패' }
    if ($script:Config.EnableRootDeltaCrl -and ([int]$after.CRLDeltaPeriodUnits -ne [int]$script:Config.RootDeltaCrlHours -or [string]$after.CRLDeltaPeriod -ne 'Hours')) { throw 'Delta CRL 기간 레지스트리 검증 실패' }
    [pscustomobject]@{
        Before=[pscustomobject]@{CRLPeriod=(Get-ObjectPropertyValue $before 'CRLPeriod');CRLPeriodUnits=(Get-ObjectPropertyValue $before 'CRLPeriodUnits');CRLDeltaPeriod=(Get-ObjectPropertyValue $before 'CRLDeltaPeriod');CRLDeltaPeriodUnits=(Get-ObjectPropertyValue $before 'CRLDeltaPeriodUnits');CRLOverlapPeriod=(Get-ObjectPropertyValue $before 'CRLOverlapPeriod');CRLOverlapUnits=(Get-ObjectPropertyValue $before 'CRLOverlapUnits')}
        After=[pscustomobject]@{CRLPeriod=$after.CRLPeriod;CRLPeriodUnits=$after.CRLPeriodUnits;CRLDeltaPeriod=$after.CRLDeltaPeriod;CRLDeltaPeriodUnits=$after.CRLDeltaPeriodUnits;CRLOverlapPeriod=$after.CRLOverlapPeriod;CRLOverlapUnits=$after.CRLOverlapUnits}
    }
}

function Set-CaPublicationRegistry {
    param([string]$CAName,[string]$PkiFqdn)
    <#
      CDP는 CRL 검색 위치, AIA는 발급 CA 인증서 검색 위치입니다.
      CertEnroll 경로는 %windir% 문자열 대신 현재 서버의 절대 C:\Windows\... 경로를 기록합니다.
      HTTP 값에는 HTML/링크 조각을 절대 넣지 않으며 REG_MULTI_SZ 요소를 각각 검증합니다.
    #>
    $regPath = "SYSTEM\CurrentControlSet\Services\CertSvc\Configuration\$CAName"
    $base = [Microsoft.Win32.RegistryKey]::OpenBaseKey([Microsoft.Win32.RegistryHive]::LocalMachine,[Microsoft.Win32.RegistryView]::Registry64)
    $key = $base.OpenSubKey($regPath,$true)
    if ($null -eq $key) { throw "CA 레지스트리 경로를 열 수 없습니다: HKLM:\$regPath" }
    $certEnroll = ConvertTo-NormalizedFullPath -Path (Join-Path $env:SystemRoot 'System32\CertSrv\CertEnroll')
    $beforeCrl = @($key.GetValue('CRLPublicationURLs',$null,[Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames))
    $beforeAia = @($key.GetValue('CACertPublicationURLs',$null,[Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames))
    try {
        [string[]]$crlUrls = @(
            "65:$certEnroll\%3%8%9.crl",
            '79:ldap:///CN=%7%8,CN=%2,CN=CDP,CN=Public Key Services,CN=Services,%6%10',
            "6:http://$PkiFqdn/pki/%3%8%9.crl"
        )
        # Menu 120C가 추가한 32:<OCSP URL>은 Menu 70 강제 재실행 시에도 보존합니다.
        [string[]]$preservedOcspUrls = @($beforeAia | Where-Object { [string]$_ -match '^32:https?://' })
        [string[]]$aiaUrls = @(
            "1:$certEnroll\%1_%3%4.crt",
            '3:ldap:///CN=%7,CN=AIA,CN=Public Key Services,CN=Services,%6%11',
            "2:http://$PkiFqdn/pki/%1_%3%4.crt"
        ) + @($preservedOcspUrls)
        $key.SetValue('CRLPublicationURLs',$crlUrls,[Microsoft.Win32.RegistryValueKind]::MultiString)
        $key.SetValue('CACertPublicationURLs',$aiaUrls,[Microsoft.Win32.RegistryValueKind]::MultiString)
    } finally { $key.Close(); $base.Close() }

    Restart-Service CertSvc -Force
    Wait-CertSvcRpc -CAName $CAName
    $verify = Get-ItemProperty -Path ("HKLM:\SYSTEM\CurrentControlSet\Services\CertSvc\Configuration\$CAName")
    if (@($verify.CRLPublicationURLs).Count -ne 3 -or @($verify.CACertPublicationURLs).Count -ne (3 + @($preservedOcspUrls).Count)) { throw 'CDP/AIA REG_MULTI_SZ 요소 수 검증 실패' }
    foreach ($entry in @($verify.CRLPublicationURLs)+@($verify.CACertPublicationURLs)) {
        if ([string]$entry -match '<|href=|target=|class=') { throw "CDP/AIA 값에 HTML 조각이 포함됨: $entry" }
    }
    [pscustomobject]@{Before=[pscustomobject]@{CRL=@($beforeCrl);AIA=@($beforeAia)};After=[pscustomobject]@{CRL=@($verify.CRLPublicationURLs);AIA=@($verify.CACertPublicationURLs)};CertEnroll=$certEnroll}
}

# -----------------------------------------------------------------------------
# Phase implementations
# -----------------------------------------------------------------------------
function Invoke-Phase00 {
    if (-not (Test-IsAdministrator)) { throw '관리자 권한 PowerShell이 필요합니다.' }
    $role = Get-HostRole
    if ($role -eq 'UNKNOWN') { throw "정의되지 않은 호스트입니다: $hostName" }
    $cs = Get-CimInstance Win32_ComputerSystem
    if (-not $cs.PartOfDomain) { throw '서버가 Active Directory 도메인에 가입되어 있지 않습니다.' }
    if ([string]$cs.Domain -ine $script:Config.DomainFqdn) { throw "현재 AD 도메인과 -DomainFqdn이 다릅니다: actual=$($cs.Domain); expected=$($script:Config.DomainFqdn)" }
    if ($role -in @('ROOT','ISSUING') -and [int]$cs.DomainRole -notin @(4,5)) { throw "$role 서버는 Domain Controller여야 합니다. Win32_ComputerSystem.DomainRole=$($cs.DomainRole)" }
    if ($role -eq 'MEMBER' -and [int]$cs.DomainRole -ne 3) { throw "MEMBER 서버는 Domain-joined Member Server여야 합니다. Win32_ComputerSystem.DomainRole=$($cs.DomainRole)" }
    if ($role -in @('ROOT','ISSUING')) {
        Import-Module ActiveDirectory -ErrorAction Stop
        $domainControllers = @(Get-ADDomainController -Filter * -ErrorAction Stop | Select-Object -ExpandProperty HostName -Unique)
        if ($domainControllers.Count -lt 2) { throw "사전 요구 사항 불충족: 도메인 컨트롤러가 2대 이상 필요합니다. discovered=$($domainControllers.Count)" }
        Write-Log PASS "도메인 컨트롤러 2대 이상 확인: $($domainControllers -join ', ')"
    }
    foreach ($name in @($script:Config.RootHost,$script:Config.IssuingHost,$script:Config.MemberHost)) {
        try { [Net.Dns]::GetHostEntry($name) | Out-Null } catch { throw "DNS 이름 해석 실패: $name" }
    }
    $w32 = Get-Service W32Time -ErrorAction SilentlyContinue
    if ($null -eq $w32 -or $w32.Status -ne 'Running') { Write-Log WARN 'Windows Time 서비스가 실행 중이 아닙니다. 인증서 유효 기간/Kerberos 문제를 점검하십시오.' }
    Write-Log PASS "권한, 3대 역할, AD 도메인($($script:Config.DomainFqdn)), DNS 기본 점검 완료. AD Site 구분은 요구하지 않습니다."
}

function Get-DnsAliasName {
    param([Parameter(Mandatory=$true)][string]$Fqdn)
    return ($Fqdn -replace ("\.{0}$" -f [regex]::Escape($script:Config.DomainFqdn)),'')
}

function Ensure-DnsCNameExact {
    param([Parameter(Mandatory=$true)][string]$Fqdn,[Parameter(Mandatory=$true)][string]$TargetHost)
    Import-Module DnsServer
    $alias = Get-DnsAliasName -Fqdn $Fqdn
    $target = "$TargetHost.$($script:Config.DomainFqdn)."
    $existing = @(Get-DnsServerResourceRecord -ZoneName $script:Config.DomainFqdn -Name $alias -RRType CName -ErrorAction SilentlyContinue)
    if ($existing.Count -gt 1) { throw "DNS CNAME이 둘 이상입니다: $Fqdn" }
    if ($existing.Count -eq 1) {
        $actual = [string]$existing[0].RecordData.HostNameAlias
        if ($actual.TrimEnd('.').ToLowerInvariant() -ne $target.TrimEnd('.').ToLowerInvariant()) { throw "기존 DNS CNAME 대상 불일치: $Fqdn -> $actual (expected $target). 자동 덮어쓰지 않습니다." }
    } else {
        Add-DnsServerResourceRecordCName -ZoneName $script:Config.DomainFqdn -Name $alias -HostNameAlias $target -TimeToLive 00:05:00 | Out-Null
    }
    Add-ResourceRecord -Type 'DnsCName' -Name $Fqdn -Args $target
    Write-Log PASS "DNS CNAME: $Fqdn -> $target"
}

function Remove-DnsCNameExact {
    param([Parameter(Mandatory=$true)][string]$Fqdn,[Parameter(Mandatory=$true)][string]$TargetHost)
    Import-Module DnsServer -ErrorAction Stop
    $alias = Get-DnsAliasName -Fqdn $Fqdn
    $expected = "$TargetHost.$($script:Config.DomainFqdn)."
    $records = @(Get-DnsServerResourceRecord -ZoneName $script:Config.DomainFqdn -Name $alias -RRType CName -ErrorAction SilentlyContinue)
    foreach ($record in $records) {
        $actual = [string]$record.RecordData.HostNameAlias
        if ($actual.TrimEnd('.').ToLowerInvariant() -eq $expected.TrimEnd('.').ToLowerInvariant()) {
            Remove-DnsServerResourceRecord -ZoneName $script:Config.DomainFqdn -InputObject $record -Force
            Write-Log PASS "DNS CNAME 제거: $Fqdn -> $actual"
        } else { throw "안전 중단: DNS $Fqdn 대상이 예상값과 다릅니다. actual=$actual expected=$expected" }
    }
}

function Invoke-Phase10 {
    Ensure-DnsCNameExact -Fqdn $script:Config.RootPkiFqdn -TargetHost $script:Config.RootHost
    Ensure-DnsCNameExact -Fqdn $script:Config.IssuingPkiFqdn -TargetHost $script:Config.IssuingHost
    Ensure-DnsCNameExact -Fqdn $script:Config.MemberWebFqdn -TargetHost $script:Config.MemberHost
    Clear-DnsClientCache
    foreach ($fqdn in @($script:Config.RootPkiFqdn,$script:Config.IssuingPkiFqdn,$script:Config.MemberWebFqdn)) { Resolve-DnsName $fqdn -ErrorAction Stop | Out-Null }
    Write-Log PASS 'PKI/Member DNS CNAME 생성 및 정확한 대상 검증 완료'
}

function Invoke-Phase20 {
    $snapshot = New-RecoverySnapshot -Reason 'Before-InstallEnterpriseRootCA-UniqueCngKey' 
    $active = Get-CaConfigurationName
    if ($active) {
        if ($active -ne $script:Config.RootCAName) { throw "다른 CA가 이미 구성되어 있습니다: $active" }
        Wait-CertSvcRpc -CAName $script:Config.RootCAName
        Write-Log WARN '대상 Root CA가 이미 정상 구성되어 있으므로 활성 CA 개인 키를 삭제하거나 재설치하지 않습니다.'
        return
    }

    Ensure-WindowsFeature -Name 'ADCS-Cert-Authority'
    Import-Module ADCSDeployment

    $service = Get-Service CertSvc -ErrorAction SilentlyContinue
    if ($service -and $service.Status -ne 'Stopped') { Stop-Service CertSvc -Force -ErrorAction Stop }

    $archiveDirectory = Join-Path $snapshot 'Deleted-RootCa-Certificates'
    $removedCertificates = @(Remove-LocalMachineCaCertificatesExact -CaName $script:Config.RootCAName -ArchiveDirectory $archiveDirectory)
    $removedContainers = New-Object System.Collections.Generic.List[string]

    # v2.3.5 기본 동작으로 생성된 CACommonName과 동일한 기존 컨테이너를 정확히 삭제합니다.
    if (Remove-CngMachineKeyExact -Name $script:Config.RootCAName) { $removedContainers.Add($script:Config.RootCAName) }

    # 이전 v2.3.6 Menu 20 실패가 남긴 Launcher 소유 컨테이너도 정확한 State 기록을 근거로 삭제합니다.
    $staleOwnedContainers = @($script:State.Resources | Where-Object {
        (Get-ObjectPropertyValue $_ 'Type') -eq 'CngKeyContainer' -and
        ([string](Get-ObjectPropertyValue $_ 'Name')).StartsWith("$($script:Config.RootCAName)-$($script:Config.RootKeyContainerTag)-",[StringComparison]::Ordinal)
    } | ForEach-Object {[string](Get-ObjectPropertyValue $_ 'Name')} | Select-Object -Unique)
    foreach ($staleName in $staleOwnedContainers) {
        if (Remove-CngMachineKeyExact -Name $staleName) { $removedContainers.Add($staleName) }
    }

    $newContainerName = New-UniqueRootCngContainerName
    $newCertificate = New-RootCaCertificateForCngContainer `
        -CaName $script:Config.RootCAName `
        -KeyContainerName $newContainerName `
        -ValidityYears $script:Config.RootValidityYears
    $newThumbprint = $newCertificate.Thumbprint

    # CertificateID parameter set을 사용하면 CA 이름은 인증서 Subject CN을 유지하면서
    # 개인 키는 위에서 만든 고유 CNG 컨테이너에 그대로 둘 수 있습니다.
    Install-AdcsCertificationAuthority `
        -CAType EnterpriseRootCA `
        -CertificateID $newThumbprint `
        -Force | Out-Null

    $configured = Get-CaConfigurationName
    if ($configured -cne $script:Config.RootCAName) { throw "설치 후 활성 CA 이름 불일치: actual=$configured, expected=$($script:Config.RootCAName)" }
    Add-ResourceRecord -Type 'CertificationAuthority' -Name $script:Config.RootCAName -Args "EnterpriseRootCA;CngKeyContainer=$newContainerName"
    Wait-CertSvcRpc -CAName $script:Config.RootCAName
    Assert-RootCaUsesCngContainer -Thumbprint $newThumbprint -ExpectedContainerName $newContainerName

    $evidencePath = Write-PhaseEvidenceFile -PhaseId '20' -Name 'Unique-CNG-Key-Container' -Data ([ordered]@{
        ActiveCA=$configured
        Provider=$script:Config.RootKeyProvider
        DeletedLegacyContainers=$removedContainers.ToArray()
        ArchivedAndRemovedCertificateThumbprints=@($removedCertificates)
        NewKeyContainer=$newContainerName
        NewCertificateThumbprint=$newThumbprint
        KeyLength=4096
        HashAlgorithm='SHA256'
        Snapshot=$snapshot
        Verification='PASS'
    })
    Write-Log PASS "Enterprise Root CA 설치 완료: $($script:Config.RootCAName); CNG=$newContainerName; Evidence=$evidencePath"
}

function Invoke-Phase30 {
    <#
      MENU 30 TRANSACTION MODEL
      -------------------------
      - Root CA/개인 키는 재설치·삭제하지 않습니다.
      - 변경 전 스냅샷을 만들고 단계마다 State StageResults에 즉시 기록합니다.
      - 실패해도 성공한 단계와 실제 IIS substatus를 보존합니다.
      - 마지막 read-only 검증이 Base/Delta CRL, AIA 인증서, HTTP, 서명을 모두 통과해야
        Phase 30의 기술 완료가 허용됩니다.
    #>
    $currentStage = 'RecoverySnapshot'
    try {
        Set-PhaseStageResult -PhaseId '30' -Stage $currentStage -Status 'Started' -Message 'Menu 30 변경 전 복구 스냅샷 시작'
        $snapshot = New-RecoverySnapshot -Reason 'Before-ConfigureRootPublication-v2310'
        Set-PhaseStageResult -PhaseId '30' -Stage $currentStage -Status 'Passed' -Message $snapshot -Evidence @("Snapshot=$snapshot")

        $currentStage = 'RootCaIdentity'
        Set-PhaseStageResult -PhaseId '30' -Stage $currentStage -Status 'Started' -Message '활성 Root CA와 CertSvc/RPC 확인'
        $active = Get-CaConfigurationName
        if ($active -ne $script:Config.RootCAName) { throw "현재 CA '$active'가 기대 Root CA와 다릅니다." }
        $activeCertificate = Get-ActiveCaCertificate -CAName $script:Config.RootCAName
        Wait-CertSvcRpc -CAName $script:Config.RootCAName
        Set-PhaseStageResult -PhaseId '30' -Stage $currentStage -Status 'Passed' -Message '기존 Root CA와 개인 키를 보존합니다.' -Evidence @("ActiveCA=$active","Thumbprint=$($activeCertificate.Thumbprint)")

        $currentStage = 'CrlPolicy'
        Set-PhaseStageResult -PhaseId '30' -Stage $currentStage -Status 'Started' -Message 'Base/Delta/Overlap CRL 기간 구성'
        $crlPolicy = Set-CaCrlPolicy -CAName $script:Config.RootCAName
        Set-PhaseStageResult -PhaseId '30' -Stage $currentStage -Status 'Passed' -Message 'CRL 기간 레지스트리 검증 완료' -Evidence @("BaseDays=$($script:Config.RootBaseCrlDays)","DeltaHours=$($script:Config.RootDeltaCrlHours)","OverlapHours=$($script:Config.CrlOverlapHours)")

        $currentStage = 'CdpAiaRegistry'
        Set-PhaseStageResult -PhaseId '30' -Stage $currentStage -Status 'Started' -Message '절대 CertEnroll/LDAP/HTTP CDP-AIA 구성'
        $publicationRegistry = Set-CaPublicationRegistry -CAName $script:Config.RootCAName -PkiFqdn $script:Config.RootPkiFqdn
        Set-PhaseStageResult -PhaseId '30' -Stage $currentStage -Status 'Passed' -Message 'CertSvc 재시작 및 RPC 재연결 완료' -Evidence @("CertEnroll=$($publicationRegistry.CertEnroll)")

        $currentStage = 'IisAndPublication'
        Set-PhaseStageResult -PhaseId '30' -Stage $currentStage -Status 'Started' -Message 'web.config, MIME, Base/Delta CRL, AIA, 자동 동기화, HTTP 검증'
        $publication = Ensure-PkiWebPublication -CAName $script:Config.RootCAName -PkiFqdn $script:Config.RootPkiFqdn -TaskSuffix 'Root'
        Set-PhaseStageResult -PhaseId '30' -Stage $currentStage -Status 'Passed' -Message 'Base/Delta CRL 및 Root CA 인증서 HTTP 200' -Evidence @($publication.HttpChecks | ForEach-Object {"HTTP=$($_.StatusCode);$($_.Uri);SHA256=$($_.SHA256)"})

        $currentStage = 'ReadOnlyCryptographicValidation'
        Set-PhaseStageResult -PhaseId '30' -Stage $currentStage -Status 'Started' -Message 'Thumbprint, Base/Delta CRL OID/Issuer/유효기간/CryptoAPI 서명 검증'
        $validation = Test-RootCaReadiness
        if (-not $validation.Passed) { throw $validation.Error }
        Set-PhaseValidation -PhaseId '30' -ValidationStatus 'Validated' -Evidence $validation.Evidence -Message 'Menu 30 strict read-only validation passed.'
        Save-State
        Set-PhaseStageResult -PhaseId '30' -Stage $currentStage -Status 'Passed' -Message 'Menu 30 strict validation PASS' -Evidence $validation.Evidence

        $currentStage = 'Evidence'
        $evidencePath = Write-PhaseEvidenceFile -PhaseId '30' -Name 'Root-Publication-Validated' -Data ([ordered]@{
            Snapshot=$snapshot
            ActiveRootThumbprint=$activeCertificate.Thumbprint
            CrlPolicy=$crlPolicy
            PublicationRegistry=$publicationRegistry
            Publication=$publication
            Validation=$validation
            Safety='Existing Root CA and private key preserved; no CA reinstall.'
        })
        Set-PhaseStageResult -PhaseId '30' -Stage $currentStage -Status 'Passed' -Message $evidencePath -Evidence @("EvidenceFile=$evidencePath")
        Write-Log PASS "Root Menu 30 완료: Base/Delta CRL + AIA + HTTP + CryptoAPI 검증. Evidence=$evidencePath"
        return [pscustomobject]@{EvidenceFile=$evidencePath;Validation=$validation;Publication=$publication}
    } catch {
        $message = $_.Exception.Message
        try { Set-PhaseStageResult -PhaseId '30' -Stage $currentStage -Status 'Failed' -Message $message -Evidence @("Error=$message") } catch { Write-Log WARN "Menu 30 stage 실패 기록 중 추가 오류: $($_.Exception.Message)" }
        throw
    }
}

function Invoke-Phase40 {
    <#
      MENU 40 FRESH KEY MODEL
      -----------------------
      - CA 이름과 같은 기존 CNG 키는 소유권이 불명확하므로 삭제하거나 덮어쓰지 않습니다.
      - Launcher 소유임을 State에 기록하는 고유 CNG RSA 4096 머신 키를 새로 만듭니다.
      - certreq는 그 기존 고유 키를 사용해 PKCS#10만 생성합니다. AD CS CA 구성은 Menu 60에서
        Root가 발급한 인증서가 원래 키와 결합된 뒤 CertificateID parameter set으로 완료합니다.
    #>
    Ensure-Directory -Path $script:Config.ExchangeRoot
    $requestPath = Join-Path $script:Config.ExchangeRoot ($script:Config.IssuingCAName + '.req')
    $infPath = Join-Path $script:Config.ExchangeRoot ($script:Config.IssuingCAName + '-v2313.inf')

    if (Test-Path -LiteralPath $requestPath) {
        $item = Get-Item -LiteralPath $requestPath
        if ($item.Length -gt 0) {
            $validation = Test-SubordinateRequest -Path $requestPath
            $active = Get-CaConfigurationName
            $ownedExistingKeys = @(Get-OwnedIssuingCngContainerNames | Where-Object { Test-CngMachineKeyExact -Name $_ })
            if (-not $active -and $ownedExistingKeys.Count -eq 0) {
                throw "기존 요청은 유효하지만 연결할 Launcher 소유 CNG 키 기록이 없습니다. 요청을 덮어쓰지 않았습니다: $requestPath"
            }
            Write-Log WARN "엄격 검증된 기존 요청을 재사용합니다. 중복 키/요청을 생성하지 않습니다: SHA256=$($validation.SHA256)"
            return [pscustomobject]@{Reused=$true;Request=$validation;OwnedKeyContainers=$ownedExistingKeys;ActiveCA=$active}
        }
        $quarantine = "$requestPath.empty-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
        Move-Item -LiteralPath $requestPath -Destination $quarantine -Force
        Write-Log WARN "0바이트 요청 파일을 보존 위치로 이동했습니다: $quarantine"
    }

    $active = Get-CaConfigurationName
    if ($active) {
        if ($active -ne $script:Config.IssuingCAName) { throw "다른 CA가 이미 구성되어 있습니다: $active" }
        throw "Issuing CA 구성이 이미 존재하지만 요청 파일이 없습니다. 새 키를 만들지 않고 안전 중단합니다: $active"
    }

    $snapshot = New-RecoverySnapshot -Reason 'Before-CreateSubordinateRequest-UniqueCngKey-v2313'
    Ensure-WindowsFeature -Name 'ADCS-Cert-Authority'

    # 진단에서 확인된 CACommonName과 같은 잔여 키는 감지만 하고 절대 삭제/덮어쓰지 않습니다.
    $legacyKeyPresent = Test-CngMachineKeyExact -Name $script:Config.IssuingCAName
    if ($legacyKeyPresent) {
        Write-Log WARN "기존 잔여 CNG 키를 보존하고 고유 Launcher 소유 키로 우회합니다: $($script:Config.IssuingCAName)"
    }

    $newContainerName = New-UniqueIssuingCngContainerName
    New-CngRsaMachineKeyExact -Name $newContainerName -KeyLength 4096
    Add-ResourceRecord -Type 'CngKeyContainer' -Name $newContainerName -Args "IssuingCA;Provider=$($script:Config.RootKeyProvider);Version=$($script:Version)"

    $content = @"
[Version]
Signature="`$Windows NT`$"

[NewRequest]
Subject = "CN=$($script:Config.IssuingCAName)"
MachineKeySet = TRUE
UseExistingKeySet = TRUE
ProviderName = "$($script:Config.RootKeyProvider)"
KeyContainer = "$newContainerName"
KeyAlgorithm = RSA
RequestType = PKCS10
HashAlgorithm = sha256
KeyUsage = 0x86
Silent = TRUE

[Extensions]
2.5.29.19 = "{critical}{text}ca=true&pathlength=0"

[RequestAttributes]
CertificateTemplate = SubCA
"@
    [IO.File]::WriteAllText($infPath,$content,(New-Object Text.ASCIIEncoding))
    Add-ResourceRecord -Type 'File' -Name $infPath -Args 'Subordinate CA request INF with Launcher-owned unique CNG key'

    try {
        Invoke-Native -FilePath 'certreq.exe' -Arguments @('-new','-machine',$infPath,$requestPath) | Out-Null
        $validation = Test-SubordinateRequest -Path $requestPath
    } catch {
        Write-Log FAIL "고유 Issuing CNG 키는 State에 소유 기록을 남겼으며 자동 삭제하지 않습니다. 요청 생성/검증 실패: $($_.Exception.Message)"
        throw
    }

    Add-ResourceRecord -Type 'File' -Name $requestPath -Args 'Subordinate CA PKCS#10 request'
    $evidencePath = Write-PhaseEvidenceFile -PhaseId '40' -Name 'Unique-CNG-PKCS10-Request' -Data ([ordered]@{
        Snapshot=$snapshot
        LegacyCaNameKeyPresent=$legacyKeyPresent
        LegacyCaNameKeyAction='Preserved; not deleted or overwritten'
        NewKeyContainer=$newContainerName
        Provider=$script:Config.RootKeyProvider
        KeyLength=4096
        Request=$validation
        InstallModel='Request only in Menu 40; certificate binding and CertificateID CA install in Menu 60'
        Verification='PASS'
    })
    Write-Log PASS "Enterprise Subordinate CA PKCS#10 생성 완료: CNG=$newContainerName; SHA256=$($validation.SHA256); Evidence=$evidencePath"
    Write-Log PASS "Transfer request to Root CA: $requestPath"
    return [pscustomobject]@{Reused=$false;Request=$validation;KeyContainer=$newContainerName;EvidenceFile=$evidencePath}
}

function Resolve-ExchangeFile {
    param([string]$FileName,[string]$SourceHost)
    $local = Join-Path $script:Config.ExchangeRoot $FileName
    if (Test-Path -LiteralPath $local) { return $local }
    $unc = "\\$SourceHost\C$\" + $script:Config.ExchangeRoot.Substring(3) + "\$FileName"
    if (Test-Path -LiteralPath $unc) {
        Ensure-Directory -Path $script:Config.ExchangeRoot
        Copy-Item -LiteralPath $unc -Destination $local
        return $local
    }
    throw "Exchange 파일을 찾을 수 없습니다. local=$local, remote=$unc"
}

function Invoke-Phase50 {
    <#
      MENU 50 ZERO-EXTRA-COMMAND HANDOFF
      ----------------------------------
      교육자는 Root 서버에서 Menu 50만 선택합니다. Launcher가 원격 Phase 40 State/Evidence 확인,
      요청 수집, 발급, 인증서 역전송, Receipt 기록까지 수행합니다. 수동 경로 입력이나 별도 복사 명령은 없습니다.
    #>
    Ensure-Directory -Path $script:Config.ExchangeRoot
    Write-Log INFO 'WHY: Root CA가 Issuing Phase 40 State/Evidence에 결합된 공개 키 요청에만 CA 권한을 위임하며, 개인 키는 Issuing 서버에 남겨야 합니다.'
    Write-Log INFO 'HOW: Root 사전 검증 -> 원격 State/요청 자동 수집 -> PKCS#10/중복 검증 -> 발급 -> 인증서/Receipt 자동 역전송 순서입니다.'
    $currentStage = 'RootPreflight'
    try {
        Set-PhaseStageResult -PhaseId '50' -Stage $currentStage -Status 'Started' -Message 'Root CA/CRL/AIA strict preflight'
        $rootValidation = Test-RootCaReadiness
        if (-not $rootValidation.Passed) {
            Set-PhaseValidation -PhaseId '30' -ValidationStatus 'ValidationFailed' -Evidence $rootValidation.Evidence -Message $rootValidation.Error
            Save-State
            $failedRootEvidencePath = Write-PhaseEvidenceFile -PhaseId '50' -Name 'Root-Preflight-Failed' -Data $rootValidation
            throw "Root CA 사전 검증 실패: $($rootValidation.Error); Evidence=$failedRootEvidencePath"
        }
        $phase30ValidationStatus = if ($script:State.Phases['30'].Status -eq 'Failed') { 'Recovered' } else { 'Validated' }
        Set-PhaseValidation -PhaseId '30' -ValidationStatus $phase30ValidationStatus -Evidence $rootValidation.Evidence -Message 'Menu 50 strict preflight passed.'
        Save-State
        $rootEvidencePath = Write-PhaseEvidenceFile -PhaseId '50' -Name 'Root-Preflight' -Data $rootValidation
        Set-PhaseStageResult -PhaseId '50' -Stage $currentStage -Status 'Passed' -Message $rootEvidencePath -Evidence @("EvidenceFile=$rootEvidencePath")
        Write-Log PASS "Root CA/CRL/AIA 사전 검증 PASS: $rootEvidencePath"

        $currentStage = 'Phase40StateAndRequestTransfer'
        Set-PhaseStageResult -PhaseId '50' -Stage $currentStage -Status 'Started' -Message 'Issuing Phase 40 State/Evidence와 요청 원본 자동 결합 검증'
        $requestContext = Resolve-Menu50RequestFile
        $requestValidation = $requestContext.Validation
        $requestEvidencePath = Write-PhaseEvidenceFile -PhaseId '50' -Name 'Phase40-State-PKCS10-Handoff' -Data $requestContext
        Set-PhaseStageResult -PhaseId '50' -Stage $currentStage -Status 'Passed' -Message "SHA256=$($requestValidation.SHA256); PublicKeyId=$($requestValidation.PublicKeyId)" -Evidence @("EvidenceFile=$requestEvidencePath")
        Write-Log PASS "Issuing Phase 40 State/Evidence + PKCS#10 자동 전송 검증 PASS: $requestEvidencePath"

        $cerName = $script:Config.IssuingCAName + '.cer'
        $certPath = Join-Path $script:Config.ExchangeRoot $cerName
        $certificateValidation = $null
        $issuanceMode = $null
        if ((Test-Path -LiteralPath $certPath) -and ((Get-Item -LiteralPath $certPath).Length -le 0)) {
            $emptyCertificate = "$certPath.empty-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
            Move-Item -LiteralPath $certPath -Destination $emptyCertificate -ErrorAction Stop
            Write-Log WARN "0바이트 인증서 파일을 덮어쓰지 않고 보존 위치로 이동했습니다: $emptyCertificate"
        }
        if ((Test-Path -LiteralPath $certPath) -and ((Get-Item -LiteralPath $certPath).Length -gt 0)) {
            $currentStage = 'ExistingCertificateValidation'
            Set-PhaseStageResult -PhaseId '50' -Stage $currentStage -Status 'Started' -Message '기존 Root 발급 인증서를 요청 공개 키에 대해 검증'
            $certificateValidation = Test-IssuedSubordinateCertificate -Path $certPath -RequestPublicKeyId $requestValidation.PublicKeyId
            $existingEvidencePath = Write-PhaseEvidenceFile -PhaseId '50' -Name 'Existing-Issued-Certificate' -Data $certificateValidation
            $issuanceMode = 'ExistingValidatedCertificateReused'
            Set-PhaseStageResult -PhaseId '50' -Stage $currentStage -Status 'Passed' -Message $issuanceMode -Evidence @("EvidenceFile=$existingEvidencePath")
            Write-Log WARN "기존 발급 인증서가 요청과 일치하여 재사용합니다. 새 인증서는 발급하지 않았습니다: $existingEvidencePath"
        } else {
            $currentStage = 'DuplicateScan'
            Set-PhaseStageResult -PhaseId '50' -Stage $currentStage -Status 'Started' -Message '동일 CA 이름/공개 키 Pending/Issued 검색'
            $duplicates = @(Find-CaDuplicateRequest -RequestPath $requestContext.Path -PublicKeyId $requestValidation.PublicKeyId)
            $duplicateEvidencePath = Write-PhaseEvidenceFile -PhaseId '50' -Name 'Duplicate-Scan' -Data ([pscustomobject]@{Request=$requestContext.Path;PublicKeyId=$requestValidation.PublicKeyId;Matches=$duplicates})
            if ($duplicates.Count -gt 0) {
                Write-Host 'CA 데이터베이스에서 중복 후보를 발견했습니다. 자동 발급을 차단합니다.' -ForegroundColor Yellow
                $duplicates | Format-Table RequestID,Disposition,CommonName,SameName,SameKey -AutoSize | Out-Host
                throw "중복 발급 안전 차단: certsrv.msc의 Pending Requests/Issued Certificates를 확인하십시오. 증적=$duplicateEvidencePath"
            }
            Set-PhaseStageResult -PhaseId '50' -Stage $currentStage -Status 'Passed' -Message 'No pending/issued duplicate' -Evidence @("EvidenceFile=$duplicateEvidencePath")

            $currentStage = 'SubmitApproveRetrieve'
            Set-PhaseStageResult -PhaseId '50' -Stage $currentStage -Status 'Started' -Message 'SubCA 요청 제출/승인/회수'
            $caConfig = "$($script:Config.RootHost)\$($script:Config.RootCAName)"
            $output = Invoke-Native -FilePath 'certreq.exe' -Arguments @('-submit','-config',$caConfig,'-attrib','CertificateTemplate:SubCA',$requestContext.Path,$certPath) -IgnoreExitCode
            if (-not (Test-Path -LiteralPath $certPath)) {
                $submitText = ($output -join "`n")
                $match = [regex]::Match($submitText,'(?im)(?:RequestId|Request\s*ID|요청\s*ID)\s*[:=]?\s*(\d+)')
                if ($match.Success) {
                    $requestId = $match.Groups[1].Value
                    Invoke-Native -FilePath 'certutil.exe' -Arguments @('-config',$caConfig,'-resubmit',$requestId) | Out-Null
                    Invoke-Native -FilePath 'certreq.exe' -Arguments @('-retrieve','-config',$caConfig,$requestId,$certPath) | Out-Null
                } else { throw '요청이 Pending일 수 있으나 Request ID를 자동 식별하지 못했습니다. certsrv.msc > Pending Requests에서 확인하십시오.' }
            }
            $certificateValidation = Test-IssuedSubordinateCertificate -Path $certPath -RequestPublicKeyId $requestValidation.PublicKeyId
            $issuanceMode = 'NewCertificateIssued'
            $certificateEvidencePath = Write-PhaseEvidenceFile -PhaseId '50' -Name 'Issued-Certificate' -Data $certificateValidation
            Set-PhaseStageResult -PhaseId '50' -Stage $currentStage -Status 'Passed' -Message "Thumbprint=$($certificateValidation.Thumbprint)" -Evidence @("EvidenceFile=$certificateEvidencePath")
        }
        Add-ResourceRecord -Type 'File' -Name $certPath -Args 'Issued subordinate CA certificate'

        $currentStage = 'CertificateAndReceiptDelivery'
        Set-PhaseStageResult -PhaseId '50' -Stage $currentStage -Status 'Started' -Message 'Root 발급 인증서와 Handoff Receipt를 Issuing으로 자동 전달'
        $handoff = Publish-Menu50CertificateToIssuing -CertificatePath $certPath -RequestContext $requestContext -CertificateValidation $certificateValidation
        $handoffEvidencePath = Write-PhaseEvidenceFile -PhaseId '50' -Name 'CrossHost-Handoff' -Data ([ordered]@{IssuanceMode=$issuanceMode;Request=$requestValidation;Certificate=$certificateValidation;Handoff=$handoff})
        Set-PhaseStageResult -PhaseId '50' -Stage $currentStage -Status 'Passed' -Message "CertificateSHA256=$($handoff.CertificateSHA256); Receipt=$($handoff.RemoteReceipt)" -Evidence @("EvidenceFile=$handoffEvidencePath")
        Write-Log PASS "Menu 50 자동 수집/발급/역전송/State 연동 완료: cert=$certPath; receipt=$($handoff.RemoteReceipt); Evidence=$handoffEvidencePath"
        return [pscustomobject]@{IssuanceMode=$issuanceMode;RootPreflight=$rootEvidencePath;Request=$requestValidation;SourceState=$requestContext.Source;Certificate=$certificateValidation;Handoff=$handoff;EvidenceFile=$handoffEvidencePath}
    } catch {
        $message = $_.Exception.Message
        try { Set-PhaseStageResult -PhaseId '50' -Stage $currentStage -Status 'Failed' -Message $message -Evidence @("Error=$message") } catch { Write-Log WARN "Menu 50 stage 실패 기록 중 추가 오류: $($_.Exception.Message)" }
        throw
    }
}

function Invoke-Phase60 {
    # Menu 50이 양방향 자동 전송한 .cer와 불변 Receipt를 먼저 검증합니다.
    # 따라서 교육자는 파일 복사나 해시 확인을 위해 Launcher를 빠져나갈 필요가 없습니다.
    $certName = $script:Config.IssuingCAName + '.cer'
    $certPath = Resolve-ExchangeFile -FileName $certName -SourceHost $script:Config.RootHost
    $requestPath = Join-Path $script:Config.ExchangeRoot ($script:Config.IssuingCAName + '.req')
    $requestValidation = Test-SubordinateRequest -Path $requestPath
    $certificateValidation = Test-IssuedSubordinateCertificate -Path $certPath -RequestPublicKeyId $requestValidation.PublicKeyId
    $handoffReceipt = Get-Menu50HandoffReceipt -RequestValidation $requestValidation -CertificateValidation $certificateValidation -CertificatePath $certPath
    Write-Log PASS "Menu 50 자동 Handoff Receipt 검증 PASS: $($handoffReceipt.Path)"
    $active = Get-CaConfigurationName

    if ($active -and $active -ne $script:Config.IssuingCAName) { throw "다른 CA가 이미 구성되어 있습니다: $active" }

    if ($active -eq $script:Config.IssuingCAName) {
        # v2.3.12 이하의 보류 중 CA 구성과 호환되는 복구 경로입니다.
        Invoke-Native -FilePath 'certutil.exe' -Arguments @('-installcert',$certPath) | Out-Null
        $service = Get-Service CertSvc -ErrorAction Stop
        if ($service.StartType -eq 'Disabled') { Set-Service CertSvc -StartupType Automatic }
        if ($service.Status -ne 'Running') { Start-Service CertSvc }
        Wait-CertSvcRpc -CAName $script:Config.IssuingCAName
        Write-Log PASS '기존 보류 중 하위 CA 구성에 인증서를 설치하고 CertSvc 시작 완료'
        return [pscustomobject]@{InstallModel='LegacyPendingCA';Certificate=$certificateValidation;HandoffReceipt=$handoffReceipt}
    }

    # v2.3.13 모델: PKCS#10을 만든 원래 머신 키와 발급 인증서를 먼저 결합합니다.
    Invoke-Native -FilePath 'certreq.exe' -Arguments @('-accept','-machine',$certPath) | Out-Null
    $thumbprint = $certificateValidation.Thumbprint
    $installed = Get-Item -LiteralPath "Cert:\LocalMachine\My\$thumbprint" -ErrorAction Stop
    if (-not $installed.HasPrivateKey) { throw "발급 인증서가 원래 Issuing CA 개인 키와 결합되지 않았습니다: $thumbprint" }
    $containerName = Assert-IssuingCertificateUsesOwnedCngContainer -Thumbprint $thumbprint

    Import-Module ADCSDeployment -ErrorAction Stop
    Install-AdcsCertificationAuthority `
        -CAType EnterpriseSubordinateCA `
        -CertificateID $thumbprint `
        -Force | Out-Null

    $configured = Get-CaConfigurationName
    if ($configured -cne $script:Config.IssuingCAName) { throw "설치 후 활성 CA 이름 불일치: actual=$configured, expected=$($script:Config.IssuingCAName)" }
    Add-ResourceRecord -Type 'CertificationAuthority' -Name $script:Config.IssuingCAName -Args "EnterpriseSubordinateCA;CngKeyContainer=$containerName"
    Add-ResourceRecord -Type 'CaCertificateThumbprint' -Name $thumbprint -Args 'Issued subordinate CA certificate bound to Launcher-owned unique CNG container'
    $service = Get-Service CertSvc -ErrorAction Stop
    if ($service.StartType -eq 'Disabled') { Set-Service CertSvc -StartupType Automatic }
    if ($service.Status -ne 'Running') { Start-Service CertSvc }
    Wait-CertSvcRpc -CAName $script:Config.IssuingCAName

    $evidencePath = Write-PhaseEvidenceFile -PhaseId '60' -Name 'CertificateID-SubordinateCA-Install' -Data ([ordered]@{
        ActiveCA=$configured
        Certificate=$certificateValidation
        Request=$requestValidation
        KeyContainer=$containerName
        Provider=$script:Config.RootKeyProvider
        KeyLength=4096
        InstallModel='certreq -accept; Install-AdcsCertificationAuthority -CertificateID'
        Menu50HandoffReceipt=$handoffReceipt
        Verification='PASS'
    })
    Write-Log PASS "하위 CA 인증서/개인 키 결합 및 CertificateID 기반 CA 설치 완료: CNG=$containerName; Evidence=$evidencePath"
    return [pscustomobject]@{InstallModel='CertificateID';Certificate=$certificateValidation;KeyContainer=$containerName;HandoffReceipt=$handoffReceipt;EvidenceFile=$evidencePath}
}

function Invoke-Phase70 {
    New-RecoverySnapshot -Reason 'Before-ConfigureIssuingPublication' | Out-Null
    $active = Get-CaConfigurationName
    if ($active -ne $script:Config.IssuingCAName) { throw "현재 CA '$active'가 기대 Issuing CA와 다릅니다." }
    Set-CaPublicationRegistry -CAName $script:Config.IssuingCAName -PkiFqdn $script:Config.IssuingPkiFqdn
    Ensure-PkiWebPublication -CAName $script:Config.IssuingCAName -PkiFqdn $script:Config.IssuingPkiFqdn -TaskSuffix 'Issuing'
    Write-Log PASS 'Issuing CDP/AIA, CRL 생성, IIS 복사, HTTP 200 검증 완료'
}

function Invoke-Phase80 {
    $active = Get-CaConfigurationName
    if ($active -ne $script:Config.IssuingCAName) { throw "현재 CA '$active'가 기대 Issuing CA와 다릅니다." }
    Wait-CertSvcRpc -CAName $script:Config.IssuingCAName

    # certutil은 표시 이름이 아니라 AD CS 템플릿의 내부 cn을 요구합니다.
    $targetTemplates = @(
        [pscustomobject]@{InternalName='WebServer';DisplayName='Web Server'}
        [pscustomobject]@{InternalName='Machine';DisplayName='Computer'}
    )

    $currentOutput = @(Invoke-Native -FilePath 'certutil.exe' -Arguments @('-CATemplates'))
    $publishedNames = @()
    foreach ($line in $currentOutput) {
        $match = [regex]::Match([string]$line,'^\s*([^:\s]+)\s*:')
        if ($match.Success) { $publishedNames += $match.Groups[1].Value }
    }

    foreach ($template in $targetTemplates) {
        if ($publishedNames -ccontains $template.InternalName) {
            Write-Log PASS "템플릿이 이미 게시되어 있습니다: $($template.DisplayName) (internal cn=$($template.InternalName))"
            continue
        }
        Invoke-Native -FilePath 'certutil.exe' -Arguments @('-SetCATemplates',"+$($template.InternalName)") | Out-Null
        Write-Log PASS "템플릿을 게시했습니다: $($template.DisplayName) (internal cn=$($template.InternalName))"
    }

    $verifyOutput = @(Invoke-Native -FilePath 'certutil.exe' -Arguments @('-CATemplates'))
    $verifiedNames = @()
    foreach ($line in $verifyOutput) {
        $match = [regex]::Match([string]$line,'^\s*([^:\s]+)\s*:')
        if ($match.Success) { $verifiedNames += $match.Groups[1].Value }
    }
    foreach ($template in $targetTemplates) {
        if ($verifiedNames -cnotcontains $template.InternalName) {
            throw "템플릿 게시 검증 실패: $($template.DisplayName) (internal cn=$($template.InternalName))"
        }
    }

    $evidencePath = Write-PhaseEvidenceFile -PhaseId '80' -Name 'Certificate-Template-Publication' -Data ([ordered]@{
        CAName=$active
        RequiredInternalNames=@($targetTemplates | ForEach-Object { $_.InternalName })
        PublishedInternalNames=@($verifiedNames | Select-Object -Unique)
        Verification='PASS'
    })
    Write-Log PASS "Web Server/Computer 템플릿 게시 검증 완료 (internal cn=WebServer/Machine): Evidence=$evidencePath"
}

function Invoke-Phase90 {
    Import-Module ActiveDirectory -ErrorAction Stop
    Import-Module GroupPolicy -ErrorAction Stop

    # AD cmdlet과 GroupPolicy cmdlet이 서로 다른 DC를 선택하면, 방금 만든 OU가 GPO 작업에서
    # 아직 보이지 않아 ERROR_DS_NO_SUCH_OBJECT가 발생할 수 있습니다. 모든 작업을 PDC에 고정합니다.
    $domain = Get-ADDomain -Server $script:DeploymentHost -ErrorAction Stop
    $managementDc = [string]$domain.PDCEmulator
    $domainDns = [string]$domain.DNSRoot
    if ([string]::IsNullOrWhiteSpace($managementDc)) { throw 'PDC Emulator를 확인하지 못했습니다.' }
    $ouDn = "OU=$($script:Config.DemoOuName),$($domain.DistinguishedName)"
    Write-Log INFO "Menu 90 directory/GPO server pinned: $managementDc; OU=$ouDn"

    # v2.3.18 FIX: -Identity는 미존재 OU를 예외로 취급할 수 있으므로 OneLevel LDAP 검색의 0건을 정상 NotFound로 처리합니다.
    $ouFilter = "(ou=$(ConvertTo-LdapFilterValue -Value $script:Config.DemoOuName))"
    $ou = @(Get-ADOrganizationalUnit -LDAPFilter $ouFilter -SearchBase $domain.DistinguishedName -SearchScope OneLevel -Server $managementDc -ErrorAction Stop) | Select-Object -First 1
    if ($null -eq $ou) {
        New-ADOrganizationalUnit -Name $script:Config.DemoOuName -Path $domain.DistinguishedName -ProtectedFromAccidentalDeletion $true -Server $managementDc -ErrorAction Stop | Out-Null
        Add-ResourceRecord -Type 'ActiveDirectoryOU' -Name $ouDn -Args $ouDn
        for ($attempt = 1; $attempt -le 30 -and $null -eq $ou; $attempt++) {
            $ou = @(Get-ADOrganizationalUnit -LDAPFilter $ouFilter -SearchBase $domain.DistinguishedName -SearchScope OneLevel -Server $managementDc -ErrorAction Stop) | Select-Object -First 1
            if ($null -eq $ou) { Start-Sleep -Seconds 2 }
        }
        if ($null -eq $ou) { throw "생성한 OU를 선택한 DC에서 확인하지 못했습니다: server=$managementDc; DN=$ouDn" }
        Write-Log PASS "PKI Demo OU 생성/가시성 검증 완료: server=$managementDc; DN=$ouDn"
    } else {
        Write-Log PASS "PKI Demo OU가 이미 존재합니다: server=$managementDc; DN=$ouDn"
    }

    # Get-GPO -Name의 NotFound 예외 대신 전체 목록에서 표시 이름을 정확히 비교합니다.
    $gpo = @(Get-GPO -All -Domain $domainDns -Server $managementDc -ErrorAction Stop | Where-Object { $_.DisplayName -eq $script:Config.GpoName }) | Select-Object -First 1
    if ($null -eq $gpo) {
        $gpo = New-GPO -Name $script:Config.GpoName -Domain $domainDns -Server $managementDc -ErrorAction Stop
        Add-ResourceRecord -Type 'GPO' -Name $script:Config.GpoName -Args $gpo.Id.ToString()
        Write-Log PASS "AutoEnrollment GPO 생성 완료: $($script:Config.GpoName); id=$($gpo.Id); server=$managementDc"
    } else {
        Write-Log PASS "AutoEnrollment GPO가 이미 존재합니다: $($script:Config.GpoName); id=$($gpo.Id); server=$managementDc"
    }

    $key = 'HKLM\Software\Policies\Microsoft\Cryptography\AutoEnrollment'
    Set-GPRegistryValue -Name $script:Config.GpoName -Key $key -ValueName 'AEPolicy' -Type DWord -Value 7 -Domain $domainDns -Server $managementDc -ErrorAction Stop | Out-Null
    Write-Log PASS 'AutoEnrollment 정책 값 구성 완료: AEPolicy=7'

    $inheritance = Get-GPInheritance -Target $ouDn -Domain $domainDns -Server $managementDc -ErrorAction Stop
    $existingLink = @($inheritance.GpoLinks | Where-Object { $_.DisplayName -eq $script:Config.GpoName })
    if ($existingLink.Count -eq 0) {
        New-GPLink -Name $script:Config.GpoName -Target $ouDn -LinkEnabled Yes -Domain $domainDns -Server $managementDc -ErrorAction Stop | Out-Null
        Write-Log PASS "GPO 링크 생성 완료: $($script:Config.GpoName) -> $ouDn"
    } else {
        Write-Log PASS "GPO 링크가 이미 존재합니다: $($script:Config.GpoName) -> $ouDn"
    }
    $verifiedLink = @((Get-GPInheritance -Target $ouDn -Domain $domainDns -Server $managementDc -ErrorAction Stop).GpoLinks | Where-Object { $_.DisplayName -eq $script:Config.GpoName })
    if ($verifiedLink.Count -eq 0) { throw "GPO 링크 사후 검증 실패: $($script:Config.GpoName) -> $ouDn" }

    # Member 컴퓨터도 동일한 DC에서 조회/이동하여 대상 OU 가시성 경합을 제거합니다.
    $member = $null
    $memberSam = "$($script:Config.MemberHost)`$"
    $memberFilter = "(sAMAccountName=$(ConvertTo-LdapFilterValue -Value $memberSam))"
    for ($attempt = 1; $attempt -le 30 -and $null -eq $member; $attempt++) {
        $member = @(Get-ADComputer -LDAPFilter $memberFilter -Properties DistinguishedName -Server $managementDc -ErrorAction Stop) | Select-Object -First 1
        if ($null -eq $member) { Start-Sleep -Seconds 2 }
    }
    if ($null -eq $member) { throw "Member 컴퓨터 개체를 찾지 못했습니다: server=$managementDc; identity=$($script:Config.MemberHost)" }

    if ($member.DistinguishedName -notlike "*,$ouDn") {
        $originalParent = $member.DistinguishedName.Substring($member.DistinguishedName.IndexOf(',') + 1)
        Add-ResourceRecord -Type 'ActiveDirectoryMove' -Name $script:Config.MemberHost -Args $originalParent
        Move-ADObject -Identity $member.DistinguishedName -TargetPath $ouDn -Server $managementDc -ErrorAction Stop
        $member = @(Get-ADComputer -LDAPFilter $memberFilter -Properties DistinguishedName -Server $managementDc -ErrorAction Stop) | Select-Object -First 1
        if ($member.DistinguishedName -notlike "*,$ouDn") { throw "Member 컴퓨터 이동 사후 검증 실패: actual=$($member.DistinguishedName); expectedParent=$ouDn" }
        Write-Log PASS "Member 컴퓨터를 데모 OU로 이동했습니다. 원래 parent=$originalParent; server=$managementDc"
    } else {
        Write-Log PASS "Member 컴퓨터가 이미 데모 OU에 있습니다: $($member.DistinguishedName)"
    }

    $evidencePath = Write-PhaseEvidenceFile -PhaseId '90' -Name 'AutoEnrollment-GPO-And-OU' -Data ([ordered]@{
        Domain=$domainDns
        DirectoryServer=$managementDc
        OrganizationalUnit=$ouDn
        GpoName=$script:Config.GpoName
        GpoId=$gpo.Id.ToString()
        GpoLinkVerified=$true
        AutoEnrollmentPolicy='AEPolicy=7'
        MemberComputer=$script:Config.MemberHost
        MemberDistinguishedName=$member.DistinguishedName
        Verification='PASS'
    })
    Write-Log PASS "AutoEnrollment GPO 구성/링크 및 Member 범위 적용 완료: $ouDn; server=$managementDc; Evidence=$evidencePath"
}

function Invoke-Phase100 {
    Ensure-Directory -Path $script:Config.ExchangeRoot
    $subject = "CN=$($script:Config.MemberWebFqdn)"
    $installed = Get-ChildItem Cert:\LocalMachine\My | Where-Object {$_.Subject -eq $subject -and $_.HasPrivateKey -and $_.NotAfter -gt (Get-Date)} | Sort-Object NotAfter -Descending | Select-Object -First 1
    if ($installed -and -not $script:CurrentForce) {
        Add-ResourceRecord -Type 'CertificateThumbprint' -Name $installed.Thumbprint -Args 'LocalMachine\My'
        Write-Log PASS "유효한 Member Web 인증서가 이미 설치되어 있어 재발급하지 않습니다: $($installed.Thumbprint)"
        return [pscustomobject]@{Reused=$true;Thumbprint=$installed.Thumbprint;NotAfter=$installed.NotAfter.ToString('o')}
    }

    $inf = Join-Path $script:Config.ExchangeRoot 'member-web.inf'
    $req = Join-Path $script:Config.ExchangeRoot 'member-web.req'
    $cer = Join-Path $script:Config.ExchangeRoot 'member-web.cer'
    $rsp = Join-Path $script:Config.ExchangeRoot 'member-web.rsp'
    foreach ($artifact in @($inf,$req,$cer,$rsp)) {
        if (Test-Path -LiteralPath $artifact) {
            $quarantine = "{0}.previous-{1}-{2}" -f $artifact,(Get-Date -Format 'yyyyMMdd-HHmmssfff'),$script:ExecutionId.Substring(0,8)
            Move-Item -LiteralPath $artifact -Destination $quarantine -ErrorAction Stop
            Write-Log WARN "기존 요청 산출물을 덮어쓰지 않고 보존했습니다: $quarantine"
        }
    }
    $content = @"
[Version]
Signature="`$Windows NT`$"
[NewRequest]
Subject = "$subject"
MachineKeySet = TRUE
Exportable = FALSE
KeyLength = 2048
KeySpec = 1
ProviderName = "Microsoft RSA SChannel Cryptographic Provider"
RequestType = PKCS10
HashAlgorithm = sha256
[Extensions]
2.5.29.17 = "{text}dns=$($script:Config.MemberWebFqdn)&dns=$hostName.$($script:Config.DomainFqdn)"
[RequestAttributes]
CertificateTemplate = WebServer
"@
    [IO.File]::WriteAllText($inf,$content,(New-Object Text.ASCIIEncoding))
    Invoke-Native -FilePath 'certreq.exe' -Arguments @('-new',$inf,$req) | Out-Null
    $caConfig = "$($script:Config.IssuingHost)\$($script:Config.IssuingCAName)"
    Invoke-Native -FilePath 'certreq.exe' -Arguments @('-submit','-q','-config',$caConfig,$req,$cer) | Out-Null
    Invoke-Native -FilePath 'certreq.exe' -Arguments @('-accept',$cer) | Out-Null
    $cert = Get-ChildItem Cert:\LocalMachine\My | Where-Object {$_.Subject -eq $subject -and $_.HasPrivateKey} | Sort-Object NotBefore -Descending | Select-Object -First 1
    if ($null -eq $cert) { throw '개인 키가 있는 Member Web 인증서를 찾지 못했습니다.' }
    Add-ResourceRecord -Type 'CertificateThumbprint' -Name $cert.Thumbprint -Args 'LocalMachine\My'
    Write-Log PASS "Member Web 인증서 설치 완료: $($cert.Thumbprint)"
    return [pscustomobject]@{Reused=$false;Thumbprint=$cert.Thumbprint;NotAfter=$cert.NotAfter.ToString('o')}
}

function Invoke-Phase110 {
    $stage = '110-Idempotent-Iis-Https-Binding'
    Set-PhaseStageResult -PhaseId '110' -Stage $stage -Status Started -Message '기존 SNI 바인딩을 재사용하고 AddSslCertificate로 필요한 인증서만 멱등 교체한 뒤 HTTPS 200과 실제 제공 TLS 인증서를 검증합니다.'
    $bindingState = $null
    $targetThumbprint = $null
    try {
        Assert-LocalPhaseCompleted -PhaseIds @('100')
        Ensure-WindowsFeature -Name 'Web-Server'
        Import-Module WebAdministration
        Ensure-Directory -Path $script:Config.WebSiteRoot
        $index = Join-Path $script:Config.WebSiteRoot 'index.html'
        [IO.File]::WriteAllText($index,"<html><body><h1>CONTOSO PKI Demo - $($script:DeploymentSite)</h1></body></html>",(New-Object Text.UTF8Encoding($true)))

        $sitePath = "IIS:\Sites\$($script:Config.WebSiteName)"
        if (-not (Test-Path $sitePath)) {
            New-Website -Name $script:Config.WebSiteName -Port 80 -HostHeader $script:Config.MemberWebFqdn -PhysicalPath $script:Config.WebSiteRoot | Out-Null
            Add-ResourceRecord -Type 'IisSite' -Name $script:Config.WebSiteName -Args $script:Config.WebSiteRoot
        }

        $cert = Get-ChildItem Cert:\LocalMachine\My | Where-Object {
            $_.Subject -eq "CN=$($script:Config.MemberWebFqdn)" -and $_.HasPrivateKey
        } | Sort-Object NotBefore -Descending | Select-Object -First 1
        if ($null -eq $cert) { throw 'HTTPS 바인딩용 인증서를 찾지 못했습니다.' }
        if ($cert.NotBefore -gt (Get-Date).AddMinutes(5) -or $cert.NotAfter -le (Get-Date)) {
            throw "HTTPS 바인딩용 인증서 유효기간 오류: $($cert.NotBefore) - $($cert.NotAfter)"
        }
        $targetThumbprint = ConvertTo-NormalizedCertificateThumbprint -Value $cert.Thumbprint

        $binding = Get-TargetMemberWebHttpsBinding
        $createdBinding = $false
        if ($null -eq $binding) {
            New-WebBinding -Name $script:Config.WebSiteName -Protocol https -IPAddress '*' -Port 443 -HostHeader $script:Config.MemberWebFqdn -SslFlags 1
            $createdBinding = $true
            $binding = Get-TargetMemberWebHttpsBinding
            if ($null -eq $binding) { throw 'Menu 110 HTTPS SNI 바인딩 생성 사후 조회에 실패했습니다.' }
        }
        $sslFlags = [int]$binding.sslFlags
        if (($sslFlags -band 1) -ne 1) {
            throw "기존 HTTPS 바인딩이 SNI가 아닙니다. 안전을 위해 자동 삭제/재생성하지 않습니다: binding=$($binding.bindingInformation); sslFlags=$sslFlags"
        }

        $previousThumbprint = ConvertTo-NormalizedCertificateThumbprint -Value $binding.certificateHash
        $bindingState = [pscustomobject]@{
            CreatedBinding=$createdBinding
            PreviousThumbprint=$previousThumbprint
            TargetThumbprint=$targetThumbprint
            Changed=($previousThumbprint -ne $targetThumbprint)
            BindingInformation=[string]$binding.bindingInformation
        }

        if ($bindingState.Changed) {
            $null = $binding.AddSslCertificate($targetThumbprint,'My')
        }
        $verifiedBinding = Get-TargetMemberWebHttpsBinding
        if ($null -eq $verifiedBinding) { throw 'Menu 110 HTTPS SNI 바인딩 사후 조회에 실패했습니다.' }
        $actualThumbprint = ConvertTo-NormalizedCertificateThumbprint -Value $verifiedBinding.certificateHash
        if ($actualThumbprint -ne $targetThumbprint) {
            throw "IIS 인증서 바인딩 사후 검증 실패: expected=$targetThumbprint; actual=$actualThumbprint"
        }

        $response = Invoke-WebRequest -Uri ("https://{0}/" -f $script:Config.MemberWebFqdn) -UseBasicParsing
        if ($response.StatusCode -ne 200) { throw "Member HTTPS HTTP 200 검증 실패: status=$($response.StatusCode)" }
        $remoteTls = Get-RemoteMemberTlsCertificateFor120F
        if ($remoteTls.Thumbprint -ne $targetThumbprint) {
            throw "실제 제공 TLS 인증서 불일치: expected=$targetThumbprint; actual=$($remoteTls.Thumbprint)"
        }

        $evidencePath = Write-PhaseEvidenceFile -PhaseId '110' -Name 'Idempotent-Iis-Https-Binding' -Data ([ordered]@{
            GenerationNumber=[int]$script:State.Generation.GenerationNumber
            GenerationId=[string]$script:State.Generation.GenerationId
            SiteName=$script:Config.WebSiteName
            BindingInformation=[string]$verifiedBinding.bindingInformation
            SslFlags=[int]$verifiedBinding.sslFlags
            PreviousThumbprint=$previousThumbprint
            TargetThumbprint=$targetThumbprint
            ActualBindingThumbprint=$actualThumbprint
            Changed=[bool]$bindingState.Changed
            CreatedBinding=[bool]$createdBinding
            HttpStatusCode=[int]$response.StatusCode
            RemoteTlsThumbprint=[string]$remoteTls.Thumbprint
            RemoteTlsSerialNumber=[string]$remoteTls.SerialNumber
            RemoteTlsSubject=[string]$remoteTls.Subject
            RemoteTlsIssuer=[string]$remoteTls.Issuer
        })
        Set-PhaseStageResult -PhaseId '110' -Stage $stage -Status Passed -Message '기존 바인딩을 삭제하지 않고 대상 인증서로 멱등 수렴했으며 HTTPS 200과 실제 제공 TLS 인증서가 일치합니다.' -Evidence @("EvidenceFile=$evidencePath","GenerationId=$($script:State.Generation.GenerationId)","PreviousThumbprint=$previousThumbprint","TargetThumbprint=$targetThumbprint","Changed=$($bindingState.Changed)","HttpStatusCode=$($response.StatusCode)","RemoteTlsThumbprint=$($remoteTls.Thumbprint)")
        Write-Log PASS "IIS HTTPS SNI 멱등 바인딩 및 TLS 검증 완료: previous=$previousThumbprint; current=$actualThumbprint; changed=$($bindingState.Changed); generation=$($script:State.Generation.GenerationId)"
        return [pscustomobject]@{EvidenceFile=$evidencePath;BindingInformation=[string]$verifiedBinding.bindingInformation;PreviousThumbprint=$previousThumbprint;TargetThumbprint=$targetThumbprint;Changed=[bool]$bindingState.Changed;HttpStatusCode=[int]$response.StatusCode;RemoteTlsThumbprint=[string]$remoteTls.Thumbprint;GenerationId=[string]$script:State.Generation.GenerationId}
    } catch {
        $primaryError = $_.Exception.Message
        $rollback = 'NotRequired'
        if ($null -ne $bindingState -and ($bindingState.Changed -or $bindingState.CreatedBinding)) {
            try {
                $rollback = Restore-MemberWebIisBindingFor120E -BindingState $bindingState
                Write-Log WARN "Menu 110 후속 검증 실패로 IIS 바인딩 자동 롤백: $rollback"
            } catch {
                $rollback = "RollbackFailed: $($_.Exception.Message)"
                Write-Log FAIL "Menu 110 IIS 바인딩 롤백 실패: $rollback"
            }
        }
        try {
            Set-PhaseStageResult -PhaseId '110' -Stage $stage -Status Failed -Message $primaryError -Evidence @("Error=$primaryError","BindingRollback=$rollback","TargetThumbprint=$targetThumbprint","GenerationId=$($script:State.Generation.GenerationId)")
        } catch { Write-Log WARN "Menu 110 실패 StageResults 저장 중 추가 오류: $($_.Exception.Message)" }
        throw "$primaryError; BindingRollback=$rollback"
    }
}

function Assert-LocalPhaseCompleted {
    param([Parameter(Mandatory=$true)][string[]]$PhaseIds)
    foreach ($requiredId in $PhaseIds) {
        $required = $script:State.Phases[$requiredId]
        if ($null -eq $required -or [string]$required.Status -ne 'Completed') {
            throw "선행 Phase가 Completed가 아닙니다: $requiredId. 권장 순서대로 실행하십시오."
        }
    }
}

function Invoke-NativeWithResult {
    <# Native 명령의 출력과 ExitCode를 함께 보존합니다. Revoked 검증처럼 non-zero가 예상되는 교육 단계에서 사용합니다. #>
    param([Parameter(Mandatory=$true)][string]$FilePath,[Parameter()][string[]]$Arguments=@(),[switch]$Quiet)
    Write-Log INFO ("{0} {1}" -f $FilePath,($Arguments -join ' '))
    $output = @(& $FilePath @Arguments 2>&1 | ForEach-Object { [string]$_ })
    $exitCode = [int]$LASTEXITCODE
    if (-not $Quiet) { foreach ($line in $output) { Write-Host $line } }
    return [pscustomobject]@{FilePath=$FilePath;Arguments=@($Arguments);ExitCode=$exitCode;Output=@($output)}
}

function Get-CertificateOcspUrls {
    param([Parameter(Mandatory=$true)][Security.Cryptography.X509Certificates.X509Certificate2]$Certificate)
    $aia = @($Certificate.Extensions | Where-Object { $_.Oid.Value -eq '1.3.6.1.5.5.7.1.1' } | ForEach-Object { $_.Format($true) }) -join "`n"
    $urls = New-Object System.Collections.Generic.List[string]
    foreach ($match in [regex]::Matches($aia,'(?i)https?://[^\s,\)\]]+')) {
        $url = $match.Value.Trim().TrimEnd('.',';')
        if ($url -match '(?i)/ocsp(?:$|[/?#])') { $urls.Add($url) }
    }
    return @($urls | Select-Object -Unique)
}

function Export-OcspDemoCertificate {
    param([Parameter(Mandatory=$true)][Security.Cryptography.X509Certificates.X509Certificate2]$Certificate,[Parameter(Mandatory=$true)][string]$Prefix)
    Ensure-Directory -Path $script:Config.ExchangeRoot
    $serial = ([string]$Certificate.SerialNumber).Replace(' ','').ToUpperInvariant()
    $path = Join-Path $script:Config.ExchangeRoot ("{0}-{1}.cer" -f $Prefix,$serial)
    Export-Certificate -Cert $Certificate -FilePath $path -Force | Out-Null
    Add-ResourceRecord -Type 'File' -Name $path -Args 'OCSP demo certificate'
    return $path
}

function Get-OcspIsapiDllCandidates {
    return @(
        (Join-Path $env:SystemRoot 'System32\ocspisapi.dll'),
        (Join-Path $env:SystemRoot 'System32\ocsp\ocspisapi.dll'),
        (Join-Path $env:SystemRoot 'System32\ocsp\isapi\ocspisapi.dll')
    )
}

function Resolve-OcspIsapiDllPath {
    $candidates = @(Get-OcspIsapiDllCandidates)
    $existing = @($candidates | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf }) | Select-Object -First 1
    if ($null -ne $existing) { return [string]$existing }

    # Future servicing layouts can move the payload. Search only when all known Microsoft paths are absent.
    $system32 = Join-Path $env:SystemRoot 'System32'
    $discovered = @(Get-ChildItem -LiteralPath $system32 -Filter 'ocspisapi.dll' -File -Recurse -ErrorAction SilentlyContinue | Select-Object -ExpandProperty FullName -First 1)
    if ($discovered.Count -gt 0) { return [string]$discovered[0] }
    return [string]$candidates[0]
}

function Get-OcspIisEndpointState {
    Import-Module WebAdministration -ErrorAction Stop
    $siteName = [string]$script:Config.IisSiteName
    $location = "$siteName/ocsp"
    $iisPath = "IIS:\Sites\$siteName\ocsp"
    $dllCandidates = @(Get-OcspIsapiDllCandidates)
    $dllPath = Resolve-OcspIsapiDllPath
    $site = Get-Website -Name $siteName -ErrorAction Stop
    $application = @(Get-WebApplication -Site $siteName -ErrorAction SilentlyContinue | Where-Object { [string]$_.Path -eq '/ocsp' }) | Select-Object -First 1
    $applicationPool = if ($null -eq $application) { $null } else { [string]$application.ApplicationPool }
    $applicationPoolExists = (-not [string]::IsNullOrWhiteSpace($applicationPool) -and (Test-Path -LiteralPath "IIS:\AppPools\$applicationPool"))
    $applicationPoolState = $null
    if ($applicationPoolExists) {
        try { $applicationPoolState = [string](Get-WebAppPoolState -Name $applicationPool -ErrorAction Stop).Value } catch { }
    }

    # Get-WebConfigurationProperty on the parent section returns the collection wrapper on some
    # Windows Server builds. Enumerate the actual /add elements instead. This is also the form
    # used by IIS Manager and appcmd for handler and ISAPI/CGI restriction entries.
    $handlers = @()
    $handlerReadError = $null
    if ($null -ne $application -and (Test-Path -LiteralPath $iisPath)) {
        try {
            $handlers = @(Get-WebConfiguration -PSPath $iisPath -Filter 'system.webServer/handlers/add' -ErrorAction Stop)
        } catch {
            $handlerReadError = $_.Exception.Message
            try {
                $handlers = @(Get-WebConfiguration -PSPath 'IIS:\' -Location $location -Filter 'system.webServer/handlers/add' -ErrorAction Stop)
                $handlerReadError = $null
            } catch {
                $handlerReadError = $_.Exception.Message
            }
        }
    }
    $handler = @($handlers | Where-Object {
        $candidateName = [string](Get-ObjectPropertyValue -Object $_ -Name 'name' -Default '')
        $candidateProcessor = [string](Get-ObjectPropertyValue -Object $_ -Name 'scriptProcessor' -Default '')
        $candidateName -match '(?i)ocsp' -or $candidateProcessor -match '(?i)ocspisapi\.dll'
    }) | Select-Object -First 1

    $restrictions = @()
    $restrictionReadError = $null
    try {
        $restrictions = @(Get-WebConfiguration -PSPath 'IIS:\' -Filter 'system.webServer/security/isapiCgiRestriction/add' -ErrorAction Stop)
    } catch {
        $restrictionReadError = $_.Exception.Message
    }
    $restriction = @($restrictions | Where-Object {
        ([string](Get-ObjectPropertyValue -Object $_ -Name 'path' -Default '')) -match '(?i)ocspisapi\.dll'
    }) | Select-Object -First 1

    $handlerName = if ($null -eq $handler) { $null } else { [string](Get-ObjectPropertyValue -Object $handler -Name 'name' -Default '') }
    $handlerProcessor = if ($null -eq $handler) { $null } else { [string](Get-ObjectPropertyValue -Object $handler -Name 'scriptProcessor' -Default '') }
    $expandedHandlerProcessor = if ([string]::IsNullOrWhiteSpace($handlerProcessor)) { $null } else { [Environment]::ExpandEnvironmentVariables($handlerProcessor.Trim().Trim('"')) }
    $handlerProcessorExists = (-not [string]::IsNullOrWhiteSpace($expandedHandlerProcessor) -and (Test-Path -LiteralPath $expandedHandlerProcessor -PathType Leaf))
    $handlerTargetsOcspDll = ($handlerProcessorExists -and ([IO.Path]::GetFileName($expandedHandlerProcessor) -ieq 'ocspisapi.dll'))
    $restrictionPath = if ($null -eq $restriction) { $null } else { [string](Get-ObjectPropertyValue -Object $restriction -Name 'path' -Default '') }
    $expandedRestrictionPath = if ([string]::IsNullOrWhiteSpace($restrictionPath)) { $null } else { [Environment]::ExpandEnvironmentVariables($restrictionPath.Trim().Trim('"')) }
    $restrictionAllowed = if ($null -eq $restriction) { $false } else { [bool](Get-ObjectPropertyValue -Object $restriction -Name 'allowed' -Default $false) }
    $pathExists = Test-Path -LiteralPath $iisPath
    $dllExists = Test-Path -LiteralPath $dllPath -PathType Leaf
    $transport = Test-OcspEndpointTransport -Uri $script:Config.OcspUrl

    $missing = New-Object System.Collections.Generic.List[string]
    if ([string]$site.State -ne 'Started') { $missing.Add("SiteNotStarted:$siteName") }
    if (-not $pathExists) { $missing.Add("IisProviderPathMissing:$iisPath") }
    if ($null -eq $application) { $missing.Add('OcspApplicationMissing') }
    if (-not $applicationPoolExists) { $missing.Add("ApplicationPoolMissing:$applicationPool") }
    if ($null -eq $handler) { $missing.Add('OcspHandlerMissing') }
    if ($null -ne $handler -and -not $handlerTargetsOcspDll) { $missing.Add("OcspHandlerProcessorInvalid:$handlerProcessor") }
    if (-not $dllExists) { $missing.Add("OcspIsapiDllMissing:$dllPath") }
    if ($null -eq $restriction) { $missing.Add('OcspIsapiRestrictionMissing') }
    if ($null -ne $restriction -and -not $restrictionAllowed) { $missing.Add("OcspIsapiRestrictionNotAllowed:$restrictionPath") }
    if (-not [string]::IsNullOrWhiteSpace($handlerReadError)) { $missing.Add("HandlerReadError:$handlerReadError") }
    if (-not [string]::IsNullOrWhiteSpace($restrictionReadError)) { $missing.Add("RestrictionReadError:$restrictionReadError") }
    $healthy = ($missing.Count -eq 0)

    return [pscustomobject]@{
        Healthy=$healthy
        MissingComponents=@($missing.ToArray())
        SiteName=$siteName
        SiteState=[string]$site.State
        Location=$location
        IisPath=$iisPath
        PathExists=$pathExists
        ApplicationExists=($null -ne $application)
        ApplicationPool=$applicationPool
        ApplicationPoolExists=$applicationPoolExists
        ApplicationPoolState=$applicationPoolState
        HandlerName=$handlerName
        HandlerProcessor=$handlerProcessor
        HandlerProcessorExpanded=$expandedHandlerProcessor
        HandlerProcessorExists=$handlerProcessorExists
        HandlerReadError=$handlerReadError
        IsapiRestrictionPath=$restrictionPath
        IsapiRestrictionPathExpanded=$expandedRestrictionPath
        IsapiRestrictionAllowed=$restrictionAllowed
        RestrictionReadError=$restrictionReadError
        OcspIsapiDll=$dllPath
        OcspIsapiDllCandidates=$dllCandidates
        OcspIsapiDllExists=$dllExists
        Transport=$transport
    }
}

function Get-OcspCertutilAssessment {
    param(
        [Parameter(Mandatory=$true)][AllowNull()][AllowEmptyCollection()][AllowEmptyString()][string[]]$Output,
        [Parameter(Mandatory=$true)][string]$ExpectedUrl,
        [Parameter(Mandatory=$true)][int]$ExitCode
    )
    $lines = @($Output | ForEach-Object { [string]$_ })
    $text = $lines -join "`n"
    $urlIndexes = New-Object System.Collections.Generic.List[int]
    for ($index = 0; $index -lt $lines.Count; $index++) {
        if ($lines[$index].IndexOf($ExpectedUrl,[StringComparison]::OrdinalIgnoreCase) -ge 0) { $urlIndexes.Add($index) }
    }
    $context = New-Object System.Collections.Generic.List[string]
    foreach ($urlIndex in @($urlIndexes)) {
        $start = [Math]::Max(0,$urlIndex - 8)
        $end = [Math]::Min($lines.Count - 1,$urlIndex + 3)
        for ($contextIndex = $start; $contextIndex -le $end; $contextIndex++) { $context.Add($lines[$contextIndex]) }
    }
    $contextText = @($context | Select-Object -Unique) -join "`n"
    $failurePattern = '(?i)(HTTP_E_STATUS_NOT_FOUND|0x80190194|찾을 수 없음\s*\(404\)|\b404\b|CRYPT_E_REVOCATION_OFFLINE|CERT_E_REVOCATION_FAILURE)'
    $mentionsOcsp = ($text -match '(?i)OCSP')
    $mentionsExpectedUrl = ($urlIndexes.Count -gt 0)
    $endpointFailure = ($contextText -match $failurePattern)
    $passed = ($ExitCode -eq 0 -and $mentionsOcsp -and $mentionsExpectedUrl -and -not $endpointFailure)
    return [pscustomobject]@{
        Passed=$passed
        ExitCode=$ExitCode
        MentionsOcsp=$mentionsOcsp
        MentionsExpectedUrl=$mentionsExpectedUrl
        EndpointFailure=$endpointFailure
        EndpointContext=$contextText
    }
}

function Test-OcspCertificateSemanticResponse {
    Ensure-Directory -Path $script:Config.EvidenceRoot
    $remote = $null
    try { $remote = Get-LatestRemoteOcspDemoCertificate } catch {
        return [pscustomobject]@{Available=$false;Passed=$null;Reason=$_.Exception.Message;CertificateFile=$null;Transcript=$null;Assessment=$null}
    }
    Invoke-Native -FilePath 'certutil.exe' -Arguments @('-urlcache','OCSP','delete') -IgnoreExitCode | Out-Null
    $verify = Invoke-NativeWithResult -FilePath 'certutil.exe' -Arguments @('-verify','-urlfetch',$remote.Path) -Quiet
    $transcript = Join-Path $script:Config.EvidenceRoot ("Phase-120A-ocsp-endpoint-{0}-{1}.txt" -f ((Get-Date).ToString('yyyyMMdd-HHmmssfff')),$script:ExecutionId.Substring(0,8))
    [IO.File]::WriteAllLines($transcript,@($verify.Output),(New-Object Text.UTF8Encoding($true)))
    Add-ResourceRecord -Type 'File' -Name $transcript -Args 'OCSP endpoint semantic verification transcript'
    $assessment = Get-OcspCertutilAssessment -Output @($verify.Output) -ExpectedUrl $script:Config.OcspUrl -ExitCode $verify.ExitCode
    return [pscustomobject]@{Available=$true;Passed=$assessment.Passed;Reason=if ($assessment.Passed) {'OCSP URL fetched without endpoint failure'} else {'OCSP semantic verification did not prove a successful response'};CertificateFile=$remote.Path;CertificateSHA256=$remote.SHA256;Transcript=$transcript;Assessment=$assessment}
}

function Invoke-OcspWindowsPayloadRepair {
    param([Parameter(Mandatory=$true)][string]$RepairRoot)
    $beforeDllPath = Resolve-OcspIsapiDllPath
    $beforeExists = Test-Path -LiteralPath $beforeDllPath -PathType Leaf
    $transcript = Join-Path $RepairRoot 'Windows-component-repair.txt'
    $lines = New-Object System.Collections.Generic.List[string]
    $lines.Add("Candidates=$((Get-OcspIsapiDllCandidates) -join ';')")
    $lines.Add("BeforeResolved=$beforeDllPath")
    $lines.Add("BeforeExists=$beforeExists")
    $dismArguments = @('/Online','/Cleanup-Image','/RestoreHealth')
    if (-not [string]::IsNullOrWhiteSpace($WindowsRepairSource)) {
        $dismArguments += "/Source:$WindowsRepairSource"
        $dismArguments += '/LimitAccess'
        $lines.Add("RepairSource=$WindowsRepairSource")
    } else {
        $lines.Add('RepairSource=Default Windows repair source')
    }

    Write-Log WARN '알려진 모든 OCSP ISAPI DLL 경로에 payload가 없습니다. DISM RestoreHealth 후 SFC 순서로 Windows 구성 요소를 복구합니다.'
    $dism = Invoke-NativeWithResult -FilePath (Join-Path $env:SystemRoot 'System32\dism.exe') -Arguments $dismArguments
    $lines.Add("DISM ExitCode=$($dism.ExitCode)")
    foreach ($line in @($dism.Output)) { $lines.Add([string]$line) }
    $sfc = Invoke-NativeWithResult -FilePath (Join-Path $env:SystemRoot 'System32\sfc.exe') -Arguments @('/scannow')
    $lines.Add("SFC ExitCode=$($sfc.ExitCode)")
    foreach ($line in @($sfc.Output)) { $lines.Add([string]$line) }

    $dllPath = Resolve-OcspIsapiDllPath
    $dllExists = Test-Path -LiteralPath $dllPath -PathType Leaf
    $pendingReboot = Test-Path -LiteralPath 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending'
    $rebootRequired = ($dism.ExitCode -eq 3010 -or $pendingReboot)
    $lines.Add("AfterResolved=$dllPath")
    $lines.Add("AfterExists=$dllExists")
    $lines.Add("RebootRequired=$rebootRequired")
    [IO.File]::WriteAllLines($transcript,$lines.ToArray(),(New-Object Text.UTF8Encoding($true)))
    Add-ResourceRecord -Type 'File' -Name $transcript -Args 'Windows component repair transcript for OCSP ISAPI payload'
    $evidence = Write-PhaseEvidenceFile -PhaseId '120A' -Name 'Windows-Component-Payload-Repair' -Data ([ordered]@{
        CandidateDlls=@(Get-OcspIsapiDllCandidates)
        BeforeResolvedDll=$beforeDllPath
        BeforeExists=$beforeExists
        AfterResolvedDll=$dllPath
        AfterExists=$dllExists
        DismExitCode=$dism.ExitCode
        SfcExitCode=$sfc.ExitCode
        RepairSource=if ([string]::IsNullOrWhiteSpace($WindowsRepairSource)) {'Default'} else {$WindowsRepairSource}
        RebootRequired=$rebootRequired
        Transcript=$transcript
    })
    return [pscustomobject]@{Attempted=$true;DllPath=$dllPath;DllExists=$dllExists;DismExitCode=$dism.ExitCode;SfcExitCode=$sfc.ExitCode;RebootRequired=$rebootRequired;Transcript=$transcript;EvidenceFile=$evidence}
}

function Invoke-OcspVirtualRootProvisioning {
    param(
        [Parameter(Mandatory=$true)][string]$RepairRoot,
        [Parameter(Mandatory=$true)][string]$AttemptName
    )
    $certutil = Join-Path $env:SystemRoot 'System32\certutil.exe'
    $result = Invoke-NativeWithResult -FilePath $certutil -Arguments @('-vocsproot')
    $transcript = Join-Path $RepairRoot ("certutil-vocsproot-{0}.txt" -f $AttemptName)
    $lines = @("Command=$certutil -vocsproot","ExitCode=$($result.ExitCode)") + @($result.Output)
    [IO.File]::WriteAllLines($transcript,$lines,(New-Object Text.UTF8Encoding($true)))
    Add-ResourceRecord -Type 'File' -Name $transcript -Args "certutil -vocsproot $AttemptName transcript"
    $evidence = Write-PhaseEvidenceFile -PhaseId '120A' -Name ("OCSP-Virtual-Root-{0}" -f $AttemptName) -Data ([ordered]@{Command="$certutil -vocsproot";ExitCode=$result.ExitCode;Succeeded=($result.ExitCode -eq 0);Transcript=$transcript})
    return [pscustomobject]@{Attempt=$AttemptName;ExitCode=$result.ExitCode;Succeeded=($result.ExitCode -eq 0);Transcript=$transcript;EvidenceFile=$evidence;Output=@($result.Output)}
}

function Repair-OcspIisEndpoint {
    param([Parameter(Mandatory=$true)]$BeforeState)
    $repairRoot = Join-Path $script:Config.RecoveryRoot ("Phase-120A-Endpoint-{0}-{1}" -f (Get-Date -Format 'yyyyMMdd-HHmmss'),$script:ExecutionId.Substring(0,8))
    Ensure-Directory -Path $repairRoot
    Import-Module WebAdministration -ErrorAction Stop
    $iisBackupName = "ContosoPkiDemo-OCSP-{0}-{1}" -f (Get-Date -Format 'yyyyMMdd-HHmmss'),$script:ExecutionId.Substring(0,8)
    $registryBackup = Join-Path $repairRoot 'OCSPSvc-before.reg'
    $iisBackupCreated = $false
    $registryBackupCreated = $false
    $configurationChanged = $false
    $payloadRepair = $null
    $virtualRootAttempts = @()
    try {
        Backup-WebConfiguration -Name $iisBackupName -ErrorAction Stop | Out-Null
        $iisBackupCreated = $true
        Invoke-RegExeCaptured -Arguments @('export','HKLM\SYSTEM\CurrentControlSet\Services\OCSPSvc',$registryBackup,'/y') | Out-Null
        $registryBackupCreated = $true

        if (-not [bool]$BeforeState.OcspIsapiDllExists) {
            $payloadRepair = Invoke-OcspWindowsPayloadRepair -RepairRoot $repairRoot
            if (-not $payloadRepair.DllExists) {
                if ($payloadRepair.RebootRequired) {
                    throw "Windows 구성 요소 복구가 재부팅을 요구하며 OCSP ISAPI DLL이 아직 없습니다. 서버를 재부팅한 뒤 동일한 Phase 120A 명령을 다시 실행하십시오. transcript=$($payloadRepair.Transcript)"
                }
                if ([string]::IsNullOrWhiteSpace($WindowsRepairSource)) {
                    throw "DISM/SFC가 알려진 모든 경로의 OCSP ISAPI DLL을 복구하지 못했습니다. 대상 서버와 동일한 Windows Server 빌드/에디션/언어 원본을 마운트하고 -WindowsRepairSource 'WIM:D:\sources\install.wim:<index>'를 추가하여 Phase 120A를 다시 실행하십시오. transcript=$($payloadRepair.Transcript)"
                }
                throw "지정한 WindowsRepairSource로도 OCSP ISAPI DLL을 복구하지 못했습니다. source=$WindowsRepairSource; transcript=$($payloadRepair.Transcript)"
            }
        }

        Write-Log WARN 'OCSP ISAPI payload가 존재합니다. certutil -vocsproot로 Microsoft /ocsp 응용 프로그램, AppPool, handler/restriction을 멱등 복구합니다.'
        $configurationChanged = $true
        $primary = Invoke-OcspVirtualRootProvisioning -RepairRoot $repairRoot -AttemptName 'Primary'
        $virtualRootAttempts += $primary
        if (-not $primary.Succeeded) {
            throw "certutil -vocsproot 실행 실패: ExitCode=$($primary.ExitCode); transcript=$($primary.Transcript)"
        }

        Set-Service -Name OCSPSvc -StartupType Automatic -ErrorAction Stop
        $ocspService = Get-Service -Name OCSPSvc -ErrorAction Stop
        if ($ocspService.Status -ne 'Running') { Start-Service -Name OCSPSvc -ErrorAction Stop }
        $webService = Get-Service -Name W3SVC -ErrorAction Stop
        if ($webService.Status -ne 'Running') { Start-Service -Name W3SVC -ErrorAction Stop } else { Restart-Service -Name W3SVC -Force -ErrorAction Stop }
        Start-Sleep -Seconds 3
        Import-Module WebAdministration -Force -ErrorAction Stop

        $afterVirtualRoot = Get-OcspIisEndpointState
        if ($afterVirtualRoot.ApplicationPoolExists -and [string]$afterVirtualRoot.ApplicationPoolState -ne 'Started') {
            Start-WebAppPool -Name ([string]$afterVirtualRoot.ApplicationPool) -ErrorAction Stop
            Start-Sleep -Seconds 2
            $afterVirtualRoot = Get-OcspIisEndpointState
        }

        if (-not $afterVirtualRoot.Healthy) {
            Write-Log WARN ("첫 번째 certutil -vocsproot 이후 누락 항목: {0}. Online Responder 역할은 이미 설치되어 있으므로 재설치하지 않고 가상 루트 구성을 한 번만 안전하게 재시도합니다." -f (@($afterVirtualRoot.MissingComponents) -join '; '))
            $retry = Invoke-OcspVirtualRootProvisioning -RepairRoot $repairRoot -AttemptName 'RetryAfterServices'
            $virtualRootAttempts += $retry
            if (-not $retry.Succeeded) {
                throw "두 번째 certutil -vocsproot 실행 실패: ExitCode=$($retry.ExitCode); transcript=$($retry.Transcript)"
            }
            Restart-Service -Name W3SVC -Force -ErrorAction Stop
            Restart-Service -Name OCSPSvc -Force -ErrorAction Stop
            Start-Sleep -Seconds 3
            Import-Module WebAdministration -Force -ErrorAction Stop
            $afterVirtualRoot = Get-OcspIisEndpointState
            if ($afterVirtualRoot.ApplicationPoolExists -and [string]$afterVirtualRoot.ApplicationPoolState -ne 'Started') {
                Start-WebAppPool -Name ([string]$afterVirtualRoot.ApplicationPool) -ErrorAction Stop
                Start-Sleep -Seconds 2
                $afterVirtualRoot = Get-OcspIisEndpointState
            }
        }

        if (-not $afterVirtualRoot.Healthy) {
            throw "certutil -vocsproot 재시도 후에도 OCSP IIS 구조 검증에 실패했습니다. Missing=$(@($afterVirtualRoot.MissingComponents) -join '; '); State=$($afterVirtualRoot | ConvertTo-Json -Compress -Depth 8)"
        }

        # Existing responder role, revocation configuration, and signer are intentionally preserved.
        # Install-AdcsOnlineResponder must not be called here: it fails when the role is already configured.
        $phase120D = $script:State.Phases['120D']
        if ($null -ne $phase120D -and [string]$phase120D.Status -eq 'Completed') {
            $definition = Get-OcspRevocationConfigurationDefinition
            $comState = Get-OcspComConfigurationState -Definition $definition
            $signers = @(Get-OcspSigningCertificateSummary)
            if (-not $comState.Found -or [int64]$comState.ErrorCode -ne 0 -or $signers.Count -eq 0) {
                throw "엔드포인트 복구 직후 기존 120D 구성 보존 검증 실패: Found=$($comState.Found); ErrorCode=$($comState.ErrorCode); SignerCount=$($signers.Count)"
            }
        }

        $mode = if ($null -ne $payloadRepair) {'DismSfcAndCertutilVocsproot'} else {'CertutilVocsproot'}
        return [pscustomobject]@{Changed=$true;RepairMode=$mode;RepairRoot=$repairRoot;IisBackupName=$iisBackupName;RegistryBackup=$registryBackup;PayloadRepair=$payloadRepair;VirtualRootProvisioning=@($virtualRootAttempts);Before=$BeforeState;After=$afterVirtualRoot;Rollback='NotRequired'}
    } catch {
        $primaryError = $_.Exception.Message
        $rollback = New-Object System.Collections.Generic.List[string]
        if ($configurationChanged -and $iisBackupCreated) {
            try { Restore-WebConfiguration -Name $iisBackupName -ErrorAction Stop; $rollback.Add('IIS=Restored') } catch { $rollback.Add("IIS=RestoreFailed:$($_.Exception.Message)") }
        } else {
            $rollback.Add('IIS=NotRequired')
        }
        if ($configurationChanged -and $registryBackupCreated -and (Test-Path -LiteralPath $registryBackup)) {
            try { Invoke-RegExeCaptured -Arguments @('import',$registryBackup) | Out-Null; $rollback.Add('OCSPSvcRegistry=Restored') } catch { $rollback.Add("OCSPSvcRegistry=RestoreFailed:$($_.Exception.Message)") }
        } else {
            $rollback.Add('OCSPSvcRegistry=NotRequired')
        }
        try { Restart-Service -Name W3SVC -Force -ErrorAction Stop; $rollback.Add('W3SVC=Restarted') } catch { $rollback.Add("W3SVC=RestartFailed:$($_.Exception.Message)") }
        try { Restart-Service -Name OCSPSvc -Force -ErrorAction Stop; $rollback.Add('OCSPSvc=Restarted') } catch { $rollback.Add("OCSPSvc=RestartFailed:$($_.Exception.Message)") }
        throw "$primaryError; EndpointRollback=$($rollback -join ';'); RepairRoot=$repairRoot"
    }
}

function Test-OcspEndpointTransport {
    param([Parameter(Mandatory=$true)][string]$Uri)
    # 빈 GET은 유효한 OCSP 요청이 아니므로 400/405/500도 전송 경로가 열렸다는 증거일 수 있습니다.
    # 이 검사는 OCSP Good/Revoked 의미 검증을 대체하지 않으며 오직 DNS/TCP/HTTP 도달성만 기록합니다.
    try {
        $response = Invoke-WebRequest -Uri $Uri -Method Get -UseBasicParsing -TimeoutSec 10 -ErrorAction Stop
        return [pscustomobject]@{Reachable=$true;StatusCode=[int]$response.StatusCode;Error=$null}
    } catch {
        $statusCode = $null
        if ($_.Exception.Response) { try { $statusCode = [int]$_.Exception.Response.StatusCode } catch { } }
        $reachable = ($null -ne $statusCode)
        return [pscustomobject]@{Reachable=$reachable;StatusCode=$statusCode;Error=$_.Exception.Message}
    }
}

function Get-LatestRemoteOcspDemoCertificate {
    $remoteExchange = "\\$($script:Config.MemberHost)\C$\PKI-Demo\Exchange"
    if (-not (Test-Path -LiteralPath $remoteExchange -ErrorAction Stop)) { throw "Member Exchange 관리 공유에 접근할 수 없습니다: $remoteExchange" }
    $candidate = Get-ChildItem -LiteralPath $remoteExchange -Filter 'ocsp-good-*.cer' -File -ErrorAction Stop | Sort-Object LastWriteTime -Descending | Select-Object -First 1
    if ($null -eq $candidate) { throw "Phase 120E가 내보낸 ocsp-good-*.cer를 찾지 못했습니다: $remoteExchange" }
    $cert = New-Object Security.Cryptography.X509Certificates.X509Certificate2 -ArgumentList $candidate.FullName
    if ($cert.Subject -ne "CN=$($script:Config.MemberWebFqdn)") { throw "OCSP 데모 인증서 Subject가 예상과 다릅니다: $($cert.Subject)" }
    return [pscustomobject]@{Path=$candidate.FullName;Certificate=$cert;SHA256=(Get-FileHash -LiteralPath $candidate.FullName -Algorithm SHA256).Hash}
}

function Invoke-Phase120A {
    $stage = '120A-Role-Service-Endpoint'
    Set-PhaseStageResult -PhaseId '120A' -Stage $stage -Status Started -Message '실제 OCSP ISAPI DLL 경로와 IIS /ocsp 응용 프로그램/AppPool/handler/restriction을 정확한 add 컬렉션으로 점검하고, certutil -vocsproot로 멱등 복구합니다. 이미 설치된 Online Responder 역할은 재설치하지 않습니다.'
    try {
        Ensure-WindowsFeature -Name 'ADCS-Online-Cert'
        $service = Get-Service -Name OCSPSvc -ErrorAction Stop
        if ($service.Status -ne 'Running') { Set-Service -Name OCSPSvc -StartupType Automatic -ErrorAction Stop; Start-Service -Name OCSPSvc -ErrorAction Stop }
        $beforeState = Get-OcspIisEndpointState
        $semanticBefore = Test-OcspCertificateSemanticResponse
        $repairRequired = (-not $beforeState.Healthy -or ($semanticBefore.Available -and -not $semanticBefore.Passed))
        $repair = if (-not $repairRequired) {
            [pscustomobject]@{Changed=$false;RepairMode='ExistingEndpointHealthy';RepairRoot=$null;IisBackupName=$null;RegistryBackup=$null;Before=$beforeState;After=$beforeState;Rollback='NotRequired'}
        } else {
            Repair-OcspIisEndpoint -BeforeState $beforeState
        }
        $afterState = Get-OcspIisEndpointState
        if (-not $afterState.Healthy) { throw "OCSP IIS endpoint final validation failed: $($afterState | ConvertTo-Json -Compress -Depth 6)" }

        $responderValidation = $null
        $phase120D = $script:State.Phases['120D']
        if ($null -ne $phase120D -and [string]$phase120D.Status -eq 'Completed') {
            $definition = Get-OcspRevocationConfigurationDefinition
            $comState = Get-OcspComConfigurationState -Definition $definition
            $signers = @(Get-OcspSigningCertificateSummary)
            if (-not $comState.Found -or [int64]$comState.ErrorCode -ne 0 -or $signers.Count -eq 0) {
                throw "Endpoint 복구 후 기존 120D Responder 구성 보존 검증 실패: Found=$($comState.Found); ErrorCode=$($comState.ErrorCode); SignerCount=$($signers.Count)"
            }
            $responderValidation = [pscustomobject]@{Checked=$true;Found=$comState.Found;ErrorCode=$comState.ErrorCode;SignerCount=$signers.Count;SignerThumbprint=$signers[0].Thumbprint}
        } else {
            $responderValidation = [pscustomobject]@{Checked=$false;Reason='Phase 120D is not Completed yet'}
        }

        $semantic = if ($repair.Changed) { Test-OcspCertificateSemanticResponse } else { $semanticBefore }
        if ($semantic.Available -and -not $semantic.Passed) {
            throw "실제 Phase 120E 인증서의 OCSP 응답 검증 실패: transcript=$($semantic.Transcript); context=$($semantic.Assessment.EndpointContext)"
        }
        $service = Get-Service -Name OCSPSvc -ErrorAction Stop
        $evidencePath = Write-PhaseEvidenceFile -PhaseId '120A' -Name 'Role-Service-Endpoint-Recovery' -Data ([ordered]@{Feature='ADCS-Online-Cert';ServiceStatus=$service.Status.ToString();OcspUrl=$script:Config.OcspUrl;Repair=$repair;FinalIisState=$afterState;ResponderConfigurationPreserved=$responderValidation;SemanticCertificateTest=$semantic;Notice='HTTP transport and certificate-specific OCSP verification are recorded separately.'})
        Set-PhaseValidation -PhaseId '120A' -ValidationStatus 'OcspEndpointValidated' -Evidence @("EvidenceFile=$evidencePath","RepairMode=$($repair.RepairMode)","OCSPSvc=$($service.Status)","IIS=$($afterState.IisPath)") -Message 'OCSP IIS application/ISAPI/서비스와 실제 인증서 응답을 검증했습니다. 인증서가 아직 없으면 120E에서 semantic Good을 검증합니다.'
        Set-PhaseStageResult -PhaseId '120A' -Stage $stage -Status Passed -Message 'OCSP IIS 엔드포인트 404 복구/검증 PASS' -Evidence @("EvidenceFile=$evidencePath","RepairMode=$($repair.RepairMode)","HTTP=$($afterState.Transport.StatusCode)","SemanticAvailable=$($semantic.Available)")
        return [pscustomobject]@{Service=$service.Status.ToString();RepairMode=$repair.RepairMode;IisState=$afterState;ResponderValidation=$responderValidation;SemanticTest=$semantic;EvidenceFile=$evidencePath}
    } catch {
        Set-PhaseStageResult -PhaseId '120A' -Stage $stage -Status Failed -Message $_.Exception.Message -Evidence @("Error=$($_.Exception.Message)")
        throw
    }
}

function Test-OcspTemplateAccessRule {
    param(
        [Parameter(Mandatory=$true)]$Acl,
        [Parameter(Mandatory=$true)][Security.Principal.SecurityIdentifier]$ComputerSid,
        [Parameter(Mandatory=$true)][DirectoryServices.ActiveDirectoryRights]$Rights,
        [guid]$ExtendedRightGuid = [guid]::Empty,
        [Security.AccessControl.AccessControlType]$AccessControlType = [Security.AccessControl.AccessControlType]::Allow
    )
    foreach ($rule in @($Acl.Access)) {
        if ($rule.AccessControlType -ne $AccessControlType) { continue }
        $ruleSid = $null
        try { $ruleSid = $rule.IdentityReference.Translate([Security.Principal.SecurityIdentifier]) } catch { continue }
        if ([string]$ruleSid.Value -cne [string]$ComputerSid.Value) { continue }
        if (([int]$rule.ActiveDirectoryRights -band [int]$Rights) -ne [int]$Rights) { continue }
        if ($ExtendedRightGuid -ne [guid]::Empty) {
            # ObjectType Guid.Empty는 모든 Extended Right를 허용하는 ACE입니다.
            if ($rule.ObjectType -ne [guid]::Empty -and $rule.ObjectType -ne $ExtendedRightGuid) { continue }
        }
        return $true
    }
    return $false
}

function Get-OcspTemplateAclState {
    param(
        [Parameter(Mandatory=$true)]$Acl,
        [Parameter(Mandatory=$true)][Security.Principal.SecurityIdentifier]$ComputerSid
    )
    $read = Test-OcspTemplateAccessRule -Acl $Acl -ComputerSid $ComputerSid -Rights ([DirectoryServices.ActiveDirectoryRights]::GenericRead)
    $enroll = Test-OcspTemplateAccessRule -Acl $Acl -ComputerSid $ComputerSid -Rights ([DirectoryServices.ActiveDirectoryRights]::ExtendedRight) -ExtendedRightGuid ([guid]$script:Config.OcspEnrollRightGuid)
    $autoEnroll = Test-OcspTemplateAccessRule -Acl $Acl -ComputerSid $ComputerSid -Rights ([DirectoryServices.ActiveDirectoryRights]::ExtendedRight) -ExtendedRightGuid ([guid]$script:Config.OcspAutoEnrollRightGuid)
    $denyRead = Test-OcspTemplateAccessRule -Acl $Acl -ComputerSid $ComputerSid -Rights ([DirectoryServices.ActiveDirectoryRights]::GenericRead) -AccessControlType ([Security.AccessControl.AccessControlType]::Deny)
    $denyEnroll = Test-OcspTemplateAccessRule -Acl $Acl -ComputerSid $ComputerSid -Rights ([DirectoryServices.ActiveDirectoryRights]::ExtendedRight) -ExtendedRightGuid ([guid]$script:Config.OcspEnrollRightGuid) -AccessControlType ([Security.AccessControl.AccessControlType]::Deny)
    $denyAutoEnroll = Test-OcspTemplateAccessRule -Acl $Acl -ComputerSid $ComputerSid -Rights ([DirectoryServices.ActiveDirectoryRights]::ExtendedRight) -ExtendedRightGuid ([guid]$script:Config.OcspAutoEnrollRightGuid) -AccessControlType ([Security.AccessControl.AccessControlType]::Deny)
    $passed = ([bool]$read -and [bool]$enroll -and [bool]$autoEnroll -and -not [bool]$denyRead -and -not [bool]$denyEnroll -and -not [bool]$denyAutoEnroll)
    [pscustomobject]@{Read=[bool]$read;Enroll=[bool]$enroll;AutoEnroll=[bool]$autoEnroll;DenyRead=[bool]$denyRead;DenyEnroll=[bool]$denyEnroll;DenyAutoEnroll=[bool]$denyAutoEnroll;Passed=$passed}
}

function Add-OcspTemplateAccessRule {
    param(
        [Parameter(Mandatory=$true)]$Acl,
        [Parameter(Mandatory=$true)][Security.Principal.SecurityIdentifier]$ComputerSid,
        [Parameter(Mandatory=$true)][ValidateSet('Read','Enroll','AutoEnroll')][string]$Kind
    )
    $allow = [Security.AccessControl.AccessControlType]::Allow
    if ($Kind -eq 'Read') {
        $rule = New-Object DirectoryServices.ActiveDirectoryAccessRule -ArgumentList @($ComputerSid,[DirectoryServices.ActiveDirectoryRights]::GenericRead,$allow)
    } else {
        $rightGuid = if ($Kind -eq 'Enroll') { [guid]$script:Config.OcspEnrollRightGuid } else { [guid]$script:Config.OcspAutoEnrollRightGuid }
        $rule = New-Object DirectoryServices.ActiveDirectoryAccessRule -ArgumentList @($ComputerSid,[DirectoryServices.ActiveDirectoryRights]::ExtendedRight,$allow,$rightGuid,[DirectoryServices.ActiveDirectorySecurityInheritance]::None)
    }
    [void]$Acl.AddAccessRule($rule)
}

function Get-OcspTemplateDirectoryServer {
    <#
      Menu 120B의 읽기, 쓰기, 검증, 롤백을 동일한 쓰기 가능한 DC에 고정합니다.
      현재 호스트가 쓰기 가능한 DC이면 해당 DC를 우선 사용하여 교차 DC 복제 경합을 피합니다.
    #>
    Import-Module ActiveDirectory -ErrorAction Stop
    $server = $null
    try {
        $localDc = Get-ADDomainController -Identity $script:DeploymentHost -ErrorAction Stop
        $isReadOnly = [bool](Get-ObjectPropertyValue -Object $localDc -Name 'IsReadOnly' -Default $false)
        $localHostName = [string](Get-ObjectPropertyValue -Object $localDc -Name 'HostName' -Default '')
        if (-not $isReadOnly -and -not [string]::IsNullOrWhiteSpace($localHostName)) { $server = $localHostName }
    } catch {
        # Member 서버 또는 DC 조회 실패 시 아래 쓰기 가능 DC 검색으로 전환합니다.
    }
    if ([string]::IsNullOrWhiteSpace([string]$server)) {
        $discovered = Get-ADDomainController -Discover -Writable -ErrorAction Stop
        $server = [string](Get-ObjectPropertyValue -Object $discovered -Name 'HostName' -Default '')
    }
    if ([string]::IsNullOrWhiteSpace([string]$server)) { throw 'OCSP 템플릿 ACL 작업에 사용할 쓰기 가능한 도메인 컨트롤러를 찾지 못했습니다.' }
    $server = $server.TrimEnd('.')
    $rootDse = Get-ADRootDSE -Server $server -ErrorAction Stop
    $configuration = [string](Get-ObjectPropertyValue -Object $rootDse -Name 'configurationNamingContext' -Default '')
    if ([string]::IsNullOrWhiteSpace($configuration)) { throw "쓰기 가능한 DC의 Configuration Naming Context를 읽지 못했습니다: $server" }
    return $server
}

function New-OcspTemplateLdapConnection {
    param([Parameter(Mandatory=$true)][string]$Server)

    # v2.3.27 FIX: DirectoryEntry.Options.SecurityMasks is not exposed consistently by every
    # Windows PowerShell 5.1 / ADSI runtime. Use the LDAP SD Flags control directly instead.
    Add-Type -AssemblyName System.DirectoryServices.Protocols -ErrorAction Stop
    $identifier = New-Object System.DirectoryServices.Protocols.LdapDirectoryIdentifier -ArgumentList @($Server,389,$true,$false)
    $connection = New-Object System.DirectoryServices.Protocols.LdapConnection -ArgumentList @($identifier)
    try {
        $connection.AuthType = [System.DirectoryServices.Protocols.AuthType]::Negotiate
        $connection.SessionOptions.ProtocolVersion = 3
        $connection.SessionOptions.Signing = $true
        $connection.SessionOptions.Sealing = $true
        $connection.Timeout = New-TimeSpan -Seconds 30
        $connection.Bind()
        return $connection
    } catch {
        try { $connection.Dispose() } catch { }
        throw
    }
}

function Get-OcspTemplateDirectoryAcl {
    param(
        [Parameter(Mandatory=$true)][string]$Server,
        [Parameter(Mandatory=$true)][string]$DistinguishedName
    )
    $connection = $null
    try {
        $connection = New-OcspTemplateLdapConnection -Server $Server
        $request = New-Object System.DirectoryServices.Protocols.SearchRequest
        $request.DistinguishedName = $DistinguishedName
        $request.Filter = '(objectClass=*)'
        $request.Scope = [System.DirectoryServices.Protocols.SearchScope]::Base
        [void]$request.Attributes.Add('nTSecurityDescriptor')
        $control = New-Object System.DirectoryServices.Protocols.SecurityDescriptorFlagControl -ArgumentList ([System.DirectoryServices.Protocols.SecurityMasks]::Dacl)
        $control.IsCritical = $true
        [void]$request.Controls.Add($control)

        $response = [System.DirectoryServices.Protocols.SearchResponse]$connection.SendRequest($request)
        if ($response.ResultCode -ne [System.DirectoryServices.Protocols.ResultCode]::Success) {
            throw "OCSP 템플릿 DACL LDAP 조회 실패: server=$Server; result=$($response.ResultCode); message=$($response.ErrorMessage)"
        }
        if ($response.Entries.Count -ne 1) {
            throw "OCSP 템플릿 DACL LDAP 조회 결과가 정확히 1개가 아닙니다: server=$Server; count=$($response.Entries.Count); dn=$DistinguishedName"
        }
        $attribute = $response.Entries[0].Attributes['nTSecurityDescriptor']
        if ($null -eq $attribute -or $attribute.Count -ne 1) {
            throw "OCSP 템플릿 nTSecurityDescriptor를 읽지 못했습니다: server=$Server; dn=$DistinguishedName"
        }
        $binary = [byte[]]$attribute[0]
        $sections = [Security.AccessControl.AccessControlSections]::Access
        $acl = New-Object DirectoryServices.ActiveDirectorySecurity
        $acl.SetSecurityDescriptorBinaryForm($binary,$sections)
        $sddl = $acl.GetSecurityDescriptorSddlForm($sections)
        return [pscustomobject]@{
            Server=$Server
            DistinguishedName=$DistinguishedName
            LdapPath="LDAP://$Server/$DistinguishedName"
            Sections=$sections
            Sddl=$sddl
            Acl=$acl
            Api='System.DirectoryServices.Protocols; LDAP_SERVER_SD_FLAGS_OID; DACL'
        }
    } finally {
        if ($null -ne $connection) { try { $connection.Dispose() } catch { } }
    }
}

function Set-OcspTemplateDirectoryAcl {
    param(
        [Parameter(Mandatory=$true)][string]$Server,
        [Parameter(Mandatory=$true)][string]$DistinguishedName,
        [Parameter(Mandatory=$true)][DirectoryServices.ActiveDirectorySecurity]$Acl
    )
    $connection = $null
    try {
        $connection = New-OcspTemplateLdapConnection -Server $Server
        $binary = [byte[]]$Acl.GetSecurityDescriptorBinaryForm()
        if ($null -eq $binary -or $binary.Length -eq 0) { throw '쓰기 전 OCSP 템플릿 DACL 이진화에 실패했습니다.' }

        $modification = New-Object System.DirectoryServices.Protocols.DirectoryAttributeModification
        $modification.Name = 'nTSecurityDescriptor'
        $modification.Operation = [System.DirectoryServices.Protocols.DirectoryAttributeOperation]::Replace
        [void]$modification.Add($binary)

        $request = New-Object System.DirectoryServices.Protocols.ModifyRequest
        $request.DistinguishedName = $DistinguishedName
        [void]$request.Modifications.Add($modification)
        $control = New-Object System.DirectoryServices.Protocols.SecurityDescriptorFlagControl -ArgumentList ([System.DirectoryServices.Protocols.SecurityMasks]::Dacl)
        $control.IsCritical = $true
        [void]$request.Controls.Add($control)

        $response = [System.DirectoryServices.Protocols.ModifyResponse]$connection.SendRequest($request)
        if ($response.ResultCode -ne [System.DirectoryServices.Protocols.ResultCode]::Success) {
            throw "OCSP 템플릿 DACL LDAP 쓰기 실패: server=$Server; result=$($response.ResultCode); message=$($response.ErrorMessage)"
        }
    } finally {
        if ($null -ne $connection) { try { $connection.Dispose() } catch { } }
    }
    return (Get-OcspTemplateDirectoryAcl -Server $Server -DistinguishedName $DistinguishedName)
}

function Get-OcspSigningTemplateReadiness {
    param([string]$DirectoryServer)
    Import-Module ActiveDirectory -ErrorAction Stop
    Import-Module ADCSAdministration -ErrorAction SilentlyContinue
    if ([string]::IsNullOrWhiteSpace($DirectoryServer)) { $DirectoryServer = Get-OcspTemplateDirectoryServer }
    $configuration = (Get-ADRootDSE -Server $DirectoryServer -ErrorAction Stop).configurationNamingContext
    $templateDn = "CN=$($script:Config.OcspSigningTemplate),CN=Certificate Templates,CN=Public Key Services,CN=Services,$configuration"
    $template = Get-ADObject -Identity $templateDn -Server $DirectoryServer -Properties displayName,pKIExtendedKeyUsage,msPKI-Enrollment-Flag -ErrorAction Stop
    $ocspEku = '1.3.6.1.5.5.7.3.9'
    $ekuPresent = (@($template.pKIExtendedKeyUsage) -contains $ocspEku)
    $computer = Get-ADComputer -Identity $script:Config.IssuingHost -Server $DirectoryServer -Properties DNSHostName -ErrorAction Stop
    $computerSid = [Security.Principal.SecurityIdentifier]$computer.SID
    if ($null -eq $computerSid) { throw "Responder 컴퓨터 SID를 읽지 못했습니다: $($script:Config.IssuingHost)" }
    $aclContext = Get-OcspTemplateDirectoryAcl -Server $DirectoryServer -DistinguishedName $templateDn
    $aclState = Get-OcspTemplateAclState -Acl $aclContext.Acl -ComputerSid $computerSid
    if (Get-Command Get-CATemplate -ErrorAction SilentlyContinue) {
        $published = (@(Get-CATemplate -ErrorAction Stop | Where-Object { $_.Name -eq $script:Config.OcspSigningTemplate }).Count -gt 0)
    } else {
        $publishedResult = Invoke-NativeWithResult -FilePath 'certutil.exe' -Arguments @('-CATemplates') -Quiet
        $published = ($publishedResult.ExitCode -eq 0 -and ((@($publishedResult.Output) -join "`n") -match ('(?im)\b' + [regex]::Escape($script:Config.OcspSigningTemplate) + '\b')))
    }
    [pscustomobject]@{
        DirectoryServer=$DirectoryServer
        TemplateDn=$templateDn
        TemplatePath=$aclContext.LdapPath
        DisplayName=[string]$template.displayName
        InternalName=$script:Config.OcspSigningTemplate
        OcspSigningEku=$ocspEku
        EkuPresent=[bool]$ekuPresent
        Published=[bool]$published
        ComputerSamAccountName=[string]$computer.SamAccountName
        ComputerDnsHostName=[string]$computer.DNSHostName
        ComputerSid=[string]$computerSid.Value
        Acl=$aclState
        Passed=([bool]$ekuPresent -and [bool]$published -and [bool]$aclState.Passed)
    }
}

function Get-OcspSigningCertificateSummary {
    $ocspEku = '1.3.6.1.5.5.7.3.9'
    $caCertificate = Get-ActiveCaCertificate -CAName $script:Config.IssuingCAName
    $now = Get-Date
    $results = New-Object System.Collections.Generic.List[object]
    foreach ($certificate in @(Get-ChildItem Cert:\LocalMachine\My -ErrorAction Stop)) {
        $ekuOids = @($certificate.EnhancedKeyUsageList | ForEach-Object { [string]$_.ObjectId })
        if (@($ekuOids) -notcontains $ocspEku) { continue }
        if (-not $certificate.HasPrivateKey) { continue }
        if ($certificate.NotBefore -gt $now -or $certificate.NotAfter -le $now) { continue }
        if ([string]$certificate.Issuer -ine [string]$caCertificate.Subject) { continue }
        $results.Add([pscustomobject]@{
            Subject=$certificate.Subject
            Issuer=$certificate.Issuer
            Thumbprint=$certificate.Thumbprint
            SerialNumber=$certificate.SerialNumber
            HasPrivateKey=[bool]$certificate.HasPrivateKey
            NotBefore=$certificate.NotBefore.ToString('o')
            NotAfter=$certificate.NotAfter.ToString('o')
            OcspSigningEku=$true
        })
    }
    return @($results.ToArray())
}

function Get-OcspSigningCertificateInventory {
    # 실패 시 단순 "없음" 대신 어느 조건이 맞지 않았는지 증적에 남깁니다.
    $ocspEku = '1.3.6.1.5.5.7.3.9'
    $caCertificate = Get-ActiveCaCertificate -CAName $script:Config.IssuingCAName
    $now = Get-Date
    $results = New-Object System.Collections.Generic.List[object]
    foreach ($certificate in @(Get-ChildItem Cert:\LocalMachine\My -ErrorAction Stop)) {
        $ekuOids = @($certificate.EnhancedKeyUsageList | ForEach-Object { [string]$_.ObjectId })
        $ekuPresent = (@($ekuOids) -contains $ocspEku)
        if (-not $ekuPresent) { continue }
        $isCurrent = ($certificate.NotBefore -le $now -and $certificate.NotAfter -gt $now)
        $issuerMatches = ([string]$certificate.Issuer -ieq [string]$caCertificate.Subject)
        $results.Add([pscustomobject]@{
            Subject=$certificate.Subject
            Issuer=$certificate.Issuer
            ExpectedIssuer=$caCertificate.Subject
            Thumbprint=$certificate.Thumbprint
            SerialNumber=$certificate.SerialNumber
            HasPrivateKey=[bool]$certificate.HasPrivateKey
            NotBefore=$certificate.NotBefore.ToString('o')
            NotAfter=$certificate.NotAfter.ToString('o')
            OcspSigningEku=$ekuPresent
            IsCurrent=$isCurrent
            IssuerMatchesActiveCa=$issuerMatches
            Eligible=($ekuPresent -and [bool]$certificate.HasPrivateKey -and $isCurrent -and $issuerMatches)
        })
    }
    return @($results.ToArray())
}

function Request-OcspSigningCertificate {
    param([Parameter(Mandatory=$true)][datetime]$Since)

    $started = Get-Date
    $before = @(Get-OcspSigningCertificateSummary)
    $beforeThumbprints = @($before | ForEach-Object { [string]$_.Thumbprint })
    $certificates = @($before)
    $pulseResult = $null
    $certreqResult = $null
    $mode = 'Existing'

    if ($certificates.Count -eq 0) {
        # 먼저 표준 자동 등록 경로를 재평가합니다. SigningFlags 0x25D가 이미 서비스에 커밋된 상태입니다.
        $mode = 'AutoEnrollmentPulse'
        $pulseResult = Invoke-NativeWithResult -FilePath 'certutil.exe' -Arguments @('-pulse') -Quiet
        for ($attempt=1; $attempt -le 6; $attempt++) {
            $certificates = @(Get-OcspSigningCertificateSummary)
            if ($certificates.Count -gt 0) { break }
            if ($attempt -lt 6) { Start-Sleep -Seconds 5 }
        }
    }

    if ($certificates.Count -eq 0) {
        # GPO 자동 등록 트리거에만 의존하지 않고, 이미 검증된 컴퓨터 Enroll 권한으로
        # OCSPResponseSigning 템플릿을 LocalMachine 컨텍스트에 명시 등록합니다.
        $mode = 'ExplicitMachineEnrollment'
        $certreqResult = Invoke-NativeWithResult -FilePath 'certreq.exe' -Arguments @('-enroll','-machine','-q',$script:Config.OcspSigningTemplate) -Quiet
        for ($attempt=1; $attempt -le 12; $attempt++) {
            $certificates = @(Get-OcspSigningCertificateSummary)
            if ($certificates.Count -gt 0) { break }
            if ($attempt -lt 12) { Start-Sleep -Seconds 5 }
        }
    }

    if ($certificates.Count -eq 0) {
        $events = @(Get-OcspEnrollmentFailureEvents -Since $Since)
        $inventory = @(Get-OcspSigningCertificateInventory)
        $certreqExit = if ($null -eq $certreqResult) { 'NotRun' } else { [string]$certreqResult.ExitCode }
        $certreqText = if ($null -eq $certreqResult) { 'NotRun' } else { (@($certreqResult.Output) -join ' | ') }
        if ($certreqText.Length -gt 2000) { $certreqText = $certreqText.Substring(0,2000) }
        $eventText = if ($events.Count -eq 0) { 'None' } else { (@($events | ForEach-Object { "Id=$($_.Id),Time=$($_.TimeCreated),Message=$($_.Message)" }) -join ' | ') }
        if ($eventText.Length -gt 2000) { $eventText = $eventText.Substring(0,2000) }
        throw "OCSP Signing 인증서 등록 실패: 자동 등록 및 certreq 컴퓨터 컨텍스트 명시 등록 후에도 유효 signer가 없습니다. certreqExit=$certreqExit; certreqOutput=$certreqText; Events=$eventText; InventoryCount=$($inventory.Count)"
    }

    $newThumbprints = @($certificates | Where-Object { @($beforeThumbprints) -notcontains [string]$_.Thumbprint } | ForEach-Object { [string]$_.Thumbprint })
    $pulseEvidence = if ($null -eq $pulseResult) { $null } else { [ordered]@{ExitCode=$pulseResult.ExitCode;Output=@($pulseResult.Output)} }
    $certreqEvidence = if ($null -eq $certreqResult) { $null } else { [ordered]@{ExitCode=$certreqResult.ExitCode;Arguments=@($certreqResult.Arguments);Output=@($certreqResult.Output)} }
    return [pscustomobject]@{
        Mode=$mode
        Started=$started.ToString('o')
        Completed=(Get-Date).ToString('o')
        ExistingBefore=@($before)
        Pulse=$pulseEvidence
        CertReq=$certreqEvidence
        Certificates=@($certificates)
        NewThumbprints=@($newThumbprints)
    }
}

function Get-OcspEnrollmentFailureEvents {
    param([Parameter(Mandatory=$true)][datetime]$Since)
    $events = New-Object System.Collections.Generic.List[object]
    foreach ($logName in @('Application','Microsoft-Windows-OnlineResponder/Operational')) {
        try {
            $candidates = @(Get-WinEvent -FilterHashtable @{LogName=$logName;StartTime=$Since;Id=@(23,34)} -ErrorAction Stop)
            foreach ($event in $candidates) {
                if ([string]$event.ProviderName -notmatch '(?i)(OnlineResponder|OCSP)') { continue }
                $events.Add([pscustomobject]@{
                    TimeCreated=$event.TimeCreated.ToString('o')
                    Id=[int]$event.Id
                    ProviderName=[string]$event.ProviderName
                    RecordId=[long]$event.RecordId
                    Message=[string]$event.Message
                    LogName=$logName
                })
            }
        } catch {
            # 운영 로그가 없거나 비활성화된 서버에서도 Application 로그 검증을 계속합니다.
        }
    }
    return @($events.ToArray() | Sort-Object TimeCreated,RecordId -Unique)
}

function Invoke-Phase120B {
    Assert-LocalPhaseCompleted -PhaseIds @('120A')
    $stage = '120B-Response-Signing-Template-Acl'
    Set-PhaseStageResult -PhaseId '120B' -Stage $stage -Status Started -Message 'OCSP Response Signing 템플릿을 게시하고 Responder 컴퓨터의 Read/Enroll/Autoenroll 최소 권한을 백업 후 멱등 구성합니다.'
    $aclChanged = $false
    $aclWriteAttempted = $false
    $aclRollback = 'NotRequired'
    $directoryServer = $null
    $templateDn = $null
    $templatePath = $null
    $beforeSddl = $null
    $aclBackupFile = $null
    try {
        Import-Module ActiveDirectory -ErrorAction Stop
        Import-Module ADCSAdministration -ErrorAction SilentlyContinue
        $directoryServer = Get-OcspTemplateDirectoryServer
        $configuration = (Get-ADRootDSE -Server $directoryServer -ErrorAction Stop).configurationNamingContext
        $templateDn = "CN=$($script:Config.OcspSigningTemplate),CN=Certificate Templates,CN=Public Key Services,CN=Services,$configuration"
        $template = Get-ADObject -Identity $templateDn -Server $directoryServer -Properties displayName,pKIExtendedKeyUsage,msPKI-Enrollment-Flag -ErrorAction Stop
        $ocspEku = '1.3.6.1.5.5.7.3.9'
        if (@($template.pKIExtendedKeyUsage) -notcontains $ocspEku) { throw "템플릿에 OCSP Signing EKU가 없습니다: $templateDn" }

        $publishedBefore = $false
        if (Get-Command Get-CATemplate -ErrorAction SilentlyContinue) {
            $publishedBefore = (@(Get-CATemplate -ErrorAction Stop | Where-Object { $_.Name -eq $script:Config.OcspSigningTemplate }).Count -gt 0)
            if (-not $publishedBefore) { Add-CATemplate -Name $script:Config.OcspSigningTemplate -ErrorAction Stop | Out-Null }
            $publishedAfter = (@(Get-CATemplate -ErrorAction Stop | Where-Object { $_.Name -eq $script:Config.OcspSigningTemplate }).Count -gt 0)
        } else {
            $before = Invoke-NativeWithResult -FilePath 'certutil.exe' -Arguments @('-CATemplates') -Quiet
            $publishedBefore = ((@($before.Output) -join "`n") -match ('(?im)\b' + [regex]::Escape($script:Config.OcspSigningTemplate) + '\b'))
            if (-not $publishedBefore) { Invoke-Native -FilePath 'certutil.exe' -Arguments @('-SetCATemplates',("+{0}" -f $script:Config.OcspSigningTemplate)) | Out-Null }
            $after = Invoke-NativeWithResult -FilePath 'certutil.exe' -Arguments @('-CATemplates') -Quiet
            $publishedAfter = ($after.ExitCode -eq 0 -and ((@($after.Output) -join "`n") -match ('(?im)\b' + [regex]::Escape($script:Config.OcspSigningTemplate) + '\b')))
        }
        if (-not $publishedAfter) { throw "Issuing CA 템플릿 게시 사후 검증 실패: $($script:Config.OcspSigningTemplate)" }

        $computer = Get-ADComputer -Identity $script:Config.IssuingHost -Server $directoryServer -Properties DNSHostName -ErrorAction Stop
        $computerSid = [Security.Principal.SecurityIdentifier]$computer.SID
        if ($null -eq $computerSid) { throw "Responder 컴퓨터 SID를 읽지 못했습니다: $($script:Config.IssuingHost)" }

        $aclContext = Get-OcspTemplateDirectoryAcl -Server $directoryServer -DistinguishedName $templateDn
        $templatePath = $aclContext.LdapPath
        $acl = $aclContext.Acl
        $sections = $aclContext.Sections
        $beforeSddl = $aclContext.Sddl
        $beforeAclState = Get-OcspTemplateAclState -Acl $acl -ComputerSid $computerSid

        $backupDirectory = Join-Path $script:Config.RecoveryRoot ("Phase-120B-{0}-{1}" -f (Get-Date -Format 'yyyyMMdd-HHmmss'),$script:ExecutionId)
        Ensure-Directory -Path $backupDirectory
        $aclBackupFile = Join-Path $backupDirectory ("{0}-template-dacl-before.sddl" -f $script:Config.OcspSigningTemplate)
        [IO.File]::WriteAllText($aclBackupFile,$beforeSddl,(New-Object Text.UTF8Encoding($true)))
        Add-ResourceRecord -Type 'File' -Name $aclBackupFile -Args "Phase 120B OCSP signing template DACL backup; DC=$directoryServer; LDAP=$templatePath"

        $addedRights = New-Object System.Collections.Generic.List[string]
        if (-not $beforeAclState.Read) { Add-OcspTemplateAccessRule -Acl $acl -ComputerSid $computerSid -Kind Read; $addedRights.Add('Read') }
        if (-not $beforeAclState.Enroll) { Add-OcspTemplateAccessRule -Acl $acl -ComputerSid $computerSid -Kind Enroll; $addedRights.Add('Enroll') }
        if (-not $beforeAclState.AutoEnroll) { Add-OcspTemplateAccessRule -Acl $acl -ComputerSid $computerSid -Kind AutoEnroll; $addedRights.Add('AutoEnroll') }
        if ($addedRights.Count -gt 0) {
            $aclWriteAttempted = $true
            $afterWrite = Set-OcspTemplateDirectoryAcl -Server $directoryServer -DistinguishedName $templateDn -Acl $acl
            $templatePath = $afterWrite.LdapPath
            $aclChanged = $true
        }

        $readiness = Get-OcspSigningTemplateReadiness -DirectoryServer $directoryServer
        if (-not $readiness.Passed) {
            throw "OCSP 템플릿 준비 상태 사후 검증 실패: Published=$($readiness.Published); EKU=$($readiness.EkuPresent); Read=$($readiness.Acl.Read); Enroll=$($readiness.Acl.Enroll); AutoEnroll=$($readiness.Acl.AutoEnroll); DenyRead=$($readiness.Acl.DenyRead); DenyEnroll=$($readiness.Acl.DenyEnroll); DenyAutoEnroll=$($readiness.Acl.DenyAutoEnroll)"
        }

        # 컴퓨터 인증서 자동 등록 정책을 즉시 재평가합니다. 실제 OCSP signer 선택/발급은 120D가
        # SigningFlags 0x25D로 구성을 커밋하고 OCSPSvc를 재시작한 뒤 최종 검증합니다.
        $pulse = Invoke-NativeWithResult -FilePath 'certutil.exe' -Arguments @('-pulse') -Quiet
        if ($pulse.ExitCode -ne 0) { Write-Log WARN "certutil -pulse 종료 코드가 0이 아닙니다: $($pulse.ExitCode). 120D의 OCSPSvc 자동 등록 검증을 계속 사용합니다." }
        $signingCertificates = @(Get-OcspSigningCertificateSummary)
        $evidencePath = Write-PhaseEvidenceFile -PhaseId '120B' -Name 'OCSP-Response-Signing-Template-Acl' -Data ([ordered]@{
            DirectoryServer=$directoryServer
            LdapPath=$templatePath
            AclApi='System.DirectoryServices.Protocols; LDAP_SERVER_SD_FLAGS_OID; SecurityMasks.Dacl; nTSecurityDescriptor Replace; same-DC reread'
            TemplateDn=$templateDn
            DisplayName=$template.displayName
            InternalName=$script:Config.OcspSigningTemplate
            OcspSigningEku=$ocspEku
            PublishedBefore=$publishedBefore
            PublishedAfter=$publishedAfter
            ResponderComputer=[ordered]@{SamAccountName=$computer.SamAccountName;DNSHostName=$computer.DNSHostName;SID=$computerSid.Value}
            DaclBackup=$aclBackupFile
            AclBefore=$beforeAclState
            RightsAdded=@($addedRights.ToArray())
            AclAfter=$readiness.Acl
            AclRollback=$aclRollback
            AutoEnrollmentPulse=[ordered]@{ExitCode=$pulse.ExitCode;Output=@($pulse.Output)}
            ExistingValidSigningCertificates=@($signingCertificates)
            FinalSignerValidation='Phase 120D requires OCSP Signing EKU, private key, direct Issuing CA issuer, COM ErrorCode=0, and no new Event ID 23/34.'
        })
        Set-PhaseStageResult -PhaseId '120B' -Stage $stage -Status Passed -Message 'OCSP 서명 템플릿 게시/EKU와 Responder 컴퓨터 Read/Enroll/Autoenroll ACL 구성 PASS' -Evidence @("EvidenceFile=$evidencePath","DirectoryServer=$directoryServer","LDAP=$templatePath","Computer=$($computer.SamAccountName)","SID=$($computerSid.Value)","RightsAdded=$(@($addedRights.ToArray()) -join ',')","DaclBackup=$aclBackupFile","AclRollback=$aclRollback")
        return [pscustomobject]@{Template=$script:Config.OcspSigningTemplate;Published=$publishedAfter;DirectoryServer=$directoryServer;LdapPath=$templatePath;Computer=$computer.SamAccountName;Acl=$readiness.Acl;RightsAdded=@($addedRights.ToArray());DaclBackup=$aclBackupFile;AclRollback=$aclRollback;ExistingSigningCertificates=@($signingCertificates);EvidenceFile=$evidencePath}
    } catch {
        $primaryError = $_.Exception.Message
        if ($aclWriteAttempted -and -not [string]::IsNullOrWhiteSpace($beforeSddl) -and -not [string]::IsNullOrWhiteSpace($directoryServer) -and -not [string]::IsNullOrWhiteSpace($templateDn)) {
            try {
                $restoreContext = Get-OcspTemplateDirectoryAcl -Server $directoryServer -DistinguishedName $templateDn
                $restoreAcl = $restoreContext.Acl
                $restoreAcl.SetSecurityDescriptorSddlForm($beforeSddl,[Security.AccessControl.AccessControlSections]::Access)
                $restored = Set-OcspTemplateDirectoryAcl -Server $directoryServer -DistinguishedName $templateDn -Acl $restoreAcl
                if ([string]$restored.Sddl -cne [string]$beforeSddl) { throw '원래 SDDL을 다시 읽었지만 백업 SDDL과 일치하지 않습니다.' }
                $aclChanged = $false
                $aclRollback = 'RestoredAndVerified'
            } catch {
                $aclRollback = "Failed: $($_.Exception.Message)"
            }
        }
        $failureMessage = "$primaryError; AclRollback=$aclRollback"
        try { Set-PhaseStageResult -PhaseId '120B' -Stage $stage -Status Failed -Message $failureMessage -Evidence @("Error=$primaryError","DirectoryServer=$directoryServer","TemplateDn=$templateDn","TemplatePath=$templatePath","AclChanged=$aclChanged","AclWriteAttempted=$aclWriteAttempted","DaclBackup=$aclBackupFile","AclRollback=$aclRollback") } catch { }
        throw $failureMessage
    }
}

function Invoke-Phase120C {
    Assert-LocalPhaseCompleted -PhaseIds @('120A','120B')
    $stage = '120C-Issuing-CA-OCSP-AIA'
    Set-PhaseStageResult -PhaseId '120C' -Stage $stage -Status Started -Message 'Issuing CA CACertPublicationURLs에 32:<OCSP URL>을 멱등 추가합니다.'
    try {
        $active = Get-CaConfigurationName
        if ($active -ne $script:Config.IssuingCAName) { throw "활성 CA가 예상 Issuing CA와 다릅니다: actual=$active expected=$($script:Config.IssuingCAName)" }
        $path = "HKLM:\SYSTEM\CurrentControlSet\Services\CertSvc\Configuration\$active"
        $before = @((Get-ItemProperty -Path $path -Name CACertPublicationURLs -ErrorAction Stop).CACertPublicationURLs)
        $expected = "32:$($script:Config.OcspUrl)"
        [string[]]$after = @($before)
        if (@($after) -notcontains $expected) { $after = @($after) + @($expected) }
        $duplicates = @($after | Group-Object | Where-Object Count -gt 1)
        if ($duplicates.Count -gt 0) { $after = @($after | Select-Object -Unique) }
        foreach ($entry in $after) { if ([string]$entry -match '<|href=|target=|class=') { throw "AIA 값에 HTML 조각이 포함되어 있습니다: $entry" } }
        Set-ItemProperty -Path $path -Name CACertPublicationURLs -Value ([string[]]$after) -ErrorAction Stop
        Restart-Service CertSvc -Force -ErrorAction Stop
        Wait-CertSvcRpc -CAName $active
        $verify = @((Get-ItemProperty -Path $path -Name CACertPublicationURLs -ErrorAction Stop).CACertPublicationURLs)
        if (@($verify) -notcontains $expected) { throw "OCSP AIA 레지스트리 사후 검증 실패: $expected" }
        Add-ResourceRecord -Type 'CaOcspAiaUrl' -Name $script:Config.OcspUrl -Args $active
        $evidencePath = Write-PhaseEvidenceFile -PhaseId '120C' -Name 'Issuing-CA-OCSP-AIA' -Data ([ordered]@{CAName=$active;ExpectedRegistryElement=$expected;Before=@($before);After=@($verify);ExistingCertificatesChanged=$false;NextAction='120D 명령줄 덮어쓰기 후 MEMBER에서 120E를 실행하여 새 인증서를 발급'})
        Set-PhaseStageResult -PhaseId '120C' -Stage $stage -Status Passed -Message 'Issuing CA OCSP AIA URL 구성/CertSvc 재시작/RPC 검증 PASS' -Evidence @("EvidenceFile=$evidencePath",$expected,'Existing certificates are not changed')
        return [pscustomobject]@{CAName=$active;OcspUrl=$script:Config.OcspUrl;EvidenceFile=$evidencePath}
    } catch {
        Set-PhaseStageResult -PhaseId '120C' -Stage $stage -Status Failed -Message $_.Exception.Message -Evidence @("Error=$($_.Exception.Message)")
        throw
    }
}

function Get-OcspRevocationConfigurationDefinition {
    # Microsoft OCSP Administration Protocol의 CA 구성 필드를 동일한 레지스트리 구조로 만듭니다.
    # 0x25D는 GUI의 Silent/Auto-renew/Issuer-is-CA/Auto-discover/Key-hash/Auto-enroll을 뜻하며
    # 화면에 보이는 NONCE 옵션은 의도적으로 켜지 않습니다.
    $active = Get-CaConfigurationName
    if ($active -ne $script:Config.IssuingCAName) { throw "활성 CA가 예상 Issuing CA와 다릅니다: actual=$active expected=$($script:Config.IssuingCAName)" }
    $caCertificate = Get-ActiveCaCertificate -CAName $script:Config.IssuingCAName
    if ($null -eq $caCertificate -or $caCertificate.RawData.Length -le 0) { throw 'Issuing CA DER 인증서를 읽지 못했습니다.' }

    $baseCrlName = "$($script:Config.IssuingCAName).crl"
    $deltaCrlName = "$($script:Config.IssuingCAName)+.crl"
    [string[]]$baseCrlUrls = @(
        "http://localhost/pki/$baseCrlName",
        "http://$($script:Config.IssuingPkiFqdn)/pki/$baseCrlName"
    )
    [string[]]$deltaCrlUrls = @(
        "http://localhost/pki/$deltaCrlName",
        "http://$($script:Config.IssuingPkiFqdn)/pki/$deltaCrlName"
    )
    $configKey = "HKLM:\SYSTEM\CurrentControlSet\Services\OCSPSvc\Responder\$($script:Config.OcspConfigurationName)"
    [pscustomobject]@{
        Identifier                 = $script:Config.OcspConfigurationName
        RegistryKey               = $configKey
        ProviderKey               = Join-Path $configKey 'Provider'
        CACertificate             = [byte[]]$caCertificate.RawData
        CAThumbprint              = $caCertificate.Thumbprint
        CAConfig                  = "$($script:Config.IssuingHost).$($script:Config.DomainFqdn)\$($script:Config.IssuingCAName)"
        HashAlgorithmId           = 'SHA256'
        ProviderCLSID             = $script:Config.OcspProviderClsid
        ReminderDuration          = [int]$script:Config.OcspReminderPercent
        SigningCertificateTemplate = $script:Config.OcspSigningTemplate
        SigningFlags              = [int]$script:Config.OcspSigningFlags
        BaseCrlUrls               = $baseCrlUrls
        DeltaCrlUrls              = $deltaCrlUrls
        RefreshTimeOut            = [int]$script:Config.OcspRefreshTimeoutMs
    }
}

function Get-ByteArraySha256 {
    param([Parameter(Mandatory=$true)][byte[]]$Bytes)
    $sha256 = [System.Security.Cryptography.SHA256]::Create()
    try { return ([BitConverter]::ToString($sha256.ComputeHash($Bytes))).Replace('-','') }
    finally { $sha256.Dispose() }
}

function Test-StringArrayExact {
    param([string[]]$Actual,[string[]]$Expected)
    if (@($Actual).Count -ne @($Expected).Count) { return $false }
    for ($i=0; $i -lt @($Expected).Count; $i++) {
        if ([string]$Actual[$i] -cne [string]$Expected[$i]) { return $false }
    }
    return $true
}

function Get-OcspRegistrySummary {
    param([Parameter(Mandatory=$true)]$Definition)
    if (-not (Test-Path -LiteralPath $Definition.RegistryKey)) { return $null }
    $config = Get-ItemProperty -LiteralPath $Definition.RegistryKey -ErrorAction Stop
    $provider = if (Test-Path -LiteralPath $Definition.ProviderKey) { Get-ItemProperty -LiteralPath $Definition.ProviderKey -ErrorAction Stop } else { $null }
    $certBytes = Get-ObjectPropertyValue $config 'CACertificate'
    [ordered]@{
        RegistryKey                = $Definition.RegistryKey
        CACertificateSHA256        = if ($certBytes) { Get-ByteArraySha256 -Bytes ([byte[]]$certBytes) } else { $null }
        CAConfig                   = Get-ObjectPropertyValue $config 'CAConfig'
        HashAlgorithmId            = Get-ObjectPropertyValue $config 'HashAlgorithmId'
        ProviderCLSID              = Get-ObjectPropertyValue $config 'ProviderCLSID'
        ReminderDuration           = Get-ObjectPropertyValue $config 'ReminderDuration'
        SigningCertificateTemplate = Get-ObjectPropertyValue $config 'SigningCertificateTemplate'
        SigningFlags               = Get-ObjectPropertyValue $config 'SigningFlags'
        BaseCrlUrls                = if ($provider) { @((Get-ObjectPropertyValue $provider 'BaseCrlUrls')) } else { @() }
        DeltaCrlUrls               = if ($provider) { @((Get-ObjectPropertyValue $provider 'DeltaCrlUrls')) } else { @() }
        RefreshTimeOut             = if ($provider) { Get-ObjectPropertyValue $provider 'RefreshTimeOut' } else { $null }
    }
}

function Test-OcspRevocationConfigurationRegistry {
    param([Parameter(Mandatory=$true)]$Definition)
    $issues = New-Object System.Collections.Generic.List[string]
    if (-not (Test-Path -LiteralPath $Definition.RegistryKey)) {
        $issues.Add("구성 키 없음: $($Definition.RegistryKey)")
        return [pscustomobject]@{Passed=$false;Issues=$issues.ToArray();Actual=$null}
    }
    if (-not (Test-Path -LiteralPath $Definition.ProviderKey)) { $issues.Add("Provider 키 없음: $($Definition.ProviderKey)") }
    $config = Get-ItemProperty -LiteralPath $Definition.RegistryKey -ErrorAction Stop
    $provider = if (Test-Path -LiteralPath $Definition.ProviderKey) { Get-ItemProperty -LiteralPath $Definition.ProviderKey -ErrorAction Stop } else { $null }
    $actualCertificate = [byte[]](Get-ObjectPropertyValue $config 'CACertificate')
    if ((Get-ByteArraySha256 -Bytes $actualCertificate) -ne (Get-ByteArraySha256 -Bytes $Definition.CACertificate)) { $issues.Add('CACertificate DER 불일치') }
    foreach ($pair in @(
        @('CAConfig',[string]$Definition.CAConfig),
        @('HashAlgorithmId',[string]$Definition.HashAlgorithmId),
        @('ProviderCLSID',[string]$Definition.ProviderCLSID),
        @('SigningCertificateTemplate',[string]$Definition.SigningCertificateTemplate)
    )) {
        if ([string](Get-ObjectPropertyValue $config $pair[0]) -cne [string]$pair[1]) { $issues.Add("$($pair[0]) 불일치") }
    }
    foreach ($pair in @(
        @('ReminderDuration',[int]$Definition.ReminderDuration),
        @('SigningFlags',[int]$Definition.SigningFlags)
    )) {
        if ([int](Get-ObjectPropertyValue $config $pair[0]) -ne [int]$pair[1]) { $issues.Add("$($pair[0]) 불일치") }
    }
    if ($provider) {
        if (-not (Test-StringArrayExact -Actual @((Get-ObjectPropertyValue $provider 'BaseCrlUrls')) -Expected $Definition.BaseCrlUrls)) { $issues.Add('Provider BaseCrlUrls 불일치') }
        if (-not (Test-StringArrayExact -Actual @((Get-ObjectPropertyValue $provider 'DeltaCrlUrls')) -Expected $Definition.DeltaCrlUrls)) { $issues.Add('Provider DeltaCrlUrls 불일치') }
        if ([int](Get-ObjectPropertyValue $provider 'RefreshTimeOut') -ne [int]$Definition.RefreshTimeOut) { $issues.Add('Provider RefreshTimeOut 불일치') }
    }
    [pscustomobject]@{Passed=($issues.Count -eq 0);Issues=$issues.ToArray();Actual=(Get-OcspRegistrySummary -Definition $Definition)}
}

function Invoke-OcspComStep {
    param(
        [Parameter(Mandatory=$true)][string]$Step,
        [Parameter(Mandatory=$true)][scriptblock]$Action
    )
    Write-Log INFO ("OCSP COM step start: {0}" -f $Step)
    try {
        $result = & $Action
        Write-Log PASS ("OCSP COM step completed: {0}" -f $Step)
        return $result
    } catch {
        $exception = $_.Exception
        $signed = [int64]$exception.HResult
        $unsigned = if ($signed -lt 0) { [uint64]($signed + 4294967296) } else { [uint64]$signed }
        $hresult = '0x{0:X8}' -f $unsigned
        throw "OCSP COM step '$Step' failed: $($exception.Message); HRESULT=$hresult"
    }
}

function Set-OcspRevocationConfigurationViaCom {
    param([Parameter(Mandatory=$true)]$Definition)
    # CertAdm.OCSPAdmin은 ocsp.msc와 같은 Microsoft 관리 인터페이스입니다. 정확한 이름의 기존
    # 구성만 삭제하고 새 CA 구성을 만든 뒤 SetConfiguration으로 Array Controller에 적용합니다.
    # ProviderProperties는 IOCSPPropertyCollection COM 객체 자체가 아니라 GetAllProperties()가
    # 반환하는 2차원 VARIANT SAFEARRAY여야 합니다.
    # 비어 있는 COM 컬렉션은 함수 출력 파이프라인에서 자동 열거되어 $null로 소실될 수 있습니다.
    # COM 참조를 PSCustomObject 안에 넣어 스칼라로 전달한 뒤 즉시 null 여부를 검증합니다.
    $adminEnvelope = Invoke-OcspComStep -Step 'Create CertAdm.OCSPAdmin' -Action {
        $instance = New-Object -ComObject 'CertAdm.OCSPAdmin' -ErrorAction Stop
        [pscustomobject]@{ Value = $instance }
    }
    $admin = $adminEnvelope.Value
    if ($null -eq $admin) { throw 'CertAdm.OCSPAdmin COM 객체 생성 결과가 null입니다.' }
    [void](Invoke-OcspComStep -Step 'Load responder configuration' -Action {
        $admin.GetConfiguration($script:Config.IssuingHost,$true)
    })
    $collection = $admin.OCSPCAConfigurationCollection
    $existing = $false
    foreach ($item in $collection) {
        if ([string]$item.Identifier -ceq [string]$Definition.Identifier) { $existing = $true; break }
    }
    if ($existing) {
        [void](Invoke-OcspComStep -Step 'Delete exact-name existing CA configuration' -Action {
            $collection.DeleteCAConfiguration([string]$Definition.Identifier)
        })
    }
    $revocationConfigurationEnvelope = Invoke-OcspComStep -Step 'Create CA configuration' -Action {
        $instance = $collection.CreateCAConfiguration([string]$Definition.Identifier,[byte[]]$Definition.CACertificate)
        [pscustomobject]@{ Value = $instance }
    }
    $revocationConfiguration = $revocationConfigurationEnvelope.Value
    if ($null -eq $revocationConfiguration) { throw 'CreateCAConfiguration이 null을 반환했습니다.' }
    [void](Invoke-OcspComStep -Step 'Set CA and signing properties' -Action {
        $revocationConfiguration.HashAlgorithm = [string]$Definition.HashAlgorithmId
        $revocationConfiguration.CAConfig = [string]$Definition.CAConfig
        $revocationConfiguration.SigningCertificateTemplate = [string]$Definition.SigningCertificateTemplate
        $revocationConfiguration.SigningFlags = [int]$Definition.SigningFlags
        $revocationConfiguration.ReminderDuration = [int]$Definition.ReminderDuration
    })

    $providerPropertiesEnvelope = Invoke-OcspComStep -Step 'Create revocation provider property collection' -Action {
        $instance = New-Object -ComObject 'CertAdm.OCSPPropertyCollection' -ErrorAction Stop
        [pscustomobject]@{ Value = $instance }
    }
    $providerProperties = $providerPropertiesEnvelope.Value
    if ($null -eq $providerProperties) { throw 'CertAdm.OCSPPropertyCollection COM 객체 생성 결과가 null입니다.' }
    # 새 컬렉션에 InitializeFromProperties($null)를 호출하면 E_INVALIDARG(값이 예상 범위를 벗어남)가
    # 발생할 수 있으므로 호출하지 않습니다. CreateProperty로 직접 채웁니다.
    [void](Invoke-OcspComStep -Step 'Create BaseCrlUrls property' -Action {
        $providerProperties.CreateProperty('BaseCrlUrls',[string[]]$Definition.BaseCrlUrls)
    })
    [void](Invoke-OcspComStep -Step 'Create DeltaCrlUrls property' -Action {
        $providerProperties.CreateProperty('DeltaCrlUrls',[string[]]$Definition.DeltaCrlUrls)
    })
    [void](Invoke-OcspComStep -Step 'Create RefreshTimeOut property' -Action {
        $providerProperties.CreateProperty('RefreshTimeOut',[int]$Definition.RefreshTimeOut)
    })
    [void](Invoke-OcspComStep -Step 'Create RevocationErrorCode property' -Action {
        $providerProperties.CreateProperty('RevocationErrorCode',[int]0)
    })
    # PSCustomObject로 감싸야 PowerShell 파이프라인이 2차원 SAFEARRAY를 평탄화하지 않습니다.
    $providerPropertyResult = Invoke-OcspComStep -Step 'Materialize provider property SAFEARRAY' -Action {
        [pscustomobject]@{Value=$providerProperties.GetAllProperties()}
    }
    $providerPropertyArray = $providerPropertyResult.Value
    if ($null -eq $providerPropertyArray -or $providerPropertyArray.Rank -ne 2) {
        throw 'OCSP ProviderProperties SAFEARRAY가 2차원 배열이 아닙니다.'
    }
    [void](Invoke-OcspComStep -Step 'Assign revocation provider properties' -Action {
        $revocationConfiguration.ProviderProperties = $providerPropertyArray
        $revocationConfiguration.ProviderCLSID = [string]$Definition.ProviderCLSID
    })
    [void](Invoke-OcspComStep -Step 'Commit responder configuration' -Action {
        $admin.SetConfiguration($script:Config.IssuingHost,$true)
    })
}

function Get-OcspComConfigurationState {
    param([Parameter(Mandatory=$true)]$Definition)
    $admin = New-Object -ComObject 'CertAdm.OCSPAdmin' -ErrorAction Stop
    [void]$admin.GetConfiguration($script:Config.IssuingHost,$false)
    $match = $null
    foreach ($item in $admin.OCSPCAConfigurationCollection) {
        if ([string]$item.Identifier -ceq [string]$Definition.Identifier) { $match = $item; break }
    }
    if ($null -eq $match) { return [pscustomobject]@{Found=$false;ErrorCode=$null} }
    [pscustomobject]@{
        Found                      = $true
        Identifier                 = [string]$match.Identifier
        ErrorCode                  = [int64]$match.ErrorCode
        CAConfig                   = [string]$match.CAConfig
        HashAlgorithm              = [string]$match.HashAlgorithm
        ProviderCLSID              = [string]$match.ProviderCLSID
        SigningCertificateTemplate = [string]$match.SigningCertificateTemplate
        SigningFlags               = [int]$match.SigningFlags
        ReminderDuration           = [int]$match.ReminderDuration
        Modified                   = [bool]$match.Modified
    }
}

function Invoke-Phase120D {
    Assert-LocalPhaseCompleted -PhaseIds @('120A','120B','120C')
    $stage = '120D-Revocation-Configuration-CommandLine-Overwrite'
    Set-PhaseStageResult -PhaseId '120D' -Stage $stage -Status Started -Message 'OCSP 템플릿 ACL 준비 상태를 먼저 검증한 뒤 현재 해지 구성을 백업하고 명령줄로 정확히 덮어씁니다.'
    $definition = $null
    $backupFile = $null
    $existingConfiguration = $false
    $mutationStarted = $false
    $phaseStarted = Get-Date
    try {
        $readiness = Get-OcspSigningTemplateReadiness
        if (-not $readiness.Passed) {
            throw "120D 사전 검증 실패. 120B를 -Force로 다시 실행하십시오: Published=$($readiness.Published); EKU=$($readiness.EkuPresent); Read=$($readiness.Acl.Read); Enroll=$($readiness.Acl.Enroll); AutoEnroll=$($readiness.Acl.AutoEnroll); DenyRead=$($readiness.Acl.DenyRead); DenyEnroll=$($readiness.Acl.DenyEnroll); DenyAutoEnroll=$($readiness.Acl.DenyAutoEnroll); Computer=$($readiness.ComputerSamAccountName)"
        }

        $definition = Get-OcspRevocationConfigurationDefinition
        $before = Get-OcspRegistrySummary -Definition $definition
        $existingConfiguration = ($null -ne $before)
        $backupDirectory = Join-Path $script:Config.RecoveryRoot ("Phase-120D-{0}-{1}" -f (Get-Date -Format 'yyyyMMdd-HHmmss'),$script:ExecutionId)
        Ensure-Directory -Path $backupDirectory
        if ($existingConfiguration) {
            $backupFile = Join-Path $backupDirectory ("OCSP-{0}-before.reg" -f $script:Config.OcspConfigurationName)
            $nativeKey = "HKLM\SYSTEM\CurrentControlSet\Services\OCSPSvc\Responder\$($script:Config.OcspConfigurationName)"
            Invoke-RegExeCaptured -Arguments @('export',$nativeKey,$backupFile,'/y') | Out-Null
            if (-not (Test-Path -LiteralPath $backupFile) -or (Get-Item -LiteralPath $backupFile).Length -le 0) { throw "OCSP 구성 레지스트리 백업 실패: $backupFile" }
            Add-ResourceRecord -Type 'File' -Name $backupFile -Args 'Phase 120D pre-overwrite OCSP registry backup'
        }

        # CRL 파일/HTTP 게시가 먼저 존재해야 잘못된 Provider URL로 기존 UI를 덮어쓰지 않습니다.
        $artifacts = Get-PublicationArtifacts -CAName $script:Config.IssuingCAName -RequireDelta:$script:Config.EnableRootDeltaCrl
        foreach ($url in @($definition.BaseCrlUrls + $definition.DeltaCrlUrls)) {
            $probe = Invoke-WebRequest -Uri $url -Method Get -UseBasicParsing -TimeoutSec 15 -ErrorAction Stop
            if ([int]$probe.StatusCode -ne 200 -or $probe.RawContentLength -le 0) { throw "OCSP Provider CRL URL 사전 검증 실패: $url" }
        }

        $service = Get-Service -Name OCSPSvc -ErrorAction Stop
        if ($service.Status -ne 'Running') { Start-Service -Name OCSPSvc -ErrorAction Stop }
        $mutationStarted = $true
        Set-OcspRevocationConfigurationViaCom -Definition $definition
        Restart-Service -Name OCSPSvc -Force -ErrorAction Stop
        Start-Sleep -Seconds 8
        $service = Get-Service -Name OCSPSvc -ErrorAction Stop
        if ($service.Status -ne 'Running') { throw "OCSPSvc가 Running이 아닙니다: $($service.Status)" }
        $validation = Test-OcspRevocationConfigurationRegistry -Definition $definition
        if (-not $validation.Passed) { throw "OCSP 명령줄 구성 사후 검증 실패: $($validation.Issues -join '; ')" }

        # SigningFlags 0x25D의 서비스 자동 등록을 먼저 재평가하고, GPO 트리거만으로 signer가
        # 생기지 않으면 certreq -enroll -machine으로 같은 템플릿을 명시 등록합니다.
        $enrollment = Request-OcspSigningCertificate -Since $phaseStarted
        Restart-Service -Name OCSPSvc -Force -ErrorAction Stop
        Start-Sleep -Seconds 8

        # 유효 signer가 생긴 뒤 COM ErrorCode=0까지 기다립니다. 그 후 별도의 안정화 창을 두어
        # 복구 이전의 Event 23/34를 최종 실패로 오인하지 않습니다.
        $comState = $null
        $signingCertificates = @()
        for ($attempt=1; $attempt -le 12; $attempt++) {
            $comState = Get-OcspComConfigurationState -Definition $definition
            $signingCertificates = @(Get-OcspSigningCertificateSummary)
            if ($comState.Found -and [int64]$comState.ErrorCode -eq 0 -and $signingCertificates.Count -gt 0) { break }
            if ($attempt -lt 12) { Start-Sleep -Seconds 5 }
        }
        if (-not $comState.Found) { throw "OCSP 서비스에서 새 해지 구성을 찾지 못했습니다: $($definition.Identifier)" }
        if ($signingCertificates.Count -eq 0) { throw "OCSP Signing 인증서 등록 후 LocalMachine\\My에서 유효 signer를 찾지 못했습니다. EnrollmentMode=$($enrollment.Mode)" }
        if ([int64]$comState.ErrorCode -ne 0) { throw "OCSP 해지 구성 ErrorCode가 0이 아닙니다: $($comState.ErrorCode). OCSPResponseSigning 인증서/개인 키/CRL 접근을 확인하십시오." }

        $steadyStateStarted = Get-Date
        Start-Sleep -Seconds 5
        $steadyComState = Get-OcspComConfigurationState -Definition $definition
        $steadySigningCertificates = @(Get-OcspSigningCertificateSummary)
        if (-not $steadyComState.Found -or [int64]$steadyComState.ErrorCode -ne 0 -or $steadySigningCertificates.Count -eq 0) {
            throw "OCSP 안정화 사후 검증 실패: Found=$($steadyComState.Found); ErrorCode=$($steadyComState.ErrorCode); SignerCount=$($steadySigningCertificates.Count)"
        }
        $comState = $steadyComState
        $signingCertificates = @($steadySigningCertificates)

        $failureEvents = @(Get-OcspEnrollmentFailureEvents -Since $phaseStarted)
        $steadyFailureEvents = @(Get-OcspEnrollmentFailureEvents -Since $steadyStateStarted)
        if ($steadyFailureEvents.Count -gt 0) {
            $eventSummary = @($steadyFailureEvents | ForEach-Object { "EventId=$($_.Id),Time=$($_.TimeCreated),Provider=$($_.ProviderName),RecordId=$($_.RecordId)" }) -join '; '
            throw "OCSP signer 복구 후 안정화 창에서 Online Responder Event ID 23/34가 발생했습니다: $eventSummary"
        }

        $transport = Test-OcspEndpointTransport -Uri $script:Config.OcspUrl
        Add-ResourceRecord -Type 'OcspRevocationConfiguration' -Name $script:Config.OcspConfigurationName -Args $definition.RegistryKey
        $evidencePath = Write-PhaseEvidenceFile -PhaseId '120D' -Name 'Revocation-Configuration-CommandLine-Overwrite' -Data ([ordered]@{
            ConfigurationName=$definition.Identifier
            ExistingConfigurationOverwritten=$existingConfiguration
            RegistryBackup=$backupFile
            TemplateReadiness=$readiness
            Before=$before
            After=$validation.Actual
            ComServiceState=$comState
            SigningCertificateEnrollment=$enrollment
            SigningCertificateInventory=@(Get-OcspSigningCertificateInventory)
            SigningCertificates=@($signingCertificates)
            EventWindowStart=$phaseStarted.ToString('o')
            EventIds23And34AfterStart=@($failureEvents)
            SteadyStateWindowStart=$steadyStateStarted.ToString('o')
            EventIds23And34AfterSteadyState=@($steadyFailureEvents)
            CAThumbprint=$definition.CAThumbprint
            CACertificateSHA256=(Get-ByteArraySha256 -Bytes $definition.CACertificate)
            CAConfig=$definition.CAConfig
            SigningTemplate=$definition.SigningCertificateTemplate
            SigningFlags=[ordered]@{Decimal=$definition.SigningFlags;Hex=('0x{0:X}' -f $definition.SigningFlags);NonceEnabled=$false;AutoEnroll=$true;AutoDiscover=$true;ResponderId='KeyHash'}
            Provider=[ordered]@{CLSID=$definition.ProviderCLSID;BaseCrlUrls=$definition.BaseCrlUrls;DeltaCrlUrls=$definition.DeltaCrlUrls;RefreshTimeOutMs=$definition.RefreshTimeOut}
            PublicationArtifacts=$artifacts
            ServiceStatus=$service.Status.ToString()
            TransportOnly=$transport
            UiRefresh="Close and reopen ocsp.msc; Online Responder > Revocation Configuration > $($script:Config.OcspConfigurationName)"
            SemanticValidation='Phase 120E issues a new certificate and proves OCSP Good; transport reachability alone is not semantic validation.'
        })
        Set-PhaseValidation -PhaseId '120D' -ValidationStatus 'RegistryAndSignerValidated' -Evidence @("EvidenceFile=$evidencePath","Registry=$($definition.RegistryKey)","Backup=$backupFile","EnrollmentMode=$($enrollment.Mode)","SigningCertificate=$($signingCertificates[0].Thumbprint)") -Message '명령줄 덮어쓰기, 템플릿 ACL, signer 자동/명시 등록, COM ErrorCode=0, 안정화 후 Event 23/34 미재발, 레지스트리/서비스 사후 검증 완료. 실제 Good는 120E에서 검증합니다.'
        Set-PhaseStageResult -PhaseId '120D' -Stage $stage -Status Passed -Message '기존 OCSP UI 구성을 덮어쓰고 Signing 인증서 자동/컴퓨터 컨텍스트 명시 등록, 개인 키, OCSPSvc ErrorCode=0을 검증했습니다.' -Evidence @("EvidenceFile=$evidencePath","Backup=$backupFile","SigningFlags=0x25D","EnrollmentMode=$($enrollment.Mode)","Signer=$($signingCertificates[0].Thumbprint)","OCSPSvc=$($service.Status)")
        return [pscustomobject]@{Configuration=$definition.Identifier;Overwritten=$existingConfiguration;Registry=$definition.RegistryKey;Backup=$backupFile;Validation=$validation;ComServiceState=$comState;Enrollment=$enrollment;SigningCertificates=@($signingCertificates);FailureEvents=@($failureEvents);SteadyFailureEvents=@($steadyFailureEvents);EvidenceFile=$evidencePath}
    } catch {
        $primaryError = $_.Exception.Message
        $rollback = 'NotRequired'
        if ($mutationStarted -and $null -ne $definition) {
            try {
                Stop-Service -Name OCSPSvc -Force -ErrorAction SilentlyContinue
                if (Test-Path -LiteralPath $definition.RegistryKey) { Remove-Item -LiteralPath $definition.RegistryKey -Recurse -Force -ErrorAction Stop }
                if ($existingConfiguration -and $backupFile -and (Test-Path -LiteralPath $backupFile)) {
                    Invoke-RegExeCaptured -Arguments @('import',$backupFile) | Out-Null
                    $rollback = 'Previous configuration restored from .reg backup'
                } else { $rollback = 'Partial new configuration removed; no previous exact-name configuration existed' }
                Start-Service -Name OCSPSvc -ErrorAction Stop
            } catch { $rollback = "RollbackFailed: $($_.Exception.Message)" }
        }
        try { Set-PhaseStageResult -PhaseId '120D' -Stage $stage -Status Failed -Message $primaryError -Evidence @("Error=$primaryError","Rollback=$rollback","Backup=$backupFile") } catch { }
        throw "$primaryError; Rollback=$rollback"
    } finally {
        try { if ((Get-Service -Name OCSPSvc -ErrorAction SilentlyContinue).Status -ne 'Running') { Start-Service -Name OCSPSvc -ErrorAction SilentlyContinue } } catch { }
    }
}

function ConvertTo-NormalizedCertificateThumbprint {
    param($Value)
    if ($null -eq $Value) { return $null }
    if ($Value -is [byte[]]) { return ([BitConverter]::ToString($Value)).Replace('-','').ToUpperInvariant() }
    return ([string]$Value).Replace(' ','').Replace('-','').ToUpperInvariant()
}

function Get-MemberWebCertificateOcspAssessment {
    param([Parameter(Mandatory=$true)]$Certificate)
    $reasons = @()
    $expectedSubject = "CN=$($script:Config.MemberWebFqdn)"
    $now = Get-Date
    if ([string]$Certificate.Subject -ne $expectedSubject) { $reasons += "SubjectMismatch=$($Certificate.Subject)" }
    if (-not $Certificate.HasPrivateKey) { $reasons += 'PrivateKeyMissing' }
    if ($Certificate.NotBefore -gt $now.AddMinutes(5)) { $reasons += "NotYetValid=$($Certificate.NotBefore.ToString('o'))" }
    if ($Certificate.NotAfter -le $now.AddMinutes(5)) { $reasons += "ExpiredOrNearExpiry=$($Certificate.NotAfter.ToString('o'))" }
    if ([string]$Certificate.Issuer -notmatch [regex]::Escape($script:Config.IssuingCAName)) { $reasons += "UnexpectedIssuer=$($Certificate.Issuer)" }

    $ekuOids = @()
    $sanText = ''
    foreach ($extension in @($Certificate.Extensions)) {
        if ($extension.Oid.Value -eq '2.5.29.37' -and $extension -is [System.Security.Cryptography.X509Certificates.X509EnhancedKeyUsageExtension]) {
            $ekuOids += @($extension.EnhancedKeyUsages | ForEach-Object { [string]$_.Value })
        }
        if ($extension.Oid.Value -eq '2.5.29.17') { $sanText = [string]$extension.Format($false) }
    }
    if (@($ekuOids) -notcontains '1.3.6.1.5.5.7.3.1') { $reasons += 'ServerAuthenticationEkuMissing' }
    foreach ($dnsName in @($script:Config.MemberWebFqdn,"$($script:Config.MemberHost).$($script:Config.DomainFqdn)")) {
        if ($sanText.IndexOf($dnsName,[System.StringComparison]::OrdinalIgnoreCase) -lt 0) { $reasons += "SanMissing=$dnsName" }
    }
    $ocspUrls = @(Get-CertificateOcspUrls -Certificate $Certificate)
    if (@($ocspUrls) -notcontains $script:Config.OcspUrl) { $reasons += "OcspAiaMissing=$($script:Config.OcspUrl)" }
    return [pscustomobject]@{Usable=($reasons.Count -eq 0);Reasons=[string[]]@($reasons);OcspUrls=[string[]]@($ocspUrls)}
}

function Get-ReusableMemberWebCertificateFor120E {
    $subject = "CN=$($script:Config.MemberWebFqdn)"
    $candidates = @(Get-ChildItem Cert:\LocalMachine\My | Where-Object { $_.Subject -eq $subject } | Sort-Object NotBefore -Descending)
    foreach ($candidate in $candidates) {
        $assessment = Get-MemberWebCertificateOcspAssessment -Certificate $candidate
        if ($assessment.Usable) { return [pscustomobject]@{Certificate=$candidate;Assessment=$assessment} }
        Write-Log WARN ("120E 재사용 후보 제외: Thumbprint={0}; Reasons={1}" -f $candidate.Thumbprint,($assessment.Reasons -join ';'))
    }
    return $null
}

function Request-MemberWebCertificateFor120E {
    Ensure-Directory -Path $script:Config.ExchangeRoot
    $requestRoot = Join-Path $script:Config.ExchangeRoot 'Phase-120E-Recovery'
    Ensure-Directory -Path $requestRoot
    $requestDirectory = Join-Path $requestRoot ("{0}-{1}" -f (Get-Date -Format 'yyyyMMdd-HHmmssfff'),$script:ExecutionId)
    Ensure-Directory -Path $requestDirectory
    $inf = Join-Path $requestDirectory 'member-web.inf'
    $req = Join-Path $requestDirectory 'member-web.req'
    $cer = Join-Path $requestDirectory 'member-web.cer'
    $subject = "CN=$($script:Config.MemberWebFqdn)"
    $content = @"
[Version]
Signature="`$Windows NT`$"
[NewRequest]
Subject = "$subject"
MachineKeySet = TRUE
Exportable = FALSE
KeyLength = 2048
KeySpec = 1
ProviderName = "Microsoft RSA SChannel Cryptographic Provider"
RequestType = PKCS10
HashAlgorithm = sha256
[Extensions]
2.5.29.17 = "{text}dns=$($script:Config.MemberWebFqdn)&dns=$($script:Config.MemberHost).$($script:Config.DomainFqdn)"
[RequestAttributes]
CertificateTemplate = WebServer
"@
    [IO.File]::WriteAllText($inf,$content,(New-Object Text.ASCIIEncoding))
    Invoke-Native -FilePath 'certreq.exe' -Arguments @('-new','-q',$inf,$req) | Out-Null
    $caConfig = "$($script:Config.IssuingHost)\$($script:Config.IssuingCAName)"
    Invoke-Native -FilePath 'certreq.exe' -Arguments @('-submit','-q','-config',$caConfig,$req,$cer) | Out-Null
    Invoke-Native -FilePath 'certreq.exe' -Arguments @('-accept','-q',$cer) | Out-Null

    $selection = $null
    for ($attempt = 1; $attempt -le 10 -and $null -eq $selection; $attempt++) {
        $selection = Get-ReusableMemberWebCertificateFor120E
        if ($null -eq $selection) { Start-Sleep -Seconds 1 }
    }
    if ($null -eq $selection) { throw "120E 고유 작업 폴더에서 발급/설치한 뒤에도 조건을 충족하는 웹 인증서를 찾지 못했습니다: $requestDirectory" }
    Add-ResourceRecord -Type 'CertificateThumbprint' -Name $selection.Certificate.Thumbprint -Args 'LocalMachine\My; Phase120E recovery issuance'
    Write-Log PASS "120E 충돌 없는 고유 작업 폴더에서 Member Web 인증서 발급 완료: Thumbprint=$($selection.Certificate.Thumbprint); Artifacts=$requestDirectory"
    return [pscustomobject]@{Certificate=$selection.Certificate;Assessment=$selection.Assessment;RequestDirectory=$requestDirectory;Inf=$inf;Req=$req;Cer=$cer}
}

function Get-TargetMemberWebHttpsBinding {
    Import-Module WebAdministration
    $suffix = ":443:$($script:Config.MemberWebFqdn)"
    $bindings = @(Get-WebBinding -Name $script:Config.WebSiteName -Protocol https -ErrorAction SilentlyContinue | Where-Object {
        ([string]$_.bindingInformation).EndsWith($suffix,[System.StringComparison]::OrdinalIgnoreCase)
    })
    if ($bindings.Count -gt 1) { throw "같은 Member Web FQDN의 HTTPS 바인딩이 여러 개입니다: $($bindings.bindingInformation -join ',')" }
    if ($bindings.Count -eq 0) { return $null }
    return $bindings[0]
}

function Restore-MemberWebIisBindingFor120E {
    param([Parameter(Mandatory=$true)]$BindingState)
    Import-Module WebAdministration
    if ($BindingState.CreatedBinding) {
        Remove-WebBinding -Name $script:Config.WebSiteName -Protocol https -Port 443 -HostHeader $script:Config.MemberWebFqdn -ErrorAction Stop
        return 'Created binding removed'
    }
    if (-not [string]::IsNullOrWhiteSpace([string]$BindingState.PreviousThumbprint)) {
        $binding = Get-TargetMemberWebHttpsBinding
        if ($null -eq $binding) { throw '롤백할 기존 HTTPS 바인딩을 찾지 못했습니다.' }
        $null = $binding.AddSslCertificate($BindingState.PreviousThumbprint,'My')
        $verified = Get-TargetMemberWebHttpsBinding
        $actual = ConvertTo-NormalizedCertificateThumbprint -Value $verified.certificateHash
        if ($actual -ne $BindingState.PreviousThumbprint) { throw "IIS 인증서 롤백 사후 검증 실패: expected=$($BindingState.PreviousThumbprint); actual=$actual" }
        return "Previous certificate restored: $actual"
    }
    return 'No previous certificate was recorded; no rollback action'
}

function Set-MemberWebIisCertificateFor120E {
    param([Parameter(Mandatory=$true)]$Certificate)
    Ensure-WindowsFeature -Name 'Web-Server'
    Import-Module WebAdministration
    Ensure-Directory -Path $script:Config.WebSiteRoot
    $index = Join-Path $script:Config.WebSiteRoot 'index.html'
    [IO.File]::WriteAllText($index,"<html><body><h1>CONTOSO PKI Demo - $($script:DeploymentSite)</h1></body></html>",(New-Object Text.UTF8Encoding($true)))
    $sitePath = "IIS:\Sites\$($script:Config.WebSiteName)"
    if (-not (Test-Path $sitePath)) {
        New-Website -Name $script:Config.WebSiteName -Port 80 -HostHeader $script:Config.MemberWebFqdn -PhysicalPath $script:Config.WebSiteRoot | Out-Null
        Add-ResourceRecord -Type 'IisSite' -Name $script:Config.WebSiteName -Args $script:Config.WebSiteRoot
    }

    $binding = Get-TargetMemberWebHttpsBinding
    $createdBinding = $false
    if ($null -eq $binding) {
        New-WebBinding -Name $script:Config.WebSiteName -Protocol https -IPAddress '*' -Port 443 -HostHeader $script:Config.MemberWebFqdn -SslFlags 1
        $createdBinding = $true
        $binding = Get-TargetMemberWebHttpsBinding
        if ($null -eq $binding) { throw '120E HTTPS 바인딩 생성 사후 조회에 실패했습니다.' }
    }
    $previousThumbprint = ConvertTo-NormalizedCertificateThumbprint -Value $binding.certificateHash
    $targetThumbprint = ConvertTo-NormalizedCertificateThumbprint -Value $Certificate.Thumbprint
    $state = [pscustomobject]@{CreatedBinding=$createdBinding;PreviousThumbprint=$previousThumbprint;TargetThumbprint=$targetThumbprint;Changed=($previousThumbprint -ne $targetThumbprint);BindingInformation=[string]$binding.bindingInformation}
    try {
        if ($state.Changed) { $null = $binding.AddSslCertificate($targetThumbprint,'My') }
        $verified = Get-TargetMemberWebHttpsBinding
        $actual = ConvertTo-NormalizedCertificateThumbprint -Value $verified.certificateHash
        if ($actual -ne $targetThumbprint) { throw "IIS 인증서 바인딩 사후 검증 실패: expected=$targetThumbprint; actual=$actual" }
        Write-Log PASS "IIS HTTPS SNI 인증서 바인딩 확인: previous=$previousThumbprint; current=$actual; changed=$($state.Changed)"
        return $state
    } catch {
        try { $rollback = Restore-MemberWebIisBindingFor120E -BindingState $state; Write-Log WARN "IIS 바인딩 설정 실패 후 자동 롤백: $rollback" } catch { Write-Log FAIL "IIS 바인딩 설정 실패 후 롤백도 실패했습니다: $($_.Exception.Message)" }
        throw
    }
}

function Invoke-Phase120E {
    $stage = '120E-New-Certificate-Good-Evidence'
    Set-PhaseStageResult -PhaseId '120E' -Stage $stage -Status Started -Message '이전 실패에서 발급된 정상 인증서를 우선 재사용하고, 필요할 때만 고유 폴더에서 발급한 뒤 IIS 멱등 재바인딩과 Good 증적을 수집합니다.'
    $bindingState = $null
    $bindingRollback = 'NotRequired'
    try {
        $selection = Get-ReusableMemberWebCertificateFor120E
        $reused = $null -ne $selection
        $requestDirectory = $null
        if ($reused) {
            $cert = $selection.Certificate
            $assessment = $selection.Assessment
            Write-Log PASS "이전 실행에서 이미 발급된 정상 OCSP AIA 웹 인증서를 재사용합니다: $($cert.Thumbprint)"
        } else {
            Write-Log WARN '재사용 가능한 OCSP AIA 웹 인증서가 없어 실행별 고유 폴더에서 한 번만 신규 발급합니다.'
            $requestResult = Request-MemberWebCertificateFor120E
            $cert = $requestResult.Certificate
            $assessment = $requestResult.Assessment
            $requestDirectory = $requestResult.RequestDirectory
        }
        $urls = @($assessment.OcspUrls)
        if (@($urls) -notcontains $script:Config.OcspUrl) { throw "선택한 인증서에 기대 OCSP URL이 없습니다: expected=$($script:Config.OcspUrl); actual=$($urls -join ',')" }

        $bindingState = Set-MemberWebIisCertificateFor120E -Certificate $cert
        $response = Invoke-WebRequest -Uri ("https://{0}/" -f $script:Config.MemberWebFqdn) -UseBasicParsing
        if ($response.StatusCode -ne 200) { throw "새 인증서 IIS HTTPS HTTP 200 검증 실패: status=$($response.StatusCode)" }

        $certPath = Export-OcspDemoCertificate -Certificate $cert -Prefix 'ocsp-good'
        $verify = Invoke-NativeWithResult -FilePath 'certutil.exe' -Arguments @('-verify','-urlfetch',$certPath)
        Ensure-Directory -Path $script:Config.EvidenceRoot
        $transcript = Join-Path $script:Config.EvidenceRoot ("Phase-120E-certutil-good-{0}-{1}.txt" -f ((Get-Date).ToString('yyyyMMdd-HHmmssfff')),$script:ExecutionId.Substring(0,8))
        [IO.File]::WriteAllLines($transcript,@($verify.Output),(New-Object Text.UTF8Encoding($true)))
        $ocspAssessment = Get-OcspCertutilAssessment -Output @($verify.Output) -ExpectedUrl $script:Config.OcspUrl -ExitCode $verify.ExitCode
        $mentionsOcsp = $ocspAssessment.MentionsOcsp
        if ($verify.ExitCode -ne 0) { throw "Good 후보 인증서 certutil -verify -urlfetch 실패: exit=$($verify.ExitCode); transcript=$transcript" }
        if (-not $ocspAssessment.Passed) { throw "certutil 전체 ExitCode는 0이지만 대상 OCSP URL의 성공 응답을 입증하지 못했습니다. CRL 성공으로 대체하지 않습니다: endpointFailure=$($ocspAssessment.EndpointFailure); expectedUrlSeen=$($ocspAssessment.MentionsExpectedUrl); transcript=$transcript; context=$($ocspAssessment.EndpointContext)" }
        Add-ResourceRecord -Type 'File' -Name $transcript -Args 'OCSP Good certutil transcript'
        $evidencePath = Write-PhaseEvidenceFile -PhaseId '120E' -Name 'New-Web-Certificate-OCSP-Good' -Data ([ordered]@{Subject=$cert.Subject;Issuer=$cert.Issuer;Thumbprint=$cert.Thumbprint;SerialNumber=$cert.SerialNumber;NotBefore=$cert.NotBefore.ToString('o');NotAfter=$cert.NotAfter.ToString('o');OcspUrls=@($urls);CertificateReused=$reused;RequestDirectory=$requestDirectory;IisBindingInformation=$bindingState.BindingInformation;PreviousIisThumbprint=$bindingState.PreviousThumbprint;CurrentIisThumbprint=$bindingState.TargetThumbprint;IisBindingChanged=$bindingState.Changed;BindingRollback=$bindingRollback;HttpsStatusCode=$response.StatusCode;CertificateFile=$certPath;CertificateSHA256=(Get-FileHash -LiteralPath $certPath -Algorithm SHA256).Hash;CertutilExitCode=$verify.ExitCode;CertutilMentionsOcsp=$mentionsOcsp;OcspSemanticPassed=$ocspAssessment.Passed;OcspEndpointFailure=$ocspAssessment.EndpointFailure;Transcript=$transcript;OperatorUiRequired='certutil -url에서 OCSP URL 선택 후 Retrieve 결과 Verified 확인'})
        Set-PhaseValidation -PhaseId '120E' -ValidationStatus 'EvidenceCaptured' -Evidence @("EvidenceFile=$evidencePath","Transcript=$transcript","OCSP=$($script:Config.OcspUrl)","CertificateReused=$reused","IisThumbprint=$($bindingState.TargetThumbprint)") -Message 'OCSP AIA/chain과 대상 OCSP URL의 비-404 응답을 자동 검증했습니다. V120E에서 URL Retrieval Tool의 Verified/Good을 최종 확인하십시오.'
        Set-PhaseStageResult -PhaseId '120E' -Stage $stage -Status Passed -Message '인증서 재사용/충돌 없는 발급, IIS 멱등 바인딩, HTTPS 200 및 certutil 증적 PASS' -Evidence @("EvidenceFile=$evidencePath","Certificate=$certPath","Transcript=$transcript","CertificateReused=$reused","IisThumbprint=$($bindingState.TargetThumbprint)")
        return [pscustomobject]@{Thumbprint=$cert.Thumbprint;Serial=$cert.SerialNumber;OcspUrls=@($urls);CertificateReused=$reused;RequestDirectory=$requestDirectory;CertificateFile=$certPath;EvidenceFile=$evidencePath}
    } catch {
        $primaryError = $_.Exception.Message
        if ($null -ne $bindingState -and $bindingState.Changed) {
            try { $bindingRollback = Restore-MemberWebIisBindingFor120E -BindingState $bindingState } catch { $bindingRollback = "RollbackFailed: $($_.Exception.Message)" }
        }
        Set-PhaseStageResult -PhaseId '120E' -Stage $stage -Status Failed -Message $primaryError -Evidence @("Error=$primaryError","BindingRollback=$bindingRollback")
        throw "$primaryError; BindingRollback=$bindingRollback"
    }
}

function Get-RemoteMemberTlsCertificateFor120F {
    param([int]$TimeoutMilliseconds = 10000)
    $fqdn = [string]$script:Config.MemberWebFqdn
    $client = New-Object Net.Sockets.TcpClient
    $ssl = $null
    $async = $null
    try {
        $async = $client.BeginConnect($fqdn,443,$null,$null)
        if (-not $async.AsyncWaitHandle.WaitOne($TimeoutMilliseconds,$false)) { throw "Member HTTPS TCP 연결 시간 초과: ${fqdn}:443" }
        $client.EndConnect($async)
        $callback = [Net.Security.RemoteCertificateValidationCallback]{ param($sender,$certificate,$chain,$sslPolicyErrors) return $true }
        $networkStream = $client.GetStream()
        $ssl = New-Object Net.Security.SslStream -ArgumentList $networkStream,$false,$callback
        $ssl.ReadTimeout = $TimeoutMilliseconds
        $ssl.WriteTimeout = $TimeoutMilliseconds
        $ssl.AuthenticateAsClient($fqdn)
        if ($null -eq $ssl.RemoteCertificate) { throw "Member HTTPS가 TLS 인증서를 제공하지 않았습니다: ${fqdn}:443" }
        $raw = $ssl.RemoteCertificate.GetRawCertData()
        $certificate = New-Object Security.Cryptography.X509Certificates.X509Certificate2 -ArgumentList (,$raw)
        $simpleName = $certificate.GetNameInfo([Security.Cryptography.X509Certificates.X509NameType]::SimpleName,$false)
        $san = @($certificate.Extensions | Where-Object {$_.Oid.Value -eq '2.5.29.17'} | ForEach-Object {[string]$_.Format($false)}) -join ';'
        if ($simpleName -ine $fqdn -and $san.IndexOf($fqdn,[StringComparison]::OrdinalIgnoreCase) -lt 0) { throw "Member HTTPS 제공 인증서 이름 불일치: expected=$fqdn; subject=$($certificate.Subject); san=$san" }
        if ([string]$certificate.Issuer -notmatch ('(?i)(?:^|,\s*)CN=' + [regex]::Escape($script:Config.IssuingCAName) + '(?:,|$)')) { throw "Member HTTPS 제공 인증서 Issuer 불일치: $($certificate.Issuer)" }
        if ($certificate.NotBefore -gt (Get-Date).AddMinutes(5) -or $certificate.NotAfter -le (Get-Date)) { throw "Member HTTPS 제공 인증서 유효기간 오류: $($certificate.NotBefore) - $($certificate.NotAfter)" }
        return [pscustomobject]@{
            Fqdn=$fqdn
            Port=443
            Certificate=$certificate
            Subject=$certificate.Subject
            Issuer=$certificate.Issuer
            Thumbprint=(ConvertTo-NormalizedCertificateThumbprint -Value $certificate.Thumbprint)
            SerialNumber=([string]$certificate.SerialNumber).Replace(' ','').ToUpperInvariant()
            NotBefore=$certificate.NotBefore.ToString('o')
            NotAfter=$certificate.NotAfter.ToString('o')
        }
    } finally {
        if ($null -ne $async -and $null -ne $async.AsyncWaitHandle) { $async.AsyncWaitHandle.Close() }
        if ($null -ne $ssl) { $ssl.Dispose() }
        $client.Close()
    }
}

function New-DedicatedOcspDemoCertificateFor120F {
    $root = Join-Path $script:Config.ExchangeRoot 'Phase-120F-Dedicated'
    Ensure-Directory -Path $root
    $runFolder = Join-Path $root ("{0}-{1}" -f (Get-Date -Format 'yyyyMMdd-HHmmssfff'),$script:ExecutionId)
    Ensure-Directory -Path $runFolder
    $label = "ocsp-demo-120f-{0}-{1}" -f (Get-Date -Format 'yyyyMMddHHmmss'),$script:ExecutionId.Substring(0,8)
    $fqdn = "$label.$($script:Config.DomainFqdn)"
    $subject = "CN=$fqdn, OU=PKI Demo Only"
    $inf = Join-Path $runFolder 'ocsp-120f-dedicated.inf'
    $req = Join-Path $runFolder 'ocsp-120f-dedicated.req'
    $cer = Join-Path $runFolder 'ocsp-120f-dedicated.cer'
    $content = @"
[Version]
Signature="`$Windows NT`$"
[NewRequest]
Subject = "$subject"
MachineKeySet = TRUE
Exportable = FALSE
KeyLength = 2048
KeySpec = 1
ProviderName = "Microsoft RSA SChannel Cryptographic Provider"
RequestType = PKCS10
HashAlgorithm = sha256
[Extensions]
2.5.29.17 = "{text}dns=$fqdn"
[RequestAttributes]
CertificateTemplate = WebServer
"@
    [IO.File]::WriteAllText($inf,$content,(New-Object Text.ASCIIEncoding))
    Invoke-Native -FilePath 'certreq.exe' -Arguments @('-new','-q',$inf,$req) | Out-Null
    $caConfig = "$($script:Config.IssuingHost)\$($script:Config.IssuingCAName)"
    Invoke-Native -FilePath 'certreq.exe' -Arguments @('-submit','-q','-config',$caConfig,$req,$cer) | Out-Null
    if (-not (Test-Path -LiteralPath $cer -PathType Leaf) -or (Get-Item -LiteralPath $cer).Length -le 0) { throw "120F 전용 인증서 발급 파일이 없습니다: $cer" }
    $issued = New-Object Security.Cryptography.X509Certificates.X509Certificate2 -ArgumentList $cer
    $thumbprint = ConvertTo-NormalizedCertificateThumbprint -Value $issued.Thumbprint
    Invoke-Native -FilePath 'certreq.exe' -Arguments @('-accept','-q',$cer) | Out-Null
    $stored = Get-Item -LiteralPath "Cert:\LocalMachine\My\$thumbprint" -ErrorAction Stop
    if (-not $stored.HasPrivateKey) { throw "120F 전용 인증서가 개인 키와 결합되지 않았습니다: $thumbprint" }
    if ($stored.GetNameInfo([Security.Cryptography.X509Certificates.X509NameType]::SimpleName,$false) -cne $fqdn) { throw "120F 전용 인증서 CN 불일치: $($stored.Subject)" }
    $san = @($stored.Extensions | Where-Object {$_.Oid.Value -eq '2.5.29.17'} | ForEach-Object {[string]$_.Format($false)}) -join ';'
    if ($san.IndexOf($fqdn,[StringComparison]::OrdinalIgnoreCase) -lt 0) { throw "120F 전용 인증서 SAN 불일치: expected=$fqdn; actual=$san" }
    $eku = @($stored.Extensions | Where-Object {$_.Oid.Value -eq '2.5.29.37'} | ForEach-Object {
        if ($_ -is [Security.Cryptography.X509Certificates.X509EnhancedKeyUsageExtension]) { @($_.EnhancedKeyUsages | ForEach-Object {[string]$_.Value}) }
    })
    if (@($eku) -notcontains '1.3.6.1.5.5.7.3.1') { throw '120F 전용 인증서에 Server Authentication EKU가 없습니다.' }
    $urls = @(Get-CertificateOcspUrls -Certificate $stored)
    if (@($urls) -notcontains $script:Config.OcspUrl) { throw "120F 전용 인증서에 기대 OCSP URL이 없습니다: $($urls -join ',')" }
    if ($stored.NotBefore -gt (Get-Date).AddMinutes(5) -or $stored.NotAfter -le (Get-Date).AddMinutes(5)) { throw "120F 전용 인증서 유효기간이 현재 시각에 유효하지 않습니다: $($stored.NotBefore) - $($stored.NotAfter)" }
    Add-ResourceRecord -Type 'CertificateThumbprint' -Name $thumbprint -Args 'LocalMachine\My; disposable Phase120F certificate; private key removed by Phase120F finally'
    Add-ResourceRecord -Type 'File' -Name $cer -Args 'Phase120F dedicated public certificate evidence'
    return [pscustomobject]@{Certificate=$stored;CertificateFile=$cer;RequestFile=$req;InfFile=$inf;RunFolder=$runFolder;Fqdn=$fqdn;OcspUrls=@($urls);SHA256=(Get-FileHash -LiteralPath $cer -Algorithm SHA256).Hash}
}

function Get-ExistingDedicatedOcspDemoCertificateFor120F {
    $root = Join-Path $script:Config.ExchangeRoot 'Phase-120F-Dedicated'
    if (-not (Test-Path -LiteralPath $root -PathType Container)) { return $null }
    foreach ($item in @(Get-ChildItem -LiteralPath $root -Filter 'ocsp-120f-dedicated.cer' -File -Recurse -ErrorAction SilentlyContinue | Sort-Object LastWriteTimeUtc -Descending)) {
        try {
            $certificate = New-Object Security.Cryptography.X509Certificates.X509Certificate2 -ArgumentList $item.FullName
            $thumbprint = ConvertTo-NormalizedCertificateThumbprint -Value $certificate.Thumbprint
            $serial = ([string]$certificate.SerialNumber).Replace(' ','').ToUpperInvariant()
            $subject = [string]$certificate.Subject
            $cnMatch = [regex]::Match($subject,'(?i)(?:^|,\s*)CN=(?<CN>[^,]+)')
            if (-not $cnMatch.Success) { continue }
            $fqdn = [string]$cnMatch.Groups['CN'].Value
            if ($fqdn -notlike "ocsp-demo-120f-*.$($script:Config.DomainFqdn)") { continue }
            if ($thumbprint -notmatch '^[0-9A-F]{40}$' -or $serial -notmatch '^[0-9A-F]+$') { continue }
            if ($certificate.NotAfter -le (Get-Date).AddMinutes(5)) { continue }
            $urls = @(Get-CertificateOcspUrls -Certificate $certificate)
            if (@($urls) -notcontains $script:Config.OcspUrl) { continue }
            $db = Get-CaCertificateRecordBySerialFor120F -SerialNumber $serial
            if ($db.Disposition -notin @(20,21)) { continue }
            if ($db.CertificateHash -ne $thumbprint) { continue }
            if ($db.CommonName -ine $fqdn) { continue }
            Write-Log INFO "120F 실패 재실행용 기존 전용 인증서를 재사용합니다: disposition=$($db.Disposition); serial=$serial; path=$($item.FullName)"
            return [pscustomobject]@{
                Certificate=$certificate
                CertificateFile=$item.FullName
                RequestFile=$null
                InfFile=$null
                RunFolder=$item.Directory.FullName
                Fqdn=$fqdn
                OcspUrls=@($urls)
                SHA256=(Get-FileHash -LiteralPath $item.FullName -Algorithm SHA256).Hash
                Reused=$true
                CADisposition=$db.Disposition
                CARecord=$db
            }
        } catch {
            Write-Log WARN "기존 120F 전용 인증서 후보를 재사용하지 않습니다: path=$($item.FullName); error=$($_.Exception.Message)"
        }
    }
    return $null
}

function Get-PriorGoodTranscriptFor120F {
    param([Parameter(Mandatory=$true)]$Dedicated)
    if (-not (Test-Path -LiteralPath $script:Config.EvidenceRoot -PathType Container)) { return $null }
    foreach ($item in @(Get-ChildItem -LiteralPath $script:Config.EvidenceRoot -Filter 'Phase-120F-dedicated-before-good-*.txt' -File -ErrorAction SilentlyContinue | Sort-Object LastWriteTimeUtc -Descending)) {
        try {
            $lines = @(Get-Content -LiteralPath $item.FullName -ErrorAction Stop)
            $text = $lines -join "`n"
            if ($text.IndexOf([string]$Dedicated.Fqdn,[StringComparison]::OrdinalIgnoreCase) -lt 0) { continue }
            $assessment = Get-OcspCertutilAssessment -Output $lines -ExpectedUrl $script:Config.OcspUrl -ExitCode 0
            if (-not $assessment.Passed) { continue }
            return [pscustomobject]@{Path=$item.FullName;Lines=$lines;Assessment=$assessment}
        } catch {
            Write-Log WARN "기존 120F Good Transcript 후보를 재사용하지 않습니다: path=$($item.FullName); error=$($_.Exception.Message)"
        }
    }
    return $null
}

function Get-CaCertificateRecordBySerialFor120F {
    param([Parameter(Mandatory=$true)][ValidatePattern('^[0-9A-Fa-f]+$')][string]$SerialNumber)
    $serial = $SerialNumber.Replace(' ','').ToUpperInvariant()
    $view = $null
    $rows = $null
    $records = New-Object System.Collections.Generic.List[object]
    try {
        $view = New-Object -ComObject CertificateAuthority.View
        [void]$view.OpenConnection("$($script:Config.IssuingHost)\$($script:Config.IssuingCAName)")
        $serialColumn = Get-CaColumnIndexSafe -View $view -Names @('SerialNumber')
        $requestId = Get-CaColumnIndexSafe -View $view -Names @('RequestID')
        $disposition = Get-CaColumnIndexSafe -View $view -Names @('Request.Disposition','Disposition')
        $certificateHash = Get-CaColumnIndexSafe -View $view -Names @('CertificateHash')
        $commonName = Get-CaColumnIndexSafe -View $view -Names @('Request.CommonName','CommonName')
        $columns = @($requestId,$disposition,$serialColumn,$certificateHash,$commonName)
        [void]$view.SetRestriction($serialColumn.Index,1,0,$serial)
        [void]$view.SetResultColumnCount($columns.Count)
        foreach ($column in $columns) { [void]$view.SetResultColumn($column.Index) }
        $rows = $view.OpenView()
        while ($rows.Next() -ne -1) {
            $enum = $rows.EnumCertViewColumn()
            $record = [ordered]@{}
            try {
                while ($enum.Next() -ne -1) {
                    $columnName = [string]$enum.GetName()
                    $record[$columnName] = $enum.GetValue(0)
                }
            } finally { if ($enum) { [void][Runtime.InteropServices.Marshal]::ReleaseComObject($enum) } }
            $records.Add([pscustomobject]$record)
        }
    } finally {
        if ($rows) { [void][Runtime.InteropServices.Marshal]::ReleaseComObject($rows) }
        if ($view) { [void][Runtime.InteropServices.Marshal]::ReleaseComObject($view) }
    }
    if ($records.Count -ne 1) { throw "CA DB에서 Serial이 정확히 한 건이어야 합니다: serial=$serial; count=$($records.Count)" }
    $row = $records[0]
    $dispositionRaw = Get-RowValue -Row $row -Names @('Request.Disposition','Disposition')
    $dispositionNumber = ConvertTo-CaDispositionNumber -Value $dispositionRaw
    $dbSerial = ([string](Get-RowValue -Row $row -Names @('SerialNumber'))).Replace(' ','').ToUpperInvariant()
    $dbCertificateHash = ([string](Get-RowValue -Row $row -Names @('CertificateHash'))).Replace(' ','').ToUpperInvariant()
    if ($dbSerial -ne $serial) { throw "CA DB Serial 조회 결과 불일치: expected=$serial; actual=$dbSerial" }
    if ($dbCertificateHash -notmatch '^[0-9A-F]{40}$') { throw "CA DB CertificateHash 형식이 잘못되었습니다: $dbCertificateHash" }
    $dispositionColumnName = if ($null -ne $row.PSObject.Properties['Request.Disposition']) { 'Request.Disposition' } elseif ($null -ne $row.PSObject.Properties['Disposition']) { 'Disposition' } else { 'Unknown' }
    return [pscustomobject]@{
        RequestID=[string](Get-RowValue -Row $row -Names @('RequestID'))
        Disposition=$dispositionNumber
        DispositionRaw=[string]$dispositionRaw
        DispositionColumnName=$dispositionColumnName
        SerialNumber=$dbSerial
        CertificateHash=$dbCertificateHash
        CommonName=[string](Get-RowValue -Row $row -Names @('Request.CommonName','CommonName'))
    }
}

function Assert-DedicatedOcspDemoCertificateSafety {
    param(
        [Parameter(Mandatory=$true)]$Dedicated,
        [Parameter(Mandatory=$true)]$ProtectedPhase120E,
        [Parameter(Mandatory=$true)]$ServedTls,
        [ValidateNotNullOrEmpty()][int[]]$AllowedCaDispositions = @(20)
    )
    $certificate = $Dedicated.Certificate
    $thumbprint = ConvertTo-NormalizedCertificateThumbprint -Value $certificate.Thumbprint
    $serial = ([string]$certificate.SerialNumber).Replace(' ','').ToUpperInvariant()
    $protectedThumbprint = ConvertTo-NormalizedCertificateThumbprint -Value $ProtectedPhase120E.Certificate.Thumbprint
    $protectedSerial = ([string]$ProtectedPhase120E.Certificate.SerialNumber).Replace(' ','').ToUpperInvariant()
    $servedThumbprint = ConvertTo-NormalizedCertificateThumbprint -Value $ServedTls.Thumbprint
    $servedSerial = ([string]$ServedTls.SerialNumber).Replace(' ','').ToUpperInvariant()
    if ($thumbprint -notmatch '^[0-9A-F]{40}$' -or $serial -notmatch '^[0-9A-F]+$') { throw '120F 전용 인증서 Thumbprint/Serial 형식이 안전 조건을 충족하지 않습니다.' }
    if ($Dedicated.Fqdn -notlike "ocsp-demo-120f-*.$($script:Config.DomainFqdn)") { throw "120F 전용 인증서 이름 공간 불일치: $($Dedicated.Fqdn)" }
    if ([string]$certificate.Subject -match ('(?i)(?:^|,\s*)CN=' + [regex]::Escape($script:Config.MemberWebFqdn) + '(?:,|$)')) { throw '안전 중단: 120F 전용 인증서 Subject가 Member 운영 웹 인증서 Subject와 같습니다.' }
    foreach ($protected in @(
        [pscustomobject]@{Name='Phase120EExport';Thumbprint=$protectedThumbprint;Serial=$protectedSerial},
        [pscustomobject]@{Name='CurrentMemberTls';Thumbprint=$servedThumbprint;Serial=$servedSerial}
    )) {
        if ($thumbprint -eq $protected.Thumbprint -or $serial -eq $protected.Serial) { throw "안전 중단: 해지 대상이 보호 대상 인증서와 일치합니다: $($protected.Name)" }
    }
    if ([string]$certificate.Issuer -notmatch ('(?i)(?:^|,\s*)CN=' + [regex]::Escape($script:Config.IssuingCAName) + '(?:,|$)')) { throw "120F 전용 인증서 Issuer 불일치: $($certificate.Issuer)" }
    if (-not (Test-Path -LiteralPath $Dedicated.CertificateFile -PathType Leaf)) { throw "120F 전용 인증서 파일이 없습니다: $($Dedicated.CertificateFile)" }
    $fullCertificatePath = [IO.Path]::GetFullPath($Dedicated.CertificateFile)
    $fullRunFolder = [IO.Path]::GetFullPath($Dedicated.RunFolder).TrimEnd('\') + '\'
    if (-not $fullCertificatePath.StartsWith($fullRunFolder,[StringComparison]::OrdinalIgnoreCase)) { throw "120F 전용 인증서가 고유 작업 폴더 밖에 있습니다: $fullCertificatePath" }

    $localBindings = @()
    if (Get-Module -ListAvailable WebAdministration) {
        Import-Module WebAdministration -ErrorAction Stop
        $localBindings = @(Get-WebBinding -Protocol https -ErrorAction Stop | ForEach-Object {
            $bindingThumbprint = ConvertTo-NormalizedCertificateThumbprint -Value $_.certificateHash
            if (-not [string]::IsNullOrWhiteSpace($bindingThumbprint)) { [pscustomobject]@{BindingInformation=[string]$_.bindingInformation;Thumbprint=$bindingThumbprint} }
        })
        if (@($localBindings | Where-Object {$_.Thumbprint -eq $thumbprint}).Count -gt 0) { throw '안전 중단: 120F 전용 인증서가 로컬 IIS HTTPS 바인딩에서 사용 중입니다.' }
    }
    $httpSys = Invoke-NativeWithResult -FilePath 'netsh.exe' -Arguments @('http','show','sslcert') -Quiet
    if ($httpSys.ExitCode -ne 0) { throw "HTTP.sys SSL 바인딩 조회 실패: exit=$($httpSys.ExitCode)" }
    $httpSysNormalized = ((@($httpSys.Output) -join "`n") -replace '[^0-9A-Fa-f]','').ToUpperInvariant()
    if ($httpSysNormalized.Contains($thumbprint)) { throw '안전 중단: 120F 전용 인증서가 HTTP.sys SSL 바인딩에서 사용 중입니다.' }

    $db = Get-CaCertificateRecordBySerialFor120F -SerialNumber $serial
    if (@($AllowedCaDispositions) -notcontains ([int]$db.Disposition)) { throw "120F 전용 인증서 CA DB 상태가 허용 범위가 아닙니다: allowed=$($AllowedCaDispositions -join ','); disposition=$($db.Disposition); raw=$($db.DispositionRaw); column=$($db.DispositionColumnName)" }
    if ($db.CertificateHash -ne $thumbprint) { throw "120F 전용 인증서 CA DB CertificateHash 불일치: expected=$thumbprint; actual=$($db.CertificateHash)" }
    if ($db.CommonName -ine $Dedicated.Fqdn) { throw "120F 전용 인증서 CA DB CommonName 불일치: expected=$($Dedicated.Fqdn); actual=$($db.CommonName)" }
    return [pscustomobject]@{
        Dedicated=[pscustomobject]@{Subject=$certificate.Subject;Fqdn=$Dedicated.Fqdn;Thumbprint=$thumbprint;Serial=$serial;SHA256=$Dedicated.SHA256;CARequestID=$db.RequestID;CADisposition=$db.Disposition;CADispositionRaw=$db.DispositionRaw;CADispositionColumn=$db.DispositionColumnName;CACertificateHash=$db.CertificateHash;LocalIisBindingCount=$localBindings.Count;HttpSysChecked=$true}
        ProtectedPhase120E=[pscustomobject]@{Subject=$ProtectedPhase120E.Certificate.Subject;Thumbprint=$protectedThumbprint;Serial=$protectedSerial;Path=$ProtectedPhase120E.Path;SHA256=$ProtectedPhase120E.SHA256}
        CurrentMemberTls=[pscustomobject]@{Subject=$ServedTls.Subject;Thumbprint=$servedThumbprint;Serial=$servedSerial;Fqdn=$ServedTls.Fqdn;NotAfter=$ServedTls.NotAfter}
        Phase120EExportMatchesCurrentTls=($protectedThumbprint -eq $servedThumbprint -and $protectedSerial -eq $servedSerial)
    }
}

function Get-PublishedRevocationEvidenceFor120F {
    param([Parameter(Mandatory=$true)][ValidatePattern('^[0-9A-Fa-f]+$')][string]$SerialNumber)
    $serial = $SerialNumber.Replace(' ','').ToUpperInvariant()
    $artifacts = Get-PublicationArtifacts -CAName $script:Config.IssuingCAName -RequireDelta:$script:Config.EnableRootDeltaCrl
    $pairs = @(
        [pscustomobject]@{Type='Base';Source=$artifacts.SourceBaseCrl;Web=$artifacts.WebBaseCrl},
        [pscustomobject]@{Type='Delta';Source=$artifacts.SourceDeltaCrl;Web=$artifacts.WebDeltaCrl}
    )
    $results = New-Object System.Collections.Generic.List[object]
    foreach ($pair in $pairs) {
        if ([string]::IsNullOrWhiteSpace([string]$pair.Source) -or [string]::IsNullOrWhiteSpace([string]$pair.Web)) { continue }
        if (-not (Test-Path -LiteralPath $pair.Source -PathType Leaf)) { throw "120F $($pair.Type) CRL 원본이 없습니다: $($pair.Source)" }
        if (-not (Test-Path -LiteralPath $pair.Web -PathType Leaf)) { throw "120F $($pair.Type) CRL IIS 게시본이 없습니다: $($pair.Web)" }
        $sourceHash = (Get-FileHash -LiteralPath $pair.Source -Algorithm SHA256).Hash
        $webHash = (Get-FileHash -LiteralPath $pair.Web -Algorithm SHA256).Hash
        if ($sourceHash -ne $webHash) { throw "120F $($pair.Type) CRL 원본/IIS SHA-256 불일치: source=$sourceHash; web=$webHash" }
        $dump = Invoke-NativeWithResult -FilePath 'certutil.exe' -Arguments @('-dump',[string]$pair.Source) -Quiet
        if ($dump.ExitCode -ne 0) { throw "120F $($pair.Type) CRL dump 실패: exit=$($dump.ExitCode); path=$($pair.Source)" }
        $normalized = ((@($dump.Output) -join "`n") -replace '\s','').ToUpperInvariant()
        $results.Add([pscustomobject]@{
            Type=$pair.Type
            Source=[string]$pair.Source
            Web=[string]$pair.Web
            SHA256=$sourceHash
            ContainsTargetSerial=$normalized.Contains($serial)
        })
    }
    if ($results.Count -eq 0) { throw '120F 게시 CRL 검증 대상이 없습니다.' }
    if (@($results | Where-Object {$_.ContainsTargetSerial}).Count -eq 0) {
        throw "120F 게시 Base/Delta CRL 어디에도 대상 Serial이 없습니다: $serial"
    }
    return [pscustomobject]@{Serial=$serial;Artifacts=$artifacts;Crls=@($results.ToArray())}
}

function Restart-OcspRuntimeFor120F {
    param([Parameter(Mandatory=$true)][string]$Reason)
    Import-Module WebAdministration -ErrorAction Stop
    $endpoint = Get-OcspIisEndpointState
    if (-not $endpoint.ApplicationExists -or -not $endpoint.ApplicationPoolExists -or [string]::IsNullOrWhiteSpace([string]$endpoint.ApplicationPool)) {
        throw "120F OCSP IIS 응용 프로그램/AppPool을 찾지 못했습니다: missing=$($endpoint.MissingComponents -join ',')"
    }

    Restart-Service -Name OCSPSvc -Force -ErrorAction Stop
    for ($attempt=1; $attempt -le 12; $attempt++) {
        if ((Get-Service -Name OCSPSvc -ErrorAction Stop).Status -eq 'Running') { break }
        Start-Sleep -Seconds 1
    }
    if ((Get-Service -Name OCSPSvc -ErrorAction Stop).Status -ne 'Running') { throw '120F OCSP 런타임 갱신 후 OCSPSvc가 Running이 아닙니다.' }

    $appPool = [string]$endpoint.ApplicationPool
    $appPoolState = [string](Get-WebAppPoolState -Name $appPool -ErrorAction Stop).Value
    if ($appPoolState -eq 'Started') { Restart-WebAppPool -Name $appPool -ErrorAction Stop }
    else { Start-WebAppPool -Name $appPool -ErrorAction Stop }
    for ($attempt=1; $attempt -le 12; $attempt++) {
        $appPoolState = [string](Get-WebAppPoolState -Name $appPool -ErrorAction Stop).Value
        if ($appPoolState -eq 'Started') { break }
        Start-Sleep -Seconds 1
    }
    if ($appPoolState -ne 'Started') { throw "120F OCSP IIS AppPool 갱신 후 Started가 아닙니다: pool=$appPool; state=$appPoolState" }

    # 디스크 URL 캐시뿐 아니라 Cryptnet 체인 캐시 세대도 전환합니다. 이 작업은 인증서/CRL을 삭제하지 않습니다.
    Invoke-Native -FilePath 'certutil.exe' -Arguments @('-setreg','chain\\ChainCacheResyncFiletime','@now') -IgnoreExitCode | Out-Null
    Invoke-Native -FilePath 'certutil.exe' -Arguments @('-urlcache','OCSP','delete') -IgnoreExitCode | Out-Null
    Start-Sleep -Seconds 5
    $transport = Test-OcspEndpointTransport -Uri $script:Config.OcspUrl
    if (-not $transport.Reachable) { throw "120F OCSP 런타임 갱신 후 Endpoint에 도달할 수 없습니다: $($script:Config.OcspUrl)" }
    return [pscustomobject]@{Reason=$Reason;ServiceStatus=(Get-Service OCSPSvc).Status.ToString();ApplicationPool=$appPool;ApplicationPoolState=$appPoolState;Transport=$transport}
}

function Publish-AndRefreshRevocationFor120F {
    param([Parameter(Mandatory=$true)][ValidatePattern('^[0-9A-Fa-f]+$')][string]$SerialNumber)
    Invoke-Native -FilePath 'certutil.exe' -Arguments @('-crl') | Out-Null
    $sync = Join-Path (Join-Path $script:Config.ProgramDataRoot 'Scripts') 'Sync-Issuing-Publication.ps1'
    if (-not (Test-Path -LiteralPath $sync -PathType Leaf)) { throw "CRL 게시 동기화 스크립트가 없습니다: $sync" }
    $syncOutput = @(& PowerShell.exe -NoProfile -ExecutionPolicy Bypass -File $sync 2>&1 | ForEach-Object {[string]$_})
    $syncExitCode = [int]$LASTEXITCODE
    foreach ($line in $syncOutput) { Write-Host $line }
    if ($syncExitCode -ne 0) { throw "CRL 게시 동기화 스크립트 실패: exit=$syncExitCode" }
    $publication = Get-PublishedRevocationEvidenceFor120F -SerialNumber $SerialNumber
    $runtime = Restart-OcspRuntimeFor120F -Reason "Published CRL contains serial $($publication.Serial)"
    Write-Log PASS "120F CRL 재발행/게시/Serial 포함 및 OCSP 서비스+IIS 런타임 갱신을 확인했습니다: serial=$($publication.Serial); appPool=$($runtime.ApplicationPool)"
    return [pscustomobject]@{Publication=$publication;Runtime=$runtime;SyncScript=$sync;SyncExitCode=$syncExitCode;SyncOutput=@($syncOutput)}
}

function Test-OcspRevokedResultFor120F {
    param([Parameter(Mandatory=$true)]$Result)
    $lines = @($Result.Output | ForEach-Object {[string]$_})
    $text = $lines -join "`n"
    $assessment = Get-OcspCertutilAssessment -Output @($Result.Output) -ExpectedUrl $script:Config.OcspUrl -ExitCode $Result.ExitCode
    $hex = ('0x{0:X8}' -f ([BitConverter]::ToUInt32([BitConverter]::GetBytes([int]$Result.ExitCode),0)))
    $revokedPattern = '(?i)(800B010C|CERT_E_REVOKED|certificate\s+is\s+(?:explicitly\s+)?revoked|인증서가\s*명시적으로\s*해지|인증서가\s*해지|해지된\s*인증서)'
    $ocspStatusPattern = '(?i)(revoked\s*[\[\(\"]?\s*OCSP|OCSP\s*[\]\)\"]?\s*[:=-]?\s*revoked|해지(?:됨|된)?\s*[\[\(\"]?\s*OCSP|OCSP\s*[\]\)\"]?\s*[:=-]?\s*해지(?:됨|된)?)'
    $revokedMarker = ($hex -eq '0x800B010C' -or $text -match $revokedPattern)

    $ocspContext = New-Object System.Collections.Generic.List[string]
    for ($index = 0; $index -lt $lines.Count; $index++) {
        if ($lines[$index].IndexOf($script:Config.OcspUrl,[StringComparison]::OrdinalIgnoreCase) -ge 0 -or $lines[$index] -match '(?i)OCSP') {
            $start = [Math]::Max(0,$index - 16)
            $end = [Math]::Min($lines.Count - 1,$index + 16)
            for ($contextIndex = $start; $contextIndex -le $end; $contextIndex++) { $ocspContext.Add($lines[$contextIndex]) }
        }
    }
    $ocspContextText = @($ocspContext | Select-Object -Unique) -join "`n"
    $ocspRevokedMarker = ($ocspContextText -match $ocspStatusPattern)
    $contextRevokedMarker = ($ocspContextText -match $revokedPattern)
    # CRL로 확인된 해지를 OCSP 성공으로 오인하지 않도록 명시적인 Revoked "OCSP" 상태가 반드시 필요합니다.
    $passed = ($revokedMarker -and $ocspRevokedMarker -and $assessment.MentionsOcsp -and $assessment.MentionsExpectedUrl -and -not $assessment.EndpointFailure)
    $statusEvidence = @($lines | Where-Object { $_ -match $ocspStatusPattern -or $_ -match $revokedPattern } | Select-Object -Unique)
    return [pscustomobject]@{Passed=$passed;ExitCode=$Result.ExitCode;HResult=$hex;RevokedMarker=$revokedMarker;OcspRevokedMarker=$ocspRevokedMarker;ContextRevokedMarker=$contextRevokedMarker;StatusEvidence=$statusEvidence;OcspContext=$ocspContextText;Assessment=$assessment}
}

function Invoke-Phase120F {
    Assert-LocalPhaseCompleted -PhaseIds @('120A','120B','120C','120D')
    $stage = '120F-Dedicated-Good-Revoked-Outage-Demo'
    Set-PhaseStageResult -PhaseId '120F' -Stage $stage -Status Started -Message '운영 IIS 인증서를 보호하고 실행별 전용 데모 인증서만 Good→Revoked→OCSP 장애/복구 순서로 검증합니다.'
    $dedicated = $null
    $safety = $null
    $before = $null
    $beforeAssessment = $null
    $beforeTranscript = $null
    $after = $null
    $afterAssessment = $null
    $afterTranscript = $null
    $outage = $null
    $outageTranscript = $null
    $recovery = $null
    $recoveryAssessment = $null
    $recoveryTranscript = $null
    $revocationRecord = $null
    $revocationStarted = $false
    $revocationConfirmed = $false
    $revocationAlreadyConfirmed = $false
    $resumeMode = $false
    $priorGoodEvidence = $null
    $revocationWaitStarted = $null
    $revocationWaitElapsedSeconds = 0
    $revocationPublication = $null
    $serviceStoppedForDemo = $false
    $serviceRestored = $false
    $privateKeyRemoved = $false
    $primaryError = $null
    $restoreError = $null
    try {
        $phase120E = Get-LatestRemoteOcspDemoCertificate
        $servedTls = Get-RemoteMemberTlsCertificateFor120F
        if (-not $script:CurrentForce -and ([int]$script:State.Phases['120F'].Attempts) -gt 1) {
            $dedicated = Get-ExistingDedicatedOcspDemoCertificateFor120F
        }
        if ($null -eq $dedicated) {
            $dedicated = New-DedicatedOcspDemoCertificateFor120F
            $dedicated | Add-Member -NotePropertyName Reused -NotePropertyValue $false -Force
            $dedicated | Add-Member -NotePropertyName CADisposition -NotePropertyValue 20 -Force
        }
        $cert = $dedicated.Certificate
        $serial = ([string]$cert.SerialNumber).Replace(' ','').ToUpperInvariant()
        $thumbprint = ConvertTo-NormalizedCertificateThumbprint -Value $cert.Thumbprint
        $allowedDispositions = if ([bool]$dedicated.Reused) { @(20,21) } else { @(20) }
        $safety = Assert-DedicatedOcspDemoCertificateSafety -Dedicated $dedicated -ProtectedPhase120E $phase120E -ServedTls $servedTls -AllowedCaDispositions $allowedDispositions
        $resumeMode = (([bool]$dedicated.Reused) -and ([int]$safety.Dedicated.CADisposition) -eq 21)

        Write-Host "보호 대상 현재 Member TLS : $($safety.CurrentMemberTls.Subject)" -ForegroundColor Green
        Write-Host "보호 대상 Thumbprint/Serial: $($safety.CurrentMemberTls.Thumbprint) / $($safety.CurrentMemberTls.Serial)" -ForegroundColor Green
        Write-Host "전용 데모 Subject          : $($cert.Subject)" -ForegroundColor Yellow
        Write-Host "전용 데모 Thumbprint/Serial: $thumbprint / $serial" -ForegroundColor Yellow
        Write-Host "전용 데모 재사용/CA 상태  : $([bool]$dedicated.Reused) / $($safety.Dedicated.CADisposition)" -ForegroundColor Yellow
        Write-Host '전용 데모 인증서는 IIS/HTTP.sys 바인딩에 사용되지 않으며, 이 인증서만 해지합니다.' -ForegroundColor Yellow

        $service = Get-Service OCSPSvc -ErrorAction Stop
        if ($service.Status -ne 'Running') { throw "120F 시작 전 OCSPSvc가 Running이 아닙니다: $($service.Status). 120A/120D 상태를 먼저 복구하십시오." }
        Ensure-Directory -Path $script:Config.EvidenceRoot
        if ($resumeMode) {
            $priorGoodEvidence = Get-PriorGoodTranscriptFor120F -Dedicated $dedicated
            if ($null -eq $priorGoodEvidence) { throw '이미 해지된 120F 전용 인증서를 찾았지만 같은 FQDN의 해지 전 OCSP Good Transcript를 검증하지 못했습니다. 새 인증서를 자동 해지하지 않고 중단합니다.' }
            $beforeTranscript = $priorGoodEvidence.Path
            $beforeAssessment = $priorGoodEvidence.Assessment
            $before = [pscustomobject]@{ExitCode=0;Output=@($priorGoodEvidence.Lines);Reused=$true}
            $revocationRecord = Get-CaCertificateRecordBySerialFor120F -SerialNumber $serial
            if ($revocationRecord.Disposition -ne 21) { throw "재개 대상 인증서가 CA DB Revoked(21)가 아닙니다: disposition=$($revocationRecord.Disposition)" }
            $revocationConfirmed = $true
            $revocationAlreadyConfirmed = $true
            Write-Log PASS "120F 재개: 기존 Good Transcript와 CA DB Revoked(21)를 검증했습니다. 추가 발급/해지를 생략합니다: serial=$serial"
        } else {
            Invoke-Native -FilePath 'certutil.exe' -Arguments @('-urlcache','OCSP','delete') -IgnoreExitCode | Out-Null
            $before = Invoke-NativeWithResult -FilePath 'certutil.exe' -Arguments @('-verify','-urlfetch',$dedicated.CertificateFile)
            $beforeTranscript = Join-Path $script:Config.EvidenceRoot ("Phase-120F-dedicated-before-good-{0}-{1}.txt" -f (Get-Date -Format 'yyyyMMdd-HHmmssfff'),$script:ExecutionId.Substring(0,8))
            [IO.File]::WriteAllLines($beforeTranscript,@($before.Output),(New-Object Text.UTF8Encoding($true)))
            $beforeAssessment = Get-OcspCertutilAssessment -Output @($before.Output) -ExpectedUrl $script:Config.OcspUrl -ExitCode $before.ExitCode
            if (-not $beforeAssessment.Passed) { throw "전용 데모 인증서의 해지 전 OCSP Good 기준선을 입증하지 못했습니다: exit=$($before.ExitCode); endpointFailure=$($beforeAssessment.EndpointFailure); transcript=$beforeTranscript" }
        }

        $outageToken = "OUTAGE-AND-RESTORE-OCSP-$($script:Config.IssuingHost)"
        if ($resumeMode) {
            $resumeToken = "RESUME-REVOKED-120F-$serial-$($thumbprint.Substring(0,12))"
            Write-Host '주의: 인증서는 이미 해지되었습니다. 추가 발급/해지 없이 OCSP 전파 대기와 장애/복구만 재개합니다.' -ForegroundColor Red
            if ((Read-Host "기존 해지 인증서로 재개하려면 정확히 입력: $resumeToken") -cne $resumeToken) { throw '120F 기존 해지 인증서 재개 토큰 불일치. 변경 없이 중단합니다.' }
            if ((Read-Host "OCSP 장애와 finally 복구까지 실행하려면 정확히 입력: $outageToken") -cne $outageToken) { throw '120F 장애/복구 확인 토큰 불일치. 변경 없이 중단합니다.' }
        } else {
            $revokeToken = "REVOKE-DEDICATED-120F-$serial-$($thumbprint.Substring(0,12))"
            Write-Host '주의: 다음 두 토큰은 모든 변경 전 함께 확인합니다. 이후에는 전용 인증서 해지와 서비스 장애/복구가 자동 진행됩니다.' -ForegroundColor Red
            if ((Read-Host "전용 인증서만 영구 해지하려면 정확히 입력: $revokeToken") -cne $revokeToken) { throw '120F 전용 인증서 해지 확인 토큰 불일치. 변경 없이 중단합니다.' }
            if ((Read-Host "OCSP 장애와 finally 복구까지 실행하려면 정확히 입력: $outageToken") -cne $outageToken) { throw '120F 장애/복구 확인 토큰 불일치. 변경 없이 중단합니다.' }

            $revocationStarted = $true
            Invoke-Native -FilePath 'certutil.exe' -Arguments @('-revoke',$serial,'1') | Out-Null

            for ($dbAttempt = 1; $dbAttempt -le 12; $dbAttempt++) {
                $revocationRecord = Get-CaCertificateRecordBySerialFor120F -SerialNumber $serial
                if ($revocationRecord.Disposition -eq 21) { $revocationConfirmed = $true; break }
                if ($dbAttempt -lt 12) { Start-Sleep -Seconds 5 }
            }
            if (-not $revocationConfirmed) { throw "CA DB에서 전용 인증서 Revoked 상태를 확인하지 못했습니다: disposition=$($revocationRecord.Disposition); raw=$($revocationRecord.DispositionRaw); column=$($revocationRecord.DispositionColumnName)" }
        }

        # 신규 해지뿐 아니라 기존 Revoked(21) 재개에서도 CRL 발행/게시와 서버 런타임 갱신을 반드시 수행합니다.
        # v2.3.38은 재개 경로에서 이 단계를 건너뛰어, 이전 Good OCSP 응답이 만료될 때까지 반복 조회할 수 있었습니다.
        $revocationPublication = Publish-AndRefreshRevocationFor120F -SerialNumber $serial

        $afterAssessment = $null
        $revocationWaitStarted = Get-Date
        $revocationDeadline = $revocationWaitStarted.AddMinutes($OcspRevocationWaitMinutes)
        $attempt = 0
        do {
            $attempt++
            Invoke-Native -FilePath 'certutil.exe' -Arguments @('-urlcache','OCSP','delete') -IgnoreExitCode | Out-Null
            $after = Invoke-NativeWithResult -FilePath 'certutil.exe' -Arguments @('-verify','-urlfetch',$dedicated.CertificateFile) -Quiet
            $afterAssessment = Test-OcspRevokedResultFor120F -Result $after
            if ($afterAssessment.Passed) { break }
            $remainingSeconds = [int][Math]::Floor(($revocationDeadline - (Get-Date)).TotalSeconds)
            if ($remainingSeconds -le 0) { break }
            $sleepSeconds = [Math]::Min(15,$remainingSeconds)
            Write-Log WARN "전용 인증서 OCSP Revoked 반영 대기: attempt=$attempt; remainingSeconds=$remainingSeconds; hresult=$($afterAssessment.HResult); server-side Revocation Provider 예약 갱신을 기다립니다."
            Start-Sleep -Seconds $sleepSeconds
        } while ((Get-Date) -lt $revocationDeadline)
        $revocationWaitElapsedSeconds = [int][Math]::Round(((Get-Date) - $revocationWaitStarted).TotalSeconds)
        $afterTranscript = Join-Path $script:Config.EvidenceRoot ("Phase-120F-dedicated-after-revoked-{0}-{1}.txt" -f (Get-Date -Format 'yyyyMMdd-HHmmssfff'),$script:ExecutionId.Substring(0,8))
        [IO.File]::WriteAllLines($afterTranscript,@($after.Output),(New-Object Text.UTF8Encoding($true)))
        if (-not $afterAssessment.Passed) { throw "CA DB Revoked(21)는 확인했지만 $OcspRevocationWaitMinutes 분 내 대상 OCSP URL의 Revoked `"OCSP`" 응답을 입증하지 못했습니다: hresult=$($afterAssessment.HResult); elapsedSeconds=$revocationWaitElapsedSeconds; transcript=$afterTranscript. ocsp.msc의 Revocation Provider 상태/갱신 주기와 게시된 Base/Delta CRL을 확인하십시오." }

        Stop-Service OCSPSvc -Force -ErrorAction Stop
        $serviceStoppedForDemo = $true
        Start-Sleep -Seconds 2
        Invoke-Native -FilePath 'certutil.exe' -Arguments @('-urlcache','OCSP','delete') -IgnoreExitCode | Out-Null
        $outageResult = Invoke-NativeWithResult -FilePath 'certutil.exe' -Arguments @('-verify','-urlfetch',$dedicated.CertificateFile) -Quiet
        $outageTranscript = Join-Path $script:Config.EvidenceRoot ("Phase-120F-dedicated-ocsp-outage-{0}-{1}.txt" -f (Get-Date -Format 'yyyyMMdd-HHmmssfff'),$script:ExecutionId.Substring(0,8))
        [IO.File]::WriteAllLines($outageTranscript,@($outageResult.Output),(New-Object Text.UTF8Encoding($true)))
        $outageAssessment = Get-OcspCertutilAssessment -Output @($outageResult.Output) -ExpectedUrl $script:Config.OcspUrl -ExitCode $outageResult.ExitCode
        $transportDuringOutage = Test-OcspEndpointTransport -Uri $script:Config.OcspUrl
        $outageObserved = ($outageAssessment.EndpointFailure -or -not $transportDuringOutage.Reachable -or ($null -ne $transportDuringOutage.StatusCode -and [int]$transportDuringOutage.StatusCode -ge 500))
        $outage = [pscustomobject]@{Observed=$outageObserved;ServiceStatus=(Get-Service OCSPSvc).Status.ToString();CertutilExitCode=$outageResult.ExitCode;Assessment=$outageAssessment;Transport=$transportDuringOutage;Transcript=$outageTranscript}
        if (-not $outageObserved) { throw "OCSPSvc 중지 중 대상 OCSP URL의 접근 불가/서버 오류를 입증하지 못했습니다: transcript=$outageTranscript" }
    } catch {
        $primaryError = $_.Exception.Message
    } finally {
        try {
            $service = Get-Service OCSPSvc -ErrorAction Stop
            if ($service.Status -ne 'Running') { Start-Service OCSPSvc -ErrorAction Stop }
            for ($serviceAttempt = 1; $serviceAttempt -le 12; $serviceAttempt++) {
                $service = Get-Service OCSPSvc -ErrorAction Stop
                if ($service.Status -eq 'Running') { $serviceRestored = $true; break }
                Start-Sleep -Seconds 1
            }
            if (-not $serviceRestored) { throw "OCSPSvc 복구 후 Running 확인 실패: $($service.Status)" }
            Write-Log PASS '120F finally: OCSPSvc Running 복구를 확인했습니다.'
        } catch { $restoreError = $_.Exception.Message; Write-Log FAIL "120F finally: OCSPSvc 복구 실패: $restoreError" }

        if ($serviceRestored -and $revocationConfirmed -and $null -ne $dedicated) {
            try {
                Invoke-Native -FilePath 'certutil.exe' -Arguments @('-urlcache','OCSP','delete') -IgnoreExitCode | Out-Null
                $recovery = Invoke-NativeWithResult -FilePath 'certutil.exe' -Arguments @('-verify','-urlfetch',$dedicated.CertificateFile) -Quiet
                $recoveryTranscript = Join-Path $script:Config.EvidenceRoot ("Phase-120F-dedicated-after-service-recovery-{0}-{1}.txt" -f (Get-Date -Format 'yyyyMMdd-HHmmssfff'),$script:ExecutionId.Substring(0,8))
                [IO.File]::WriteAllLines($recoveryTranscript,@($recovery.Output),(New-Object Text.UTF8Encoding($true)))
                $recoveryAssessment = Test-OcspRevokedResultFor120F -Result $recovery
                if (-not $recoveryAssessment.Passed -and [string]::IsNullOrWhiteSpace($primaryError)) { $primaryError = "OCSPSvc 복구 후 OCSP Revoked 재검증 실패: transcript=$recoveryTranscript" }
            } catch { if ([string]::IsNullOrWhiteSpace($primaryError)) { $primaryError = "OCSPSvc 복구 후 검증 예외: $($_.Exception.Message)" } }
        }
        if ($null -ne $dedicated -and $null -ne $dedicated.Certificate) {
            $storePath = "Cert:\LocalMachine\My\$(ConvertTo-NormalizedCertificateThumbprint -Value $dedicated.Certificate.Thumbprint)"
            try {
                if (Test-Path -LiteralPath $storePath) { Remove-Item -LiteralPath $storePath -DeleteKey -Force -ErrorAction Stop }
                $privateKeyRemoved = -not (Test-Path -LiteralPath $storePath)
                if ($privateKeyRemoved) { Write-Log PASS '120F 전용 인증서와 개인 키를 LocalMachine\\My에서 제거했습니다. 공개 .cer 증적은 보존합니다.' }
            } catch { if ([string]::IsNullOrWhiteSpace($primaryError)) { $primaryError = "120F 전용 인증서 개인 키 제거 실패: $($_.Exception.Message)" } }
        }
    }

    if (-not [string]::IsNullOrWhiteSpace($restoreError) -and [string]::IsNullOrWhiteSpace($primaryError)) { $primaryError = "OCSPSvc 자동 복구 실패: $restoreError" }
    if (-not [string]::IsNullOrWhiteSpace($primaryError)) {
        $failureEvidence = @("Error=$primaryError","ResumeMode=$resumeMode","RevocationStarted=$revocationStarted","RevocationAlreadyConfirmed=$revocationAlreadyConfirmed","RevocationConfirmed=$revocationConfirmed","RevocationPublishedAndRuntimeRefreshed=$($null -ne $revocationPublication)","RevocationWaitElapsedSeconds=$revocationWaitElapsedSeconds","ServiceStoppedForDemo=$serviceStoppedForDemo","ServiceRestored=$serviceRestored","PrivateKeyRemoved=$privateKeyRemoved")
        if ($null -ne $dedicated) { $failureEvidence += @("DedicatedCertificate=$($dedicated.CertificateFile)","DedicatedSHA256=$($dedicated.SHA256)") }
        try { Set-PhaseStageResult -PhaseId '120F' -Stage $stage -Status Failed -Message $primaryError -Evidence $failureEvidence } catch { Write-Log WARN "120F 실패 StageResults 저장 중 추가 오류: $($_.Exception.Message)" }
        throw $primaryError
    }

    $guidePath = Join-Path $script:Config.EvidenceRoot ("Phase-120F-Customer-Demo-{0}-{1}.md" -f (Get-Date -Format 'yyyyMMdd-HHmmssfff'),$script:ExecutionId.Substring(0,8))
    $guide = @"
# Customer PKI Demo Evidence - Phase 120F

## 0. Safety boundary
- Protected current Member TLS: $($safety.CurrentMemberTls.Subject)
- Protected current Thumbprint / Serial: $($safety.CurrentMemberTls.Thumbprint) / $($safety.CurrentMemberTls.Serial)
- Dedicated disposable certificate: $($safety.Dedicated.Subject)
- Dedicated Thumbprint / Serial: $($safety.Dedicated.Thumbprint) / $($safety.Dedicated.Serial)
- Dedicated certificate was not bound to IIS or HTTP.sys and its local private key was removed after the demo: $privateKeyRemoved

## 1. CRL vs OCSP
- CRL: 전체 해지 목록을 주기적으로 다운로드/캐시하여 Serial을 대조합니다.
- OCSP: 인증서 한 장의 상태를 Responder에 질의하고 서명된 Good / Revoked / Unknown 응답을 받습니다.
- OCSP는 CRL을 무조건 대체하지 않습니다. Windows Online Responder도 CA의 해지 정보 게시와 서명 인증서에 의존합니다.

## 2. Dedicated Good -> Revoked Before/After
- Subject: $($dedicated.Certificate.Subject)
- Serial: $($safety.Dedicated.Serial)
- OCSP URL: $($script:Config.OcspUrl)
- Before transcript: $beforeTranscript (ExitCode=$($before.ExitCode))
- After transcript: $afterTranscript (HResult=$($afterAssessment.HResult))
- CA DB disposition after revoke: $($revocationRecord.Disposition)
- CRL republished/synchronized and OCSP service+IIS runtime refreshed: $($null -ne $revocationPublication)
- Resume existing revoked certificate: $resumeMode
- OCSP propagation wait seconds: $revocationWaitElapsedSeconds

## 3. OCSP unavailable and recovery
- Outage transcript: $outageTranscript
- Outage observed: $($outage.Observed)
- OCSPSvc restored: $serviceRestored
- Recovery transcript: $recoveryTranscript
- Recovery OCSP Revoked revalidated: $($recoveryAssessment.Passed)
- 실제 애플리케이션의 fail-open/fail-closed는 클라이언트/정책에 따라 다르므로 OCSP 오류와 CRL fallback 여부를 함께 설명합니다.

## 4. Customer capture checklist
- 보호 대상 현재 IIS 인증서와 전용 데모 인증서가 서로 다른 화면/증적
- CRL vs OCSP 비교표
- 전용 인증서의 해지 전 Good
- CA Revoked Certificates + CRL 재게시
- 동일 전용 인증서의 해지 후 Revoked
- OCSPSvc 중지 중 OCSP 오류와 finally 복구 후 Revoked 재확인
"@
    [IO.File]::WriteAllText($guidePath,$guide,(New-Object Text.UTF8Encoding($true)))
    Add-ResourceRecord -Type 'File' -Name $guidePath -Args 'Customer OCSP demo guide with dedicated-certificate safety boundary'
    foreach ($path in @($beforeTranscript,$afterTranscript,$outageTranscript,$recoveryTranscript)) { if (-not [string]::IsNullOrWhiteSpace($path)) { Add-ResourceRecord -Type 'File' -Name $path -Args 'Phase120F transcript' } }
    $evidencePath = Write-PhaseEvidenceFile -PhaseId '120F' -Name 'Dedicated-Good-Revoked-Outage-Recovery' -Data ([ordered]@{Safety=$safety;ResumeMode=$resumeMode;DedicatedCertificate=[ordered]@{Subject=$dedicated.Certificate.Subject;Fqdn=$dedicated.Fqdn;Thumbprint=$safety.Dedicated.Thumbprint;Serial=$safety.Dedicated.Serial;CertificateFile=$dedicated.CertificateFile;CertificateSHA256=$dedicated.SHA256;RequestFile=$dedicated.RequestFile;Reused=[bool]$dedicated.Reused;PrivateKeyRemoved=$privateKeyRemoved};Before=[ordered]@{ExitCode=$before.ExitCode;Assessment=$beforeAssessment;Transcript=$beforeTranscript;Reused=$resumeMode};Revocation=[ordered]@{Started=$revocationStarted;AlreadyConfirmed=$revocationAlreadyConfirmed;CARecord=$revocationRecord;Confirmed=$revocationConfirmed;PublicationAndRuntimeRefresh=$revocationPublication;OcspWaitMinutes=$OcspRevocationWaitMinutes;OcspWaitElapsedSeconds=$revocationWaitElapsedSeconds};After=[ordered]@{ExitCode=$after.ExitCode;Assessment=$afterAssessment;Transcript=$afterTranscript};Outage=$outage;Recovery=[ordered]@{ServiceRestored=$serviceRestored;Assessment=$recoveryAssessment;Transcript=$recoveryTranscript};CustomerGuide=$guidePath;PptRequiredSections=@('Safety boundary','CRL vs OCSP','Dedicated Good -> Revoked Before/After','OCSP unavailable and recovery')})
    Set-PhaseValidation -PhaseId '120F' -ValidationStatus 'DedicatedDemoValidated' -Evidence @("EvidenceFile=$evidencePath","DedicatedCertificate=$($dedicated.CertificateFile)","ProtectedTlsThumbprint=$($safety.CurrentMemberTls.Thumbprint)","DedicatedThumbprint=$($safety.Dedicated.Thumbprint)","Before=$beforeTranscript","After=$afterTranscript","Outage=$outageTranscript","Recovery=$recoveryTranscript","Guide=$guidePath") -Message '운영 IIS 인증서와 분리된 전용 인증서의 Good→Revoked, CA DB Revoked, OCSP 장애, finally 서비스 복구 및 복구 후 Revoked를 검증했습니다.'
    Set-PhaseStageResult -PhaseId '120F' -Stage $stage -Status Passed -Message '전용 미바인딩 인증서만 해지하고 Good→Revoked→OCSP 장애→자동 복구 증적을 저장했습니다.' -Evidence @("EvidenceFile=$evidencePath","Guide=$guidePath","ProtectedTlsThumbprint=$($safety.CurrentMemberTls.Thumbprint)","DedicatedThumbprint=$($safety.Dedicated.Thumbprint)","ServiceRestored=$serviceRestored","PrivateKeyRemoved=$privateKeyRemoved")
    return [pscustomobject]@{ProtectedTlsThumbprint=$safety.CurrentMemberTls.Thumbprint;DedicatedThumbprint=$safety.Dedicated.Thumbprint;DedicatedSerial=$safety.Dedicated.Serial;ResumeMode=$resumeMode;BeforeGood=$beforeAssessment.Passed;Revoked=$afterAssessment.Passed;RevocationWaitElapsedSeconds=$revocationWaitElapsedSeconds;OutageObserved=$outage.Observed;ServiceRestored=$serviceRestored;RecoveryRevoked=$recoveryAssessment.Passed;PrivateKeyRemoved=$privateKeyRemoved;Guide=$guidePath;EvidenceFile=$evidencePath}
}

function Get-Phase120FReusableEvidenceFor130 {
    $phase120F = $script:State.Phases['120F']
    if ($null -eq $phase120F -or [string]$phase120F.Status -ne 'Completed') {
        throw 'B 방식 Menu 130은 Phase 120F Completed 증적이 필요합니다.'
    }
    if ([string]$phase120F.UIStatus -ne 'Confirmed') {
        throw "B 방식 Menu 130은 Phase 120F UI Confirmed가 필요합니다: actual=$($phase120F.UIStatus)"
    }
    if ([string]$phase120F.ValidationStatus -ne 'DedicatedDemoValidated') {
        throw "B 방식 Menu 130은 Phase 120F DedicatedDemoValidated가 필요합니다: actual=$($phase120F.ValidationStatus)"
    }

    $paths = New-Object System.Collections.Generic.List[string]
    foreach ($entry in @($phase120F.ValidationEvidence) + @($phase120F.Evidence) + @($phase120F.EvidenceFiles)) {
        $value = [string]$entry
        if ($value -match '^(?:EvidenceFile=)?(?<Path>.+\.json)$') {
            $candidatePath = [string]$matches['Path']
            if ([IO.Path]::GetFileName($candidatePath) -like 'Phase-120F-Dedicated-Good-Revoked-Outage-Recovery-*.json') { $paths.Add($candidatePath) }
        }
    }
    foreach ($stageResult in @($phase120F.StageResults)) {
        foreach ($entry in @((Get-ObjectPropertyValue -Object $stageResult -Name 'Evidence' -Default @()))) {
            $value = [string]$entry
            if ($value -match '^EvidenceFile=(?<Path>.+\.json)$') {
                $candidatePath = [string]$matches['Path']
                if ([IO.Path]::GetFileName($candidatePath) -like 'Phase-120F-Dedicated-Good-Revoked-Outage-Recovery-*.json') { $paths.Add($candidatePath) }
            }
        }
    }
    if (Test-Path -LiteralPath $script:Config.EvidenceRoot -PathType Container) {
        foreach ($file in @(Get-ChildItem -LiteralPath $script:Config.EvidenceRoot -Filter 'Phase-120F-Dedicated-Good-Revoked-Outage-Recovery-*.json' -File -ErrorAction SilentlyContinue)) { $paths.Add($file.FullName) }
    }

    $evidenceRoot = [IO.Path]::GetFullPath($script:Config.EvidenceRoot).TrimEnd('\') + '\'
    $candidates = New-Object System.Collections.Generic.List[object]
    foreach ($path in @($paths.ToArray() | Select-Object -Unique)) {
        try {
            $fullPath = [IO.Path]::GetFullPath([Environment]::ExpandEnvironmentVariables([string]$path))
            if (-not $fullPath.StartsWith($evidenceRoot,[StringComparison]::OrdinalIgnoreCase)) { continue }
            if (-not (Test-Path -LiteralPath $fullPath -PathType Leaf)) { continue }
            $envelope = Get-Content -LiteralPath $fullPath -Raw -Encoding UTF8 | ConvertFrom-Json
            if ([string](Get-ObjectPropertyValue -Object $envelope -Name 'Phase') -ne '120F') { continue }
            if ([string](Get-ObjectPropertyValue -Object $envelope -Name 'Site') -ine $script:DeploymentSite) { continue }
            if ([string](Get-ObjectPropertyValue -Object $envelope -Name 'Host') -ine $script:DeploymentHost) { continue }
            if ([string](Get-ObjectPropertyValue -Object $envelope -Name 'Role') -ne 'ISSUING') { continue }
            $data = Get-ObjectPropertyValue -Object $envelope -Name 'Data'
            if ($null -eq $data) { continue }
            $candidates.Add([pscustomobject]@{Path=$fullPath;Envelope=$envelope;Data=$data;LastWriteTimeUtc=(Get-Item -LiteralPath $fullPath).LastWriteTimeUtc})
        } catch {
            Write-Log WARN "120F Evidence 후보를 재사용하지 않습니다: path=$path; error=$($_.Exception.Message)"
        }
    }
    if ($candidates.Count -eq 0) { throw 'B 방식 Menu 130에 사용할 원본 Phase 120F Evidence JSON을 찾지 못했습니다.' }

    foreach ($candidate in @($candidates.ToArray() | Sort-Object LastWriteTimeUtc -Descending)) {
        try {
            $data = $candidate.Data
            $safety = Get-ObjectPropertyValue -Object $data -Name 'Safety'
            $dedicatedSafety = Get-ObjectPropertyValue -Object $safety -Name 'Dedicated'
            $protectedTls = Get-ObjectPropertyValue -Object $safety -Name 'CurrentMemberTls'
            $dedicated = Get-ObjectPropertyValue -Object $data -Name 'DedicatedCertificate'
            $before = Get-ObjectPropertyValue -Object $data -Name 'Before'
            $beforeAssessment = Get-ObjectPropertyValue -Object $before -Name 'Assessment'
            $revocation = Get-ObjectPropertyValue -Object $data -Name 'Revocation'
            $caRecord = Get-ObjectPropertyValue -Object $revocation -Name 'CARecord'
            $after = Get-ObjectPropertyValue -Object $data -Name 'After'
            $afterAssessment = Get-ObjectPropertyValue -Object $after -Name 'Assessment'
            $outage = Get-ObjectPropertyValue -Object $data -Name 'Outage'
            $recovery = Get-ObjectPropertyValue -Object $data -Name 'Recovery'
            $recoveryAssessment = Get-ObjectPropertyValue -Object $recovery -Name 'Assessment'

            $serial = ([string](Get-ObjectPropertyValue -Object $dedicated -Name 'Serial')).Replace(' ','').ToUpperInvariant()
            $thumbprint = (ConvertTo-NormalizedCertificateThumbprint -Value ([string](Get-ObjectPropertyValue -Object $dedicated -Name 'Thumbprint')))
            $requestId = [string](Get-ObjectPropertyValue -Object $caRecord -Name 'RequestID')
            if ($serial -notmatch '^[0-9A-F]+$' -or $thumbprint -notmatch '^[0-9A-F]{40}$' -or $requestId -notmatch '^\d+$') { throw '전용 인증서 Serial/Thumbprint/Request ID 형식 오류' }
            if (([string](Get-ObjectPropertyValue -Object $dedicatedSafety -Name 'Serial')).Replace(' ','').ToUpperInvariant() -ne $serial) { throw 'Safety와 DedicatedCertificate Serial 불일치' }
            if ((ConvertTo-NormalizedCertificateThumbprint -Value ([string](Get-ObjectPropertyValue -Object $dedicatedSafety -Name 'Thumbprint'))) -ne $thumbprint) { throw 'Safety와 DedicatedCertificate Thumbprint 불일치' }
            if ([int](Get-ObjectPropertyValue -Object $caRecord -Name 'Disposition' -Default 0) -ne 21) { throw '원본 CA Record가 Revoked(21)가 아님' }
            if (([string](Get-ObjectPropertyValue -Object $caRecord -Name 'SerialNumber')).Replace(' ','').ToUpperInvariant() -ne $serial) { throw '원본 CA Record Serial 불일치' }
            if ((ConvertTo-NormalizedCertificateThumbprint -Value ([string](Get-ObjectPropertyValue -Object $caRecord -Name 'CertificateHash'))) -ne $thumbprint) { throw '원본 CA Record CertificateHash 불일치' }
            if (-not [bool](Get-ObjectPropertyValue -Object $beforeAssessment -Name 'Passed' -Default $false)) { throw '원본 Before Good 검증 실패' }
            if (-not [bool](Get-ObjectPropertyValue -Object $revocation -Name 'Confirmed' -Default $false)) { throw '원본 Revocation Confirmed가 아님' }
            if ($null -eq (Get-ObjectPropertyValue -Object $revocation -Name 'PublicationAndRuntimeRefresh')) { throw '원본 CRL 게시/런타임 갱신 증적 누락' }
            if (-not [bool](Get-ObjectPropertyValue -Object $afterAssessment -Name 'Passed' -Default $false)) { throw '원본 After OCSP Revoked 검증 실패' }
            if (-not [bool](Get-ObjectPropertyValue -Object $outage -Name 'Observed' -Default $false)) { throw '원본 OCSP 장애 관찰 증적 누락' }
            if (-not [bool](Get-ObjectPropertyValue -Object $recovery -Name 'ServiceRestored' -Default $false) -or -not [bool](Get-ObjectPropertyValue -Object $recoveryAssessment -Name 'Passed' -Default $false)) { throw '원본 OCSP 복구/Revoked 재검증 실패' }
            if (-not [bool](Get-ObjectPropertyValue -Object $dedicated -Name 'PrivateKeyRemoved' -Default $false)) { throw '원본 전용 개인 키 제거 증적 누락' }
            $protectedSerial = ([string](Get-ObjectPropertyValue -Object $protectedTls -Name 'Serial')).Replace(' ','').ToUpperInvariant()
            $protectedThumbprint = ConvertTo-NormalizedCertificateThumbprint -Value ([string](Get-ObjectPropertyValue -Object $protectedTls -Name 'Thumbprint'))
            if ($protectedSerial -notmatch '^[0-9A-F]+$' -or $protectedThumbprint -notmatch '^[0-9A-F]{40}$') { throw '원본 보호 대상 TLS 식별자 형식 오류' }
            if ($protectedSerial -eq $serial -or $protectedThumbprint -eq $thumbprint) { throw '원본 보호 대상과 전용 해지 대상이 같음' }

            return [pscustomobject]@{Path=$candidate.Path;Envelope=$candidate.Envelope;Data=$data;Serial=$serial;Thumbprint=$thumbprint;RequestID=$requestId;ProtectedSerial=$protectedSerial;ProtectedThumbprint=$protectedThumbprint;Dedicated=$dedicated;Safety=$safety;OriginalCARecord=$caRecord}
        } catch {
            Write-Log WARN "120F Evidence 무결성 검증 실패로 후보를 건너뜁니다: path=$($candidate.Path); error=$($_.Exception.Message)"
        }
    }
    throw 'Phase 120F 후보 Evidence는 존재하지만 B 방식 재사용 무결성 조건을 충족하지 못했습니다.'
}

function Get-CrlNumberEvidenceFor130 {
    param(
        [Parameter(Mandatory=$true)][string]$Path,
        [Parameter(Mandatory=$true)][ValidateSet('Base','Delta')][string]$Type
    )
    $dump = Invoke-NativeWithResult -FilePath 'certutil.exe' -Arguments @('-dump',$Path) -Quiet
    if ($dump.ExitCode -ne 0) { throw "Phase 130 $Type CRL Number 조회 실패: exit=$($dump.ExitCode); path=$Path" }
    $lines = @($dump.Output | ForEach-Object {[string]$_})
    $oidIndex = -1
    for ($index=0; $index -lt $lines.Count; $index++) {
        if ($lines[$index] -match '(?i)2\.5\.29\.20') { $oidIndex = $index; break }
    }
    if ($oidIndex -lt 0) { throw "Phase 130 $Type CRL에서 CRL Number OID(2.5.29.20)를 찾지 못했습니다: $Path" }
    $start = [Math]::Max(0,$oidIndex - 1)
    $end = [Math]::Min($lines.Count - 1,$oidIndex + 8)
    $context = @($lines[$start..$end])
    $number = $null
    foreach ($line in $context) {
        if ($line -match '(?i)CRL\s*(?:Number|번호)\s*[:=]\s*(?<Number>(?:0x)?[0-9A-F]+)') { $number = [string]$matches['Number']; break }
    }
    if ([string]::IsNullOrWhiteSpace($number)) {
        throw "Phase 130 $Type CRL Number 값을 해석하지 못했습니다. OID context=$($context -join ' | ')"
    }
    $normalized = $number.ToUpperInvariant()
    if ($normalized.StartsWith('0X')) { $normalized = $normalized.Substring(2) }
    $normalized = $normalized.TrimStart('0')
    if ([string]::IsNullOrWhiteSpace($normalized)) { $normalized = '0' }
    return [pscustomobject]@{Type=$Type;Path=$Path;NumberRaw=$number;NumberNormalizedHex=$normalized;Oid='2.5.29.20';Context=@($context);SHA256=(Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash}
}

function Invoke-Phase130 {
    Assert-LocalPhaseCompleted -PhaseIds @('120F')
    $stage = '130-Reuse-120F-Revocation-Evidence'
    Set-PhaseStageResult -PhaseId '130' -Stage $stage -Status Started -Message 'B 방식: 신규 해지/CRL 재발행 없이 120F 원본 증적과 현재 CA DB·CRL·OCSP·Member TLS를 교차 검증합니다.'
    try {
        $source = Get-Phase120FReusableEvidenceFor130
        $certificatePath = [string](Get-ObjectPropertyValue -Object $source.Dedicated -Name 'CertificateFile')
        if ([string]::IsNullOrWhiteSpace($certificatePath) -or -not (Test-Path -LiteralPath $certificatePath -PathType Leaf)) { throw "120F 전용 공개 인증서가 없습니다: $certificatePath" }
        $dedicatedRoot = [IO.Path]::GetFullPath((Join-Path $script:Config.ExchangeRoot 'Phase-120F-Dedicated')).TrimEnd('\') + '\'
        $certificateFullPath = [IO.Path]::GetFullPath($certificatePath)
        if (-not $certificateFullPath.StartsWith($dedicatedRoot,[StringComparison]::OrdinalIgnoreCase)) { throw "전용 공개 인증서가 Phase-120F-Dedicated 경로 밖에 있습니다: $certificateFullPath" }
        $certificate = New-Object Security.Cryptography.X509Certificates.X509Certificate2 -ArgumentList $certificateFullPath
        $certificateSerial = ([string]$certificate.SerialNumber).Replace(' ','').ToUpperInvariant()
        $certificateThumbprint = ConvertTo-NormalizedCertificateThumbprint -Value $certificate.Thumbprint
        if ($certificateSerial -ne $source.Serial -or $certificateThumbprint -ne $source.Thumbprint) { throw '원본 Evidence와 전용 공개 인증서의 Serial/Thumbprint가 다릅니다.' }
        $expectedCertificateHash = [string](Get-ObjectPropertyValue -Object $source.Dedicated -Name 'CertificateSHA256')
        $actualCertificateHash = (Get-FileHash -LiteralPath $certificateFullPath -Algorithm SHA256).Hash
        if ([string]::IsNullOrWhiteSpace($expectedCertificateHash) -or $actualCertificateHash -cne $expectedCertificateHash) { throw "전용 공개 인증서 SHA-256 불일치: expected=$expectedCertificateHash; actual=$actualCertificateHash" }

        $currentDedicatedRecord = Get-CaCertificateRecordBySerialFor120F -SerialNumber $source.Serial
        if ([int]$currentDedicatedRecord.Disposition -ne 21) { throw "현재 CA DB에서 120F 전용 인증서가 Revoked(21)가 아닙니다: disposition=$($currentDedicatedRecord.Disposition)" }
        if ([string]$currentDedicatedRecord.RequestID -ne $source.RequestID) { throw "Request ID 불일치: evidence=$($source.RequestID); current=$($currentDedicatedRecord.RequestID)" }
        if ($currentDedicatedRecord.CertificateHash -ne $source.Thumbprint) { throw '현재 CA DB CertificateHash가 120F Evidence와 다릅니다.' }

        $servedTls = Get-RemoteMemberTlsCertificateFor120F
        if ($servedTls.SerialNumber -ne $source.ProtectedSerial -or $servedTls.Thumbprint -ne $source.ProtectedThumbprint) {
            throw "현재 Member TLS가 120F 보호 대상과 달라 안전상 중단합니다: evidence=$($source.ProtectedThumbprint)/$($source.ProtectedSerial); current=$($servedTls.Thumbprint)/$($servedTls.SerialNumber)"
        }
        if ($servedTls.SerialNumber -eq $source.Serial -or $servedTls.Thumbprint -eq $source.Thumbprint) { throw '안전 중단: 현재 Member TLS가 120F 전용 해지 대상과 같습니다.' }
        $protectedRecord = Get-CaCertificateRecordBySerialFor120F -SerialNumber $servedTls.SerialNumber
        if ([int]$protectedRecord.Disposition -ne 20) { throw "보호 대상 현재 Member TLS가 CA DB Issued(20)가 아닙니다: disposition=$($protectedRecord.Disposition)" }
        if ($protectedRecord.CertificateHash -ne $servedTls.Thumbprint) { throw '보호 대상 현재 Member TLS의 CA DB CertificateHash가 다릅니다.' }

        $publication = Get-PublishedRevocationEvidenceFor120F -SerialNumber $source.Serial
        $crlNumbers = New-Object System.Collections.Generic.List[object]
        foreach ($crl in @($publication.Crls)) {
            $crlNumbers.Add((Get-CrlNumberEvidenceFor130 -Path ([string]$crl.Source) -Type ([string]$crl.Type)))
        }
        if ($crlNumbers.Count -eq 0) { throw 'Phase 130 CRL Number 증적을 수집하지 못했습니다.' }

        $service = Get-Service -Name OCSPSvc -ErrorAction Stop
        if ($service.Status -ne 'Running') { throw "Phase 130 현재 OCSPSvc가 Running이 아닙니다: $($service.Status)" }
        Invoke-Native -FilePath 'certutil.exe' -Arguments @('-urlcache','OCSP','delete') -IgnoreExitCode | Out-Null
        $ocsp = Invoke-NativeWithResult -FilePath 'certutil.exe' -Arguments @('-verify','-urlfetch',$certificateFullPath) -Quiet
        $ocspAssessment = Test-OcspRevokedResultFor120F -Result $ocsp
        $ocspTranscript = Join-Path $script:Config.EvidenceRoot ("Phase-130-reused-120F-ocsp-revoked-{0}-{1}.txt" -f (Get-Date -Format 'yyyyMMdd-HHmmssfff'),$script:ExecutionId.Substring(0,8))
        [IO.File]::WriteAllLines($ocspTranscript,@($ocsp.Output),(New-Object Text.UTF8Encoding($true)))
        Add-ResourceRecord -Type 'File' -Name $ocspTranscript -Args 'Phase130 B-method live OCSP Revoked transcript for reused Phase120F certificate'
        if (-not $ocspAssessment.Passed) { throw "현재 OCSP Revoked 응답 재검증 실패: hresult=$($ocspAssessment.HResult); transcript=$ocspTranscript" }
        $transport = Test-OcspEndpointTransport -Uri $script:Config.OcspUrl
        if (-not $transport.Reachable) { throw "현재 OCSP Endpoint에 도달할 수 없습니다: $($script:Config.OcspUrl)" }

        $evidenceData = [ordered]@{
            Method='B-Reuse-Phase120F-Evidence'
            DestructiveOperations=[ordered]@{NewCertificateIssued=$false;CertificateRevoked=$false;CrlRepublished=$false;PublicationSyncExecuted=$false}
            SourcePhase120FEvidence=[ordered]@{Path=$source.Path;SHA256=(Get-FileHash -LiteralPath $source.Path -Algorithm SHA256).Hash;CapturedUtc=(Get-ObjectPropertyValue -Object $source.Envelope -Name 'CapturedUtc');ScriptVersion=(Get-ObjectPropertyValue -Object $source.Envelope -Name 'ScriptVersion');ValidationStatus=[string]$script:State.Phases['120F'].ValidationStatus;UIStatus=[string]$script:State.Phases['120F'].UIStatus}
            DedicatedRevokedCertificate=[ordered]@{Subject=$certificate.Subject;CertificateFile=$certificateFullPath;CertificateSHA256=$actualCertificateHash;RequestID=$currentDedicatedRecord.RequestID;Serial=$source.Serial;Thumbprint=$source.Thumbprint;CADisposition=$currentDedicatedRecord.Disposition;CADispositionRaw=$currentDedicatedRecord.DispositionRaw}
            ProtectedMemberTls=[ordered]@{Fqdn=$servedTls.Fqdn;Subject=$servedTls.Subject;Serial=$servedTls.SerialNumber;Thumbprint=$servedTls.Thumbprint;CADisposition=$protectedRecord.Disposition;CARequestID=$protectedRecord.RequestID;NotAfter=$servedTls.NotAfter;MatchesPhase120FEvidence=$true}
            PublishedCrl=[ordered]@{Serial=$publication.Serial;Artifacts=$publication.Artifacts;Crls=@($publication.Crls);CrlNumbers=@($crlNumbers.ToArray())}
            CurrentOcsp=[ordered]@{Url=$script:Config.OcspUrl;ServiceStatus=$service.Status.ToString();Transport=$transport;Assessment=$ocspAssessment;Transcript=$ocspTranscript}
        }
        $evidencePath = Write-PhaseEvidenceFile -PhaseId '130' -Name 'Reused-120F-Revocation-Evidence' -Data $evidenceData
        Set-PhaseValidation -PhaseId '130' -ValidationStatus 'Reused120FEvidenceValidated' -Evidence @("EvidenceFile=$evidencePath","Source120F=$($source.Path)","RequestID=$($source.RequestID)","DedicatedSerial=$($source.Serial)","DedicatedThumbprint=$($source.Thumbprint)","ProtectedTlsSerial=$($servedTls.SerialNumber)","ProtectedTlsThumbprint=$($servedTls.Thumbprint)","OCSPTranscript=$ocspTranscript") -Message 'B 방식으로 120F 증적을 재사용하고 현재 CA DB Revoked(21), 게시 CRL Serial/CRL Number, OCSP Revoked, 보호 대상 Member TLS Issued(20)를 교차 검증했습니다.'
        Set-PhaseStageResult -PhaseId '130' -Stage $stage -Status Passed -Message '신규 해지/CRL 재발행 없이 120F 해지 수명주기 증적의 현재 유효성을 검증했습니다.' -Evidence @("EvidenceFile=$evidencePath","Source120F=$($source.Path)","RequestID=$($source.RequestID)","DedicatedSerial=$($source.Serial)","ProtectedTlsSerial=$($servedTls.SerialNumber)","OCSPTranscript=$ocspTranscript")
        Write-Log PASS "Phase 130 B 방식 완료: RequestID=$($source.RequestID); revokedSerial=$($source.Serial); protectedTlsSerial=$($servedTls.SerialNumber); 신규 해지/CRL 재발행 없음"
        return [pscustomobject]@{Method='B';Source120FEvidence=$source.Path;EvidenceFile=$evidencePath;RequestID=$source.RequestID;DedicatedSerial=$source.Serial;DedicatedDisposition=$currentDedicatedRecord.Disposition;ProtectedTlsSerial=$servedTls.SerialNumber;ProtectedTlsDisposition=$protectedRecord.Disposition;CrlNumbers=@($crlNumbers.ToArray());OcspRevoked=$ocspAssessment.Passed;OcspTranscript=$ocspTranscript;DestructiveOperationsPerformed=$false}
    } catch {
        $message = $_.Exception.Message
        try { Set-PhaseStageResult -PhaseId '130' -Stage $stage -Status Failed -Message $message -Evidence @("Error=$message",'DestructiveOperationsPerformed=False') } catch { Write-Log WARN "Phase 130 실패 StageResults 저장 중 추가 오류: $($_.Exception.Message)" }
        throw
    }
}

function Invoke-Phase140 {
    $role = Get-HostRole
    foreach ($fqdn in @($script:Config.RootPkiFqdn,$script:Config.IssuingPkiFqdn)) { Resolve-DnsName $fqdn -ErrorAction Stop | Out-Null }
    if ($role -in @('ROOT','ISSUING')) {
        $ca = Get-CaConfigurationName
        if (-not $ca) { throw '활성 CA 구성이 없습니다.' }
        if ((Get-Service CertSvc).Status -ne 'Running') { throw 'CertSvc가 Running이 아닙니다.' }
        Wait-CertSvcRpc -CAName $ca
    }
    if ($role -eq 'MEMBER') {
        $cert = Get-ChildItem Cert:\LocalMachine\My | Where-Object { $_.Subject -eq "CN=$($script:Config.MemberWebFqdn)" } | Sort-Object NotBefore -Descending | Select-Object -First 1
        if ($null -eq $cert) { throw 'Member Web 인증서 없음' }
        $tmp = Join-Path $env:TEMP 'contoso-member-web.cer'
        Export-Certificate -Cert $cert -FilePath $tmp -Force | Out-Null
        Invoke-Native -FilePath 'certutil.exe' -Arguments @('-urlfetch','-verify',$tmp) | Out-Null
        $response = Invoke-WebRequest -Uri ("https://{0}/" -f $script:Config.MemberWebFqdn) -UseBasicParsing
        if ($response.StatusCode -ne 200) { throw 'Member HTTPS 검증 실패' }
    }
    Write-Log PASS "종합 검증 완료: role=$role"
}

function Get-PhasePlanLines {
    param([string]$PhaseId)
    switch ($PhaseId) {
        '00' { return @('3대 역할 확인: ROOT/ISSUING=Domain Controller 2대, MEMBER=Domain-joined Member Server 1대','입력 DomainFqdn과 실제 AD DNS 도메인 일치 확인','Root/Issuing/Member DNS 해석','Windows Time 상태 확인','AD Site 구분은 요구하지 않음') }
        '10' { return @('PKI Root/Issuing 및 Member Web CNAME 생성','DNS 질의로 결과 검증') }
        '20' { return @('복구 스냅샷','기존 Root CA 인증서 공개본 보관/제거','기존 정확한 CNG 개인 키 삭제','고유 CNG RSA 4096 머신 키 생성','자체 서명 Root CA 인증서 생성','CertificateID 기반 Enterprise Root CA 설치','CNG 컨테이너/CertSvc RPC 검증') }
        '30' { return @('변경 전 State/CertSvc/증적 복구 스냅샷','기존 Root CA/개인 키 Thumbprint 보존 확인','Base 7일/Delta 24시간/Overlap 12시간 정책','절대 CertEnroll + LDAP + HTTP CDP/AIA REG_MULTI_SZ','CertSvc 재시작 후 RPC 제한 재시도','/pki 물리 폴더 web.config에만 allowDoubleEscaping=true','Base/Delta CRL 및 CA 인증서 SHA-256 동기화','5분 SYSTEM Scheduled Task','Base/Delta/AIA HTTP 200 및 IIS 404 substatus 진단','Root Thumbprint + CRL Issuer/OID/ThisUpdate/NextUpdate/CryptoAPI 서명','StageResults + Validated/Recovered + LastKnownGoodValidation 상태 보존') }
        '40' { return @('복구 스냅샷 및 기존 CA 구성 확인','CA 이름과 같은 기존 잔여 CNG 키 보존','고유 Launcher 소유 CNG RSA 4096 머신 키 생성','기존 고유 키를 사용한 PKCS#10 생성','Subject/SubCA/RSA4096/CA=True/Key Usage/서명 검증',"요청 파일을 $($script:Config.ExchangeRoot)에 저장",'State/Evidence에 키 컨테이너와 요청 SHA-256 기록') }
        '50' { return @('Root CertSvc/RPC/CRL/AIA strict preflight','Issuing canonical State의 Phase 40 Completed/UI Confirmed 확인','Phase 40 Evidence SHA-256/PublicKeyId와 원본 요청 결합 검증','Root의 과거 충돌 요청은 Recovery에 SHA-256 증적과 함께 보존','임시 파일 + SHA-256 + rename 방식 ISSUING -> ROOT 자동 전송','PKCS#10 Subject/SubCA/RSA4096/CA=True/Key Usage/서명 검증','동일 CA 이름/동일 공개 키 Pending/Issued 검색','신규 요청만 제출/승인 또는 동일 기존 인증서 검증 재사용','발급 인증서 Subject/Issuer/CA/Key Usage/CDP/AIA/공개 키/체인 검증','ROOT -> ISSUING 인증서 자동 역전송','양쪽 Exchange에 Handoff Receipt 및 State/Evidence 기록') }
        '60' { return @('Menu 50 Handoff Receipt와 요청/인증서 SHA-256/PublicKeyId 검증','발급 인증서와 Menu 40 요청 공개 키 일치 검증','certreq -accept로 원래 고유 머신 키와 결합','Launcher 소유 CNG 컨테이너/RSA4096/Provider 검증','CertificateID 기반 Enterprise Subordinate CA 설치','CertSvc RPC 및 Evidence 검증') }
        '70' { return @('Issuing CDP/AIA 구성','CRL/CA 인증서 IIS 게시','HTTP 200','5분 동기화 작업') }
        '80' { return @('WebServer/Machine(표시 이름 Computer) 템플릿 게시','CA 게시 목록을 내부 이름으로 재검증') }
        '90' { return @('PDC Emulator에 PKI-Demo OU 생성/가시성 검증','같은 DC에서 AutoEnrollment GPO 생성/설정','OU 링크 및 Member 컴퓨터 이동 사후 검증') }
        '100' { return @('SAN 포함 WebServer 요청 생성','Issuing CA 제출','LocalMachine\My 설치/개인 키 확인') }
        '110' { return @('Menu 100 Completed 및 개인 키가 있는 최신 Web 인증서 확인','기존 IIS Demo Site/SNI HTTPS 443 바인딩 재사용','Thumbprint가 다를 때만 AddSslCertificate로 멱등 교체','HTTPS 200 및 실제 제공 TLS 인증서 Thumbprint 검증','후속 검증 실패 시 이전 Thumbprint 자동 롤백','Generation/State/Evidence 보존') }
        '120A' { return @('ADCS-Online-Cert 역할/관리 도구 설치 또는 재사용','OCSPSvc/W3SVC Running 확인','System32\ocspisapi.dll 우선 및 호환 경로 탐지','Get-WebConfiguration의 handlers/add 및 isapiCgiRestriction/add 실제 컬렉션 진단','IIS/OCSPSvc 백업 후 certutil -vocsproot로 Microsoft OCSP 가상 루트 멱등 복구','이미 설치된 Online Responder에 Install-AdcsOnlineResponder 재호출 금지','서비스/AppPool 재기동 후 정확한 구조 재검증 및 1회 안전 재시도','모든 알려진 DLL 경로가 없을 때만 DISM RestoreHealth/SFC 및 선택적 -WindowsRepairSource 사용','실패 시 IIS/OCSPSvc 자동 롤백','기존 120D COM ErrorCode=0 및 signer 보존 검증','Phase 120E 인증서가 있으면 certutil transcript에서 대상 OCSP URL 404를 차단','StageResults/Evidence JSON 저장') }
        '120B' { return @('AD의 OCSPResponseSigning 템플릿 존재 확인','OCSP Signing EKU 1.3.6.1.5.5.7.3.9 검증','Issuing CA에 템플릿 멱등 게시','동일 쓰기 가능 DC/LDAP에서 SDDL 백업 후 Responder 컴퓨터 Read/Enroll/Autoenroll 최소 권한 멱등 복구','ACL 재독출 검증/실패 시 원래 SDDL 자동 복원','certtmpl.msc에서 권한 확인 및 Signing Certificate 갱신 경로 교육') }
        '120C' { return @('현재 Issuing CA 이름 일치 확인','CACertPublicationURLs 기존 값 보존','32:http://.../ocsp 요소만 멱등 추가','CertSvc 재시작/RPC 검증','기존 인증서는 변경되지 않음을 Evidence에 기록') }
        '120D' { return @('현재 정확한 이름의 해지 구성을 .reg로 복구 백업',"CertAdm.OCSPAdmin으로 $($script:Config.OcspConfigurationName) 삭제/재생성 및 기존 UI 정보 덮어쓰기",'Issuing CA DER/CAConfig/SHA256/OCSPResponseSigning/SigningFlags 0x25D 기록','HTTP Base/Delta CRL Provider 및 300000ms 갱신 제한 기록','자동 등록 대기 후 필요 시 certreq -enroll -machine 명시 등록','OCSPSvc 재시작/COM ErrorCode=0/유효 signer/안정화 후 Event 23·34 미재발 검증','레지스트리 검증/실패 시 자동 롤백','V120D에서 실제 한국어 MMC 경로와 서명 인증서 상태 확인') }
        '120E' { return @('이전 실패에서 이미 발급된 정상 OCSP AIA 웹 인증서 우선 재사용','신규 발급이 필요하면 실행별 고유 폴더로 .inf/.req/.cer/.rsp 충돌 제거','AddSslCertificate로 기존 IIS SNI 바인딩 멱등 교체','후속 검증 실패 시 이전 IIS Thumbprint 자동 롤백','ocsp-good-<serial>.cer 내보내기','certutil -verify -urlfetch Good 증적/Transcript','V120E에서 URL Retrieval Tool OCSP Verified 확인') }
        '120F' { return @('Member Phase 120E 공개 인증서와 현재 HTTPS 제공 TLS 인증서를 각각 수집하여 보호 대상 확정','Failed/Interrupted 재실행이면 최신 안전 전용 인증서와 기존 Good Transcript 검증 후 재사용','재사용 불가 시 실행별 고유 Subject/SAN의 전용 OCSP 데모 인증서를 Issuing CA에서 신규 발급','전용 인증서의 Issuer/EKU/OCSP AIA/CA DB Issued 또는 기존 Revoked/미바인딩 상태 검증','전용 인증서가 Phase 120E 및 현재 Member TLS와 Serial/Thumbprint 모두 다르지 않으면 안전 중단','전용 인증서 해지 전 대상 OCSP URL Good Transcript','신규 해지 또는 기존 Revoked 재개 토큰과 장애 토큰을 변경 전에 확인','전용 Serial만 certutil -revoke + CRL 게시 동기화 + CA DB Revoked 검증','Revocation Provider 예약 갱신을 고려하여 최대 OcspRevocationWaitMinutes 동안 대상 OCSP Revoked 대기','동일 전용 인증서의 대상 URL Revoked "OCSP" Transcript','OCSPSvc 중지 중 오류 Transcript와 finally Running 복구','복구 후 대상 OCSP URL Revoked 재검증','전용 개인 키 자동 제거, 공개 .cer/Evidence/PPT 체크리스트 보존') }
        '130' { return @('120F Completed/UI Confirmed/DedicatedDemoValidated 선행 게이트','120F 전용 인증서 공개본과 Evidence JSON의 Serial/Thumbprint/Request ID 결합 검증','CA DB Request ID/Revoked(21) 현재 상태 재검증','게시 Base/Delta CRL 원본-IIS SHA-256/대상 Serial/CRL Number 증적 재검증','동일 전용 인증서의 현재 OCSP Revoked 응답 재검증','현재 Member TLS 인증서가 120F 보호 대상과 동일하고 CA DB Issued(20)임을 재검증','신규 인증서 발급/해지, certutil -crl, 게시 동기화를 수행하지 않고 Phase 130 Evidence만 생성') }
        '140' { return @('DNS/서비스/RPC 확인','certutil -urlfetch -verify','Member HTTPS 확인') }
        '900' { return @('역할별 토큰 및 MEMBER -> ISSUING -> ROOT 영수증 게이트','변경 전 전체 archive와 해시 manifest','OCSP 템플릿 DACL 원복/해지 구성/Signing 인증서 제거','IIS/인증서 개인 키/CA/AD PKI/NTAuth/CNG/GPO/OU/DNS 정확한 제거','강화된 사후 검증','재부팅 후 CleanupAudit 및 Phase 00 진입 게이트') }
    }
}

function Show-PhasePlan {
    param([string]$PhaseId)
    $phase = $script:PhaseCatalog[$PhaseId]
    Write-Host ('='*78) -ForegroundColor Cyan
    Write-Host "  Phase $PhaseId - $($phase.Title)" -ForegroundColor Cyan
    Write-Host ('='*78) -ForegroundColor Cyan
    Write-Host "EXECUTION TARGET : $(Get-PhaseExecutionTargetText -PhaseId $PhaseId)" -ForegroundColor Green
    Write-Host "WHY              : $($phase.Why)"
    Write-Host "FAILURE PHENOMENA: $($phase.Failure)" -ForegroundColor Yellow
    foreach ($line in @(Get-PhasePlanLines -PhaseId $PhaseId)) { Write-Log PLAN $line }
}

function Invoke-Phase {
    param([string]$PhaseId,[switch]$ForceRun,[switch]$NoUiPrompt)
    $PhaseId = ConvertTo-PhaseId -Value $PhaseId
    if ($PhaseId -eq '900') { throw 'Phase 900은 Invoke-Cleanup 또는 -Mode Cleanup으로만 실행하십시오.' }
    Assert-PhaseHost -PhaseId $PhaseId
    Assert-RebuildEntryGate -PhaseId $PhaseId
    $record = $script:State.Phases[$PhaseId]
    if ($record.Status -eq 'Completed' -and -not $ForceRun) {
        Write-Log WARN "Phase $PhaseId 는 이미 Completed입니다. 중복 실행하지 않습니다. UI 확인은 V 또는 -Mode Verify를 사용하십시오."
        return
    }
    Show-PhasePlan -PhaseId $PhaseId
    if ($PlanOnly) { return }

    $script:CurrentForce = [bool]$ForceRun
    New-RecoverySnapshot -Reason ("Before-Phase-{0}" -f $PhaseId) | Out-Null
    Set-PhaseState -PhaseId $PhaseId -Status 'Running' -UIStatus 'Pending' -IncrementAttempt -AllowRestart:$ForceRun
    try {
        $handler = Get-Command ("Invoke-Phase{0}" -f $PhaseId) -CommandType Function -ErrorAction Stop
        $result = @(& $handler)
        $successEvidence = Write-PhaseEvidenceFile -PhaseId $PhaseId -Name 'Success' -Data ([ordered]@{Plan=@(Get-PhasePlanLines -PhaseId $PhaseId);Result=$result})
        $evidence = @($script:State.Phases[$PhaseId].Evidence) + @("Completed by $(Get-CurrentOperator)","Host=$hostName","Version=$($script:Version)","SuccessEvidence=$successEvidence")
        Set-PhaseState -PhaseId $PhaseId -Status 'Completed' -UIStatus 'Pending' -ResultText "SuccessEvidence=$successEvidence" -Evidence $evidence
        if ($PhaseId -eq '00') { Complete-RebuildEntryGate }
        Write-Log PASS "Phase $PhaseId completed and persisted. Evidence=$successEvidence"
        if (-not $NoUiPrompt -and -not $SkipUiPrompt) { Invoke-UIVerification -PhaseId $PhaseId }
    } catch {
        $message = $_.Exception.Message
        try {
            $failureEvidence = Write-PhaseEvidenceFile -PhaseId $PhaseId -Name 'Failed' -Data ([ordered]@{Error=$message;ScriptStackTrace=$_.ScriptStackTrace;Position=$_.InvocationInfo.PositionMessage})
            Set-PhaseState -PhaseId $PhaseId -Status 'Failed' -UIStatus 'Pending' -ErrorText $message -ResultText "FailureEvidence=$failureEvidence"
        } catch { Write-Log FAIL "State/증적 실패 기록 중 추가 오류: $($_.Exception.Message)" }
        Write-Log FAIL "Phase $PhaseId failed: $message"
        throw
    } finally { $script:CurrentForce = $false }
}

function Get-UiSteps {
    param([string]$PhaseId)
    switch ($PhaseId) {
        '00' { return @([pscustomobject]@{Tool='Server Manager';Path='Local Server';Expect='Domain, computer name, time zone, Ethernet/DNS 상태가 의도한 값'},[pscustomobject]@{Tool='Event Viewer';Path='Windows Logs > System';Expect='DNS/Time/Netlogon 반복 오류가 없음'}) }
        '10' { return @([pscustomobject]@{Tool='DNS Manager';Path="Forward Lookup Zones > $($script:Config.DomainFqdn)";Expect="$($script:Config.RootPkiAlias), $($script:Config.IssuingPkiAlias), $($script:Config.MemberWebAlias) 레코드가 올바른 대상을 가리킴"}) }
        '20' { return @([pscustomobject]@{Tool='Certification Authority';Path=$script:Config.RootCAName;Expect='Root CA 노드가 열리고 서비스가 실행 중'},[pscustomobject]@{Tool='Server Manager';Path='AD CS';Expect='Certification Authority 역할이 설치됨'}) }
        '30' { return @([pscustomobject]@{Tool='Certification Authority';Path='CA Properties > Extensions > CRL Distribution Point';Expect='절대 CertEnroll/LDAP/HTTP CDP가 독립 항목'},[pscustomobject]@{Tool='Certification Authority';Path='CA Properties > Extensions > Authority Information Access';Expect='절대 CertEnroll/LDAP/HTTP AIA가 독립 항목'},[pscustomobject]@{Tool='IIS Manager';Path='Default Web Site > pki > Request Filtering';Expect='물리 폴더 web.config 범위에서 Allow double escaping=True'},[pscustomobject]@{Tool='File Explorer';Path=$script:Config.WebPublishRoot;Expect='Base CRL, +가 포함된 Delta CRL, Root CA 인증서, web.config가 존재'},[pscustomobject]@{Tool='Task Scheduler';Path='Task Scheduler Library > ContosoPkiDemo-Sync-Root';Expect='5분 반복 작업의 Last Result가 0x0'},[pscustomobject]@{Tool='Browser/PowerShell';Path="http://$($script:Config.RootPkiFqdn)/pki/";Expect='Base CRL, Delta CRL, Root CA 인증서가 모두 HTTP 200'}) }
        '40' { return @([pscustomobject]@{Tool='Server Manager';Path='AD CS role services';Expect='Certification Authority 역할은 설치되어 있지만 CA 구성은 Menu 60 전까지 의도적으로 완료하지 않음'},[pscustomobject]@{Tool='File Explorer';Path=$script:Config.ExchangeRoot;Expect="$($script:Config.IssuingCAName).req 와 -v2313.inf가 존재하고 요청 파일이 0바이트가 아님"},[pscustomobject]@{Tool='Windows PowerShell';Path='certutil -csp "Microsoft Software Key Storage Provider" -key';Expect="$($script:Config.IssuingCAName)-$($script:Config.IssuingKeyContainerTag)-... 고유 키가 표시되고 기존 CA 이름 키도 삭제되지 않음"},[pscustomobject]@{Tool='Services';Path='Active Directory Certificate Services (CertSvc)';Expect='Menu 60의 CertificateID 설치 전에는 Stopped/Disabled 상태가 정상'}) }
        '50' { return @([pscustomobject]@{Tool='Certification Authority';Path='Pending Requests / Issued Certificates';Expect='동일 CA 이름/공개 키의 중복 항목 없이 단일 하위 CA 인증서만 Issued Certificates에 존재'},[pscustomobject]@{Tool='Certification Authority';Path='Issued certificate > Details';Expect='Subject/Issuer, Basic Constraints CA=True, Certificate/CRL Signing, CDP/AIA가 기대값'},[pscustomobject]@{Tool='File Explorer';Path=$script:Config.ExchangeRoot;Expect="$($script:Config.IssuingCAName).req/.cer 및 Menu50-Handoff-<thumbprint>.json이 존재"},[pscustomobject]@{Tool='File Explorer';Path="\\$($script:Config.IssuingHost)\C$\PKI-Demo\Exchange";Expect='동일 .req/.cer/Handoff Receipt가 자동 전달되고 SHA-256 검증됨'},[pscustomobject]@{Tool='File Explorer';Path=$script:Config.EvidenceRoot;Expect='Root-Preflight, Phase40-State-PKCS10-Handoff, Duplicate-Scan/기존 인증서, CrossHost-Handoff JSON 증적이 존재'}) }
        '60' { return @([pscustomobject]@{Tool='File Explorer';Path=$script:Config.ExchangeRoot;Expect='Menu 50이 자동 전달한 .cer와 Menu50-Handoff-<thumbprint>.json이 존재'},[pscustomobject]@{Tool='Certification Authority';Path=$script:Config.IssuingCAName;Expect='CA 노드가 열리고 서비스가 실행 중'},[pscustomobject]@{Tool='Services';Path='Active Directory Certificate Services';Expect='Running'}) }
        '70' { return @([pscustomobject]@{Tool='Certification Authority';Path='Issuing CA Properties > Extensions';Expect='Issuing CDP/AIA HTTP URL이 정확함'},[pscustomobject]@{Tool='IIS Manager';Path='Default Web Site > pki';Expect='Issuing CRL/CA 인증서 존재'},[pscustomobject]@{Tool='Task Scheduler';Path='ContosoPkiDemo-Sync-Issuing';Expect='반복 작업 정상'}) }
        '80' { return @([pscustomobject]@{Tool='Certification Authority';Path='Certificate Templates';Expect='Web Server 및 Computer 템플릿이 게시됨'},[pscustomobject]@{Tool='Certificate Templates Console';Path='certtmpl.msc';Expect='템플릿 권한/EKU/유효기간을 교육 설계와 비교'}) }
        '90' { return @([pscustomobject]@{Tool='Group Policy Management';Path="$($script:Config.DemoOuName) > Group Policy Inheritance";Expect=$script:Config.GpoName},[pscustomobject]@{Tool='Group Policy Management Editor';Path='Computer Configuration > Policies > Windows Settings > Security Settings > Public Key Policies';Expect='Certificate Services Client - Auto-Enrollment이 Enabled'}) }
        '100' { return @([pscustomobject]@{Tool='Certificates MMC';Path='Computer account > Personal > Certificates';Expect='Web 인증서에 개인 키가 있고 SAN/EKU가 올바름'}) }
        '110' { return @([pscustomobject]@{Tool='IIS Manager';Path="Sites > $($script:Config.WebSiteName) > Bindings";Expect='https/443/SNI/hostname/인증서가 일치'},[pscustomobject]@{Tool='Browser';Path="https://$($script:Config.MemberWebFqdn)/";Expect='신뢰 경고 없이 데모 페이지 표시'}) }
        '120A' { return @([pscustomobject]@{Tool='Server Manager';Path='AD CS > Role Services';Expect='Online Responder 및 관리 도구가 설치됨'},[pscustomobject]@{Tool='Services';Path='Online Responder Service (OCSPSvc)';Expect='Status=Running, Startup type=Automatic'},[pscustomobject]@{Tool='IIS Manager';Path='Sites > Default Web Site > ocsp > Handler Mappings';Expect='OCSP ISAPI 응용 프로그램과 ocspisapi.dll handler가 존재하고 HTTP 404가 아님'},[pscustomobject]@{Tool='URL Retrieval Tool';Path='certutil -url <ocsp-good-serial.cer> > OCSP URL > Retrieve';Expect='OCSP URL이 Verified/Good; CRL 성공만으로 대체하지 않음'}) }
        '120B' { return @([pscustomobject]@{Tool='Certification Authority';Path='Issuing CA > Certificate Templates';Expect='OCSP Response Signing(내부 이름 OCSPResponseSigning)이 게시됨'},[pscustomobject]@{Tool='Certificate Templates Console';Path='certtmpl.msc > OCSP Response Signing > Extensions';Expect='Application Policies에 OCSP Signing (1.3.6.1.5.5.7.3.9)'},[pscustomobject]@{Tool='Certificate Templates Console';Path='certtmpl.msc > OCSP Response Signing > Security';Expect="$($script:Config.IssuingHost)$ 컴퓨터에 필요한 최소 Read/Enroll/Autoenroll 권한; 불필요한 주체에는 권한 없음"}) }
        '120C' { return @([pscustomobject]@{Tool='Certification Authority';Path='Issuing CA > Properties > Extensions > Authority Information Access (AIA)';Expect="$($script:Config.OcspUrl) 항목에 Include in the online certificate status protocol (OCSP) extension 선택"},[pscustomobject]@{Tool='Certificates MMC';Path='기존 웹 인증서 > Details > Authority Information Access';Expect='기존 인증서는 바뀌지 않음; 120E 신규 인증서에서만 OCSP URL 확인'}) }
        '120D' { return @([pscustomobject]@{Tool='온라인 응답기 (ocsp.msc)';Path="온라인 응답기: $($script:Config.IssuingHost).$($script:Config.DomainFqdn) > 해지 구성 > $($script:Config.OcspConfigurationName)";Expect='명령줄에서 다시 만든 단일 구성이 표시되고 자동으로 등록됨 / OCSPResponseSigning으로 표시'},[pscustomobject]@{Tool='온라인 응답기 (ocsp.msc)';Path="$($script:Config.OcspConfigurationName) 우클릭 > 속성 > 서명";Expect='SHA256, 자동 갱신/자동 등록, 공개 키 해시 식별자, NONCE 미사용, 잘못된 서명 인증서 경고 없음'},[pscustomobject]@{Tool='온라인 응답기 (ocsp.msc)';Path="$($script:Config.OcspConfigurationName) 우클릭 > 속성 > 해지 공급자";Expect='Base/Delta CRL URL과 갱신 상태가 정상'},[pscustomobject]@{Tool='온라인 응답기 (ocsp.msc)';Path="배열 구성 > $($script:Config.IssuingHost).$($script:Config.DomainFqdn)";Expect='로컬 배열 구성과 해지 구성 상태가 정상; 이전 MMC 창은 닫고 다시 열어 새 값을 확인'}) }
        '120E' { return @([pscustomobject]@{Tool='Certificates MMC';Path="Computer account > Personal > Certificates > 신규 $($script:Config.MemberWebAlias) 인증서 > Details > Authority Information Access";Expect="$($script:Config.OcspUrl) OCSP 항목과 CA Issuers 항목이 함께 존재"},[pscustomobject]@{Tool='IIS Manager';Path="Sites > $($script:Config.WebSiteName) > Bindings > https/443";Expect='신규 인증서 Thumbprint로 재바인딩'},[pscustomobject]@{Tool='URL Retrieval Tool';Path='certutil -url <ocsp-good-serial.cer> > OCSP URL 선택 > Retrieve';Expect='Certificate OCSP 결과 Verified/Good; CRL 성공만으로 대체하지 않음'}) }
        '120F' { return @([pscustomobject]@{Tool='Evidence JSON / IIS Manager';Path='120F Safety + Member HTTPS 443 binding';Expect='ProtectedTlsThumbprint와 DedicatedThumbprint/Serial이 다르고 전용 인증서는 IIS/HTTP.sys 미바인딩'},[pscustomobject]@{Tool='URL Retrieval Tool';Path='Phase-120F-Dedicated 전용 .cer > OCSP > Retrieve';Expect='Before=Verified/Good 화면 또는 저장된 before transcript 확인'},[pscustomobject]@{Tool='Certification Authority';Path='Issuing CA > Revoked Certificates';Expect='전용 ocsp-demo-120f-* Serial만 표시되고 현재 Member TLS Serial은 해지되지 않음'},[pscustomobject]@{Tool='Online Responder Management';Path="$($script:Config.OcspConfigurationName) > Revocation Provider";Expect='새 해지 정보 반영 후 상태 정상'},[pscustomobject]@{Tool='URL Retrieval Tool';Path='동일 전용 .cer > OCSP > Retrieve';Expect='After=Revoked 및 서비스 복구 후에도 Revoked'},[pscustomobject]@{Tool='Services / Evidence';Path='OCSPSvc 장애 transcript > finally 복구 > recovery transcript';Expect='중지 중 OCSP 오류, 최종 Running, 복구 후 Revoked 재검증'}) }
        '130' { return @([pscustomobject]@{Tool='Evidence JSON';Path='Phase-130-Reused-120F-Revocation-Evidence-*.json';Expect='SourcePhase120FEvidence, Request ID, Dedicated Serial/Thumbprint, Protected Member TLS가 서로 일치'},[pscustomobject]@{Tool='Certification Authority';Path='Issuing CA > Revoked Certificates';Expect='120F 전용 ocsp-demo-120f-* 인증서가 동일 Request ID/Serial의 Revoked(21)이고 현재 Member TLS 인증서는 Issued(20)'},[pscustomobject]@{Tool='Certification Authority / certutil';Path='게시 Base/Delta CRL 속성 및 Phase 130 CRL Number context';Expect='대상 Serial 포함, 원본-IIS SHA-256 일치, 현재 CRL Number 기록'},[pscustomobject]@{Tool='URL Retrieval Tool';Path='120F 전용 .cer > OCSP > Retrieve';Expect='현재 응답도 Revoked이며 Phase 130 transcript와 일치'},[pscustomobject]@{Tool='IIS Manager';Path="Member $($script:Config.MemberWebFqdn) HTTPS binding";Expect='120F에서 보호한 Thumbprint/Serial이 그대로 제공되고 CA DB Issued(20)'}) }
        '140' { return @([pscustomobject]@{Tool='PKIView';Path='Enterprise PKI';Expect='CDP/AIA/CA 상태가 Error가 아님'},[pscustomobject]@{Tool='Browser';Path="https://$($script:Config.MemberWebFqdn)/";Expect='종단 간 HTTPS 성공'}) }
    }
}

function Invoke-UIVerification {
    param([string]$PhaseId)
    $phase = $script:PhaseCatalog[$PhaseId]
    Write-Host ('='*78) -ForegroundColor Magenta
    Write-Host "  UI verification for Phase $PhaseId - $($phase.Title)" -ForegroundColor Magenta
    Write-Host ('='*78) -ForegroundColor Magenta
    Write-Host "EXECUTION TARGET : $(Get-PhaseExecutionTargetText -PhaseId $PhaseId)" -ForegroundColor Green
    Write-Host 'Technical completion and operator UI confirmation are stored separately.'
    Write-Host "Failure if omitted: $($phase.Failure)" -ForegroundColor Yellow
    $index = 0
    foreach ($step in @(Get-UiSteps -PhaseId $PhaseId)) {
        $index++
        Write-Host "[$index] Tool    : $($step.Tool)"
        Write-Host "    UI path : $($step.Path)"
        Write-Host "    Expect  : $($step.Expect)"
    }
    if ($script:State.Phases[$PhaseId].Status -ne 'Completed') {
        Write-Log WARN '기술 상태가 Completed가 아니므로 UI 확인을 저장하지 않습니다.'
        return
    }
    $token = "CONFIRM-UI-$PhaseId"
    $answer = Read-Host "모든 UI 단계를 직접 확인했다면 정확히 입력: $token (나중에 하려면 Enter)"
    if ($answer -eq $token) {
        $record = $script:State.Phases[$PhaseId]
        $record.UIStatus = 'Confirmed'
        $record.ConfirmedBy = "$env:USERDOMAIN\$env:USERNAME"
        $record.ConfirmedAt = (Get-Date).ToString('o')
        Save-State
        Assert-StateCheckpoint -PhaseId $PhaseId -ExpectedStatus 'Completed' -ExpectedUIStatus 'Confirmed'
        Write-Log PASS "Phase $PhaseId UI verification confirmed and persisted by $($record.ConfirmedBy)."
    }
}

function Show-StateDetail {
    Write-Host ('='*78) -ForegroundColor Cyan
    Write-Host '  상태 상세' -ForegroundColor Cyan
    Write-Host ('='*78) -ForegroundColor Cyan
    Write-Host "Canonical State : $($script:StatePath)"
    Write-Host "State backup    : $($script:StatePath).bak"
    Write-Host "Schema / Version: $($script:State.SchemaVersion) / $($script:State.ScriptVersion)"
    Write-Host "Generation      : #$($script:State.Generation.GenerationNumber) $($script:State.Generation.GenerationId) [$($script:State.Generation.Source)]"
    Write-Host "Generation prior: $(@($script:State.GenerationHistory).Count); legacy import allowed=$($script:State.Generation.LegacyMigrationAllowed)"
    if (@($script:State.GenerationHistory).Count -gt 0) {
        foreach ($generationItem in @($script:State.GenerationHistory)) {
            Write-Host ("  Prior G{0}: {1}; closed={2}; archive={3}" -f $generationItem.GenerationNumber,$generationItem.GenerationId,$generationItem.ClosedUtc,$generationItem.Archive)
        }
    }
    Write-Host "Revision        : $($script:State.StateRevision)"
    Write-Host "Deploy/Host/Role: $($script:State.DeploymentId) / $($script:State.Host) / $($script:State.Role)"
    Write-Host "Domain/Profile   : $($script:State.DomainFqdn) / $($script:State.NameProfile)"
    Write-Host "Config fingerprint: $($script:State.ConfigurationFingerprint)"
    Write-Host "ExecutionId     : $($script:ExecutionId)"
    Write-Host "Migrated sources: $(@($script:State.MigrationSources).Count)"
    if (@($script:State.MigrationDiagnostics).Count -gt 0) {
        Write-Host "`nMigration diagnostics:"
        foreach ($diag in @($script:State.MigrationDiagnostics)) {
            Write-Host ("  [{0,-20}] records={1}  {2}" -f (Get-ObjectPropertyValue $diag 'Status'),(Get-ObjectPropertyValue $diag 'Records'),(Get-ObjectPropertyValue $diag 'Path'))
            $msg = Get-ObjectPropertyValue $diag 'Message'; if ($msg) { Write-Host "      $msg" }
        }
    }
    Write-Host ''
    foreach ($id in $script:PhaseCatalog.Keys) {
        $r = $script:State.Phases[$id]
        $updated = if ($r.Updated) {[string]$r.Updated} else {'-'}
        Write-Host ("[{0,3}] [{1,-11}] UI={2,-10} VAL={3,-16} Attempts={4,-2} Updated={5}" -f $id,$r.Status,$r.UIStatus,$r.ValidationStatus,$r.Attempts,$updated)
        if ($r.LastError) { Write-Host "      LastError: $($r.LastError)" -ForegroundColor Red }
        if ($r.LastResult) { Write-Host "      LastResult: $($r.LastResult)" }
        if (@($r.ValidationEvidence).Count -gt 0) { Write-Host "      ValidationEvidence: $(@($r.ValidationEvidence).Count) item(s)" }
        if (@($r.EvidenceFiles).Count -gt 0) { Write-Host "      EvidenceFiles: $(@($r.EvidenceFiles).Count) item(s)" }
        if (@($r.History).Count -gt 0) { Write-Host "      History: $(@($r.History).Count) event(s)" }
        if (@($r.StageResults).Count -gt 0) {
            $lastStage = @($r.StageResults | Select-Object -Last 1)[0]
            Write-Host ("      StageResults: {0} item(s); Last={1}/{2}" -f @($r.StageResults).Count,$lastStage.Stage,$lastStage.Status)
        }
        if ([int]$r.RecoveryCount -gt 0) { Write-Host "      RecoveryCount: $($r.RecoveryCount); LastRecoveredAt=$($r.LastRecoveredAt)" }
    }
}

function Show-Order {
    Write-Host ('='*78) -ForegroundColor Cyan
    Write-Host '  서버별 권장 순서' -ForegroundColor Cyan
    Write-Host ('='*78) -ForegroundColor Cyan
    Write-Host "Role inputs: ROOT=$($script:Config.RootHost) | ISSUING=$($script:Config.IssuingHost) | MEMBER=$($script:Config.MemberHost)" -ForegroundColor Green
    Write-Host 'Clean rebuild: MEMBER Cleanup -> ISSUING Cleanup -> ROOT Cleanup -> 세 서버 재부팅 -> 각 서버 CleanupAudit -> 각 서버 Phase 00' -ForegroundColor Yellow
    Write-Host "  MEMBER : -Mode Cleanup -CleanupToken 'DELETE-CONTOSO-PKI-$($script:Config.DeploymentId.ToUpperInvariant())-MEMBER'"
    Write-Host "  ISSUING: -Mode Cleanup -CleanupToken 'DELETE-CONTOSO-PKI-$($script:Config.DeploymentId.ToUpperInvariant())-ISSUING'"
    Write-Host "  ROOT   : -Mode Cleanup -CleanupToken 'DELETE-CONTOSO-PKI-$($script:Config.DeploymentId.ToUpperInvariant())-ROOT'"
    Write-Host "ROOT    $($script:Config.RootHost) : 00 -> V00 -> 10 -> V10 -> 20 -> V20 -> 30 -> V30 -> 50(요청 수집/발급/인증서 전달 자동) -> V50 -> 90 -> V90"
    Write-Host "ISSUING $($script:Config.IssuingHost) : 00 -> V00 -> 40 -> V40 -> [ROOT에서 50/V50; 별도 복사 명령 없음] -> 60 -> V60 -> 70 -> V70 -> 80 -> V80 -> 120A -> V120A -> 120B -> V120B -> 120C -> V120C -> 120D -> V120D -> [MEMBER 120E/V120E] -> 120F -> V120F -> 130(별도 CRL 전용 데모가 필요할 때)"
    Write-Host "MEMBER  $($script:Config.MemberHost) : 00 -> V00 -> 100 -> V100 -> 110 -> V110 -> [ISSUING 120A~120D 후] 120E -> V120E"
    Write-Host 'ALL                         : 140 -> V140'
    Write-Host ''
    Write-Host 'Phase 책임 매트릭스:' -ForegroundColor Cyan
    foreach ($id in $script:PhaseCatalog.Keys) {
        Write-Host ("  {0,-4} {1,-28} {2}" -f $id,(Get-PhaseExecutionTargetShortText -PhaseId $id),$script:PhaseCatalog[$id].Title)
    }
    Write-Host 'Vnn means: open [V], select phase nn, follow the ordered UI path, then record confirmation.'
    Write-Host "비대화형 예: .\Invoke-ContosoPkiDemo-v2.3.55.ps1 -RootServer $($script:Config.RootHost) -IssuingServer $($script:Config.IssuingHost) -MemberServer $($script:Config.MemberHost) -Mode RunPhase -Phase 40 -SkipUiPrompt"
}

function ConvertTo-LdapFilterValue {
    param([Parameter(Mandatory=$true)][string]$Value)
    $escaped = $Value.Replace('\','\5c').Replace('*','\2a').Replace('(','\28').Replace(')','\29')
    return $escaped.Replace(([string][char]0),'\00')
}

function Get-ExactAdPkiObjects {
    param([Parameter(Mandatory=$true)][string]$CaName)
    Import-Module ActiveDirectory -ErrorAction Stop
    $configuration = (Get-ADRootDSE).configurationNamingContext
    $pkiBase = "CN=Public Key Services,CN=Services,$configuration"
    $escaped = ConvertTo-LdapFilterValue -Value $CaName
    $bases = @(
        "CN=Enrollment Services,$pkiBase",
        "CN=AIA,$pkiBase",
        "CN=Certification Authorities,$pkiBase",
        "CN=CDP,$pkiBase"
    )
    $found = @()
    foreach ($base in $bases) {
        $found += @(Get-ADObject -SearchBase $base -LDAPFilter "(cn=$escaped)" -SearchScope Subtree -Properties objectClass -ErrorAction SilentlyContinue)
    }
    return @($found | Sort-Object DistinguishedName -Unique)
}

function Get-NtAuthCertificateEntries {
    param($DirectoryObject)
    $entries = New-Object System.Collections.Generic.List[object]
    if ($null -eq $DirectoryObject) { return @() }

    # Active Directory removes an empty multi-valued attribute from the returned property bag.
    # Never access .cACertificate directly under StrictMode; its absence is a valid empty state.
    $property = $DirectoryObject.PSObject.Properties['cACertificate']
    if ($null -eq $property -or $null -eq $property.Value) { return @() }

    $candidates = New-Object System.Collections.Generic.List[object]
    if ($property.Value -is [byte[]]) {
        $candidates.Add($property.Value)
    } else {
        foreach ($candidate in $property.Value) { $candidates.Add($candidate) }
    }

    foreach ($candidate in $candidates) {
        if ($null -eq $candidate) { continue }
        try {
            $source = [byte[]]$candidate
            if ($source.Length -eq 0) { continue }
            $copy = New-Object byte[] $source.Length
            [Array]::Copy($source,$copy,$source.Length)
            $entries.Add([pscustomobject]@{Bytes=$copy})
        } catch {
            throw "NTAuthCertificates cACertificate 값 복제 실패: $($_.Exception.Message)"
        }
    }
    return $entries.ToArray()
}

function ConvertTo-ValidatedCertificateThumbprint {
    param(
        [Parameter(Mandatory=$true)]$Value,
        [string]$Context='인증서 Thumbprint'
    )
    $normalized = ConvertTo-NormalizedCertificateThumbprint -Value $Value
    if ([string]::IsNullOrWhiteSpace($normalized) -or $normalized -cnotmatch '^[0-9A-F]{40}$') {
        throw "$Context 형식이 올바른 SHA-1 Thumbprint가 아닙니다: $Value"
    }
    return $normalized
}

function Get-RecordedCaCertificateThumbprints {
    param([Parameter(Mandatory=$true)][object[]]$Resources)
    $thumbprints = New-Object System.Collections.Generic.List[string]
    foreach ($resource in @($Resources)) {
        if ([string](Get-ObjectPropertyValue $resource 'Type' '') -ine 'CaCertificateThumbprint') { continue }
        $raw = [string](Get-ObjectPropertyValue $resource 'Name' '')
        $thumbprints.Add((ConvertTo-ValidatedCertificateThumbprint -Value $raw -Context 'State CaCertificateThumbprint'))
    }
    return @($thumbprints.ToArray() | Sort-Object -Unique)
}

function Resolve-CaCertificateThumbprintFromState {
    param([Parameter(Mandatory=$true)][string]$CaName)
    $candidates = @(Get-RecordedCaCertificateThumbprints -Resources @($script:State.Resources))
    if ($candidates.Count -eq 0) { throw "State에 Launcher 소유 CA 인증서 Thumbprint가 없습니다: $CaName" }

    $localMatches = New-Object System.Collections.Generic.List[string]
    foreach ($thumbprint in $candidates) {
        $cert = Get-Item -LiteralPath "Cert:\LocalMachine\My\$thumbprint" -ErrorAction SilentlyContinue
        if ($null -eq $cert) { continue }
        $simpleName = [string]($cert.GetNameInfo([Security.Cryptography.X509Certificates.X509NameType]::SimpleName,$false))
        if ($simpleName -ieq $CaName) { $localMatches.Add($thumbprint) }
        else { throw "State 소유 CA Thumbprint의 로컬 인증서 이름이 대상과 다릅니다: thumbprint=$thumbprint; actual=$simpleName; expected=$CaName" }
    }
    if ($localMatches.Count -eq 1) { return $localMatches[0] }
    if ($localMatches.Count -gt 1) { throw "대상 CA 이름과 일치하는 State 소유 Thumbprint가 여러 개입니다: $($localMatches -join ',')" }
    if ($candidates.Count -eq 1) { return $candidates[0] }
    throw "로컬 인증서가 이미 제거되었고 State의 CA Thumbprint가 여러 개라 대상을 단일 판정할 수 없습니다: $($candidates -join ',')"
}

function Get-NtAuthCertificateInventory {
    param([string]$DirectoryServer='')
    Import-Module ActiveDirectory -ErrorAction Stop
    $configuration = if ([string]::IsNullOrWhiteSpace($DirectoryServer)) {
        (Get-ADRootDSE).configurationNamingContext
    } else {
        (Get-ADRootDSE -Server $DirectoryServer).configurationNamingContext
    }
    $dn = "CN=NTAuthCertificates,CN=Public Key Services,CN=Services,$configuration"
    $parameters = @{Identity=$dn;Properties='cACertificate';ErrorAction='Stop'}
    if (-not [string]::IsNullOrWhiteSpace($DirectoryServer)) { $parameters.Server = $DirectoryServer }
    $obj = $null
    try {
        $obj = Get-ADObject @parameters
    } catch [Microsoft.ActiveDirectory.Management.ADIdentityNotFoundException] {
        $obj = $null
    } catch {
        throw "NTAuthCertificates 조회 실패: server=$(if ([string]::IsNullOrWhiteSpace($DirectoryServer)) {'Default'} else {$DirectoryServer}); $($_.Exception.Message)"
    }
    $entries = New-Object System.Collections.Generic.List[object]
    foreach ($entry in @(Get-NtAuthCertificateEntries -DirectoryObject $obj)) {
        $cert = $null
        try {
            $raw = [byte[]]$entry.Bytes
            $cert = New-Object Security.Cryptography.X509Certificates.X509Certificate2 -ArgumentList (,$raw)
            $entries.Add([pscustomobject]@{
                Bytes=$raw
                Thumbprint=(ConvertTo-ValidatedCertificateThumbprint -Value $cert.Thumbprint -Context 'NTAuthCertificates 인증서 Thumbprint')
                Subject=[string]$cert.Subject
                SerialNumber=[string]$cert.SerialNumber
                ValueSHA256=(Get-ByteArraySha256 -Bytes $raw)
            })
        } catch {
            throw "NTAuthCertificates 인증서 값 해석 실패: $($_.Exception.Message)"
        } finally {
            if ($null -ne $cert) { $cert.Dispose() }
        }
    }
    return [pscustomobject]@{
        DirectoryServer=$(if ([string]::IsNullOrWhiteSpace($DirectoryServer)) {'Default'} else {$DirectoryServer})
        DistinguishedName=$dn
        ObjectExists=($null -ne $obj)
        Entries=$entries.ToArray()
    }
}

function Test-NtAuthContainsCertificateThumbprint {
    param(
        [Parameter(Mandatory=$true)][string]$ExpectedThumbprint,
        [string]$DirectoryServer=''
    )
    $expected = ConvertTo-ValidatedCertificateThumbprint -Value $ExpectedThumbprint -Context '대상 NTAuth Thumbprint'
    $inventory = Get-NtAuthCertificateInventory -DirectoryServer $DirectoryServer
    return (@($inventory.Entries | Where-Object {$_.Thumbprint -ceq $expected}).Count -gt 0)
}

function Assert-NtAuthTargetAbsentAcrossDirectoryServers {
    param(
        [Parameter(Mandatory=$true)][string]$ExpectedThumbprint,
        [Parameter(Mandatory=$true)][string]$CaName,
        [Parameter(Mandatory=$true)][string[]]$DirectoryServers
    )
    $expected = ConvertTo-ValidatedCertificateThumbprint -Value $ExpectedThumbprint -Context '교차 검증 대상 NTAuth Thumbprint'
    $summaries = New-Object System.Collections.Generic.List[object]
    foreach ($server in @($DirectoryServers | Where-Object {-not [string]::IsNullOrWhiteSpace($_)} | Select-Object -Unique)) {
        $inventory = Get-NtAuthCertificateInventory -DirectoryServer $server
        $target = @($inventory.Entries | Where-Object {$_.Thumbprint -ceq $expected})
        if ($target.Count -gt 0) { throw "NTAuthCertificates에 정확한 대상 Thumbprint가 남아 있습니다: server=$server; thumbprint=$expected" }
        $sameNameOther = @($inventory.Entries | Where-Object {
            $_.Thumbprint -cne $expected -and $_.Subject -match ('(?i)(?:^|,\s*)CN=' + [regex]::Escape($CaName) + '(?:,|$)')
        } | ForEach-Object {[string]$_.Thumbprint} | Sort-Object -Unique)
        $summaries.Add([pscustomobject]@{
            DirectoryServer=$server;TargetThumbprint=$expected;TargetPresent=$false
            TotalValues=@($inventory.Entries).Count;SameCnOtherThumbprints=$sameNameOther
        })
        Write-Log PASS "NTAuthCertificates 정확한 Thumbprint 부재 교차 검증: server=$server; target=$expected; same-CN-other=$($sameNameOther -join ',')"
    }
    if ($summaries.Count -eq 0) { throw 'NTAuthCertificates 교차 검증 대상 DC가 없습니다.' }
    return $summaries.ToArray()
}

function Remove-CaCertificateFromNtAuth {
    param(
        [Parameter(Mandatory=$true)][string]$CaName,
        [Parameter(Mandatory=$true)][string]$ExpectedThumbprint,
        [string]$DirectoryServer=''
    )
    $expected = ConvertTo-ValidatedCertificateThumbprint -Value $ExpectedThumbprint -Context '삭제 대상 NTAuth Thumbprint'
    $before = Get-NtAuthCertificateInventory -DirectoryServer $DirectoryServer
    if (-not [bool]$before.ObjectExists) {
        Write-Log PASS "NTAuthCertificates 객체가 없어 정확한 대상 인증서가 이미 없습니다: $expected"
        return
    }
    $entries = @($before.Entries)
    if ($entries.Count -eq 0) {
        Write-Log PASS "NTAuthCertificates cACertificate 속성이 비어 있어 정확한 대상 인증서가 이미 없습니다: $expected"
        return
    }

    $matches = @($entries | Where-Object {$_.Thumbprint -ceq $expected})
    $preservedHashes = @($entries | Where-Object {$_.Thumbprint -cne $expected} | ForEach-Object {$_.ValueSHA256} | Sort-Object)
    $sameNameOther = @($entries | Where-Object {
        $_.Thumbprint -cne $expected -and $_.Subject -match ('(?i)(?:^|,\s*)CN=' + [regex]::Escape($CaName) + '(?:,|$)')
    } | ForEach-Object {[string]$_.Thumbprint} | Sort-Object -Unique)

    if ($matches.Count -eq 0) {
        Write-Log PASS "NTAuthCertificates에 정확한 대상 Thumbprint가 이미 없습니다: $expected; 동일 CN의 다른 Thumbprint 보존=$($sameNameOther -join ',')"
        return
    }

    foreach ($match in $matches) {
        try {
            $parameters = @{Identity=$before.DistinguishedName;Remove=@{cACertificate=([byte[]]$match.Bytes)};ErrorAction='Stop'}
            if (-not [string]::IsNullOrWhiteSpace($DirectoryServer)) { $parameters.Server = $DirectoryServer }
            Set-ADObject @parameters
            Write-Log PASS "NTAuthCertificates에서 정확한 CA 인증서 Thumbprint 값 제거: $expected; server=$($before.DirectoryServer)"
        } catch {
            $removeError = $_.Exception.Message
            $attributeMissing = $removeError -match '(?i)(해당\s*특성을\s*찾을\s*수\s*없|no\s+such\s+attribute|attribute.+(?:not found|does not exist|not present))'
            if ($attributeMissing -and -not (Test-NtAuthContainsCertificateThumbprint -ExpectedThumbprint $expected -DirectoryServer $DirectoryServer)) {
                Write-Log PASS "NTAuthCertificates 마지막 대상 값 제거 후 cACertificate 속성이 비어 있습니다: $expected"
                continue
            }
            throw "NTAuthCertificates 인증서 값 제거 실패: $removeError"
        }
    }

    $after = Get-NtAuthCertificateInventory -DirectoryServer $DirectoryServer
    if (@($after.Entries | Where-Object {$_.Thumbprint -ceq $expected}).Count -gt 0) {
        throw "NTAuthCertificates 사후 검증 실패: 정확한 대상 Thumbprint가 남아 있습니다: $expected"
    }
    $afterHashes = @($after.Entries | ForEach-Object {$_.ValueSHA256} | Sort-Object)
    $preservedSetChanged = ($preservedHashes.Count -ne $afterHashes.Count)
    if (-not $preservedSetChanged -and $preservedHashes.Count -gt 0) {
        $preservedSetChanged = (@(Compare-Object -ReferenceObject $preservedHashes -DifferenceObject $afterHashes -CaseSensitive).Count -ne 0)
    }
    if ($preservedSetChanged) { throw 'NTAuthCertificates 사후 검증 실패: 대상이 아닌 인증서 값 집합이 변경되었습니다.' }
    Write-Log PASS "NTAuthCertificates 사후 검증 완료: target=$expected 없음; 다른 값 $($afterHashes.Count)개 보존; same-CN-other=$($sameNameOther -join ',')"
}

function Remove-ExactAdPkiObjects {
    param(
        [Parameter(Mandatory=$true)][string]$CaName,
        [Parameter(Mandatory=$true)][string]$CaHost,
        [Parameter(Mandatory=$true)][string]$ExpectedThumbprint,
        [string]$DirectoryServer=''
    )
    $objects = @(Get-ExactAdPkiObjects -CaName $CaName)
    foreach ($obj in $objects | Sort-Object {$_.DistinguishedName.Length} -Descending) {
        Write-Log WARN "정확한 AD PKI 객체 제거: $($obj.DistinguishedName)"
        Remove-ADObject -Identity $obj.DistinguishedName -Recursive -Confirm:$false -ErrorAction Stop
    }
    Remove-CaCertificateFromNtAuth -CaName $CaName -ExpectedThumbprint $ExpectedThumbprint -DirectoryServer $DirectoryServer

    # CDP의 서버 컨테이너는 이 CA의 자식 객체를 제거한 뒤 비어 있을 때만 제거합니다.
    $configuration = (Get-ADRootDSE).configurationNamingContext
    $cdpHostDn = "CN=$CaHost,CN=CDP,CN=Public Key Services,CN=Services,$configuration"
    $hostContainer = Get-ADObject -Identity $cdpHostDn -ErrorAction SilentlyContinue
    if ($hostContainer) {
        $children = @(Get-ADObject -SearchBase $cdpHostDn -SearchScope OneLevel -Filter * -ErrorAction SilentlyContinue)
        if ($children.Count -eq 0) { Remove-ADObject -Identity $cdpHostDn -Confirm:$false; Write-Log PASS "빈 CDP 호스트 컨테이너 제거: $cdpHostDn" }
        else { Write-Log WARN "CDP 호스트 컨테이너에 다른 자식이 있어 보존합니다: $cdpHostDn" }
    }
}

function Get-IisPkiVirtualDirectoryConfigState {
    <# applicationHost.config is the authoritative source; the IIS provider can be stale around feature removal. #>
    $configPath = Join-Path $env:windir 'System32\inetsrv\config\applicationHost.config'
    if (-not (Test-Path -LiteralPath $configPath -PathType Leaf)) {
        return [pscustomobject]@{ConfigPath=$configPath;Exists=$false;PhysicalPath=''}
    }
    try {
        [xml]$configuration = Get-Content -LiteralPath $configPath -Raw -Encoding UTF8 -ErrorAction Stop
        $matches = @()
        foreach ($siteNode in @($configuration.SelectNodes('/configuration/system.applicationHost/sites/site'))) {
            if ([string]$siteNode.name -ine $script:Config.IisSiteName) { continue }
            foreach ($applicationNode in @($siteNode.application)) {
                if ([string]$applicationNode.path -ne '/') { continue }
                foreach ($virtualDirectoryNode in @($applicationNode.virtualDirectory)) {
                    if ([string]$virtualDirectoryNode.path -ieq '/pki') { $matches += $virtualDirectoryNode }
                }
            }
        }
        if ($matches.Count -gt 1) { throw "동일 site/root application에 /pki 가상 디렉터리가 여러 개입니다: count=$($matches.Count)" }
        if ($matches.Count -eq 0) { return [pscustomobject]@{ConfigPath=$configPath;Exists=$false;PhysicalPath=''} }
        $physicalPath = [Environment]::ExpandEnvironmentVariables([string]$matches[0].physicalPath)
        return [pscustomobject]@{ConfigPath=$configPath;Exists=$true;PhysicalPath=$physicalPath}
    } catch {
        throw "applicationHost.config의 정확한 /pki 조회 실패: $($_.Exception.Message)"
    }
}

function Remove-OwnedIisPkiVirtualDirectoryExact {
    param([Parameter(Mandatory=$true)][bool]$OwnershipVerified)
    $state = Get-IisPkiVirtualDirectoryConfigState
    if (-not [bool]$state.Exists) {
        Write-Log PASS "applicationHost.config에서 IIS /pki 가상 디렉터리가 이미 없습니다: $($script:Config.IisSiteName)/pki"
        return
    }
    if (-not $OwnershipVerified) { throw "안전 중단: IIS /pki가 남아 있으나 State 소유 기록이 없습니다: $($script:Config.IisSiteName)/pki" }
    if (-not (Test-SameFileSystemPath -Left ([string]$state.PhysicalPath) -Right $script:Config.WebPublishRoot)) {
        throw "안전 중단: 소유 기록과 applicationHost.config의 IIS /pki 실제 경로가 다릅니다: $($state.PhysicalPath)"
    }

    $cmdletError = ''
    if (Get-Module -ListAvailable WebAdministration) {
        try {
            Import-Module WebAdministration -ErrorAction Stop
            Remove-WebVirtualDirectory -Site $script:Config.IisSiteName -Name 'pki' -ErrorAction Stop
            Write-Log PASS "WebAdministration으로 정확한 IIS /pki 가상 디렉터리 제거: $($script:Config.IisSiteName)/pki"
        } catch {
            $cmdletError = $_.Exception.Message
            Write-Log WARN "WebAdministration /pki 제거를 직접 구성 API로 재시도합니다: $cmdletError"
        }
    }

    $state = Get-IisPkiVirtualDirectoryConfigState
    if ([bool]$state.Exists) {
        $administrationAssembly = Join-Path $env:windir 'System32\inetsrv\Microsoft.Web.Administration.dll'
        if (-not (Test-Path -LiteralPath $administrationAssembly -PathType Leaf)) {
            throw "IIS /pki가 남아 있으나 Microsoft.Web.Administration.dll이 없습니다. cmdletError=$cmdletError"
        }
        $manager = $null
        try {
            if ($null -eq ('Microsoft.Web.Administration.ServerManager' -as [type])) { Add-Type -Path $administrationAssembly -ErrorAction Stop }
            $manager = New-Object Microsoft.Web.Administration.ServerManager
            $site = $manager.Sites[$script:Config.IisSiteName]
            if ($null -eq $site) { throw "IIS site를 찾을 수 없습니다: $($script:Config.IisSiteName)" }
            $rootApplication = @($site.Applications | Where-Object {[string]$_.Path -eq '/'} | Select-Object -First 1)
            if ($rootApplication.Count -eq 0) { throw "IIS root application을 찾을 수 없습니다: $($script:Config.IisSiteName)/" }
            $virtualDirectory = @($rootApplication[0].VirtualDirectories | Where-Object {[string]$_.Path -ieq '/pki'} | Select-Object -First 1)
            if ($virtualDirectory.Count -eq 0) { throw 'applicationHost.config에는 /pki가 있으나 Microsoft.Web.Administration 조회에는 없습니다.' }
            $actualPhysicalPath = [Environment]::ExpandEnvironmentVariables([string]$virtualDirectory[0].PhysicalPath)
            if (-not (Test-SameFileSystemPath -Left $actualPhysicalPath -Right $script:Config.WebPublishRoot)) {
                throw "안전 중단: 직접 구성 API의 IIS /pki 실제 경로가 소유 경로와 다릅니다: $actualPhysicalPath"
            }
            $rootApplication[0].VirtualDirectories.Remove($virtualDirectory[0])
            $manager.CommitChanges()
            Write-Log PASS "Microsoft.Web.Administration으로 정확한 IIS /pki 가상 디렉터리 제거: $($script:Config.IisSiteName)/pki"
        } finally {
            if ($null -ne $manager) { $manager.Dispose() }
        }
    }

    $after = Get-IisPkiVirtualDirectoryConfigState
    if ([bool]$after.Exists) { throw "IIS /pki 직접 제거 후 applicationHost.config 사후 검증 실패: $($after.PhysicalPath)" }
    Write-Log PASS "applicationHost.config 기준 IIS /pki 부재 검증 완료: $($script:Config.IisSiteName)/pki"
}

function Remove-LauncherWebPublication {
    param([Parameter(Mandatory=$true)][string]$CaName,[Parameter(Mandatory=$true)][string]$TaskSuffix)
    $taskName = "ContosoPkiDemo-Sync-$TaskSuffix"
    if ((Get-Command Get-ScheduledTask -ErrorAction SilentlyContinue) -and (Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue)) { Unregister-ScheduledTask -TaskName $taskName -Confirm:$false }

    $webConfig = Join-Path $script:Config.WebPublishRoot 'web.config'
    $modified = @($script:State.Resources | Where-Object {(Get-ObjectPropertyValue $_ 'Type') -eq 'PkiWebConfigModified' -and (Get-ObjectPropertyValue $_ 'Name') -eq $webConfig} | Select-Object -Last 1)
    $created = @($script:State.Resources | Where-Object {(Get-ObjectPropertyValue $_ 'Type') -eq 'PkiWebConfigCreated' -and (Get-ObjectPropertyValue $_ 'Name') -eq $webConfig} | Select-Object -Last 1)
    if ($modified.Count -gt 0) {
        $backup = [string](Get-ObjectPropertyValue $modified[0] 'Args' '')
        if ([string]::IsNullOrWhiteSpace($backup)) {
            # v2.3.48 passed this empty value to Test-Path -LiteralPath and stopped after CA removal.
            # Without a verified backup, preserving the current file is safer than deleting or replacing it.
            Write-Log WARN "web.config 수정 소유 기록의 backup 경로가 비어 있어 복원을 생략하고 현재 파일을 보존합니다: $webConfig"
        } elseif (Test-Path -LiteralPath $backup -PathType Leaf) {
            Ensure-Directory -Path (Split-Path -Parent $webConfig)
            Copy-Item -LiteralPath $backup -Destination $webConfig -Force -ErrorAction Stop
            Write-Log PASS "기존 web.config 복원: $backup"
        } else {
            Write-Log WARN "web.config backup 파일이 없어 복원을 생략하고 현재 파일을 보존합니다: $backup"
        }
    } elseif ($created.Count -gt 0 -and (Test-Path -LiteralPath $webConfig -PathType Leaf)) {
        $expectedHash = [string](Get-ObjectPropertyValue $created[0] 'Args' '')
        if ([string]::IsNullOrWhiteSpace($expectedHash)) {
            Write-Log WARN "Launcher 생성 web.config의 기록된 SHA-256이 비어 있어 현재 파일을 보존합니다: $webConfig"
        } else {
            $actualHash = (Get-FileHash -LiteralPath $webConfig -Algorithm SHA256 -ErrorAction Stop).Hash
            if ($expectedHash -ceq $actualHash) { Remove-Item -LiteralPath $webConfig -Force -ErrorAction Stop; Write-Log PASS 'Launcher 생성 web.config 제거' }
            else { Write-Log WARN 'web.config가 생성 후 변경되어 안전상 제거하지 않습니다.' }
        }
    }

    $ownedVdir = @($script:State.Resources | Where-Object {
        (Get-ObjectPropertyValue $_ 'Type') -eq 'IisVirtualDirectory' -and
        (Get-ObjectPropertyValue $_ 'Name') -eq "$($script:Config.IisSiteName)/pki"
    })
    Remove-OwnedIisPkiVirtualDirectoryExact -OwnershipVerified:($ownedVdir.Count -gt 0)

    if (Test-Path -LiteralPath $script:Config.WebPublishRoot) {
        Get-ChildItem -LiteralPath $script:Config.WebPublishRoot -File | Where-Object {$_.Name -like "*$CaName*"} | Remove-Item -Force
    }
}

function Get-CleanupReceiptPath {
    param([Parameter(Mandatory=$true)][ValidateSet('ROOT','ISSUING','MEMBER')][string]$Role)
    $directory = Join-Path $script:Config.CleanupControlRoot 'Receipts'
    return (Join-Path $directory ("cleanup-{0}-{1}.json" -f $script:Config.Site.ToUpperInvariant(),$Role))
}

function Get-RemoteCleanupReceiptPath {
    param(
        [Parameter(Mandatory=$true)][ValidateSet('ROOT','ISSUING','MEMBER')][string]$Role,
        [Parameter(Mandatory=$true)][string]$Server
    )
    return ('\\{0}\C$\ProgramData\ContosoPkiDemo-Cleanup\Receipts\cleanup-{1}-{2}.json' -f $Server,$script:Config.Site.ToUpperInvariant(),$Role)
}

function Get-CleanupJournalPath {
    param([Parameter(Mandatory=$true)][ValidateSet('ROOT','ISSUING','MEMBER')][string]$Role)
    $directory = Join-Path $script:Config.CleanupControlRoot 'Journals'
    return (Join-Path $directory ("cleanup-{0}-{1}.json" -f $script:Config.Site.ToUpperInvariant(),$Role))
}

function Save-CleanupJournal {
    param(
        [Parameter(Mandatory=$true)][ValidateSet('ROOT','ISSUING','MEMBER')][string]$Role,
        [Parameter(Mandatory=$true)][string]$Stage,
        [AllowEmptyString()][string]$Archive = '',
        [AllowEmptyCollection()][string[]]$OwnedCngContainers = @(),
        [AllowEmptyString()][string]$ErrorText = '',
        [AllowEmptyString()][string]$RecoverySourceExecutionId = '',
        [AllowEmptyString()][string]$RecoveryEvidence = ''
    )
    $path = Get-CleanupJournalPath -Role $Role
    Ensure-Directory -Path (Split-Path -Parent $path)
    $createdUtc = (Get-Date).ToUniversalTime().ToString('o')
    $previousExecutionId = ''
    $preservedRecoverySourceExecutionId = ''
    if (Test-Path -LiteralPath $path -PathType Leaf) {
        try {
            $old = Get-Content -LiteralPath $path -Raw -Encoding UTF8 | ConvertFrom-Json
            $oldCreated = [string](Get-ObjectPropertyValue $old 'CreatedUtc' '')
            if (-not [string]::IsNullOrWhiteSpace($oldCreated)) { $createdUtc = $oldCreated }
            $previousExecutionId = [string](Get-ObjectPropertyValue $old 'ExecutionId' '')
            $preservedRecoverySourceExecutionId = [string](Get-ObjectPropertyValue $old 'RecoverySourceExecutionId' '')
        } catch { }
    }
    if ([string]::IsNullOrWhiteSpace($RecoverySourceExecutionId)) { $RecoverySourceExecutionId = $preservedRecoverySourceExecutionId }
    $journal = [ordered]@{
        JournalSchema=1;ScriptVersion=$script:Version;StateSchema=$script:SchemaVersion;GenerationId=[string]$script:State.Generation.GenerationId;ExecutionId=$script:ExecutionId
        PreviousExecutionId=$previousExecutionId;RecoverySourceExecutionId=$RecoverySourceExecutionId;RecoveryEvidence=$RecoveryEvidence
        Site=$script:Config.Site;DeploymentId=$script:Config.DeploymentId;DomainFqdn=$script:Config.DomainFqdn;ConfigurationFingerprint=$script:ConfigurationFingerprint
        Role=$Role;Host=$hostName;RoleServers=[ordered]@{ROOT=$script:Config.RootHost;ISSUING=$script:Config.IssuingHost;MEMBER=$script:Config.MemberHost}
        Stage=$Stage;Archive=$Archive;OwnedCngContainers=@($OwnedCngContainers);Error=$ErrorText
        CreatedUtc=$createdUtc;UpdatedUtc=(Get-Date).ToUniversalTime().ToString('o')
    }
    $temp = "$path.$($script:ExecutionId).tmp"
    [IO.File]::WriteAllText($temp,($journal | ConvertTo-Json -Depth 12),(New-Object Text.UTF8Encoding($true)))
    Move-Item -LiteralPath $temp -Destination $path -Force
    return $path
}

function Write-CleanupControlEvidence {
    param(
        [Parameter(Mandatory=$true)][ValidateSet('ROOT','ISSUING','MEMBER')][string]$Role,
        [Parameter(Mandatory=$true)][string]$Name,
        [Parameter(Mandatory=$true)]$Data
    )
    $directory = Join-Path $script:Config.CleanupControlRoot 'Evidence'
    Ensure-Directory -Path $directory
    $safeName = ($Name -replace '[^A-Za-z0-9._-]','_')
    $path = Join-Path $directory ("{0}-{1}-{2}-{3}.json" -f (Get-Date -Format 'yyyyMMdd-HHmmss'),$Role,$safeName,$script:ExecutionId.Substring(0,8))
    $envelope = [ordered]@{
        EvidenceSchema=1;ScriptVersion=$script:Version;StateSchema=$script:SchemaVersion;GenerationId=[string]$script:State.Generation.GenerationId;ExecutionId=$script:ExecutionId
        Site=$script:Config.Site;DomainFqdn=$script:Config.DomainFqdn;ConfigurationFingerprint=$script:ConfigurationFingerprint
        Role=$Role;Host=$hostName;CapturedUtc=(Get-Date).ToUniversalTime().ToString('o');Data=$Data
    }
    [IO.File]::WriteAllText($path,($envelope | ConvertTo-Json -Depth 14),(New-Object Text.UTF8Encoding($true)))
    return $path
}

function Get-CleanupReceipt {
    param(
        [Parameter(Mandatory=$true)][string]$Path,
        [Parameter(Mandatory=$true)][ValidateSet('ROOT','ISSUING','MEMBER')][string]$ExpectedRole,
        [Parameter(Mandatory=$true)][string]$ExpectedHost
    )
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { throw "Cleanup 영수증이 없습니다: $Path" }
    $receipt = Get-Content -LiteralPath $Path -Raw -Encoding UTF8 | ConvertFrom-Json
    if ([string](Get-ObjectPropertyValue $receipt 'Site') -ine $script:Config.Site) { throw "Cleanup 영수증 DeploymentId 불일치: $Path" }
    $receiptFingerprint = [string](Get-ObjectPropertyValue $receipt 'ConfigurationFingerprint' '')
    if ($receiptFingerprint -and $receiptFingerprint -cne $script:ConfigurationFingerprint) { throw "Cleanup 영수증 configuration fingerprint 불일치: $Path" }
    if ([string](Get-ObjectPropertyValue $receipt 'Role') -cne $ExpectedRole) { throw "Cleanup 영수증 Role 불일치: $Path" }
    if ([string](Get-ObjectPropertyValue $receipt 'Host') -ine $ExpectedHost) { throw "Cleanup 영수증 Host 불일치: expected=$ExpectedHost; path=$Path" }
    if (-not [bool](Get-ObjectPropertyValue $receipt 'CleanupComplete' -Default $false)) { throw "Cleanup 완료 영수증이 아닙니다: $Path" }
    $mapping = Get-ObjectPropertyValue $receipt 'RoleServers'
    if ($null -eq $mapping -or [string](Get-ObjectPropertyValue $mapping 'ROOT') -ine $script:Config.RootHost -or [string](Get-ObjectPropertyValue $mapping 'ISSUING') -ine $script:Config.IssuingHost -or [string](Get-ObjectPropertyValue $mapping 'MEMBER') -ine $script:Config.MemberHost) {
        throw "Cleanup 영수증의 역할 서버 매핑이 현재 입력과 다릅니다: $Path"
    }
    return $receipt
}

function Assert-CleanupOrder {
    param([Parameter(Mandatory=$true)][ValidateSet('ROOT','ISSUING','MEMBER')][string]$Role)
    $requiredPriorRoles = switch ($Role) {
        'MEMBER'  { @() }
        'ISSUING' { @('MEMBER') }
        'ROOT'    { @('MEMBER','ISSUING') }
    }
    foreach ($priorRole in $requiredPriorRoles) {
        $server = Get-RoleServerName -Role $priorRole
        $path = Get-RemoteCleanupReceiptPath -Role $priorRole -Server $server
        [void](Get-CleanupReceipt -Path $path -ExpectedRole $priorRole -ExpectedHost $server)
        Write-Log PASS "Cleanup 순서 영수증 확인: role=$priorRole; server=$server; path=$path"
    }
}

function Get-PendingRebootReasons {
    $reasons = New-Object System.Collections.Generic.List[string]
    if (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending') { $reasons.Add('CBS RebootPending') }
    if (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired') { $reasons.Add('Windows Update RebootRequired') }
    $sessionManager = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager' -Name PendingFileRenameOperations -ErrorAction SilentlyContinue
    if ($null -ne $sessionManager -and @($sessionManager.PendingFileRenameOperations).Count -gt 0) { $reasons.Add('PendingFileRenameOperations') }
    try {
        $activeName = [string](Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\ComputerName\ActiveComputerName' -Name ComputerName -ErrorAction Stop).ComputerName
        $configuredName = [string](Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\ComputerName\ComputerName' -Name ComputerName -ErrorAction Stop).ComputerName
        if ($activeName -ine $configuredName) { $reasons.Add('Computer rename pending') }
    } catch { }
    return $reasons.ToArray()
}

function Get-ArchiveIdentityFields {
    param([Parameter(Mandatory=$true)][string]$Role)
    return [ordered]@{
        Version=$script:Version;Schema=$script:SchemaVersion;ExecutionId=$script:ExecutionId;Site=$script:Config.Site;DeploymentId=$script:Config.DeploymentId;DomainFqdn=$script:Config.DomainFqdn;ConfigurationFingerprint=$script:ConfigurationFingerprint;Host=$hostName;Role=$Role
        RoleServers=[ordered]@{ROOT=$script:Config.RootHost;ISSUING=$script:Config.IssuingHost;MEMBER=$script:Config.MemberHost}
    }
}

function New-VerifiedDirectoryZipArchive {
    <#
      Write the source tree into one short ZIP path instead of expanding it below the
      already-long Cleanup archive directory.  This is compatible with Windows
      PowerShell 5.1 systems where Win32 MAX_PATH remains enabled.  Every archived
      file is reopened from the completed ZIP and SHA-256 verified before this
      function returns; callers must not remove the source until it succeeds.
    #>
    param(
        [Parameter(Mandatory=$true)][string]$Source,
        [Parameter(Mandatory=$true)][string]$Destination,
        [Parameter(Mandatory=$true)][string]$Label
    )

    if (-not (Test-Path -LiteralPath $Source -PathType Container)) { return $null }
    Ensure-Directory -Path (Split-Path -Parent $Destination)
    Add-Type -AssemblyName System.IO.Compression -ErrorAction Stop

    $sourceItem = Get-Item -LiteralPath $Source -Force -ErrorAction Stop
    $sourceRoot = $sourceItem.FullName.TrimEnd('\')
    $files = @(Get-ChildItem -LiteralPath $sourceRoot -File -Recurse -Force -ErrorAction Stop | Sort-Object FullName)
    $directories = @(Get-ChildItem -LiteralPath $sourceRoot -Directory -Recurse -Force -ErrorAction Stop | ForEach-Object {
        $_.FullName.Substring($sourceRoot.Length).TrimStart('\').Replace('\','/')
    } | Sort-Object -Unique)
    $temp = "$Destination.$($script:ExecutionId).tmp"
    if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp -Force -ErrorAction Stop }

    $outputStream = $null
    $zip = $null
    try {
        $outputStream = [System.IO.File]::Open($temp,[System.IO.FileMode]::CreateNew,[System.IO.FileAccess]::ReadWrite,[System.IO.FileShare]::None)
        $zip = New-Object -TypeName System.IO.Compression.ZipArchive -ArgumentList @($outputStream,[System.IO.Compression.ZipArchiveMode]::Create,$false)

        foreach ($directory in $directories) {
            if (-not [string]::IsNullOrWhiteSpace($directory)) { [void]$zip.CreateEntry(($directory.TrimEnd('/') + '/')) }
        }
        foreach ($file in $files) {
            $relative = $file.FullName.Substring($sourceRoot.Length).TrimStart('\').Replace('\','/')
            if ([string]::IsNullOrWhiteSpace($relative)) { throw "Archive 상대 경로를 계산할 수 없습니다: $($file.FullName)" }
            $entry = $zip.CreateEntry($relative,[System.IO.Compression.CompressionLevel]::Fastest)
            try { $entry.LastWriteTime = [DateTimeOffset]$file.LastWriteTime } catch { }
            $inputStream = $null
            $entryStream = $null
            try {
                $inputStream = [System.IO.File]::Open($file.FullName,[System.IO.FileMode]::Open,[System.IO.FileAccess]::Read,[System.IO.FileShare]::ReadWrite)
                $entryStream = $entry.Open()
                $inputStream.CopyTo($entryStream)
            } finally {
                if ($null -ne $entryStream) { $entryStream.Dispose() }
                if ($null -ne $inputStream) { $inputStream.Dispose() }
            }
        }
    } catch {
        if ($null -ne $zip) { $zip.Dispose(); $zip = $null }
        if ($null -ne $outputStream) { $outputStream.Dispose(); $outputStream = $null }
        Remove-Item -LiteralPath $temp -Force -ErrorAction SilentlyContinue
        throw
    } finally {
        if ($null -ne $zip) { $zip.Dispose() }
        if ($null -ne $outputStream) { $outputStream.Dispose() }
    }

    if (Test-Path -LiteralPath $Destination) {
        Remove-Item -LiteralPath $temp -Force -ErrorAction SilentlyContinue
        throw "기존 Cleanup archive package를 덮어쓰지 않습니다: $Destination"
    }
    Move-Item -LiteralPath $temp -Destination $Destination -ErrorAction Stop

    $expected = @{}
    foreach ($file in $files) {
        $relative = $file.FullName.Substring($sourceRoot.Length).TrimStart('\').Replace('\','/')
        $key = $relative.ToLowerInvariant()
        if ($expected.ContainsKey($key)) { throw "Archive 내 중복 상대 경로가 감지되었습니다: $relative" }
        $expected[$key] = [pscustomobject]@{RelativePath=$relative;SourcePath=$file.FullName}
    }
    $currentRelativePaths = @(Get-ChildItem -LiteralPath $sourceRoot -File -Recurse -Force -ErrorAction Stop | ForEach-Object {
        $_.FullName.Substring($sourceRoot.Length).TrimStart('\').Replace('\','/').ToLowerInvariant()
    })
    if ($currentRelativePaths.Count -ne $expected.Count -or @($currentRelativePaths | Where-Object {-not $expected.ContainsKey($_)}).Count -gt 0) {
        Remove-Item -LiteralPath $Destination -Force -ErrorAction SilentlyContinue
        throw "Archive 생성 중 source tree가 변경되었습니다. 안전을 위해 Cleanup을 시작하지 않습니다: $sourceRoot"
    }

    $verifiedEntries = New-Object System.Collections.Generic.List[object]
    $verifyStream = $null
    $verifyZip = $null
    $verificationError = $null
    try {
        $verifyStream = [System.IO.File]::Open($Destination,[System.IO.FileMode]::Open,[System.IO.FileAccess]::Read,[System.IO.FileShare]::Read)
        $verifyZip = New-Object -TypeName System.IO.Compression.ZipArchive -ArgumentList @($verifyStream,[System.IO.Compression.ZipArchiveMode]::Read,$false)
        $seen = @{}
        foreach ($entry in @($verifyZip.Entries)) {
            if ([string]::IsNullOrEmpty($entry.Name)) { continue }
            $key = $entry.FullName.ToLowerInvariant()
            if (-not $expected.ContainsKey($key)) { throw "검증 중 예상하지 않은 ZIP entry가 발견되었습니다: $($entry.FullName)" }
            if ($seen.ContainsKey($key)) { throw "검증 중 중복 ZIP entry가 발견되었습니다: $($entry.FullName)" }
            $entryStream = $null
            $sha = $null
            try {
                $entryStream = $entry.Open()
                $sha = [System.Security.Cryptography.SHA256]::Create()
                $hash = ([BitConverter]::ToString($sha.ComputeHash($entryStream))).Replace('-','')
            } finally {
                if ($null -ne $sha) { $sha.Dispose() }
                if ($null -ne $entryStream) { $entryStream.Dispose() }
            }
            $sourceHash = (Get-FileHash -LiteralPath $expected[$key].SourcePath -Algorithm SHA256 -ErrorAction Stop).Hash
            if ($sourceHash -cne $hash) { throw "ZIP entry SHA-256이 source와 다릅니다: $($expected[$key].RelativePath)" }
            $seen[$key] = $true
            $verifiedEntries.Add([pscustomobject]@{RelativePath=$expected[$key].RelativePath;Length=[int64]$entry.Length;SHA256=$hash})
        }
        if ($seen.Count -ne $expected.Count) { throw "ZIP entry 수 불일치: expected=$($expected.Count); actual=$($seen.Count)" }
    } catch {
        $verificationError = $_
    } finally {
        if ($null -ne $verifyZip) { $verifyZip.Dispose() }
        if ($null -ne $verifyStream) { $verifyStream.Dispose() }
    }
    if ($null -ne $verificationError) {
        Remove-Item -LiteralPath $Destination -Force -ErrorAction SilentlyContinue
        throw $verificationError
    }

    $packageItem = Get-Item -LiteralPath $Destination -Force -ErrorAction Stop
    return [pscustomobject]@{
        Label=$Label;Source=$sourceRoot;Package=$packageItem.Name;PackageLength=[int64]$packageItem.Length
        PackageSHA256=(Get-FileHash -LiteralPath $Destination -Algorithm SHA256 -ErrorAction Stop).Hash
        FileCount=$verifiedEntries.Count;DirectoryCount=$directories.Count;Entries=$verifiedEntries.ToArray()
    }
}

function Write-CleanupArchiveManifest {
    param(
        [Parameter(Mandatory=$true)][string]$Archive,
        [Parameter(Mandatory=$true)][string]$Role,
        [Parameter(Mandatory=$true)][string]$Name,
        [Parameter(Mandatory=$true)][object[]]$Snapshots
    )
    $manifest = Get-ArchiveIdentityFields -Role $Role
    $manifest.CreatedUtc = (Get-Date).ToUniversalTime().ToString('o')
    $manifest.Format = 'VerifiedDirectoryZip-v1'
    $manifest.Snapshots = @($Snapshots)
    $manifest.Files = @($Snapshots | ForEach-Object {
        $packageName = $_.Package
        foreach ($entry in @($_.Entries)) {
            [pscustomobject]@{Package=$packageName;RelativePath=$entry.RelativePath;Length=$entry.Length;SHA256=$entry.SHA256}
        }
    })
    $manifestPath = Join-Path $Archive $Name
    [IO.File]::WriteAllText($manifestPath,($manifest | ConvertTo-Json -Depth 12),(New-Object Text.UTF8Encoding($true)))
    return $manifestPath
}

function Remove-CleanupSourceTreeSafe {
    param([Parameter(Mandatory=$true)][string]$Path)
    if (-not (Test-Path -LiteralPath $Path)) { return }
    $fullPath = [IO.Path]::GetFullPath($Path).TrimEnd('\')
    $allowed = @([IO.Path]::GetFullPath($script:Config.ProgramDataRoot).TrimEnd('\'),[IO.Path]::GetFullPath($script:Config.WorkRoot).TrimEnd('\'))
    if (@($allowed | Where-Object { $_ -ieq $fullPath }).Count -ne 1) { throw "안전 중단: Cleanup source tree 허용 경로가 아닙니다: $fullPath" }
    try {
        Remove-Item -LiteralPath $fullPath -Recurse -Force -ErrorAction Stop
    } catch {
        $firstError = $_.Exception.Message
        $empty = Join-Path $script:Config.CleanupControlRoot ("Empty-{0}" -f $script:ExecutionId.Substring(0,8))
        Ensure-Directory -Path $empty
        $robocopyOutput = @(& robocopy.exe $empty $fullPath /MIR /R:2 /W:1 /XJ /NP /NFL /NDL /NJH /NJS 2>&1)
        $robocopyExit = $LASTEXITCODE
        Remove-Item -LiteralPath $empty -Recurse -Force -ErrorAction SilentlyContinue
        if ($robocopyExit -ge 8) { throw "Cleanup source tree 삭제 실패: path=$fullPath; Remove-Item=$firstError; robocopyExit=$robocopyExit; output=$($robocopyOutput -join ' | ')" }
        Remove-Item -LiteralPath $fullPath -Force -ErrorAction Stop
    }
    if (Test-Path -LiteralPath $fullPath) { throw "Cleanup source tree가 남아 있습니다: $fullPath" }
}

function New-CleanupArchive {
    param([Parameter(Mandatory=$true)][string]$Role)
    Ensure-Directory -Path $script:Config.ArchiveRoot
    $shortExecutionId = $script:ExecutionId.Substring(0,8)
    $versionToken = $script:Version.Replace('.','')
    $archive = Join-Path $script:Config.ArchiveRoot ("{0}-{1}-{2}-{3}-v{4}" -f (Get-Date -Format 'yyyyMMdd-HHmmss'),$Role,$hostName,$shortExecutionId,$versionToken)
    Ensure-Directory -Path $archive
    $snapshots = New-Object System.Collections.Generic.List[object]
    if (Test-Path -LiteralPath $script:Config.ProgramDataRoot) {
        $snapshots.Add((New-VerifiedDirectoryZipArchive -Source $script:Config.ProgramDataRoot -Destination (Join-Path $archive 'PD-before.zip') -Label 'ProgramData-BeforeCleanup'))
    }
    if (Test-Path -LiteralPath $script:Config.WorkRoot) {
        $snapshots.Add((New-VerifiedDirectoryZipArchive -Source $script:Config.WorkRoot -Destination (Join-Path $archive 'WR-before.zip') -Label 'WorkRoot-BeforeCleanup'))
    }
    [void](Write-CleanupArchiveManifest -Archive $archive -Role $Role -Name 'manifest-before-cleanup.json' -Snapshots $snapshots.ToArray())
    Write-Log PASS "Cleanup 변경 전 전체 archive 완료(verified ZIP, MAX_PATH-safe): $archive"
    return $archive
}

function Save-CleanupReceipt {
    param(
        [Parameter(Mandatory=$true)][ValidateSet('ROOT','ISSUING','MEMBER')][string]$Role,
        [Parameter(Mandatory=$true)][string]$Archive,
        [AllowEmptyCollection()][string[]]$OwnedCngContainers=@(),
        [Parameter(Mandatory=$true)][bool]$RebuildReady,
        [string[]]$PendingRebootReasons=@(),
        $OcspTemplateAclRestore=$null,
        [string]$CompletionSource='Normal',
        [AllowEmptyString()][string]$CleanupExecutionId='',
        [AllowEmptyString()][string]$RecoveryExecutionId='',
        [AllowEmptyString()][string]$RecoveryEvidence=''
    )
    $path = Get-CleanupReceiptPath -Role $Role
    Ensure-Directory -Path (Split-Path -Parent $path)
    if ([string]::IsNullOrWhiteSpace($CleanupExecutionId)) { $CleanupExecutionId = $script:ExecutionId }
    $receipt = [ordered]@{
        SchemaVersion=2;ScriptVersion=$script:Version;GenerationId=[string]$script:State.Generation.GenerationId;GenerationNumber=[int]$script:State.Generation.GenerationNumber;Site=$script:Config.Site;DeploymentId=$script:Config.DeploymentId;DomainFqdn=$script:Config.DomainFqdn;ConfigurationFingerprint=$script:ConfigurationFingerprint;Role=$Role;Host=$hostName
        CleanupExecutionId=$CleanupExecutionId;RecoveryExecutionId=$RecoveryExecutionId;RecoveryEvidence=$RecoveryEvidence
        RoleServers=[ordered]@{ROOT=$script:Config.RootHost;ISSUING=$script:Config.IssuingHost;MEMBER=$script:Config.MemberHost}
        CleanupComplete=$true;Postconditions='PASS';RebuildReady=$RebuildReady
        CleanupCompletedUtc=(Get-Date).ToUniversalTime().ToString('o');LastAuditUtc=(Get-Date).ToUniversalTime().ToString('o')
        PendingRebootReasons=@($PendingRebootReasons);OwnedCngContainers=@($OwnedCngContainers);Archive=$Archive
        OcspTemplateAclRestore=$OcspTemplateAclRestore;CompletionSource=$CompletionSource
    }
    $temp = "$path.$($script:ExecutionId).tmp"
    [IO.File]::WriteAllText($temp,($receipt | ConvertTo-Json -Depth 12),(New-Object Text.UTF8Encoding($true)))
    Move-Item -LiteralPath $temp -Destination $path -Force
    return $path
}

function Assert-RebuildEntryGate {
    param([Parameter(Mandatory=$true)][string]$PhaseId)
    $role = Get-HostRole
    if ($role -eq 'UNKNOWN') { return }
    $path = Get-CleanupReceiptPath -Role $role
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { return }
    $receipt = Get-CleanupReceipt -Path $path -ExpectedRole $role -ExpectedHost $hostName
    if ($PhaseId -ne '00') { throw "Cleanup 후 첫 실행은 현재 서버의 Phase 00이어야 합니다. requested=$PhaseId; receipt=$path" }
    $receiptCleanupExecutionId = [string](Get-ObjectPropertyValue -Object $receipt -Name 'CleanupExecutionId' -Default '')
    $generationCleanupExecutionId = [string](Get-ObjectPropertyValue -Object $script:State.Generation -Name 'CleanupExecutionId' -Default '')
    if ($receiptCleanupExecutionId -cne $generationCleanupExecutionId) { throw "Generation/Receipt 결합 검증 실패. currentGeneration=$($script:State.Generation.GenerationId); generationCleanup=$generationCleanupExecutionId; receiptCleanup=$receiptCleanupExecutionId" }
    if (-not [bool](Get-ObjectPropertyValue $receipt 'RebuildReady' -Default $false)) {
        $reasons = @((Get-ObjectPropertyValue $receipt 'PendingRebootReasons' -Default @())) -join ', '
        throw "Cleanup은 완료되었지만 재구축 준비 상태가 아닙니다. 서버를 재부팅한 뒤 -Mode CleanupAudit를 실행하십시오. pending=$reasons"
    }
    Write-Log PASS "재구축 진입 게이트 통과: CleanupAudit PASS; Phase 00 시작 허용: $path"
}

function Complete-RebuildEntryGate {
    $role = Get-HostRole
    if ($role -eq 'UNKNOWN') { return }
    $path = Get-CleanupReceiptPath -Role $role
    if (Test-Path -LiteralPath $path) {
        $consumed = "$path.consumed-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
        Move-Item -LiteralPath $path -Destination $consumed -Force
        $script:State.Generation.ReceiptConsumedUtc = (Get-Date).ToUniversalTime().ToString('o')
        $script:State.Generation.ReceiptConsumedPath = $consumed
        Save-State
        Write-Log PASS "Phase 00 완료로 Cleanup 영수증을 소비 처리했습니다: $consumed"
    }
}

function Remove-CertificateWithPrivateKey {
    param([Parameter(Mandatory=$true)][string]$Path)
    if (-not (Test-Path -LiteralPath $Path)) { return }
    try { Remove-Item -LiteralPath $Path -DeleteKey -Force -ErrorAction Stop }
    catch { Remove-Item -LiteralPath $Path -Force -ErrorAction Stop }
    if (Test-Path -LiteralPath $Path) { throw "인증서 삭제 후에도 남아 있습니다: $Path" }
}

function Remove-OcspSigningAndDisposableCertificates {
    foreach ($cert in @(Get-ChildItem Cert:\LocalMachine\My -ErrorAction SilentlyContinue)) {
        $subjectSimple = [string]($cert.GetNameInfo([Security.Cryptography.X509Certificates.X509NameType]::SimpleName,$false))
        $issuerSimple = [string]($cert.GetNameInfo([Security.Cryptography.X509Certificates.X509NameType]::SimpleName,$true))
        $ekuOids = @($cert.EnhancedKeyUsageList | ForEach-Object {[string]$_.ObjectId})
        $isOcspDemo = (($subjectSimple -like 'ocsp-demo-120f-*') -and $issuerSimple -ieq $script:Config.IssuingCAName)
        $isOcspSigner = (($ekuOids -contains '1.3.6.1.5.5.7.3.9') -and $issuerSimple -ieq $script:Config.IssuingCAName)
        if ($isOcspDemo -or $isOcspSigner) {
            Remove-CertificateWithPrivateKey -Path $cert.PSPath
            Write-Log PASS "OCSP 전용/Signing 인증서와 개인 키 제거: subject=$subjectSimple; thumbprint=$($cert.Thumbprint)"
        }
    }
}

function Remove-DemoCertificatesForRole {
    param([Parameter(Mandatory=$true)][ValidateSet('ROOT','ISSUING','MEMBER')][string]$Role)
    $recordedThumbprints = @($script:State.Resources | Where-Object {
        (Get-ObjectPropertyValue $_ 'Type') -in @('CertificateThumbprint','CaCertificateThumbprint')
    } | ForEach-Object { (ConvertTo-NormalizedCertificateThumbprint -Value ([string](Get-ObjectPropertyValue $_ 'Name'))) } | Where-Object { $_ } | Select-Object -Unique)
    foreach ($cert in @(Get-ChildItem Cert:\LocalMachine\My -ErrorAction SilentlyContinue)) {
        $subjectSimple = [string]($cert.GetNameInfo([Security.Cryptography.X509Certificates.X509NameType]::SimpleName,$false))
        $issuerSimple = [string]($cert.GetNameInfo([Security.Cryptography.X509Certificates.X509NameType]::SimpleName,$true))
        $ekuOids = @($cert.EnhancedKeyUsageList | ForEach-Object {[string]$_.ObjectId})
        $isRecorded = $recordedThumbprints -contains (ConvertTo-NormalizedCertificateThumbprint -Value $cert.Thumbprint)
        $isMemberDemo = ($subjectSimple -ieq $script:Config.MemberWebFqdn -and $issuerSimple -ieq $script:Config.IssuingCAName)
        $isOcspDemo = (($subjectSimple -like 'ocsp-demo-120f-*') -and $issuerSimple -ieq $script:Config.IssuingCAName)
        $isOcspSigner = (($ekuOids -contains '1.3.6.1.5.5.7.3.9') -and $issuerSimple -ieq $script:Config.IssuingCAName)
        if ($isRecorded -or $isMemberDemo -or $isOcspDemo -or $isOcspSigner) {
            Remove-CertificateWithPrivateKey -Path $cert.PSPath
            Write-Log PASS "데모 인증서/개인 키 제거: role=$Role; subject=$subjectSimple; thumbprint=$($cert.Thumbprint)"
        }
    }
    foreach ($storeName in @('Root','CA')) {
        foreach ($cert in @(Get-ChildItem "Cert:\LocalMachine\$storeName" -ErrorAction SilentlyContinue)) {
            $normalized = ConvertTo-NormalizedCertificateThumbprint -Value $cert.Thumbprint
            if ($recordedThumbprints -contains $normalized) {
                $subjectSimple = [string]($cert.GetNameInfo([Security.Cryptography.X509Certificates.X509NameType]::SimpleName,$false))
                Remove-Item -LiteralPath $cert.PSPath -Force -ErrorAction Stop
                Write-Log PASS "Launcher 소유 로컬 공개 CA 인증서 제거: store=$storeName; subject=$subjectSimple; thumbprint=$normalized"
            }
        }
    }
}

function Test-PathUnderRoot {
    param(
        [Parameter(Mandatory=$true)][string]$Path,
        [Parameter(Mandatory=$true)][string]$Root
    )
    try {
        $fullPath = [IO.Path]::GetFullPath($Path).TrimEnd('\')
        $fullRoot = [IO.Path]::GetFullPath($Root).TrimEnd('\')
        return $fullPath.StartsWith(($fullRoot + '\'),[StringComparison]::OrdinalIgnoreCase)
    } catch {
        return $false
    }
}

function Get-SddlSemanticHash {
    param([Parameter(Mandatory=$true)][string]$Sddl)
    $descriptor = [Security.AccessControl.RawSecurityDescriptor]::new($Sddl)
    $canonical = $descriptor.GetSddlForm([Security.AccessControl.AccessControlSections]::Access)
    $sha = [Security.Cryptography.SHA256]::Create()
    try {
        return ([BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($canonical)))).Replace('-','')
    } finally {
        $sha.Dispose()
    }
}

function Get-DomainFqdnFromDistinguishedName {
    param([Parameter(Mandatory=$true)][string]$DistinguishedName)
    $labels = New-Object System.Collections.Generic.List[string]
    foreach ($match in [regex]::Matches($DistinguishedName,'(?i)(?:^|,)\s*DC\s*=\s*([^,]+)')) {
        $label = ([string]$match.Groups[1].Value).Trim()
        if ($label -notmatch '^[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?$') {
            throw "TemplateDn의 DC 구성요소가 올바른 DNS 레이블이 아닙니다: $label"
        }
        $labels.Add($label)
    }
    if ($labels.Count -lt 2) { throw "TemplateDn에서 유효한 도메인 DC 구성요소를 찾지 못했습니다: $DistinguishedName" }
    return (@($labels.ToArray()) -join '.').ToLowerInvariant()
}

function Get-Phase120BEvidenceRecords {
    param(
        [Parameter(Mandatory=$true)][string]$ExpectedTemplateDn,
        [Parameter(Mandatory=$true)][string]$ExpectedComputerSid
    )
    $candidatePaths = New-Object System.Collections.Generic.List[string]
    if (Test-Path -LiteralPath $script:Config.EvidenceRoot -PathType Container) {
        foreach ($file in @(Get-ChildItem -LiteralPath $script:Config.EvidenceRoot -Filter 'Phase-120B-OCSP-Response-Signing-Template-Acl-*.json' -File -ErrorAction SilentlyContinue)) {
            $candidatePaths.Add($file.FullName)
        }
    }
    $phase120B = $script:State.Phases['120B']
    foreach ($path in @((Get-ObjectPropertyValue $phase120B 'EvidenceFiles' @()))) {
        if ([string]$path -like '*Phase-120B-OCSP-Response-Signing-Template-Acl-*.json' -and (Test-Path -LiteralPath ([string]$path) -PathType Leaf)) {
            $candidatePaths.Add([string]$path)
        }
    }

    $records = New-Object System.Collections.Generic.List[object]
    foreach ($path in @($candidatePaths.ToArray() | Sort-Object -Unique)) {
        try {
            $envelope = Get-Content -LiteralPath $path -Raw -Encoding UTF8 | ConvertFrom-Json
            $data = Get-ObjectPropertyValue $envelope 'Data'
            if ($null -eq $data) { throw 'Data가 없습니다.' }

            $evidenceSchema = [int](Get-ObjectPropertyValue $envelope 'SchemaVersion' (Get-ObjectPropertyValue $envelope 'StateSchema' 0))
            $evidenceScriptVersion = [string](Get-ObjectPropertyValue $envelope 'ScriptVersion' '')
            $legacySchema8 = ($evidenceSchema -gt 0 -and $evidenceSchema -le 8)
            if ([string](Get-ObjectPropertyValue $envelope 'Phase') -cne '120B') { throw 'Phase가 120B가 아닙니다.' }

            $evidenceSite = [string](Get-ObjectPropertyValue $envelope 'Site' '')
            if ([string]::IsNullOrWhiteSpace($evidenceSite) -or $evidenceSite -ine $script:Config.Site) { throw 'Site가 현재 DeploymentId와 다릅니다.' }
            $evidenceDeploymentId = [string](Get-ObjectPropertyValue $envelope 'DeploymentId' '')
            if (-not [string]::IsNullOrWhiteSpace($evidenceDeploymentId) -and $evidenceDeploymentId -ine $script:Config.DeploymentId) { throw 'DeploymentId가 현재 입력과 다릅니다.' }
            if ([string](Get-ObjectPropertyValue $envelope 'Host') -ine $script:Config.IssuingHost) { throw 'Host가 현재 ISSUING 서버와 다릅니다.' }
            if ([string](Get-ObjectPropertyValue $envelope 'Role') -cne 'ISSUING') { throw 'Role이 ISSUING이 아닙니다.' }

            if ([string](Get-ObjectPropertyValue $data 'InternalName') -cne $script:Config.OcspSigningTemplate) { throw '템플릿 내부 이름이 다릅니다.' }
            $evidenceTemplateDn = [string](Get-ObjectPropertyValue $data 'TemplateDn' '')
            if ([string]::IsNullOrWhiteSpace($evidenceTemplateDn) -or $evidenceTemplateDn -ine $ExpectedTemplateDn) { throw '템플릿 DN이 현재 도메인과 다릅니다.' }

            $evidenceDomain = [string](Get-ObjectPropertyValue $envelope 'DomainFqdn' '')
            $evidenceFingerprint = [string](Get-ObjectPropertyValue $envelope 'ConfigurationFingerprint' '')
            $identityMode = 'Schema9DomainAndFingerprint'
            if ([string]::IsNullOrWhiteSpace($evidenceDomain)) {
                if (-not $legacySchema8 -or -not (Test-IsExactLegacyNyConfiguration)) {
                    throw 'DomainFqdn이 없는 Evidence는 정확한 LegacyNy Schema 8 이하 구성에서만 사용할 수 있습니다.'
                }
                $templateDomain = Get-DomainFqdnFromDistinguishedName -DistinguishedName $evidenceTemplateDn
                if ($templateDomain -ine $script:Config.DomainFqdn) { throw "TemplateDn의 DC 도메인이 현재 입력과 다릅니다: $templateDomain" }
                $identityMode = 'LegacySchema8TemplateDnDomain'
            } elseif ($evidenceDomain -ine $script:Config.DomainFqdn) {
                throw 'DomainFqdn이 현재 입력과 다릅니다.'
            }
            if ([string]::IsNullOrWhiteSpace($evidenceFingerprint)) {
                if (-not $legacySchema8 -or -not (Test-IsExactLegacyNyConfiguration)) {
                    throw 'ConfigurationFingerprint가 없는 Evidence는 정확한 LegacyNy Schema 8 이하 구성에서만 사용할 수 있습니다.'
                }
                if ($identityMode -eq 'Schema9DomainAndFingerprint') { $identityMode = 'LegacySchema8DomainAndTemplateDn' }
            } elseif ($evidenceFingerprint -cne $script:ConfigurationFingerprint) {
                throw 'ConfigurationFingerprint가 현재 입력과 다릅니다.'
            }

            $responder = Get-ObjectPropertyValue $data 'ResponderComputer'
            $evidenceSid = [string](Get-ObjectPropertyValue $responder 'SID' '')
            if ([string]::IsNullOrWhiteSpace($evidenceSid) -or $evidenceSid -cne $ExpectedComputerSid) { throw 'Responder 컴퓨터 SID가 현재 ISSUING 서버와 다릅니다.' }

            $backupPath = [string](Get-ObjectPropertyValue $data 'DaclBackup' '')
            if ([string]::IsNullOrWhiteSpace($backupPath)) { throw 'DaclBackup 경로가 없습니다.' }
            $executionId = [string](Get-ObjectPropertyValue $envelope 'ExecutionId' '')
            if ($executionId -notmatch '^[0-9A-Fa-f]{32}$') { throw 'ExecutionId 형식이 올바르지 않습니다.' }
            $stateExecutionId = [string](Get-ObjectPropertyValue $phase120B 'ExecutionId' '')
            if (-not [string]::IsNullOrWhiteSpace($stateExecutionId) -and $executionId -cne $stateExecutionId) { throw 'Evidence ExecutionId가 State Phase 120B ExecutionId와 다릅니다.' }
            if ((Split-Path -Leaf $path) -notmatch (('-' + [regex]::Escape($executionId) + '\.json$'))) { throw 'Evidence 파일명의 ExecutionId가 본문과 다릅니다.' }

            $capturedUtc = [string](Get-ObjectPropertyValue $envelope 'CapturedUtc' '')
            if ([string]::IsNullOrWhiteSpace($capturedUtc)) { throw 'CapturedUtc가 없습니다.' }
            try { [void][DateTimeOffset]::Parse($capturedUtc,[Globalization.CultureInfo]::InvariantCulture,[Globalization.DateTimeStyles]::RoundtripKind) }
            catch { throw 'CapturedUtc가 ISO 8601 형식이 아닙니다.' }

            $rightsAdded = @((Get-ObjectPropertyValue $data 'RightsAdded' @()))
            $rollback = [string](Get-ObjectPropertyValue $data 'AclRollback' '')
            $publishedProperty = $data.PSObject.Properties['PublishedBefore']
            if ($null -eq $publishedProperty -or $publishedProperty.Value -isnot [bool]) { throw 'PublishedBefore가 Boolean으로 존재하지 않습니다.' }
            $publishedBefore = [bool]$publishedProperty.Value

            $records.Add([pscustomobject]@{
                EvidencePath=$path
                EvidenceData=$data
                BackupPath=$backupPath
                ExecutionId=$executionId
                CapturedUtc=$capturedUtc
                EvidenceSchema=$evidenceSchema
                EvidenceScriptVersion=$evidenceScriptVersion
                IdentityMode=$identityMode
                MutationEvidence=($rightsAdded.Count -gt 0 -and $rollback -notmatch '^Restored')
                PublishedBefore=$publishedBefore
            })
        } catch {
            Write-Log WARN "120B Evidence 제외: $($path): $($_.Exception.Message)"
        }
    }
    return @($records.ToArray())
}

function Get-ValidatedOcspTemplateAclBackupFile {
    param(
        [Parameter(Mandatory=$true)][string]$Path,
        [Parameter(Mandatory=$true)][string]$ExpectedDomainSid,
        [AllowEmptyString()][string]$ExpectedExecutionId = ''
    )
    if (-not (Test-PathUnderRoot -Path $Path -Root $script:Config.RecoveryRoot)) { throw 'RecoveryRoot 밖의 경로입니다.' }
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { throw '파일이 없습니다.' }
    $item = Get-Item -LiteralPath $Path -ErrorAction Stop
    $expectedName = "{0}-template-dacl-before.sddl" -f $script:Config.OcspSigningTemplate
    if ($item.Name -cne $expectedName) { throw "파일명이 정확하지 않습니다: expected=$expectedName" }
    if ($item.Directory.Name -notmatch '^Phase-120B-\d{8}-\d{6}-(?<ExecutionId>[0-9A-Fa-f]{32})$') { throw '부모 폴더명이 Phase 120B 백업 형식과 다릅니다.' }
    $folderExecutionId = [string]$Matches.ExecutionId
    if (-not [string]::IsNullOrWhiteSpace($ExpectedExecutionId) -and $folderExecutionId -cne $ExpectedExecutionId) { throw 'Evidence ExecutionId와 백업 폴더 ExecutionId가 다릅니다.' }
    if ($item.Length -lt 8 -or $item.Length -gt 65536) { throw "비정상 파일 크기입니다: $($item.Length) bytes" }

    $sddl = (Get-Content -LiteralPath $item.FullName -Raw -Encoding UTF8).Trim()
    if ([string]::IsNullOrWhiteSpace($sddl) -or $sddl.IndexOf([char]0) -ge 0) { throw 'SDDL이 비어 있거나 NUL 문자를 포함합니다.' }
    $descriptor = [Security.AccessControl.RawSecurityDescriptor]::new($sddl)
    if ($null -eq $descriptor.DiscretionaryAcl -or $descriptor.DiscretionaryAcl.Count -eq 0) { throw '유효한 비어 있지 않은 DACL이 없습니다.' }

    $foreignDomainSids = New-Object System.Collections.Generic.List[string]
    foreach ($match in [regex]::Matches($sddl,'S-1-5-21-(?:\d+-){3}\d+')) {
        $sid = [Security.Principal.SecurityIdentifier]::new($match.Value)
        $accountDomainSid = $sid.AccountDomainSid
        if ($null -eq $accountDomainSid -or $accountDomainSid.Value -cne $ExpectedDomainSid) { $foreignDomainSids.Add($sid.Value) }
    }
    if ($foreignDomainSids.Count -gt 0) { throw "현재 도메인과 다른 SID가 있습니다: $(@($foreignDomainSids.ToArray() | Sort-Object -Unique) -join ',')" }

    return [pscustomobject]@{
        Path=$item.FullName
        Sddl=$sddl
        SemanticHash=(Get-SddlSemanticHash -Sddl $sddl)
        AceCount=$descriptor.DiscretionaryAcl.Count
        Length=$item.Length
        LastWriteTimeUtc=$item.LastWriteTimeUtc
        FolderExecutionId=$folderExecutionId
    }
}

function Resolve-OcspTemplateAclBackup {
    param(
        [Parameter(Mandatory=$true)][string]$ExpectedTemplateDn,
        [Parameter(Mandatory=$true)][string]$ExpectedDomainSid,
        [Parameter(Mandatory=$true)][string]$ExpectedComputerSid
    )
    $map = @{}
    $rejections = New-Object System.Collections.Generic.List[string]
    $evidenceRecords = @(Get-Phase120BEvidenceRecords -ExpectedTemplateDn $ExpectedTemplateDn -ExpectedComputerSid $ExpectedComputerSid)

    foreach ($record in $evidenceRecords) {
        try { $key = ([IO.Path]::GetFullPath([string]$record.BackupPath)).ToUpperInvariant() }
        catch { $rejections.Add("Phase120BEvidence: $($record.BackupPath): 경로 정규화 실패: $($_.Exception.Message)"); continue }
        $rank = if ($record.MutationEvidence) { 400 } else { 300 }
        if (-not $map.ContainsKey($key) -or [int]$map[$key].Rank -lt $rank) {
            $map[$key] = [pscustomobject]@{Path=[string]$record.BackupPath;Source='Phase120BEvidence';Rank=$rank;Evidence=$record;ExpectedExecutionId=[string]$record.ExecutionId}
        }
    }

    foreach ($resource in @($script:State.Resources | Where-Object {
        (Get-ObjectPropertyValue $_ 'Type') -eq 'File' -and
        ([string](Get-ObjectPropertyValue $_ 'Args')) -like 'Phase 120B OCSP signing template DACL backup*' -and
        ([string](Get-ObjectPropertyValue $_ 'Owner' 'ContosoPkiDemo')) -eq 'ContosoPkiDemo'
    })) {
        $path = [string](Get-ObjectPropertyValue $resource 'Name' '')
        if ([string]::IsNullOrWhiteSpace($path)) { continue }
        try { $key = ([IO.Path]::GetFullPath($path)).ToUpperInvariant() }
        catch { $rejections.Add("StateResource: $($path): 경로 정규화 실패: $($_.Exception.Message)"); continue }
        if (-not $map.ContainsKey($key)) { $map[$key] = [pscustomobject]@{Path=$path;Source='StateResource';Rank=200;Evidence=$null;ExpectedExecutionId=''} }
    }

    if (Test-Path -LiteralPath $script:Config.RecoveryRoot -PathType Container) {
        $expectedName = "{0}-template-dacl-before.sddl" -f $script:Config.OcspSigningTemplate
        foreach ($directory in @(Get-ChildItem -LiteralPath $script:Config.RecoveryRoot -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '^Phase-120B-\d{8}-\d{6}-[0-9A-Fa-f]{32}$' })) {
            $path = Join-Path $directory.FullName $expectedName
            if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { continue }
            $key = ([IO.Path]::GetFullPath($path)).ToUpperInvariant()
            if (-not $map.ContainsKey($key)) { $map[$key] = [pscustomobject]@{Path=$path;Source='StrictRecoveryScan';Rank=100;Evidence=$null;ExpectedExecutionId=''} }
        }
    }

    $validated = New-Object System.Collections.Generic.List[object]
    foreach ($candidate in @($map.Values)) {
        try {
            $file = Get-ValidatedOcspTemplateAclBackupFile -Path $candidate.Path -ExpectedDomainSid $ExpectedDomainSid -ExpectedExecutionId $candidate.ExpectedExecutionId
            $validated.Add([pscustomobject]@{
                Path=$file.Path;Sddl=$file.Sddl;SemanticHash=$file.SemanticHash;AceCount=$file.AceCount;Length=$file.Length;LastWriteTimeUtc=$file.LastWriteTimeUtc
                Source=$candidate.Source;Rank=$candidate.Rank;Evidence=$candidate.Evidence
            })
        } catch {
            $rejections.Add("$($candidate.Source): $($candidate.Path): $($_.Exception.Message)")
        }
    }
    if ($validated.Count -eq 0) {
        throw "검증 가능한 OCSPResponseSigning DACL 원본 백업이 없습니다. 제외 사유: $(@($rejections.ToArray()) -join ' | ')"
    }

    $pool = @($validated.ToArray() | Where-Object { $_.Rank -eq 400 })
    $selectionBasis = 'EvidenceWithRightsAdded'
    if ($pool.Count -eq 0) { $pool = @($validated.ToArray() | Where-Object { $_.Rank -eq 300 }); $selectionBasis = 'IdentityMatchedEvidence' }
    if ($pool.Count -eq 0) { $pool = @($validated.ToArray() | Where-Object { $_.Rank -eq 200 }); $selectionBasis = 'StateResource' }
    if ($pool.Count -eq 0) { $pool = @($validated.ToArray() | Where-Object { $_.Rank -eq 100 }); $selectionBasis = 'StrictRecoveryScan' }

    $hashes = @($pool | Select-Object -ExpandProperty SemanticHash -Unique)
    if ($hashes.Count -ne 1) {
        $details = @($pool | Sort-Object LastWriteTimeUtc | ForEach-Object { "$($_.SemanticHash):$($_.Path)" }) -join ' | '
        throw "서로 다른 유효 DACL 백업이 여러 개여서 원본을 단정할 수 없습니다. 수동 선택 없이 중단합니다: $details"
    }

    $selected = @($pool | Sort-Object @{Expression={ if ($null -ne $_.Evidence) {[string]$_.Evidence.CapturedUtc} else {$_.LastWriteTimeUtc.ToString('o')} }},Path | Select-Object -First 1)[0]
    $selected | Add-Member -NotePropertyName SelectionBasis -NotePropertyValue $selectionBasis -Force
    $selected | Add-Member -NotePropertyName RejectedCandidates -NotePropertyValue @($rejections.ToArray()) -Force
    return $selected
}

function Restore-OcspTemplateAclAndPublication {
    $phase120B = $script:State.Phases['120B']
    $backupResources = @($script:State.Resources | Where-Object {
        (Get-ObjectPropertyValue $_ 'Type') -eq 'File' -and ([string](Get-ObjectPropertyValue $_ 'Args')) -like 'Phase 120B OCSP signing template DACL backup*'
    })
    $hasRecoveryCandidate = $false
    if (Test-Path -LiteralPath $script:Config.RecoveryRoot -PathType Container) {
        $expectedName = "{0}-template-dacl-before.sddl" -f $script:Config.OcspSigningTemplate
        $hasRecoveryCandidate = (@(Get-ChildItem -LiteralPath $script:Config.RecoveryRoot -Directory -ErrorAction SilentlyContinue | Where-Object {
            $_.Name -match '^Phase-120B-\d{8}-\d{6}-[0-9A-Fa-f]{32}$' -and (Test-Path -LiteralPath (Join-Path $_.FullName $expectedName) -PathType Leaf)
        }).Count -gt 0)
    }
    if ([string]$phase120B.Status -ne 'Completed' -and $backupResources.Count -eq 0 -and -not $hasRecoveryCandidate) {
        return [pscustomobject]@{Required=$false;AclRestored=$false;PublicationRestored=$false}
    }

    Import-Module ActiveDirectory -ErrorAction Stop
    $directoryServer = Get-OcspTemplateDirectoryServer
    $rootDse = Get-ADRootDSE -Server $directoryServer -ErrorAction Stop
    $configuration = [string]$rootDse.configurationNamingContext
    $templateDn = "CN=$($script:Config.OcspSigningTemplate),CN=Certificate Templates,CN=Public Key Services,CN=Services,$configuration"
    $template = Get-ADObject -Identity $templateDn -Server $directoryServer -Properties objectClass,name -ErrorAction Stop
    if ([string]$template.Name -cne $script:Config.OcspSigningTemplate -or @($template.objectClass) -notcontains 'pKICertificateTemplate') {
        throw "복원 대상이 정확한 OCSPResponseSigning 인증서 템플릿이 아닙니다: $templateDn"
    }
    $domain = Get-ADDomain -Server $directoryServer -ErrorAction Stop
    if ([string]$domain.DNSRoot -ine $script:Config.DomainFqdn) { throw "현재 AD 도메인이 입력과 다릅니다: $($domain.DNSRoot)" }
    $domainSid = ([Security.Principal.SecurityIdentifier]$domain.DomainSID).Value
    $issuingComputer = Get-ADComputer -Identity $script:Config.IssuingHost -Server $directoryServer -Properties SID -ErrorAction Stop
    $issuingComputerSid = ([Security.Principal.SecurityIdentifier]$issuingComputer.SID).Value

    $backup = Resolve-OcspTemplateAclBackup -ExpectedTemplateDn $templateDn -ExpectedDomainSid $domainSid -ExpectedComputerSid $issuingComputerSid
    if ($null -eq $backup.Evidence) {
        throw "DACL 백업 파일은 검증했지만 해당 실행의 120B Evidence를 찾지 못해 PublishedBefore를 안전하게 판단할 수 없습니다: $($backup.Path)"
    }
    $publishedBefore = [bool]$backup.Evidence.PublishedBefore
    $sections = [Security.AccessControl.AccessControlSections]::Access
    $before = Get-OcspTemplateDirectoryAcl -Server $directoryServer -DistinguishedName $templateDn
    $beforeHash = Get-SddlSemanticHash -Sddl ([string]$before.Sddl)
    $publicationQuery = Invoke-NativeWithResult -FilePath 'certutil.exe' -Arguments @('-CATemplates') -Quiet
    if ($publicationQuery.ExitCode -ne 0) { throw "Issuing CA 템플릿 게시 상태 조회 실패: exit=$($publicationQuery.ExitCode)" }
    $publicationPattern = '(?im)\b' + [regex]::Escape($script:Config.OcspSigningTemplate) + '\b'
    $publishedNow = ((@($publicationQuery.Output) -join "`n") -match $publicationPattern)

    $preflightEvidence = Write-CleanupControlEvidence -Role 'ISSUING' -Name 'OCSP-Template-Dacl-Restore-Preflight-v2354' -Data ([ordered]@{
        DirectoryServer=$directoryServer;TemplateDn=$templateDn;DomainSid=$domainSid;IssuingComputerSid=$issuingComputerSid
        Backup=$backup.Path;BackupSource=$backup.Source;SelectionBasis=$backup.SelectionBasis;BackupSemanticSHA256=$backup.SemanticHash;BackupAceCount=$backup.AceCount
        EvidenceSchema=$backup.Evidence.EvidenceSchema;EvidenceScriptVersion=$backup.Evidence.EvidenceScriptVersion;EvidenceIdentityMode=$backup.Evidence.IdentityMode
        EvidenceExecutionId=$backup.Evidence.ExecutionId;CurrentSddl=$before.Sddl;CurrentSemanticSHA256=$beforeHash;PublishedBefore=$publishedBefore;PublishedNow=$publishedNow
        Phase120BEvidence=$backup.Evidence.EvidencePath;RejectedCandidates=@($backup.RejectedCandidates)
    })

    $aclChanged = $false
    if ($beforeHash -cne $backup.SemanticHash) {
        $restoreAcl = $before.Acl
        $restoreAcl.SetSecurityDescriptorSddlForm($backup.Sddl,$sections)
        $after = Set-OcspTemplateDirectoryAcl -Server $directoryServer -DistinguishedName $templateDn -Acl $restoreAcl
        $afterHash = Get-SddlSemanticHash -Sddl ([string]$after.Sddl)
        if ($afterHash -cne $backup.SemanticHash) { throw 'OCSPResponseSigning 템플릿 DACL 원본 복원 후 의미 해시가 일치하지 않습니다.' }
        $aclChanged = $true
    } else {
        $after = $before
        $afterHash = $beforeHash
    }

    if ($publishedBefore -and -not $publishedNow) {
        Invoke-Native -FilePath 'certutil.exe' -Arguments @('-SetCATemplates',("+{0}" -f $script:Config.OcspSigningTemplate)) | Out-Null
    } elseif (-not $publishedBefore -and $publishedNow) {
        Invoke-Native -FilePath 'certutil.exe' -Arguments @('-SetCATemplates',("-{0}" -f $script:Config.OcspSigningTemplate)) | Out-Null
    }
    $publicationVerify = Invoke-NativeWithResult -FilePath 'certutil.exe' -Arguments @('-CATemplates') -Quiet
    if ($publicationVerify.ExitCode -ne 0) { throw "Issuing CA 템플릿 게시 상태 재검증 실패: exit=$($publicationVerify.ExitCode)" }
    $publishedAfter = ((@($publicationVerify.Output) -join "`n") -match $publicationPattern)
    if ($publishedAfter -ne $publishedBefore) { throw "OCSPResponseSigning 템플릿 게시 상태 원복 검증 실패: expected=$publishedBefore; actual=$publishedAfter" }

    $postEvidence = Write-CleanupControlEvidence -Role 'ISSUING' -Name 'OCSP-Template-Dacl-Restore-Verified-v2354' -Data ([ordered]@{
        PreflightEvidence=$preflightEvidence;DirectoryServer=$directoryServer;TemplateDn=$templateDn;Backup=$backup.Path;BackupSource=$backup.Source
        SelectionBasis=$backup.SelectionBasis;BackupSemanticSHA256=$backup.SemanticHash;BeforeSemanticSHA256=$beforeHash;AfterSemanticSHA256=$afterHash
        EvidenceSchema=$backup.Evidence.EvidenceSchema;EvidenceIdentityMode=$backup.Evidence.IdentityMode;EvidenceExecutionId=$backup.Evidence.ExecutionId
        AclChanged=$aclChanged;PublishedBefore=$publishedBefore;PublishedAfter=$publishedAfter;Phase120BEvidence=$backup.Evidence.EvidencePath
    })
    Write-Log PASS "OCSPResponseSigning 템플릿 DACL/게시 상태 원복 검증: backup=$($backup.Path); source=$($backup.Source); basis=$($backup.SelectionBasis); hash=$($backup.SemanticHash); PublishedBefore=$publishedBefore; evidence=$postEvidence"
    return [pscustomobject]@{
        Required=$true;AclRestored=$true;AclChanged=$aclChanged;Backup=$backup.Path;BackupSource=$backup.Source;SelectionBasis=$backup.SelectionBasis
        BackupSemanticSHA256=$backup.SemanticHash;DirectoryServer=$directoryServer;TemplateDn=$templateDn;PublishedBefore=$publishedBefore;PublicationRestored=$true
        PreflightEvidence=$preflightEvidence;PostEvidence=$postEvidence
    }
}

function Remove-OcspRevocationConfigurationExact {
    $registryPath = "HKLM:\SYSTEM\CurrentControlSet\Services\OCSPSvc\Responder\$($script:Config.OcspConfigurationName)"
    $service = Get-Service -Name OCSPSvc -ErrorAction SilentlyContinue
    if ($null -eq $service -and -not (Test-Path $registryPath)) { return }
    if ($null -ne $service -and $service.Status -ne 'Running') { Start-Service OCSPSvc -ErrorAction Stop; Start-Sleep -Seconds 2 }
    $comRemoved = $false
    try {
        $admin = New-Object -ComObject 'CertAdm.OCSPAdmin' -ErrorAction Stop
        [void]$admin.GetConfiguration($script:Config.IssuingHost,$true)
        $collection = $admin.OCSPCAConfigurationCollection
        $found = $false
        foreach ($item in $collection) { if ([string]$item.Identifier -ceq $script:Config.OcspConfigurationName) { $found=$true; break } }
        if ($found) {
            $collection.DeleteCAConfiguration($script:Config.OcspConfigurationName)
            $admin.SetConfiguration($script:Config.IssuingHost,$true)
            $comRemoved = $true
        }
    } catch {
        Write-Log WARN "OCSP COM 제거 실패. 정확한 레지스트리 키 제거로 계속합니다: $($_.Exception.Message)"
    }
    if (Test-Path $registryPath) { Remove-Item -LiteralPath $registryPath -Recurse -Force -ErrorAction Stop }
    if ($null -ne $service) { Restart-Service OCSPSvc -Force -ErrorAction SilentlyContinue; Start-Sleep -Seconds 2 }
    if (Test-Path $registryPath) { throw "OCSP 해지 구성 레지스트리 키가 남아 있습니다: $registryPath" }
    Write-Log PASS "정확한 OCSP 해지 구성 제거: $($script:Config.OcspConfigurationName); COM=$comRemoved"
}

function Restore-MemberComputerLocation {
    Import-Module ActiveDirectory -ErrorAction Stop
    $move = @($script:State.Resources | Where-Object {(Get-ObjectPropertyValue $_ 'Type') -eq 'ActiveDirectoryMove' -and (Get-ObjectPropertyValue $_ 'Name') -eq $script:Config.MemberHost} | Select-Object -First 1)
    $originalParent = if ($move.Count -gt 0) {[string](Get-ObjectPropertyValue $move[0] 'Args')} else {$null}
    $legacyParentFile = Join-Path (Join-Path $script:Config.ProgramDataRoot 'State') 'member-original-parent.txt'
    if (-not $originalParent -and (Test-Path -LiteralPath $legacyParentFile)) { $originalParent = (Get-Content -LiteralPath $legacyParentFile -Raw).Trim() }
    $domain = Get-ADDomain
    $ouDn = "OU=$($script:Config.DemoOuName),$($domain.DistinguishedName)"
    $member = Get-ADComputer -Identity $script:Config.MemberHost -Properties DistinguishedName -ErrorAction SilentlyContinue
    if ($null -eq $member) { throw "Member 컴퓨터 개체를 찾지 못했습니다: $($script:Config.MemberHost)" }
    if (-not $originalParent -and $member.DistinguishedName -like "*,$ouDn") {
        $originalParent = [string]$domain.ComputersContainer
        Write-Log WARN "Member 원래 parent 기록이 없어 도메인 기본 ComputersContainer로 복구합니다: $originalParent"
    }
    if ($originalParent -and $member.DistinguishedName -notlike "*,$originalParent") {
        Move-ADObject -Identity $member.DistinguishedName -TargetPath $originalParent -ErrorAction Stop
        Write-Log PASS "Member 컴퓨터 원위치 복구: $originalParent"
    }
}

function Get-RootCleanupDirectoryContext {
    Import-Module ActiveDirectory -ErrorAction Stop
    $domain = Get-ADDomain -Server $script:Config.RootHost -ErrorAction Stop
    $managementDc = [string]$domain.PDCEmulator
    if ([string]::IsNullOrWhiteSpace($managementDc)) { $managementDc = $script:Config.RootHost }
    return [pscustomobject]@{Domain=$domain;ManagementDc=$managementDc}
}

function Get-RootDemoOuExact {
    param(
        [Parameter(Mandatory=$true)][string]$DomainDistinguishedName,
        [Parameter(Mandatory=$true)][string]$DirectoryServer
    )
    $ouFilter = "(ou=$(ConvertTo-LdapFilterValue -Value $script:Config.DemoOuName))"
    $matches = @(Get-ADOrganizationalUnit -LDAPFilter $ouFilter -SearchBase $DomainDistinguishedName -SearchScope OneLevel -Server $DirectoryServer -ErrorAction Stop |
        Where-Object {[string]$_.DistinguishedName -ieq "OU=$($script:Config.DemoOuName),$DomainDistinguishedName"})
    if ($matches.Count -gt 1) { throw "도메인 루트에 동일한 데모 OU가 여러 개입니다: $($script:Config.DemoOuName)" }
    return ($matches | Select-Object -First 1)
}

function Get-RootDemoGpoExact {
    param(
        [Parameter(Mandatory=$true)][string]$DomainDnsRoot,
        [Parameter(Mandatory=$true)][string]$DirectoryServer
    )
    Import-Module GroupPolicy -ErrorAction Stop
    $matches = @(Get-GPO -All -Domain $DomainDnsRoot -Server $DirectoryServer -ErrorAction Stop | Where-Object {[string]$_.DisplayName -ceq $script:Config.GpoName})
    if ($matches.Count -gt 1) { throw "동일한 표시 이름의 데모 GPO가 여러 개입니다: $($script:Config.GpoName)" }
    return ($matches | Select-Object -First 1)
}

function Remove-RootDirectoryPolicyAndDnsObjectsExact {
    Restore-MemberComputerLocation
    $directory = Get-RootCleanupDirectoryContext
    $domain = $directory.Domain
    $managementDc = $directory.ManagementDc

    $gpo = Get-RootDemoGpoExact -DomainDnsRoot $domain.DNSRoot -DirectoryServer $managementDc
    if ($null -ne $gpo) {
        Remove-GPO -Guid $gpo.Id -Domain $domain.DNSRoot -Server $managementDc -Confirm:$false -ErrorAction Stop
        Write-Log PASS "GPO 제거: $($script:Config.GpoName); server=$managementDc"
    } else {
        Write-Log PASS "GPO가 이미 없습니다: $($script:Config.GpoName); server=$managementDc"
    }

    $ouDn = "OU=$($script:Config.DemoOuName),$($domain.DistinguishedName)"
    $ou = Get-RootDemoOuExact -DomainDistinguishedName $domain.DistinguishedName -DirectoryServer $managementDc
    if ($null -ne $ou) {
        $children = @(Get-ADObject -SearchBase $ou.DistinguishedName -SearchScope OneLevel -Filter * -Server $managementDc -ErrorAction Stop)
        if ($children.Count -eq 0) {
            Set-ADOrganizationalUnit -Identity $ou.DistinguishedName -ProtectedFromAccidentalDeletion $false -Server $managementDc -ErrorAction Stop
            Remove-ADOrganizationalUnit -Identity $ou.DistinguishedName -Server $managementDc -Confirm:$false -ErrorAction Stop
            Write-Log PASS "빈 데모 OU 제거: $ouDn; server=$managementDc"
        } else {
            throw "데모 OU가 비어 있지 않아 삭제하지 않았습니다: $ouDn; children=$($children.Count); server=$managementDc"
        }
    } else {
        Write-Log PASS "데모 OU가 이미 없습니다: $ouDn; server=$managementDc"
    }

    Remove-DnsCNameExact -Fqdn $script:Config.RootPkiFqdn -TargetHost $script:Config.RootHost
    Remove-DnsCNameExact -Fqdn $script:Config.IssuingPkiFqdn -TargetHost $script:Config.IssuingHost
    Remove-DnsCNameExact -Fqdn $script:Config.MemberWebFqdn -TargetHost $script:Config.MemberHost
}

function Test-IisPkiVirtualDirectoryResidual {
    # applicationHost.config is authoritative. WebAdministration can retain a stale provider item until reboot.
    $state = Get-IisPkiVirtualDirectoryConfigState
    return [bool]$state.Exists
}

function Resolve-CleanupPostconditionCaThumbprint {
    param(
        [Parameter(Mandatory=$true)][ValidateSet('ROOT','ISSUING')][string]$Role,
        [Parameter(Mandatory=$true)][string]$CaName,
        [AllowEmptyString()][string]$CleanupArchive=''
    )
    if ([string]::IsNullOrWhiteSpace($CleanupArchive)) {
        return (Resolve-CaCertificateThumbprintFromState -CaName $CaName)
    }

    $manifest = Test-RecoverableCleanupArchive -Archive $CleanupArchive -Role $Role
    if ($null -eq $manifest) { throw "CleanupAudit용 after-cleanup manifest가 없습니다: $CleanupArchive" }
    $snapshots = @((Get-ObjectPropertyValue $manifest 'Snapshots' @()) | Where-Object {
        ([string](Get-ObjectPropertyValue $_ 'Label' '')).StartsWith('ProgramData-AfterCleanup',[StringComparison]::OrdinalIgnoreCase)
    })
    if ($snapshots.Count -ne 1) {
        throw "검증된 after-cleanup manifest의 ProgramData snapshot이 정확히 하나가 아닙니다: count=$($snapshots.Count); archive=$CleanupArchive"
    }

    $packageName = [string](Get-ObjectPropertyValue $snapshots[0] 'Package' '')
    $packagePath = Join-Path $CleanupArchive $packageName
    $relativeStatePath = $script:StatePath.Substring($script:Config.ProgramDataRoot.TrimEnd('\').Length).TrimStart('\').Replace('\','/')
    Add-Type -AssemblyName System.IO.Compression -ErrorAction Stop
    $stream = $null
    $zip = $null
    $entryStream = $null
    $reader = $null
    try {
        $stream = [IO.File]::Open($packagePath,[IO.FileMode]::Open,[IO.FileAccess]::Read,[IO.FileShare]::Read)
        $zip = New-Object -TypeName System.IO.Compression.ZipArchive -ArgumentList @($stream,[System.IO.Compression.ZipArchiveMode]::Read,$false)
        $entries = @($zip.Entries | Where-Object {$_.FullName -ieq $relativeStatePath})
        if ($entries.Count -ne 1) {
            throw "검증된 ProgramData after snapshot의 canonical State가 정확히 하나가 아닙니다: count=$($entries.Count); package=$packagePath; state=$relativeStatePath"
        }
        $entryStream = $entries[0].Open()
        $reader = New-Object System.IO.StreamReader -ArgumentList $entryStream
        $archivedState = ($reader.ReadToEnd() | ConvertFrom-Json)
    } finally {
        if ($null -ne $reader) { $reader.Dispose() }
        elseif ($null -ne $entryStream) { $entryStream.Dispose() }
        if ($null -ne $zip) { $zip.Dispose() }
        if ($null -ne $stream) { $stream.Dispose() }
    }

    if ([int](Get-ObjectPropertyValue $archivedState 'SchemaVersion' 0) -ne [int]$script:SchemaVersion) {
        throw "ProgramData after snapshot State Schema 불일치: $packagePath/$relativeStatePath"
    }
    if ([string](Get-ObjectPropertyValue $archivedState 'ConfigurationFingerprint' '') -cne $script:ConfigurationFingerprint) {
        throw "ProgramData after snapshot State fingerprint 불일치: $packagePath/$relativeStatePath"
    }
    if ([string](Get-ObjectPropertyValue $archivedState 'Host' '') -ine $hostName -or [string](Get-ObjectPropertyValue $archivedState 'Role' '') -cne $Role) {
        throw "ProgramData after snapshot State 역할/호스트 불일치: expected=$Role/$hostName"
    }
    $candidates = @(Get-RecordedCaCertificateThumbprints -Resources @((Get-ObjectPropertyValue $archivedState 'Resources' @())))
    if ($candidates.Count -ne 1) {
        throw "ProgramData after snapshot의 Launcher 소유 CA Thumbprint가 정확히 하나가 아닙니다: ca=$CaName; count=$($candidates.Count); values=$($candidates -join ',')"
    }
    return (ConvertTo-ValidatedCertificateThumbprint -Value $candidates[0] -Context 'CleanupAudit archived State CaCertificateThumbprint')
}

function Test-CleanupPostconditions {
    param(
        [Parameter(Mandatory=$true)][ValidateSet('ROOT','ISSUING','MEMBER')][string]$Role,
        [string[]]$OwnedCngContainers=@(),
        [switch]$RequireFeaturesRemoved,
        [AllowEmptyString()][string]$CleanupArchive=''
    )
    $failures = New-Object System.Collections.Generic.List[string]
    foreach ($taskName in @('ContosoPkiDemo-Sync-Root','ContosoPkiDemo-Sync-Issuing')) {
        if ((Get-Command Get-ScheduledTask -ErrorAction SilentlyContinue) -and (Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue)) { $failures.Add("예약 작업이 남아 있음: $taskName") }
    }
    if ($Role -in @('ROOT','ISSUING')) {
        $expected = if ($Role -eq 'ROOT') {$script:Config.RootCAName} else {$script:Config.IssuingCAName}
        $active = Get-CaConfigurationName
        if ($active -eq $expected) { $failures.Add("활성 CA가 남아 있음: $active") }
        $caRegistry = "HKLM:\SYSTEM\CurrentControlSet\Services\CertSvc\Configuration\$expected"
        if (Test-Path $caRegistry) { $failures.Add("CA 레지스트리 구성이 남아 있음: $caRegistry") }
        $expectedThumbprint = ''
        try {
            $expectedThumbprint = Resolve-CleanupPostconditionCaThumbprint -Role $Role -CaName $expected -CleanupArchive $CleanupArchive
            if ([string]::IsNullOrWhiteSpace($expectedThumbprint)) { throw "대상 CA Thumbprint 해석 결과가 비어 있습니다: $expected" }
            if (@(Get-ExactAdPkiObjects -CaName $expected).Count -gt 0) { $failures.Add("AD PKI 객체가 남아 있음: $expected") }
            if (Test-NtAuthContainsCertificateThumbprint -ExpectedThumbprint $expectedThumbprint -DirectoryServer $hostName) {
                $failures.Add("NTAuthCertificates에 정확한 대상 CA Thumbprint가 남아 있음: $expectedThumbprint")
            }
        } catch { $failures.Add("AD PKI 사후 검증 실패: $($_.Exception.Message)") }
        foreach ($containerName in @($OwnedCngContainers | Select-Object -Unique)) {
            try { if (Test-CngMachineKeyExact -Name $containerName) { $failures.Add("Launcher 소유 CNG 키 컨테이너가 남아 있음: $containerName") } }
            catch { $failures.Add("CNG 키 사후 검증 실패: $containerName : $($_.Exception.Message)") }
        }
        try {
            $pkiPath = "IIS:\Sites\$($script:Config.IisSiteName)\pki"
            if (Test-IisPkiVirtualDirectoryResidual) { $failures.Add("IIS /pki 가상 디렉터리가 남아 있음: $pkiPath") }
        } catch { $failures.Add("IIS /pki 사후 검증 실패: $($_.Exception.Message)") }
        if (-not [string]::IsNullOrWhiteSpace($expectedThumbprint)) {
            foreach ($storeName in @('My','Root','CA')) {
                foreach ($cert in @(Get-ChildItem "Cert:\LocalMachine\$storeName" -ErrorAction SilentlyContinue)) {
                    $normalized = ConvertTo-NormalizedCertificateThumbprint -Value $cert.Thumbprint
                    if ($normalized -ceq $expectedThumbprint) { $failures.Add("Launcher 소유 CA 인증서가 남아 있음: store=$storeName; thumbprint=$normalized") }
                }
            }
        }
        if ($RequireFeaturesRemoved) {
            try {
                Import-Module ServerManager -ErrorAction Stop
                $caFeature = Get-WindowsFeature -Name ADCS-Cert-Authority -ErrorAction Stop
                if ($caFeature.Installed) { $failures.Add('ADCS-Cert-Authority 기능이 재부팅 후에도 설치 상태임') }
                if ($Role -eq 'ISSUING') {
                    $ocspFeature = Get-WindowsFeature -Name ADCS-Online-Cert -ErrorAction Stop
                    if ($ocspFeature.Installed) { $failures.Add('ADCS-Online-Cert 기능이 재부팅 후에도 설치 상태임') }
                }
            } catch { $failures.Add("Windows 기능 사후 검증 실패: $($_.Exception.Message)") }
        }
    }
    if ($Role -eq 'ISSUING') {
        $ocspRegistry = "HKLM:\SYSTEM\CurrentControlSet\Services\OCSPSvc\Responder\$($script:Config.OcspConfigurationName)"
        if (Test-Path $ocspRegistry) { $failures.Add("OCSP 해지 구성이 남아 있음: $ocspRegistry") }
        foreach ($cert in @(Get-ChildItem Cert:\LocalMachine\My -ErrorAction SilentlyContinue)) {
            $issuerSimple = [string]($cert.GetNameInfo([Security.Cryptography.X509Certificates.X509NameType]::SimpleName,$true))
            $ekuOids = @($cert.EnhancedKeyUsageList | ForEach-Object {[string]$_.ObjectId})
            if ($issuerSimple -eq $script:Config.IssuingCAName -and $ekuOids -contains '1.3.6.1.5.5.7.3.9') { $failures.Add("OCSP Signing 인증서가 남아 있음: $($cert.Thumbprint)") }
        }
    }
    if ($Role -eq 'MEMBER') {
        if (Get-Module -ListAvailable WebAdministration) {
            Import-Module WebAdministration
            if (Test-Path "IIS:\Sites\$($script:Config.WebSiteName)") { $failures.Add("IIS 데모 사이트가 남아 있음: $($script:Config.WebSiteName)") }
            $sslPath = "IIS:\SslBindings\0.0.0.0!443!$($script:Config.MemberWebFqdn)"
            if (Test-Path $sslPath) { $failures.Add("IIS SNI SSL 바인딩이 남아 있음: $sslPath") }
        }
        if (Test-Path -LiteralPath $script:Config.WebSiteRoot) { $failures.Add("Member 데모 웹 루트가 남아 있음: $($script:Config.WebSiteRoot)") }
        foreach ($cert in @(Get-ChildItem Cert:\LocalMachine\My -ErrorAction SilentlyContinue)) {
            $subjectSimple = [string]($cert.GetNameInfo([Security.Cryptography.X509Certificates.X509NameType]::SimpleName,$false))
            $issuerSimple = [string]($cert.GetNameInfo([Security.Cryptography.X509Certificates.X509NameType]::SimpleName,$true))
            if ($subjectSimple -eq $script:Config.MemberWebFqdn -and $issuerSimple -eq $script:Config.IssuingCAName) { $failures.Add("Member Web 인증서가 남아 있음: $($cert.Thumbprint)") }
        }
    }
    if ($Role -eq 'ROOT') {
        try {
            $directory = Get-RootCleanupDirectoryContext
            $domain = $directory.Domain
            $managementDc = $directory.ManagementDc
            if ($null -ne (Get-RootDemoGpoExact -DomainDnsRoot $domain.DNSRoot -DirectoryServer $managementDc)) {
                $failures.Add("GPO가 남아 있음: $($script:Config.GpoName); server=$managementDc")
            }
            $ouDn = "OU=$($script:Config.DemoOuName),$($domain.DistinguishedName)"
            if ($null -ne (Get-RootDemoOuExact -DomainDistinguishedName $domain.DistinguishedName -DirectoryServer $managementDc)) {
                $failures.Add("데모 OU가 남아 있음: $ouDn; server=$managementDc")
            }
        } catch { $failures.Add("ROOT AD/GPO 사후 검증 실패: $($_.Exception.Message)") }
        try {
            Import-Module DnsServer -ErrorAction Stop
            foreach ($fqdn in @($script:Config.RootPkiFqdn,$script:Config.IssuingPkiFqdn,$script:Config.MemberWebFqdn)) {
                $alias = Get-DnsAliasName -Fqdn $fqdn
                if (@(Get-DnsServerResourceRecord -ZoneName $script:Config.DomainFqdn -Name $alias -RRType CName -ErrorAction SilentlyContinue).Count -gt 0) { $failures.Add("DNS CNAME이 남아 있음: $fqdn") }
            }
        } catch { $failures.Add("ROOT DNS 사후 검증 실패: $($_.Exception.Message)") }
    }
    return $failures.ToArray()
}

function Test-RecoverableCleanupArchive {
    param(
        [Parameter(Mandatory=$true)][string]$Archive,
        [Parameter(Mandatory=$true)][ValidateSet('ROOT','ISSUING','MEMBER')][string]$Role
    )
    $manifestPath = Join-Path $Archive 'manifest-after-cleanup.json'
    if (-not (Test-Path -LiteralPath $manifestPath -PathType Leaf)) { return $null }
    $manifest = Get-Content -LiteralPath $manifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
    if ([string](Get-ObjectPropertyValue $manifest 'Site' '') -ine $script:Config.Site) { throw "Archive Site 불일치: $manifestPath" }
    if ([string](Get-ObjectPropertyValue $manifest 'DomainFqdn' '') -ine $script:Config.DomainFqdn) { throw "Archive DomainFqdn 불일치: $manifestPath" }
    if ([string](Get-ObjectPropertyValue $manifest 'ConfigurationFingerprint' '') -cne $script:ConfigurationFingerprint) { throw "Archive configuration fingerprint 불일치: $manifestPath" }
    if ([string](Get-ObjectPropertyValue $manifest 'Role' '') -cne $Role) { throw "Archive Role 불일치: $manifestPath" }
    if ([string](Get-ObjectPropertyValue $manifest 'Host' '') -ine $hostName) { throw "Archive Host 불일치: $manifestPath" }
    if ([int](Get-ObjectPropertyValue $manifest 'Schema' 0) -ne [int]$script:SchemaVersion) { throw "Archive State Schema 불일치: $manifestPath" }
    $mapping = Get-ObjectPropertyValue $manifest 'RoleServers'
    if ($null -eq $mapping -or [string](Get-ObjectPropertyValue $mapping 'ROOT') -ine $script:Config.RootHost -or [string](Get-ObjectPropertyValue $mapping 'ISSUING') -ine $script:Config.IssuingHost -or [string](Get-ObjectPropertyValue $mapping 'MEMBER') -ine $script:Config.MemberHost) {
        throw "Archive 역할 서버 매핑 불일치: $manifestPath"
    }
    foreach ($snapshot in @((Get-ObjectPropertyValue $manifest 'Snapshots' @()))) {
        $packageName = [string](Get-ObjectPropertyValue $snapshot 'Package' '')
        $expectedHash = [string](Get-ObjectPropertyValue $snapshot 'PackageSHA256' '')
        if ([string]::IsNullOrWhiteSpace($packageName) -or [string]::IsNullOrWhiteSpace($expectedHash)) { throw "Archive package metadata가 불완전합니다: $manifestPath" }
        $packagePath = Join-Path $Archive $packageName
        if (-not (Test-Path -LiteralPath $packagePath -PathType Leaf)) { throw "Archive package가 없습니다: $packagePath" }
        $actualHash = (Get-FileHash -LiteralPath $packagePath -Algorithm SHA256 -ErrorAction Stop).Hash
        if ($actualHash -cne $expectedHash) { throw "Archive package SHA-256 불일치: $packagePath" }
    }
    return $manifest
}

function Get-CleanupArchivedState {
    param([Parameter(Mandatory=$true)][string]$Archive)
    $manifestPath = Join-Path $Archive 'manifest-before-cleanup.json'
    if (-not (Test-Path -LiteralPath $manifestPath -PathType Leaf)) { throw "변경 전 manifest가 없습니다: $manifestPath" }
    $manifest = Get-Content -LiteralPath $manifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $snapshot = @((Get-ObjectPropertyValue $manifest 'Snapshots' @()) | Where-Object {[string](Get-ObjectPropertyValue $_ 'Label' '') -eq 'ProgramData-BeforeCleanup'} | Select-Object -First 1)
    if ($snapshot.Count -eq 0) { throw "변경 전 manifest에 ProgramData-BeforeCleanup snapshot이 없습니다: $manifestPath" }
    $packagePath = Join-Path $Archive ([string](Get-ObjectPropertyValue $snapshot[0] 'Package' ''))
    if (-not (Test-Path -LiteralPath $packagePath -PathType Leaf)) { throw "변경 전 ProgramData package가 없습니다: $packagePath" }
    Add-Type -AssemblyName System.IO.Compression -ErrorAction Stop
    $relativeStatePath = $script:StatePath.Substring($script:Config.ProgramDataRoot.TrimEnd('\').Length).TrimStart('\').Replace('\','/')
    $stream = $null
    $zip = $null
    $entryStream = $null
    $reader = $null
    try {
        $stream = [IO.File]::Open($packagePath,[IO.FileMode]::Open,[IO.FileAccess]::Read,[IO.FileShare]::Read)
        $zip = New-Object -TypeName System.IO.Compression.ZipArchive -ArgumentList @($stream,[System.IO.Compression.ZipArchiveMode]::Read,$false)
        $entry = @($zip.Entries | Where-Object {$_.FullName -ieq $relativeStatePath} | Select-Object -First 1)
        if ($entry.Count -eq 0) { throw "변경 전 ProgramData package에 State가 없습니다: $packagePath/$relativeStatePath" }
        $entryStream = $entry[0].Open()
        $reader = New-Object System.IO.StreamReader -ArgumentList $entryStream
        $state = ($reader.ReadToEnd() | ConvertFrom-Json)
        if ([int](Get-ObjectPropertyValue $state 'SchemaVersion' 0) -ne [int]$script:SchemaVersion) { throw "Archived State Schema 불일치: $packagePath/$relativeStatePath" }
        $fingerprint = [string](Get-ObjectPropertyValue $state 'ConfigurationFingerprint' '')
        if ($fingerprint -and $fingerprint -cne $script:ConfigurationFingerprint) { throw "Archived State fingerprint 불일치: $packagePath/$relativeStatePath" }
        return $state
    } finally {
        if ($null -ne $reader) { $reader.Dispose() }
        elseif ($null -ne $entryStream) { $entryStream.Dispose() }
        if ($null -ne $zip) { $zip.Dispose() }
        if ($null -ne $stream) { $stream.Dispose() }
    }
}

function Get-OwnedCngContainersFromCleanupArchive {
    param([Parameter(Mandatory=$true)][string]$Archive)
    $state = Get-CleanupArchivedState -Archive $Archive
    return @((Get-ObjectPropertyValue $state 'Resources' @()) | Where-Object {[string](Get-ObjectPropertyValue $_ 'Type' '') -eq 'CngKeyContainer'} | ForEach-Object {[string](Get-ObjectPropertyValue $_ 'Name' '')} | Where-Object {-not [string]::IsNullOrWhiteSpace($_)} | Select-Object -Unique)
}

function Get-CaCertificateThumbprintsFromCleanupArchive {
    param([Parameter(Mandatory=$true)][string]$Archive)
    $state = Get-CleanupArchivedState -Archive $Archive
    return @(Get-RecordedCaCertificateThumbprints -Resources @((Get-ObjectPropertyValue $state 'Resources' @())))
}

function Resolve-RootCleanupTargetThumbprint {
    param(
        [Parameter(Mandatory=$true)][string]$Archive,
        [Parameter(Mandatory=$true)][string]$CaName
    )
    $current = @(Get-RecordedCaCertificateThumbprints -Resources @($script:State.Resources))
    $archived = @(Get-CaCertificateThumbprintsFromCleanupArchive -Archive $Archive)
    if ($current.Count -ne 1) { throw "현재 State의 Launcher 소유 CA Thumbprint가 정확히 하나가 아닙니다: count=$($current.Count); values=$($current -join ',')" }
    if ($archived.Count -ne 1) { throw "변경 전 Archived State의 Launcher 소유 CA Thumbprint가 정확히 하나가 아닙니다: count=$($archived.Count); values=$($archived -join ',')" }
    if ($current[0] -cne $archived[0]) { throw "현재/Archived State의 Launcher 소유 CA Thumbprint가 다릅니다: current=$($current[0]); archived=$($archived[0])" }
    $resolved = Resolve-CaCertificateThumbprintFromState -CaName $CaName
    if ($resolved -cne $current[0]) { throw "대상 CA Thumbprint 해석 결과가 State/Archive 교차 검증과 다릅니다: resolved=$resolved; recorded=$($current[0])" }
    return $resolved
}

function Find-RecoverableCleanupArchive {
    param([Parameter(Mandatory=$true)][ValidateSet('ROOT','ISSUING','MEMBER')][string]$Role)
    if (-not (Test-Path -LiteralPath $script:Config.ArchiveRoot -PathType Container)) { return $null }
    $pattern = "*-$Role-$hostName-*-v*"
    $latest = @(Get-ChildItem -LiteralPath $script:Config.ArchiveRoot -Directory -Filter $pattern -ErrorAction SilentlyContinue | Sort-Object LastWriteTimeUtc -Descending | Select-Object -First 1)
    if ($latest.Count -eq 0) { return $null }
    $afterManifest = Join-Path $latest[0].FullName 'manifest-after-cleanup.json'
    if (-not (Test-Path -LiteralPath $afterManifest -PathType Leaf)) { return $null }
    $manifest = Test-RecoverableCleanupArchive -Archive $latest[0].FullName -Role $Role
    $owned = @(Get-OwnedCngContainersFromCleanupArchive -Archive $latest[0].FullName)
    if ($Role -in @('ROOT','ISSUING') -and $owned.Count -eq 0) {
        $journalPath = Get-CleanupJournalPath -Role $Role
        if (Test-Path -LiteralPath $journalPath -PathType Leaf) {
            $journal = Get-Content -LiteralPath $journalPath -Raw -Encoding UTF8 | ConvertFrom-Json
            if ([string](Get-ObjectPropertyValue $journal 'Archive' '') -ieq $latest[0].FullName -and [string](Get-ObjectPropertyValue $journal 'ConfigurationFingerprint' '') -ceq $script:ConfigurationFingerprint) {
                $owned = @((Get-ObjectPropertyValue $journal 'OwnedCngContainers' @()) | ForEach-Object {[string]$_} | Where-Object {-not [string]::IsNullOrWhiteSpace($_)} | Select-Object -Unique)
            }
        }
        if ($owned.Count -eq 0) { throw "CA 역할의 archived State/cleanup journal에서 Launcher 소유 CNG 컨테이너를 복구할 수 없습니다. 파괴 작업을 자동 반복하지 않습니다: $($latest[0].FullName)" }
    }
    return [pscustomobject]@{Archive=$latest[0].FullName;Manifest=$manifest;OwnedCngContainers=$owned}
}

function Assert-CleanupRoleServerMapping {
    param([Parameter(Mandatory=$true)]$Mapping,[Parameter(Mandatory=$true)][string]$Context)
    if ($null -eq $Mapping -or
        [string](Get-ObjectPropertyValue $Mapping 'ROOT' '') -ine $script:Config.RootHost -or
        [string](Get-ObjectPropertyValue $Mapping 'ISSUING' '') -ine $script:Config.IssuingHost -or
        [string](Get-ObjectPropertyValue $Mapping 'MEMBER' '') -ine $script:Config.MemberHost) {
        throw "$Context 역할 서버 매핑이 현재 입력과 다릅니다."
    }
}

function Assert-CleanupEvidenceEnvelopeIdentity {
    param(
        [Parameter(Mandatory=$true)]$Envelope,
        [Parameter(Mandatory=$true)][string]$ExpectedExecutionId,
        [Parameter(Mandatory=$true)][ValidateSet('ROOT','ISSUING','MEMBER')][string]$ExpectedRole,
        [Parameter(Mandatory=$true)][string]$Context
    )
    if ([string](Get-ObjectPropertyValue $Envelope 'ExecutionId' '') -cne $ExpectedExecutionId) { throw "$Context ExecutionId 불일치" }
    if ([string](Get-ObjectPropertyValue $Envelope 'Site' '') -ine $script:Config.Site) { throw "$Context Site 불일치" }
    $domain = [string](Get-ObjectPropertyValue $Envelope 'DomainFqdn' '')
    if ([string]::IsNullOrWhiteSpace($domain) -or $domain -ine $script:Config.DomainFqdn) { throw "$Context DomainFqdn 불일치" }
    if ([string](Get-ObjectPropertyValue $Envelope 'ConfigurationFingerprint' '') -cne $script:ConfigurationFingerprint) { throw "$Context configuration fingerprint 불일치" }
    if ([string](Get-ObjectPropertyValue $Envelope 'Role' '') -cne $ExpectedRole) { throw "$Context Role 불일치" }
    if ([string](Get-ObjectPropertyValue $Envelope 'Host' '') -ine $hostName) { throw "$Context Host 불일치" }
}

function Assert-CleanupManifestPackages {
    param([Parameter(Mandatory=$true)][string]$Archive,[Parameter(Mandatory=$true)]$Manifest,[Parameter(Mandatory=$true)][string]$Context)
    $snapshots = @((Get-ObjectPropertyValue $Manifest 'Snapshots' @()))
    if ($snapshots.Count -eq 0) { throw "$Context Snapshot이 없습니다." }
    foreach ($snapshot in $snapshots) {
        $packageName = [string](Get-ObjectPropertyValue $snapshot 'Package' '')
        $expectedHash = [string](Get-ObjectPropertyValue $snapshot 'PackageSHA256' '')
        if ([string]::IsNullOrWhiteSpace($packageName) -or $packageName -cne [IO.Path]::GetFileName($packageName) -or [IO.Path]::IsPathRooted($packageName)) {
            throw "$Context package 이름이 안전하지 않습니다: $packageName"
        }
        if ($expectedHash -notmatch '^[0-9A-Fa-f]{64}$') { throw "$Context package SHA-256 형식이 올바르지 않습니다: $packageName" }
        $packagePath = Join-Path $Archive $packageName
        if (-not (Test-Path -LiteralPath $packagePath -PathType Leaf)) { throw "$Context package가 없습니다: $packagePath" }
        $actualHash = (Get-FileHash -LiteralPath $packagePath -Algorithm SHA256 -ErrorAction Stop).Hash
        if ($actualHash -cne $expectedHash) { throw "$Context package SHA-256 불일치: $packagePath" }
        $expectedLength = [int64](Get-ObjectPropertyValue $snapshot 'PackageLength' 0)
        if ($expectedLength -gt 0 -and (Get-Item -LiteralPath $packagePath -Force).Length -ne $expectedLength) { throw "$Context package 길이 불일치: $packagePath" }
    }
    return $snapshots
}

function Get-V2347PartialCleanupRecoveryContext {
    param([Parameter(Mandatory=$true)][ValidateSet('ROOT','ISSUING','MEMBER')][string]$Role)
    if ($Role -ne 'ISSUING') { return $null }
    $journalPath = Get-CleanupJournalPath -Role $Role
    if (-not (Test-Path -LiteralPath $journalPath -PathType Leaf)) { return $null }
    $journal = Get-Content -LiteralPath $journalPath -Raw -Encoding UTF8 | ConvertFrom-Json
    if ([string](Get-ObjectPropertyValue $journal 'Stage' '') -ne 'Failed') { return $null }

    if ([string](Get-ObjectPropertyValue $journal 'ScriptVersion' '') -cne '2.3.47') {
        throw "Failed Cleanup journal이 있으나 v2.3.47 ISSUING /pki 복구 대상이 아닙니다. 삭제 작업을 자동 반복하지 않습니다: $journalPath"
    }
    if ([int](Get-ObjectPropertyValue $journal 'StateSchema' 0) -ne [int]$script:SchemaVersion) { throw "Cleanup journal State Schema 불일치: $journalPath" }
    if ([string](Get-ObjectPropertyValue $journal 'Site' '') -ine $script:Config.Site) { throw "Cleanup journal Site 불일치: $journalPath" }
    if ([string](Get-ObjectPropertyValue $journal 'DeploymentId' '') -ine $script:Config.DeploymentId) { throw "Cleanup journal DeploymentId 불일치: $journalPath" }
    if ([string](Get-ObjectPropertyValue $journal 'DomainFqdn' '') -ine $script:Config.DomainFqdn) { throw "Cleanup journal DomainFqdn 불일치: $journalPath" }
    if ([string](Get-ObjectPropertyValue $journal 'ConfigurationFingerprint' '') -cne $script:ConfigurationFingerprint) { throw "Cleanup journal configuration fingerprint 불일치: $journalPath" }
    if ([string](Get-ObjectPropertyValue $journal 'Role' '') -cne $Role -or [string](Get-ObjectPropertyValue $journal 'Host' '') -ine $hostName) { throw "Cleanup journal Role/Host 불일치: $journalPath" }
    Assert-CleanupRoleServerMapping -Mapping (Get-ObjectPropertyValue $journal 'RoleServers') -Context 'Cleanup journal'

    $cleanupExecutionId = [string](Get-ObjectPropertyValue $journal 'ExecutionId' '')
    if ($cleanupExecutionId -notmatch '^[0-9A-Fa-f]{32}$') { throw "Cleanup journal ExecutionId 형식이 올바르지 않습니다: $journalPath" }
    $journalError = [string](Get-ObjectPropertyValue $journal 'Error' '')
    if ($journalError -notmatch '(?i)Cleanup 사후 검증 실패' -or $journalError -notmatch '(?i)IIS.+/pki.+가상 디렉터리') {
        throw "Failed Cleanup journal의 오류가 검증된 v2.3.47 IIS /pki stale-provider 패턴이 아닙니다. 삭제 작업을 자동 반복하지 않습니다: $journalError"
    }

    $archive = [string](Get-ObjectPropertyValue $journal 'Archive' '')
    if ([string]::IsNullOrWhiteSpace($archive) -or -not (Test-PathUnderRoot -Path $archive -Root $script:Config.ArchiveRoot) -or -not (Test-Path -LiteralPath $archive -PathType Container)) {
        throw "Cleanup journal Archive 경로가 유효한 ArchiveRoot 하위 폴더가 아닙니다: $archive"
    }
    $expectedArchiveToken = "-$Role-$hostName-$($cleanupExecutionId.Substring(0,8))-v2347"
    if ((Split-Path -Leaf $archive) -notlike "*$expectedArchiveToken") { throw "Cleanup journal Archive 이름과 ExecutionId/Role/Host가 연결되지 않습니다: $archive" }

    $beforeManifestPath = Join-Path $archive 'manifest-before-cleanup.json'
    if (-not (Test-Path -LiteralPath $beforeManifestPath -PathType Leaf)) { throw "변경 전 Cleanup manifest가 없습니다: $beforeManifestPath" }
    $beforeManifest = Get-Content -LiteralPath $beforeManifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
    if ([string](Get-ObjectPropertyValue $beforeManifest 'Version' '') -cne '2.3.47') { throw "변경 전 manifest ScriptVersion 불일치: $beforeManifestPath" }
    if ([int](Get-ObjectPropertyValue $beforeManifest 'Schema' 0) -ne [int]$script:SchemaVersion) { throw "변경 전 manifest State Schema 불일치: $beforeManifestPath" }
    if ([string](Get-ObjectPropertyValue $beforeManifest 'ExecutionId' '') -cne $cleanupExecutionId) { throw "변경 전 manifest와 journal ExecutionId 불일치: $beforeManifestPath" }
    if ([string](Get-ObjectPropertyValue $beforeManifest 'Site' '') -ine $script:Config.Site -or [string](Get-ObjectPropertyValue $beforeManifest 'DeploymentId' '') -ine $script:Config.DeploymentId) { throw "변경 전 manifest Site/DeploymentId 불일치: $beforeManifestPath" }
    if ([string](Get-ObjectPropertyValue $beforeManifest 'DomainFqdn' '') -ine $script:Config.DomainFqdn -or [string](Get-ObjectPropertyValue $beforeManifest 'ConfigurationFingerprint' '') -cne $script:ConfigurationFingerprint) { throw "변경 전 manifest domain/fingerprint 불일치: $beforeManifestPath" }
    if ([string](Get-ObjectPropertyValue $beforeManifest 'Role' '') -cne $Role -or [string](Get-ObjectPropertyValue $beforeManifest 'Host' '') -ine $hostName) { throw "변경 전 manifest Role/Host 불일치: $beforeManifestPath" }
    if ([string](Get-ObjectPropertyValue $beforeManifest 'Format' '') -cne 'VerifiedDirectoryZip-v1') { throw "변경 전 manifest format 불일치: $beforeManifestPath" }
    Assert-CleanupRoleServerMapping -Mapping (Get-ObjectPropertyValue $beforeManifest 'RoleServers') -Context '변경 전 manifest'
    $beforeSnapshots = @(Assert-CleanupManifestPackages -Archive $archive -Manifest $beforeManifest -Context '변경 전 manifest')
    if (@($beforeSnapshots | Where-Object {[string](Get-ObjectPropertyValue $_ 'Label' '') -eq 'ProgramData-BeforeCleanup'}).Count -ne 1) {
        throw "변경 전 manifest에 ProgramData-BeforeCleanup snapshot이 정확히 하나가 아닙니다: $beforeManifestPath"
    }

    $archiveOwned = @(Get-OwnedCngContainersFromCleanupArchive -Archive $archive | Sort-Object -Unique)
    $journalOwned = @((Get-ObjectPropertyValue $journal 'OwnedCngContainers' @()) | ForEach-Object {[string]$_} | Where-Object {-not [string]::IsNullOrWhiteSpace($_)} | Sort-Object -Unique)
    if ($archiveOwned.Count -eq 0 -or $journalOwned.Count -eq 0 -or (@(Compare-Object -ReferenceObject $archiveOwned -DifferenceObject $journalOwned -CaseSensitive).Count -ne 0)) {
        throw "변경 전 archived State와 Cleanup journal의 Launcher 소유 CNG 컨테이너가 일치하지 않습니다."
    }

    $phase900 = $script:State.Phases['900']
    if ([string](Get-ObjectPropertyValue $phase900 'Status' '') -ne 'Failed') { throw "현재 State의 Phase 900이 Failed가 아닙니다." }
    $stateLastError = [string](Get-ObjectPropertyValue $phase900 'LastError' '')
    if ($stateLastError -notmatch '(?i)IIS.+/pki.+가상 디렉터리') { throw "현재 State Phase 900 LastError가 journal의 IIS /pki 실패와 일치하지 않습니다." }

    $failureCandidates = @(Get-ChildItem -LiteralPath (Join-Path $script:Config.CleanupControlRoot 'Evidence') -Filter '*-ISSUING-Cleanup-Failed-v2347-*.json' -File -ErrorAction SilentlyContinue)
    $failureEvidence = $null
    foreach ($candidate in $failureCandidates) {
        try {
            $envelope = Get-Content -LiteralPath $candidate.FullName -Raw -Encoding UTF8 | ConvertFrom-Json
            if ([string](Get-ObjectPropertyValue $envelope 'ExecutionId' '') -cne $cleanupExecutionId) { continue }
            Assert-CleanupEvidenceEnvelopeIdentity -Envelope $envelope -ExpectedExecutionId $cleanupExecutionId -ExpectedRole $Role -Context 'Cleanup 실패 Evidence'
            $data = Get-ObjectPropertyValue $envelope 'Data'
            if ([string](Get-ObjectPropertyValue $data 'Archive' '') -ine $archive) { throw 'Cleanup 실패 Evidence Archive가 journal과 다릅니다.' }
            $evidenceError = [string](Get-ObjectPropertyValue $data 'Error' '')
            if ($evidenceError -cne $journalError) { throw 'Cleanup 실패 Evidence Error가 journal과 다릅니다.' }
            $failureEvidence = $candidate.FullName
            break
        } catch { Write-Log WARN "v2.3.47 Cleanup 실패 Evidence 제외: $($candidate.FullName): $($_.Exception.Message)" }
    }
    if ([string]::IsNullOrWhiteSpace($failureEvidence)) { throw "journal ExecutionId와 연결된 v2.3.47 Cleanup 실패 Evidence가 없습니다: $cleanupExecutionId" }

    $aclCandidates = @(Get-ChildItem -LiteralPath (Join-Path $script:Config.CleanupControlRoot 'Evidence') -Filter '*-ISSUING-OCSP-Template-Dacl-Restore-Verified-v2347-*.json' -File -ErrorAction SilentlyContinue)
    $aclEvidencePath = $null
    $aclEvidenceData = $null
    foreach ($candidate in $aclCandidates) {
        try {
            $envelope = Get-Content -LiteralPath $candidate.FullName -Raw -Encoding UTF8 | ConvertFrom-Json
            if ([string](Get-ObjectPropertyValue $envelope 'ExecutionId' '') -cne $cleanupExecutionId) { continue }
            Assert-CleanupEvidenceEnvelopeIdentity -Envelope $envelope -ExpectedExecutionId $cleanupExecutionId -ExpectedRole $Role -Context 'OCSP DACL 복원 Evidence'
            $data = Get-ObjectPropertyValue $envelope 'Data'
            $backupHash = [string](Get-ObjectPropertyValue $data 'BackupSemanticSHA256' '')
            $afterHash = [string](Get-ObjectPropertyValue $data 'AfterSemanticSHA256' '')
            if ($backupHash -notmatch '^[0-9A-Fa-f]{64}$' -or $afterHash -cne $backupHash) { throw 'OCSP DACL 복원 전/후 의미 해시가 일치하지 않습니다.' }
            if ([bool](Get-ObjectPropertyValue $data 'PublishedAfter' $false) -ne [bool](Get-ObjectPropertyValue $data 'PublishedBefore' $false)) { throw 'OCSP 템플릿 게시 상태 복원 Evidence가 일치하지 않습니다.' }
            $directoryServer = [string](Get-ObjectPropertyValue $data 'DirectoryServer' '')
            $templateDn = [string](Get-ObjectPropertyValue $data 'TemplateDn' '')
            if ([string]::IsNullOrWhiteSpace($directoryServer) -or [string]::IsNullOrWhiteSpace($templateDn)) { throw 'OCSP DACL 복원 Evidence의 DirectoryServer/TemplateDn이 없습니다.' }
            $currentAcl = Get-OcspTemplateDirectoryAcl -Server $directoryServer -DistinguishedName $templateDn
            $currentHash = Get-SddlSemanticHash -Sddl ([string]$currentAcl.Sddl)
            if ($currentHash -cne $backupHash) { throw '현재 OCSPResponseSigning 템플릿 DACL이 검증된 원본 백업과 다릅니다.' }
            $aclEvidencePath = $candidate.FullName
            $aclEvidenceData = $data
            break
        } catch { Write-Log WARN "v2.3.47 OCSP DACL 복원 Evidence 제외: $($candidate.FullName): $($_.Exception.Message)" }
    }
    if ([string]::IsNullOrWhiteSpace($aclEvidencePath)) { throw "journal ExecutionId와 연결되고 현재 DACL까지 일치하는 OCSP 템플릿 복원 Evidence가 없습니다: $cleanupExecutionId" }

    return [pscustomobject]@{
        JournalPath=$journalPath;Journal=$journal;CleanupExecutionId=$cleanupExecutionId;Archive=$archive;BeforeManifestPath=$beforeManifestPath
        OwnedCngContainers=$journalOwned;FailureEvidence=$failureEvidence;AclEvidencePath=$aclEvidencePath;AclEvidenceData=$aclEvidenceData
    }
}

function Get-V2349NestedRootRecoveryFailureEvidence {
    param(
        [Parameter(Mandatory=$true)][string]$CleanupExecutionId,
        [Parameter(Mandatory=$true)][string]$Archive
    )
    $evidenceRoot = Join-Path $script:Config.CleanupControlRoot 'Evidence'
    if (-not (Test-Path -LiteralPath $evidenceRoot -PathType Container)) { return $null }
    $candidates = @(Get-ChildItem -LiteralPath $evidenceRoot -Filter '*-ROOT-Root-Partial-Cleanup-Recovery-Failed-v2349-*.json' -File -ErrorAction SilentlyContinue | Sort-Object LastWriteTimeUtc -Descending)
    foreach ($candidate in $candidates) {
        try {
            $envelope = Get-Content -LiteralPath $candidate.FullName -Raw -Encoding UTF8 | ConvertFrom-Json
            if ([string](Get-ObjectPropertyValue $envelope 'ScriptVersion' '') -cne '2.3.49') { continue }
            $recoveryExecutionId = [string](Get-ObjectPropertyValue $envelope 'ExecutionId' '')
            if ($recoveryExecutionId -notmatch '^[0-9A-Fa-f]{32}$') { continue }
            Assert-CleanupEvidenceEnvelopeIdentity -Envelope $envelope -ExpectedExecutionId $recoveryExecutionId -ExpectedRole 'ROOT' -Context 'v2.3.49 ROOT 중첩 복구 실패 Evidence'
            $data = Get-ObjectPropertyValue $envelope 'Data'
            if ([string](Get-ObjectPropertyValue $data 'CleanupExecutionId' '') -cne $CleanupExecutionId) { continue }
            if ([string](Get-ObjectPropertyValue $data 'RecoveryExecutionId' '') -cne $recoveryExecutionId) { throw 'v2.3.49 중첩 복구 RecoveryExecutionId 불일치' }
            if ([string](Get-ObjectPropertyValue $data 'Archive' '') -ine $Archive) { throw 'v2.3.49 중첩 복구 Archive 불일치' }
            $errorText = [string](Get-ObjectPropertyValue $data 'Error' '')
            $stack = [string](Get-ObjectPropertyValue $data 'Stack' '')
            if ($errorText -notmatch '(?i)NTAuthCertificates' -or $errorText -notmatch '(?i)(해당\s*특성을\s*찾을\s*수\s*없|no\s+such\s+attribute|attribute.+(?:not found|does not exist|not present))') {
                throw 'v2.3.49 중첩 복구 Error가 검증된 NTAuth 빈 속성 패턴이 아닙니다.'
            }
            foreach ($requiredFunction in @('Remove-CaCertificateFromNtAuth','Remove-ExactAdPkiObjects','Invoke-V2348RootPartialCleanupRecovery')) {
                if ($stack -notmatch [regex]::Escape($requiredFunction)) { throw "v2.3.49 중첩 복구 stack에 $requiredFunction 함수가 없습니다." }
            }

            $preflightPath = [string](Get-ObjectPropertyValue $data 'PreflightEvidence' '')
            if ([string]::IsNullOrWhiteSpace($preflightPath) -or -not (Test-PathUnderRoot -Path $preflightPath -Root $evidenceRoot) -or -not (Test-Path -LiteralPath $preflightPath -PathType Leaf)) {
                throw 'v2.3.49 중첩 복구 사전검증 Evidence 경로가 유효하지 않습니다.'
            }
            $preflightEnvelope = Get-Content -LiteralPath $preflightPath -Raw -Encoding UTF8 | ConvertFrom-Json
            if ([string](Get-ObjectPropertyValue $preflightEnvelope 'ScriptVersion' '') -cne '2.3.49') { throw 'v2.3.49 중첩 복구 사전검증 ScriptVersion 불일치' }
            Assert-CleanupEvidenceEnvelopeIdentity -Envelope $preflightEnvelope -ExpectedExecutionId $recoveryExecutionId -ExpectedRole 'ROOT' -Context 'v2.3.49 ROOT 중첩 복구 사전검증 Evidence'
            $preflightData = Get-ObjectPropertyValue $preflightEnvelope 'Data'
            if ([string](Get-ObjectPropertyValue $preflightData 'CleanupExecutionId' '') -cne $CleanupExecutionId -or [string](Get-ObjectPropertyValue $preflightData 'Archive' '') -ine $Archive) {
                throw 'v2.3.49 중첩 복구 사전검증과 원본 Cleanup identity가 일치하지 않습니다.'
            }
            return [pscustomobject]@{
                FailureEvidence=$candidate.FullName;PreflightEvidence=$preflightPath;RecoveryExecutionId=$recoveryExecutionId
                Error=$errorText;Stack=$stack
            }
        } catch {
            Write-Log WARN "v2.3.49 ROOT 중첩 복구 실패 Evidence 제외: $($candidate.FullName): $($_.Exception.Message)"
        }
    }
    return $null
}

function Get-V2348RootPartialCleanupRecoveryContext {
    param([Parameter(Mandatory=$true)][ValidateSet('ROOT','ISSUING','MEMBER')][string]$Role)
    if ($Role -ne 'ROOT') { return $null }

    $journalPath = Get-CleanupJournalPath -Role $Role
    if (-not (Test-Path -LiteralPath $journalPath -PathType Leaf)) { return $null }
    $journal = Get-Content -LiteralPath $journalPath -Raw -Encoding UTF8 | ConvertFrom-Json
    if ([string](Get-ObjectPropertyValue $journal 'Stage' '') -ne 'Failed') { return $null }

    if ([string](Get-ObjectPropertyValue $journal 'ScriptVersion' '') -cne '2.3.48') {
        throw "Failed ROOT Cleanup journal이 있으나 v2.3.48 web.config 빈 backup 경로 복구 대상이 아닙니다. 파괴 작업을 자동 반복하지 않습니다: $journalPath"
    }
    if ([int](Get-ObjectPropertyValue $journal 'StateSchema' 0) -ne [int]$script:SchemaVersion) { throw "Cleanup journal State Schema 불일치: $journalPath" }
    if ([string](Get-ObjectPropertyValue $journal 'Site' '') -ine $script:Config.Site) { throw "Cleanup journal Site 불일치: $journalPath" }
    if ([string](Get-ObjectPropertyValue $journal 'DeploymentId' '') -ine $script:Config.DeploymentId) { throw "Cleanup journal DeploymentId 불일치: $journalPath" }
    if ([string](Get-ObjectPropertyValue $journal 'DomainFqdn' '') -ine $script:Config.DomainFqdn) { throw "Cleanup journal DomainFqdn 불일치: $journalPath" }
    if ([string](Get-ObjectPropertyValue $journal 'ConfigurationFingerprint' '') -cne $script:ConfigurationFingerprint) { throw "Cleanup journal configuration fingerprint 불일치: $journalPath" }
    if ([string](Get-ObjectPropertyValue $journal 'Role' '') -cne $Role -or [string](Get-ObjectPropertyValue $journal 'Host' '') -ine $hostName) { throw "Cleanup journal Role/Host 불일치: $journalPath" }
    Assert-CleanupRoleServerMapping -Mapping (Get-ObjectPropertyValue $journal 'RoleServers') -Context 'Cleanup journal'

    $cleanupExecutionId = [string](Get-ObjectPropertyValue $journal 'ExecutionId' '')
    if ($cleanupExecutionId -notmatch '^[0-9A-Fa-f]{32}$') { throw "Cleanup journal ExecutionId 형식이 올바르지 않습니다: $journalPath" }
    $journalError = [string](Get-ObjectPropertyValue $journal 'Error' '')
    if ($journalError -notmatch '(?i)LiteralPath' -or $journalError -notmatch '(?i)(빈\s*문자열|empty\s+string)') {
        throw "Failed ROOT Cleanup journal의 오류가 검증된 v2.3.48 빈 LiteralPath 패턴이 아닙니다. 파괴 작업을 자동 반복하지 않습니다: $journalError"
    }

    $archive = [string](Get-ObjectPropertyValue $journal 'Archive' '')
    if ([string]::IsNullOrWhiteSpace($archive) -or -not (Test-PathUnderRoot -Path $archive -Root $script:Config.ArchiveRoot) -or -not (Test-Path -LiteralPath $archive -PathType Container)) {
        throw "Cleanup journal Archive 경로가 유효한 ArchiveRoot 하위 폴더가 아닙니다: $archive"
    }
    $expectedArchiveToken = "-$Role-$hostName-$($cleanupExecutionId.Substring(0,8))-v2348"
    if ((Split-Path -Leaf $archive) -notlike "*$expectedArchiveToken") { throw "Cleanup journal Archive 이름과 ExecutionId/Role/Host가 연결되지 않습니다: $archive" }
    $afterManifestPath = Join-Path $archive 'manifest-after-cleanup.json'
    if (Test-Path -LiteralPath $afterManifestPath -PathType Leaf) {
        throw "v2.3.48 ROOT 부분 Cleanup 복구 전에 예상하지 않은 after-cleanup manifest가 있습니다. 자동 덮어쓰기하지 않습니다: $afterManifestPath"
    }

    $beforeManifestPath = Join-Path $archive 'manifest-before-cleanup.json'
    if (-not (Test-Path -LiteralPath $beforeManifestPath -PathType Leaf)) { throw "변경 전 Cleanup manifest가 없습니다: $beforeManifestPath" }
    $beforeManifest = Get-Content -LiteralPath $beforeManifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
    if ([string](Get-ObjectPropertyValue $beforeManifest 'Version' '') -cne '2.3.48') { throw "변경 전 manifest ScriptVersion 불일치: $beforeManifestPath" }
    if ([int](Get-ObjectPropertyValue $beforeManifest 'Schema' 0) -ne [int]$script:SchemaVersion) { throw "변경 전 manifest State Schema 불일치: $beforeManifestPath" }
    if ([string](Get-ObjectPropertyValue $beforeManifest 'ExecutionId' '') -cne $cleanupExecutionId) { throw "변경 전 manifest와 journal ExecutionId 불일치: $beforeManifestPath" }
    if ([string](Get-ObjectPropertyValue $beforeManifest 'Site' '') -ine $script:Config.Site -or [string](Get-ObjectPropertyValue $beforeManifest 'DeploymentId' '') -ine $script:Config.DeploymentId) { throw "변경 전 manifest Site/DeploymentId 불일치: $beforeManifestPath" }
    if ([string](Get-ObjectPropertyValue $beforeManifest 'DomainFqdn' '') -ine $script:Config.DomainFqdn -or [string](Get-ObjectPropertyValue $beforeManifest 'ConfigurationFingerprint' '') -cne $script:ConfigurationFingerprint) { throw "변경 전 manifest domain/fingerprint 불일치: $beforeManifestPath" }
    if ([string](Get-ObjectPropertyValue $beforeManifest 'Role' '') -cne $Role -or [string](Get-ObjectPropertyValue $beforeManifest 'Host' '') -ine $hostName) { throw "변경 전 manifest Role/Host 불일치: $beforeManifestPath" }
    if ([string](Get-ObjectPropertyValue $beforeManifest 'Format' '') -cne 'VerifiedDirectoryZip-v1') { throw "변경 전 manifest format 불일치: $beforeManifestPath" }
    Assert-CleanupRoleServerMapping -Mapping (Get-ObjectPropertyValue $beforeManifest 'RoleServers') -Context '변경 전 manifest'
    $beforeSnapshots = @(Assert-CleanupManifestPackages -Archive $archive -Manifest $beforeManifest -Context '변경 전 manifest')
    if (@($beforeSnapshots | Where-Object {[string](Get-ObjectPropertyValue $_ 'Label' '') -eq 'ProgramData-BeforeCleanup'}).Count -ne 1) {
        throw "변경 전 manifest에 ProgramData-BeforeCleanup snapshot이 정확히 하나가 아닙니다: $beforeManifestPath"
    }

    $archiveOwned = @(Get-OwnedCngContainersFromCleanupArchive -Archive $archive | Sort-Object -Unique)
    $journalOwned = @((Get-ObjectPropertyValue $journal 'OwnedCngContainers' @()) | ForEach-Object {[string]$_} | Where-Object {-not [string]::IsNullOrWhiteSpace($_)} | Sort-Object -Unique)
    $stateOwned = @($script:State.Resources | Where-Object {(Get-ObjectPropertyValue $_ 'Type') -eq 'CngKeyContainer'} | ForEach-Object {[string](Get-ObjectPropertyValue $_ 'Name' '')} | Where-Object {-not [string]::IsNullOrWhiteSpace($_)} | Sort-Object -Unique)
    if ($archiveOwned.Count -eq 0 -or $journalOwned.Count -eq 0 -or $stateOwned.Count -eq 0 -or
        @(Compare-Object -ReferenceObject $archiveOwned -DifferenceObject $journalOwned -CaseSensitive).Count -ne 0 -or
        @(Compare-Object -ReferenceObject $archiveOwned -DifferenceObject $stateOwned -CaseSensitive).Count -ne 0) {
        throw '변경 전 archived State, Cleanup journal, 현재 State의 Launcher 소유 CNG 컨테이너가 일치하지 않습니다.'
    }

    $webConfig = Join-Path $script:Config.WebPublishRoot 'web.config'
    $emptyBackupRecords = @($script:State.Resources | Where-Object {
        [string](Get-ObjectPropertyValue $_ 'Type' '') -eq 'PkiWebConfigModified' -and
        [string](Get-ObjectPropertyValue $_ 'Name' '') -ieq $webConfig -and
        [string]::IsNullOrWhiteSpace([string](Get-ObjectPropertyValue $_ 'Args' ''))
    })
    if ($emptyBackupRecords.Count -eq 0) { throw "현재 State에서 v2.3.48 오류를 유발한 빈 web.config backup 소유 기록을 찾지 못했습니다: $webConfig" }

    $phase900 = $script:State.Phases['900']
    $phaseStatus = [string](Get-ObjectPropertyValue $phase900 'Status' '')
    if ($phaseStatus -notin @('Failed','Completed')) { throw "현재 State의 Phase 900 상태가 복구 가능한 Failed/Completed가 아닙니다: $phaseStatus" }
    if ($phaseStatus -eq 'Failed') {
        $stateLastError = [string](Get-ObjectPropertyValue $phase900 'LastError' '')
        if ($stateLastError -cne $journalError) { throw '현재 State Phase 900 LastError가 Cleanup journal Error와 일치하지 않습니다.' }
    }

    $failureCandidates = @(Get-ChildItem -LiteralPath (Join-Path $script:Config.CleanupControlRoot 'Evidence') -Filter '*-ROOT-Cleanup-Failed-v2348-*.json' -File -ErrorAction SilentlyContinue)
    $failureEvidence = $null
    $failureStack = ''
    foreach ($candidate in $failureCandidates) {
        try {
            $envelope = Get-Content -LiteralPath $candidate.FullName -Raw -Encoding UTF8 | ConvertFrom-Json
            if ([string](Get-ObjectPropertyValue $envelope 'ExecutionId' '') -cne $cleanupExecutionId) { continue }
            Assert-CleanupEvidenceEnvelopeIdentity -Envelope $envelope -ExpectedExecutionId $cleanupExecutionId -ExpectedRole $Role -Context 'ROOT Cleanup 실패 Evidence'
            $data = Get-ObjectPropertyValue $envelope 'Data'
            if ([string](Get-ObjectPropertyValue $data 'Archive' '') -ine $archive) { throw 'ROOT Cleanup 실패 Evidence Archive가 journal과 다릅니다.' }
            if ([string](Get-ObjectPropertyValue $data 'Error' '') -cne $journalError) { throw 'ROOT Cleanup 실패 Evidence Error가 journal과 다릅니다.' }
            $stack = [string](Get-ObjectPropertyValue $data 'Stack' '')
            if ($stack -notmatch '(?i)Remove-LauncherWebPublication' -or $stack -notmatch '(?i)Invoke-Cleanup') { throw 'ROOT Cleanup 실패 Evidence stack이 예상 함수 경로와 다릅니다.' }
            $failureEvidence = $candidate.FullName
            $failureStack = $stack
            break
        } catch { Write-Log WARN "v2.3.48 ROOT Cleanup 실패 Evidence 제외: $($candidate.FullName): $($_.Exception.Message)" }
    }
    if ([string]::IsNullOrWhiteSpace($failureEvidence)) { throw "journal ExecutionId와 연결된 v2.3.48 ROOT Cleanup 실패 Evidence가 없습니다: $cleanupExecutionId" }

    $expectedCa = $script:Config.RootCAName
    $expectedCaThumbprint = Resolve-RootCleanupTargetThumbprint -Archive $archive -CaName $expectedCa
    $activeCa = Get-CaConfigurationName
    if ($activeCa) {
        if ($activeCa -eq $expectedCa) { throw "v2.3.48 ROOT 부분 Cleanup 전제와 달리 대상 Root CA가 아직 활성 상태입니다. 자동 제거를 반복하지 않습니다: $activeCa" }
        throw "안전 중단: 다른 CA가 활성 상태입니다. actual=$activeCa; expected removed=$expectedCa"
    }
    $targetRegistry = "HKLM:\SYSTEM\CurrentControlSet\Services\CertSvc\Configuration\$expectedCa"
    if (Test-Path -LiteralPath $targetRegistry) { throw "v2.3.48 ROOT 부분 Cleanup 전제와 달리 대상 CA 레지스트리 구성이 남아 있습니다: $targetRegistry" }

    # If v2.3.49 already removed the exact AD PKI objects and the target NTAuth value before the
    # empty-attribute exception, verify that nested recovery evidence and do not repeat those writes.
    $nestedRecovery = Get-V2349NestedRootRecoveryFailureEvidence -CleanupExecutionId $cleanupExecutionId -Archive $archive
    $adPkiAndNtAuthAlreadyRemoved = $false
    $ntAuthDirectoryVerification = @()
    if ($null -ne $nestedRecovery) {
        $remainingObjects = @(Get-ExactAdPkiObjects -CaName $expectedCa)
        if ($remainingObjects.Count -gt 0) { throw "v2.3.49 중첩 복구 Evidence와 달리 대상 AD PKI 객체가 남아 있습니다: $($remainingObjects.Count)" }
        $ntAuthDirectoryVerification = @(Assert-NtAuthTargetAbsentAcrossDirectoryServers -ExpectedThumbprint $expectedCaThumbprint -CaName $expectedCa -DirectoryServers @($script:Config.RootHost,$script:Config.IssuingHost))
        $adPkiAndNtAuthAlreadyRemoved = $true
    }

    return [pscustomobject]@{
        JournalPath=$journalPath;Journal=$journal;CleanupExecutionId=$cleanupExecutionId;Archive=$archive;BeforeManifestPath=$beforeManifestPath
        OwnedCngContainers=$journalOwned;FailureEvidence=$failureEvidence;FailureStack=$failureStack;WebConfig=$webConfig;OriginalError=$journalError
        AdPkiAndNtAuthAlreadyRemoved=$adPkiAndNtAuthAlreadyRemoved;ExpectedCaThumbprint=$expectedCaThumbprint
        NtAuthDirectoryVerification=@($ntAuthDirectoryVerification)
        PreviousRecoveryFailureEvidence=$(if ($null -ne $nestedRecovery) {$nestedRecovery.FailureEvidence} else {''})
        PreviousRecoveryPreflightEvidence=$(if ($null -ne $nestedRecovery) {$nestedRecovery.PreflightEvidence} else {''})
        PreviousRecoveryExecutionId=$(if ($null -ne $nestedRecovery) {$nestedRecovery.RecoveryExecutionId} else {''})
    }
}

function Write-PartialCleanupRecoveryAfterManifest {
    param(
        [Parameter(Mandatory=$true)][string]$Archive,
        [Parameter(Mandatory=$true)][string]$Role,
        [Parameter(Mandatory=$true)][string]$CleanupExecutionId,
        [Parameter(Mandatory=$true)][string]$RecoveryEvidence,
        [Parameter(Mandatory=$true)][object[]]$Snapshots,
        [Parameter(Mandatory=$true)][string]$CompletionSource
    )
    $manifest = Get-ArchiveIdentityFields -Role $Role
    $manifest.Version = $script:Version
    $manifest.ExecutionId = $CleanupExecutionId
    $manifest.RecoveryExecutionId = $script:ExecutionId
    $manifest.RecoveryEvidence = $RecoveryEvidence
    $manifest.CompletionSource = $CompletionSource
    $manifest.CreatedUtc = (Get-Date).ToUniversalTime().ToString('o')
    $manifest.Format = 'VerifiedDirectoryZip-v1'
    $manifest.Snapshots = @($Snapshots)
    $manifest.Files = @($Snapshots | ForEach-Object {
        $packageName = $_.Package
        foreach ($entry in @($_.Entries)) {
            [pscustomobject]@{Package=$packageName;RelativePath=$entry.RelativePath;Length=$entry.Length;SHA256=$entry.SHA256}
        }
    })
    $manifestPath = Join-Path $Archive 'manifest-after-cleanup.json'
    if (Test-Path -LiteralPath $manifestPath) { throw "기존 after-cleanup manifest를 덮어쓰지 않습니다: $manifestPath" }
    $temp = "$manifestPath.$($script:ExecutionId).tmp"
    [IO.File]::WriteAllText($temp,($manifest | ConvertTo-Json -Depth 12),(New-Object Text.UTF8Encoding($true)))
    Move-Item -LiteralPath $temp -Destination $manifestPath -ErrorAction Stop
    [void](Test-RecoverableCleanupArchive -Archive $Archive -Role $Role)
    return $manifestPath
}

function Invoke-V2347PartialCleanupReceiptRecovery {
    param([Parameter(Mandatory=$true)][ValidateSet('ROOT','ISSUING','MEMBER')][string]$Role)
    $context = Get-V2347PartialCleanupRecoveryContext -Role $Role
    if ($null -eq $context) { return $false }

    $failures = @(Test-CleanupPostconditions -Role $Role -OwnedCngContainers $context.OwnedCngContainers -RequireFeaturesRemoved)
    if ($failures.Count -gt 0) {
        throw "v2.3.47 부분 Cleanup 증적은 검증했지만 현재 사후 조건이 실패했습니다. 기존 CA/OCSP/CNG 삭제는 반복하지 않습니다: $($failures -join '; ')"
    }
    $pending = @(Get-PendingRebootReasons)
    $recoveryEvidence = Write-CleanupControlEvidence -Role $Role -Name 'Partial-Cleanup-Recovery-Preflight-v2354' -Data ([ordered]@{
        CompletionSource='RecoveredV2347IisPkiPostReboot';CleanupExecutionId=$context.CleanupExecutionId;RecoveryExecutionId=$script:ExecutionId
        Journal=$context.JournalPath;Archive=$context.Archive;BeforeManifest=$context.BeforeManifestPath;FailureEvidence=$context.FailureEvidence
        OcspTemplateAclRestoreEvidence=$context.AclEvidencePath;OwnedCngContainers=@($context.OwnedCngContainers)
        Verification='Journal + before archive package SHA-256 + failure evidence + OCSP DACL evidence/live DACL + live postconditions + removed Windows features'
        PendingRebootReasons=$pending
    })

    $phaseEvidence = Write-PhaseEvidenceFile -PhaseId '900' -Name 'Partial-Cleanup-Recovery-v2354' -Data ([ordered]@{
        Role=$Role;Postconditions='PASS';DestructiveRepeat=$false;Archive=$context.Archive;CleanupExecutionId=$context.CleanupExecutionId
        RecoveryExecutionId=$script:ExecutionId;RecoveryControlEvidence=$recoveryEvidence;PendingRebootReasons=$pending
    })
    Complete-CleanupPhaseStateForResume -ResultText "PartialCleanupRecoveryEvidence=$phaseEvidence; ControlEvidence=$recoveryEvidence"

    $script:LogFile = $null
    $snapshots = New-Object System.Collections.Generic.List[object]
    $packageSuffix = $script:ExecutionId.Substring(0,8)
    if (Test-Path -LiteralPath $script:Config.ProgramDataRoot) {
        $snapshots.Add((New-VerifiedDirectoryZipArchive -Source $script:Config.ProgramDataRoot -Destination (Join-Path $context.Archive ("PD-after-recovery-{0}.zip" -f $packageSuffix)) -Label 'ProgramData-AfterCleanup-Recovered'))
    }
    if (Test-Path -LiteralPath $script:Config.WorkRoot) {
        $snapshots.Add((New-VerifiedDirectoryZipArchive -Source $script:Config.WorkRoot -Destination (Join-Path $context.Archive ("WR-retired-recovery-{0}.zip" -f $packageSuffix)) -Label 'WorkRoot-Retired-Recovered'))
    }
    $afterManifest = Write-PartialCleanupRecoveryAfterManifest -Archive $context.Archive -Role $Role -CleanupExecutionId $context.CleanupExecutionId -RecoveryEvidence $recoveryEvidence -Snapshots $snapshots.ToArray() -CompletionSource 'RecoveredV2347IisPkiPostReboot'
    [void](Save-CleanupJournal -Role $Role -Stage 'PartialRecoveryAfterArchiveVerified' -Archive $context.Archive -OwnedCngContainers $context.OwnedCngContainers -RecoverySourceExecutionId $context.CleanupExecutionId -RecoveryEvidence $recoveryEvidence)

    Remove-CleanupSourceTreeSafe -Path $script:Config.ProgramDataRoot
    Remove-CleanupSourceTreeSafe -Path $script:Config.WorkRoot
    [void](Save-CleanupJournal -Role $Role -Stage 'PartialRecoverySourcesRetired' -Archive $context.Archive -OwnedCngContainers $context.OwnedCngContainers -RecoverySourceExecutionId $context.CleanupExecutionId -RecoveryEvidence $recoveryEvidence)

    $receiptPath = Save-CleanupReceipt -Role $Role -Archive $context.Archive -OwnedCngContainers $context.OwnedCngContainers -RebuildReady:($pending.Count -eq 0) -PendingRebootReasons $pending -OcspTemplateAclRestore ([ordered]@{RecoveredFrom=$context.AclEvidencePath;Verified=$true}) -CompletionSource 'RecoveredV2347IisPkiPostReboot' -CleanupExecutionId $context.CleanupExecutionId -RecoveryExecutionId $script:ExecutionId -RecoveryEvidence $recoveryEvidence
    [void](Save-CleanupJournal -Role $Role -Stage 'RecoveredComplete' -Archive $context.Archive -OwnedCngContainers $context.OwnedCngContainers -RecoverySourceExecutionId $context.CleanupExecutionId -RecoveryEvidence $recoveryEvidence)
    $script:CleanupCompleted = $true
    Write-Host "[PASS] v2.3.47 부분 Cleanup의 journal/archive/실패 Evidence/OCSP DACL/현재 사후 조건을 검증하고 영수증을 복구했습니다." -ForegroundColor Green
    Write-Host "[PASS] 기존 CA/OCSP/CNG 삭제는 반복하지 않았습니다. after-manifest=$afterManifest" -ForegroundColor Green
    Write-Host "[PASS] Cleanup 순서 영수증: $receiptPath" -ForegroundColor Green
    if ($pending.Count -gt 0) { Write-Host "[WARN] 재부팅 대기 신호가 남아 있습니다. 재부팅 후 -Mode CleanupAudit 필요: $($pending -join '; ')" -ForegroundColor Yellow }
    return $true
}

function Invoke-V2348RootPartialCleanupRecovery {
    param([Parameter(Mandatory=$true)][ValidateSet('ROOT','ISSUING','MEMBER')][string]$Role)
    $context = Get-V2348RootPartialCleanupRecoveryContext -Role $Role
    if ($null -eq $context) { return $false }

    $completionSource = 'RecoveredV2348OrV2349RootCleanupV2353'
    $preflightEvidence = Write-CleanupControlEvidence -Role $Role -Name 'Root-Partial-Cleanup-Recovery-Preflight-v2354' -Data ([ordered]@{
        CompletionSource=$completionSource;CleanupExecutionId=$context.CleanupExecutionId;RecoveryExecutionId=$script:ExecutionId
        Journal=$context.JournalPath;Archive=$context.Archive;BeforeManifest=$context.BeforeManifestPath;FailureEvidence=$context.FailureEvidence
        OriginalError=$context.OriginalError;VerifiedFailureFunctions=@('Remove-LauncherWebPublication','Invoke-Cleanup')
        WebConfig=$context.WebConfig;EmptyBackupRecordVerified=$true;RootCaConfigurationRemoved=$true;OwnedCngContainers=@($context.OwnedCngContainers)
        PreviousRecoveryFailureEvidence=$context.PreviousRecoveryFailureEvidence;PreviousRecoveryPreflightEvidence=$context.PreviousRecoveryPreflightEvidence
        PreviousRecoveryExecutionId=$context.PreviousRecoveryExecutionId;AdPkiAndNtAuthAlreadyRemoved=[bool]$context.AdPkiAndNtAuthAlreadyRemoved
        ExpectedCaThumbprint=$context.ExpectedCaThumbprint;NtAuthDirectoryVerification=@($context.NtAuthDirectoryVerification)
        Verification='Journal + before archive package SHA-256 + original failure evidence/stack + archived/current exact CA thumbprint ownership + optional v2.3.49 nested failure/preflight evidence + exact-thumbprint NTAuth state on ROOT/ISSUING DCs + removed Root CA configuration'
    })

    try {
        # The target CA is already removed. Resume only the exact remaining idempotent work.
        Remove-LauncherWebPublication -CaName $script:Config.RootCAName -TaskSuffix 'Root'
        if ([bool]$context.AdPkiAndNtAuthAlreadyRemoved) {
            Write-Log PASS 'v2.3.49 Evidence와 현재 AD 상태가 일치하므로 AD PKI/NTAuth 삭제를 반복하지 않습니다.'
        } else {
            Remove-ExactAdPkiObjects -CaName $script:Config.RootCAName -CaHost $hostName -ExpectedThumbprint $context.ExpectedCaThumbprint -DirectoryServer $hostName
        }
        Remove-DemoCertificatesForRole -Role $Role
        foreach ($containerName in $context.OwnedCngContainers) { Remove-CngMachineKeyExact -Name $containerName | Out-Null }

        $restartSignals = New-Object System.Collections.Generic.List[string]
        Import-Module ServerManager -ErrorAction Stop
        $caFeatureResult = Remove-WindowsFeature ADCS-Cert-Authority -ErrorAction SilentlyContinue
        if ($null -ne $caFeatureResult -and $caFeatureResult.RestartNeeded -and [string]$caFeatureResult.RestartNeeded -ne 'No') { $restartSignals.Add('Remove ADCS-Cert-Authority') }

        Remove-RootDirectoryPolicyAndDnsObjectsExact

        $ownedFeatures = @($script:State.Resources | Where-Object {(Get-ObjectPropertyValue $_ 'Type') -eq 'WindowsFeatureInstalledByLauncher'} | ForEach-Object {[string](Get-ObjectPropertyValue $_ 'Name' '')} | Where-Object {-not [string]::IsNullOrWhiteSpace($_)} | Select-Object -Unique)
        foreach ($featureName in $ownedFeatures) {
            $feature = Get-WindowsFeature -Name $featureName -ErrorAction SilentlyContinue
            if ($feature -and $feature.Installed) {
                $result = Remove-WindowsFeature -Name $featureName -ErrorAction Stop
                if ($null -ne $result -and $result.RestartNeeded -and [string]$result.RestartNeeded -ne 'No') { $restartSignals.Add("Remove $featureName") }
                Write-Log PASS "Launcher 설치 Windows 기능 제거: $featureName"
            }
        }

        $postFailures = @(Test-CleanupPostconditions -Role $Role -OwnedCngContainers $context.OwnedCngContainers)
        if ($postFailures.Count -gt 0) { throw "ROOT 부분 Cleanup 복구 사후 검증 실패: $($postFailures -join '; ')" }
        $pending = @(@($restartSignals.ToArray()) + @(Get-PendingRebootReasons) | Select-Object -Unique)
        $recoveryEvidence = Write-CleanupControlEvidence -Role $Role -Name 'Root-Partial-Cleanup-Recovery-Verified-v2354' -Data ([ordered]@{
            CompletionSource=$completionSource;CleanupExecutionId=$context.CleanupExecutionId;RecoveryExecutionId=$script:ExecutionId
            PreflightEvidence=$preflightEvidence;Archive=$context.Archive;DestructiveCaRemovalRepeated=$false;RemainingPostconditions='PASS'
            AdPkiAndNtAuthRemovalRepeated=(-not [bool]$context.AdPkiAndNtAuthAlreadyRemoved)
            ExpectedCaThumbprint=$context.ExpectedCaThumbprint;NtAuthDirectoryVerification=@($context.NtAuthDirectoryVerification)
            PreviousRecoveryFailureEvidence=$context.PreviousRecoveryFailureEvidence
            CompletedScopes=@('WebPublication','AdPkiAndNtAuth','CertificatesAndPrivateKeys','OwnedCng','WindowsFeatures','MemberLocation','Gpo','Ou','Dns')
            PendingRebootReasons=$pending
        })
        $phaseEvidence = Write-PhaseEvidenceFile -PhaseId '900' -Name 'Root-Partial-Cleanup-Recovery-v2354' -Data ([ordered]@{
            Role=$Role;Postconditions='PASS';DestructiveCaRemovalRepeated=$false;Archive=$context.Archive;CleanupExecutionId=$context.CleanupExecutionId
            RecoveryExecutionId=$script:ExecutionId;RecoveryControlEvidence=$recoveryEvidence;PendingRebootReasons=$pending
        })
        Complete-CleanupPhaseStateForResume -ResultText "PartialCleanupRecoveryEvidence=$phaseEvidence; ControlEvidence=$recoveryEvidence"

        $script:LogFile = $null
        $snapshots = New-Object System.Collections.Generic.List[object]
        $packageSuffix = $script:ExecutionId.Substring(0,8)
        if (Test-Path -LiteralPath $script:Config.ProgramDataRoot -PathType Container) {
            $snapshots.Add((New-VerifiedDirectoryZipArchive -Source $script:Config.ProgramDataRoot -Destination (Join-Path $context.Archive ("PD-after-root-recovery-{0}.zip" -f $packageSuffix)) -Label 'ProgramData-AfterCleanup-RootRecovered'))
        }
        if (Test-Path -LiteralPath $script:Config.WorkRoot -PathType Container) {
            $snapshots.Add((New-VerifiedDirectoryZipArchive -Source $script:Config.WorkRoot -Destination (Join-Path $context.Archive ("WR-retired-root-recovery-{0}.zip" -f $packageSuffix)) -Label 'WorkRoot-Retired-RootRecovered'))
        }
        $afterManifest = Write-PartialCleanupRecoveryAfterManifest -Archive $context.Archive -Role $Role -CleanupExecutionId $context.CleanupExecutionId -RecoveryEvidence $recoveryEvidence -Snapshots $snapshots.ToArray() -CompletionSource $completionSource
        [void](Save-CleanupJournal -Role $Role -Stage 'RootPartialRecoveryAfterArchiveVerified' -Archive $context.Archive -OwnedCngContainers $context.OwnedCngContainers -RecoverySourceExecutionId $context.CleanupExecutionId -RecoveryEvidence $recoveryEvidence)

        Remove-CleanupSourceTreeSafe -Path $script:Config.ProgramDataRoot
        Remove-CleanupSourceTreeSafe -Path $script:Config.WorkRoot
        [void](Save-CleanupJournal -Role $Role -Stage 'RootPartialRecoverySourcesRetired' -Archive $context.Archive -OwnedCngContainers $context.OwnedCngContainers -RecoverySourceExecutionId $context.CleanupExecutionId -RecoveryEvidence $recoveryEvidence)

        $receiptPath = Save-CleanupReceipt -Role $Role -Archive $context.Archive -OwnedCngContainers $context.OwnedCngContainers -RebuildReady:($pending.Count -eq 0) -PendingRebootReasons $pending -CompletionSource $completionSource -CleanupExecutionId $context.CleanupExecutionId -RecoveryExecutionId $script:ExecutionId -RecoveryEvidence $recoveryEvidence
        [void](Save-CleanupJournal -Role $Role -Stage 'RecoveredComplete' -Archive $context.Archive -OwnedCngContainers $context.OwnedCngContainers -RecoverySourceExecutionId $context.CleanupExecutionId -RecoveryEvidence $recoveryEvidence)
        $script:CleanupCompleted = $true
        Write-Host '[PASS] v2.3.48 원본 ROOT Cleanup과 v2.3.49 중첩 복구 증적(있는 경우), 소유 기록 및 현재 AD 상태를 검증했습니다.' -ForegroundColor Green
        Write-Host "[PASS] 이미 완료된 Root CA 제거와 검증된 AD PKI/NTAuth 삭제는 반복하지 않고 나머지 ROOT Cleanup을 완료했습니다. after-manifest=$afterManifest" -ForegroundColor Green
        Write-Host "[PASS] Cleanup 순서 영수증: $receiptPath" -ForegroundColor Green
        if ($pending.Count -gt 0) { Write-Host "[WARN] 재부팅 후 -Mode CleanupAudit 필요: $($pending -join '; ')" -ForegroundColor Yellow }
        return $true
    } catch {
        $recoveryMessage = $_.Exception.Message
        $recoveryStack = $_.ScriptStackTrace
        try {
            [void](Write-CleanupControlEvidence -Role $Role -Name 'Root-Partial-Cleanup-Recovery-Failed-v2354' -Data ([ordered]@{
                CompletionSource=$completionSource;CleanupExecutionId=$context.CleanupExecutionId;RecoveryExecutionId=$script:ExecutionId
                PreflightEvidence=$preflightEvidence;Archive=$context.Archive;Error=$recoveryMessage;Stack=$recoveryStack
            }))
        } catch { Write-Log FAIL "ROOT 부분 Cleanup 복구 실패 증적 기록 중 추가 오류: $($_.Exception.Message)" }
        throw
    }
}

function Complete-CleanupPhaseStateForResume {
    param([Parameter(Mandatory=$true)][string]$ResultText)
    $record = $script:State.Phases['900']
    if ($record.Status -eq 'Completed') {
        Set-PhaseState -PhaseId '900' -Status 'Completed' -UIStatus 'N/A' -ResultText $ResultText
        return
    }
    $allowRestart = $record.Status -in @('Completed','Failed','Interrupted')
    Set-PhaseState -PhaseId '900' -Status 'Running' -UIStatus 'N/A' -IncrementAttempt -AllowRestart:$allowRestart
    Set-PhaseState -PhaseId '900' -Status 'Completed' -UIStatus 'N/A' -ResultText $ResultText
}

function Resume-CleanupWithoutDestructiveRepeat {
    param([Parameter(Mandatory=$true)][ValidateSet('ROOT','ISSUING','MEMBER')][string]$Role)
    $receiptPath = Get-CleanupReceiptPath -Role $Role
    if (Test-Path -LiteralPath $receiptPath -PathType Leaf) {
        $receipt = Get-CleanupReceipt -Path $receiptPath -ExpectedRole $Role -ExpectedHost $hostName
        $owned = @((Get-ObjectPropertyValue $receipt 'OwnedCngContainers' @()) | ForEach-Object {[string]$_})
        $cleanupArchive = [string](Get-ObjectPropertyValue $receipt 'Archive' '')
        $failures = @(Test-CleanupPostconditions -Role $Role -OwnedCngContainers $owned -CleanupArchive $cleanupArchive)
        if ($failures.Count -gt 0) { throw "기존 Cleanup 영수증은 있으나 사후 조건이 실패했습니다. 삭제를 반복하지 않습니다: $($failures -join '; ')" }
        $script:CleanupCompleted = $true
        Write-Host "[PASS] 기존 Cleanup 완료 영수증과 현재 사후 조건을 확인했습니다. 삭제 작업을 반복하지 않습니다: $receiptPath" -ForegroundColor Green
        return $true
    }

    $candidate = Find-RecoverableCleanupArchive -Role $Role
    if ($null -eq $candidate) { return $false }
    $owned = @($candidate.OwnedCngContainers)
    $failures = @(Test-CleanupPostconditions -Role $Role -OwnedCngContainers $owned -CleanupArchive $candidate.Archive)
    if ($failures.Count -gt 0) {
        throw "검증된 after-cleanup archive는 있으나 현재 사후 조건이 실패했습니다. 파괴 작업을 자동 반복하지 않습니다: archive=$($candidate.Archive); failures=$($failures -join '; ')"
    }
    $pending = @(Get-PendingRebootReasons)
    $evidence = Write-CleanupControlEvidence -Role $Role -Name 'Recovered-Completed-Cleanup' -Data ([ordered]@{
        Archive=$candidate.Archive;Recovery='Verified manifest-after-cleanup + package SHA-256 + live postconditions + source retirement';OwnedCngContainers=$owned;PendingRebootReasons=$pending
    })
    try { Complete-CleanupPhaseStateForResume -ResultText "RecoveredCleanupEvidence=$evidence; Archive=$($candidate.Archive)" }
    catch { Write-Log WARN "검증된 after-cleanup archive 복구 중 Phase 900 기록을 갱신하지 못했습니다: $($_.Exception.Message)" }
    $script:LogFile = $null
    Remove-CleanupSourceTreeSafe -Path $script:Config.ProgramDataRoot
    Remove-CleanupSourceTreeSafe -Path $script:Config.WorkRoot
    [void](Save-CleanupJournal -Role $Role -Stage 'RecoveredSourcesRetired' -Archive $candidate.Archive -OwnedCngContainers $owned)
    $receiptPath = Save-CleanupReceipt -Role $Role -Archive $candidate.Archive -OwnedCngContainers $owned -RebuildReady:($pending.Count -eq 0) -PendingRebootReasons $pending -CompletionSource 'RecoveredFromVerifiedAfterArchive'
    [void](Save-CleanupJournal -Role $Role -Stage 'RecoveredComplete' -Archive $candidate.Archive -OwnedCngContainers $owned)
    $script:CleanupCompleted = $true
    Write-Host "[PASS] 검증된 기존 Cleanup archive와 현재 사후 조건으로 영수증을 복구했습니다. 삭제 작업은 반복하지 않았습니다: $receiptPath" -ForegroundColor Green
    if ($pending.Count -gt 0) { Write-Host "[WARN] 재부팅 후 -Mode CleanupAudit 필요: $($pending -join '; ')" -ForegroundColor Yellow }
    return $true
}

function Invoke-CleanupAudit {
    if (-not (Test-IsAdministrator)) { throw 'CleanupAudit는 관리자 권한 PowerShell이 필요합니다.' }
    $role = Get-HostRole
    if ($role -eq 'UNKNOWN') { throw '정의되지 않은 서버에서는 CleanupAudit를 실행하지 않습니다.' }
    $path = Get-CleanupReceiptPath -Role $role
    $receipt = Get-CleanupReceipt -Path $path -ExpectedRole $role -ExpectedHost $hostName
    $ownedKeys = @((Get-ObjectPropertyValue $receipt 'OwnedCngContainers' -Default @()) | ForEach-Object {[string]$_})
    $cleanupArchive = [string](Get-ObjectPropertyValue $receipt 'Archive' '')
    $failures = @(Test-CleanupPostconditions -Role $role -OwnedCngContainers $ownedKeys -RequireFeaturesRemoved -CleanupArchive $cleanupArchive)
    if ($failures.Count -gt 0) { throw "CleanupAudit 사후 검증 실패: $($failures -join '; ')" }
    $pending = @(Get-PendingRebootReasons)
    $receipt.Postconditions = 'PASS'
    $receipt.PendingRebootReasons = @($pending)
    $receipt.RebuildReady = ($pending.Count -eq 0)
    $receipt.LastAuditUtc = (Get-Date).ToUniversalTime().ToString('o')
    $temp = "$path.$($script:ExecutionId).tmp"
    [IO.File]::WriteAllText($temp,($receipt | ConvertTo-Json -Depth 12),(New-Object Text.UTF8Encoding($true)))
    Move-Item -LiteralPath $temp -Destination $path -Force
    if ($pending.Count -gt 0) { throw "Cleanup 객체 검증은 PASS이지만 재부팅 대기 상태가 남아 있습니다: $($pending -join '; ')" }
    Write-Host "[PASS] CleanupAudit 완료. 이 서버에서 Phase 00 재실행 가능: $path" -ForegroundColor Green
}

function Invoke-Cleanup {
    <#
      v2.3.54 Cleanup 안전 원칙:
        1) MEMBER -> ISSUING -> ROOT 순서를 원격 영수증으로 강제합니다.
        2) 현재 역할과 정확히 일치하는 토큰이 필요합니다.
        3) 변경 전에 State/Evidence/Logs/Recovery/WorkRoot 전체를 별도 archive에 복사하고 해시 manifest를 생성합니다.
        4) OCSP 템플릿 DACL과 게시 전 상태를 원복한 뒤 정확한 해지 구성/Signing 인증서를 제거합니다.
        5) 실패 시 State/WorkRoot를 보존하고, 성공 후에도 receipt와 archive는 ProgramDataRoot 밖에 보존합니다.
        6) 재부팅 후 CleanupAudit PASS 전에는 Phase 00 재구축을 허용하지 않습니다.
    #>
    if (-not (Test-IsAdministrator)) { throw 'Cleanup은 관리자 권한 PowerShell이 필요합니다.' }
    $role = Get-HostRole
    if ($role -eq 'UNKNOWN') { throw '정의되지 않은 서버에서는 Cleanup을 실행하지 않습니다.' }
    $required = "DELETE-CONTOSO-PKI-$($script:Config.Site.ToUpperInvariant())-$role"
    $provided = $CleanupToken
    Write-Host "Cleanup role=$role; 정확한 데모 이름/경로와 State 소유 기록만 제거합니다." -ForegroundColor Red
    Write-Host '강제 순서: MEMBER -> ISSUING -> ROOT (서버 간 Cleanup 영수증 검증)' -ForegroundColor Yellow
    if ([string]::IsNullOrWhiteSpace($provided)) { $provided = Read-Host "계속하려면 정확히 입력: $required" }
    if ($provided -cne $required) { throw "Cleanup token 불일치. 필요한 값: $required" }
    Assert-CleanupOrder -Role $role
    if (Resume-CleanupWithoutDestructiveRepeat -Role $role) { return }
    if (Invoke-V2347PartialCleanupReceiptRecovery -Role $role) { return }
    if (Invoke-V2348RootPartialCleanupRecovery -Role $role) { return }

    New-RecoverySnapshot -Reason 'Before-Phase-900-v2355' | Out-Null
    $archive = New-CleanupArchive -Role $role
    $ownedCngContainers = @($script:State.Resources | Where-Object {(Get-ObjectPropertyValue $_ 'Type') -eq 'CngKeyContainer'} | ForEach-Object {[string](Get-ObjectPropertyValue $_ 'Name')} | Select-Object -Unique)
    [void](Save-CleanupJournal -Role $role -Stage 'ArchiveVerified' -Archive $archive -OwnedCngContainers $ownedCngContainers)
    $record = $script:State.Phases['900']
    $allowRestart = $record.Status -in @('Completed','Failed','Interrupted')
    Set-PhaseState -PhaseId '900' -Status 'Running' -UIStatus 'N/A' -IncrementAttempt -AllowRestart:$allowRestart
    $aclRestore = $null
    $restartSignals = New-Object System.Collections.Generic.List[string]

    try {
        foreach ($resource in @($script:State.Resources)) {
            $type = [string](Get-ObjectPropertyValue $resource 'Type')
            $name = [string](Get-ObjectPropertyValue $resource 'Name')
            if ($type -eq 'ScheduledTask' -and (Get-Command Get-ScheduledTask -ErrorAction SilentlyContinue) -and (Get-ScheduledTask -TaskName $name -ErrorAction SilentlyContinue)) {
                Unregister-ScheduledTask -TaskName $name -Confirm:$false -ErrorAction Stop
            }
        }

        if ($role -eq 'MEMBER') {
            if (Get-Module -ListAvailable WebAdministration) {
                Import-Module WebAdministration
                if (Test-Path "IIS:\Sites\$($script:Config.WebSiteName)") { Remove-Website -Name $script:Config.WebSiteName }
                $sslPath = "IIS:\SslBindings\0.0.0.0!443!$($script:Config.MemberWebFqdn)"
                if (Test-Path $sslPath) { Remove-Item $sslPath -Force }
            }
            Remove-DemoCertificatesForRole -Role $role
            if (Test-Path -LiteralPath $script:Config.WebSiteRoot) { Remove-Item -LiteralPath $script:Config.WebSiteRoot -Recurse -Force -ErrorAction Stop }
        }

        if ($role -eq 'ISSUING') {
            $aclRestore = Restore-OcspTemplateAclAndPublication
            Remove-OcspRevocationConfigurationExact
            Remove-OcspSigningAndDisposableCertificates
        }

        if ($role -in @('ROOT','ISSUING')) {
            $expected = if ($role -eq 'ROOT') {$script:Config.RootCAName} else {$script:Config.IssuingCAName}
            $suffix = if ($role -eq 'ROOT') {'Root'} else {'Issuing'}
            $expectedThumbprint = Resolve-CaCertificateThumbprintFromState -CaName $expected
            $active = Get-CaConfigurationName
            if ($active -and $active -ne $expected) { throw "안전 중단: 활성 CA '$active'는 대상 '$expected'와 다릅니다." }
            if ($active -eq $expected) {
                Import-Module ADCSDeployment
                Uninstall-AdcsCertificationAuthority -Force
                Write-Log PASS "CA 구성 제거: $expected"
            }
            Remove-LauncherWebPublication -CaName $expected -TaskSuffix $suffix
            Remove-ExactAdPkiObjects -CaName $expected -CaHost $hostName -ExpectedThumbprint $expectedThumbprint -DirectoryServer $hostName
            Remove-DemoCertificatesForRole -Role $role
            foreach ($containerName in $ownedCngContainers) { Remove-CngMachineKeyExact -Name $containerName | Out-Null }
            Import-Module ServerManager
            if ($role -eq 'ISSUING') {
                $result = Remove-WindowsFeature ADCS-Online-Cert -ErrorAction SilentlyContinue
                if ($null -ne $result -and $result.RestartNeeded -and [string]$result.RestartNeeded -ne 'No') { $restartSignals.Add('Remove ADCS-Online-Cert') }
            }
            $result = Remove-WindowsFeature ADCS-Cert-Authority -ErrorAction SilentlyContinue
            if ($null -ne $result -and $result.RestartNeeded -and [string]$result.RestartNeeded -ne 'No') { $restartSignals.Add('Remove ADCS-Cert-Authority') }
        }

        if ($role -eq 'ROOT') {
            Remove-RootDirectoryPolicyAndDnsObjectsExact
        }

        $ownedFeatures = @($script:State.Resources | Where-Object {(Get-ObjectPropertyValue $_ 'Type') -eq 'WindowsFeatureInstalledByLauncher'} | ForEach-Object {[string](Get-ObjectPropertyValue $_ 'Name')} | Select-Object -Unique)
        if ($ownedFeatures.Count -gt 0) {
            Import-Module ServerManager
            foreach ($featureName in $ownedFeatures) {
                $feature = Get-WindowsFeature -Name $featureName -ErrorAction SilentlyContinue
                if ($feature -and $feature.Installed) {
                    $result = Remove-WindowsFeature -Name $featureName -ErrorAction Stop
                    if ($null -ne $result -and $result.RestartNeeded -and [string]$result.RestartNeeded -ne 'No') { $restartSignals.Add("Remove $featureName") }
                    Write-Log PASS "Launcher 설치 Windows 기능 제거: $featureName"
                }
            }
        }

        [void](Save-CleanupJournal -Role $role -Stage 'ObjectsRemoved' -Archive $archive -OwnedCngContainers $ownedCngContainers)
        $postFailures = @(Test-CleanupPostconditions -Role $role -OwnedCngContainers $ownedCngContainers)
        if ($postFailures.Count -gt 0) { throw "Cleanup 사후 검증 실패: $($postFailures -join '; ')" }
        [void](Save-CleanupJournal -Role $role -Stage 'PostconditionsPassed' -Archive $archive -OwnedCngContainers $ownedCngContainers)
        $pending = @(@($restartSignals.ToArray()) + @(Get-PendingRebootReasons) | Select-Object -Unique)
        $cleanupEvidence = Write-PhaseEvidenceFile -PhaseId '900' -Name 'Cleanup-Success-v2354' -Data ([ordered]@{Role=$role;Postconditions='PASS';RequiredOrder='MEMBER -> ISSUING -> ROOT';Archive=$archive;PendingRebootReasons=$pending;OcspTemplateAclRestore=$aclRestore})
        Set-PhaseState -PhaseId '900' -Status 'Completed' -UIStatus 'N/A' -ResultText "CleanupEvidence=$cleanupEvidence"

        $script:LogFile = $null
        $retiredSnapshots = New-Object System.Collections.Generic.List[object]
        if (Test-Path -LiteralPath $script:Config.ProgramDataRoot) {
            $retiredSnapshots.Add((New-VerifiedDirectoryZipArchive -Source $script:Config.ProgramDataRoot -Destination (Join-Path $archive 'PD-after.zip') -Label 'ProgramData-AfterCleanup'))
        }
        if (Test-Path -LiteralPath $script:Config.WorkRoot) {
            $retiredSnapshots.Add((New-VerifiedDirectoryZipArchive -Source $script:Config.WorkRoot -Destination (Join-Path $archive 'WR-retired.zip') -Label 'WorkRoot-Retired'))
        }
        [void](Write-CleanupArchiveManifest -Archive $archive -Role $role -Name 'manifest-after-cleanup.json' -Snapshots $retiredSnapshots.ToArray())
        [void](Save-CleanupJournal -Role $role -Stage 'AfterArchiveVerified' -Archive $archive -OwnedCngContainers $ownedCngContainers)
        Remove-CleanupSourceTreeSafe -Path $script:Config.ProgramDataRoot
        Remove-CleanupSourceTreeSafe -Path $script:Config.WorkRoot
        [void](Save-CleanupJournal -Role $role -Stage 'SourcesRetired' -Archive $archive -OwnedCngContainers $ownedCngContainers)
        $receiptPath = Save-CleanupReceipt -Role $role -Archive $archive -OwnedCngContainers $ownedCngContainers -RebuildReady:($pending.Count -eq 0) -PendingRebootReasons $pending -OcspTemplateAclRestore $aclRestore
        [void](Save-CleanupJournal -Role $role -Stage 'Complete' -Archive $archive -OwnedCngContainers $ownedCngContainers)
        $script:CleanupCompleted = $true
        Write-Host "[PASS] Cleanup 객체 제거/사후 검증 완료. Archive: $archive" -ForegroundColor Green
        Write-Host "[PASS] Cleanup 순서 영수증: $receiptPath" -ForegroundColor Green
        if ($pending.Count -gt 0) { Write-Host "[WARN] 재부팅 후 -Mode CleanupAudit 필요: $($pending -join '; ')" -ForegroundColor Yellow }
        else { Write-Host '[PASS] 재부팅 대기 신호가 없습니다. 그래도 교육 재실행 전 1회 재부팅과 CleanupAudit를 권장합니다.' -ForegroundColor Green }
    } catch {
        $message = $_.Exception.Message
        $stack = $_.ScriptStackTrace
        try { [void](Save-CleanupJournal -Role $role -Stage 'Failed' -Archive $archive -OwnedCngContainers $ownedCngContainers -ErrorText $message) }
        catch { Write-Log FAIL "Cleanup 실패 저널 기록 중 추가 오류: $($_.Exception.Message)" }
        try {
            $controlEvidence = Write-CleanupControlEvidence -Role $role -Name 'Cleanup-Failed-v2354' -Data ([ordered]@{Role=$role;Error=$message;Stack=$stack;Archive=$archive;PhaseStatus=([string]$script:State.Phases['900'].Status)})
        } catch {
            $controlEvidence = $null
            Write-Log FAIL "Cleanup 외부 실패 증적 기록 중 추가 오류: $($_.Exception.Message)"
        }
        try {
            if (([string]$script:State.Phases['900'].Status) -eq 'Completed') {
                Add-PhaseHistory -PhaseId '900' -Event 'CleanupFinalizationFailure' -Message "Completed 상태 이후 후처리 실패; 외부 저널/증적에서 재개: $message"
                if (Test-Path -LiteralPath $script:Config.ProgramDataRoot -PathType Container) { Save-State }
                Write-Log WARN 'Phase 900이 이미 Completed이므로 허용되지 않은 Completed -> Failed 전이를 시도하지 않습니다.'
            } else {
                $failureEvidence = Write-PhaseEvidenceFile -PhaseId '900' -Name 'Cleanup-Failed-v2354' -Data ([ordered]@{Role=$role;Error=$message;Stack=$stack;Archive=$archive;ControlEvidence=$controlEvidence})
                Set-PhaseState -PhaseId '900' -Status 'Failed' -UIStatus 'N/A' -ErrorText $message -ResultText "FailureEvidence=$failureEvidence; ControlEvidence=$controlEvidence"
            }
        } catch { Write-Log FAIL "Cleanup 실패 State 기록 중 추가 오류: $($_.Exception.Message)" }
        Write-Log FAIL "Cleanup 실패. 변경 전 archive와 삭제 대상 밖의 Cleanup 저널/증적을 보존했습니다: $message; archive=$archive"
        throw
    }
}

function Show-Menu {
    Clear-Host
    Write-Host ('='*118)
    Write-Host " CONTOSO AD CS - ENTERPRISE ROOT TWO-TIER PKI INTEGRATED LAUNCHER v$($script:Version)"
    Write-Host ('='*118)
    Write-Host " Deploy: $($script:Config.DeploymentId) (not AD Site) | Domain=$($script:Config.DomainFqdn) | Profile=$($script:Config.NameProfile)"
    Write-Host " Roles : Root=$($script:Config.RootHost) | Issuing=$($script:Config.IssuingHost) | Member=$($script:Config.MemberHost)"
    Write-Host " Host : $hostName | Role=$(Get-HostRole) | PS $($PSVersionTable.PSVersion)"
    Write-Host " State: $($script:StatePath)"
    Write-Host " Generation: #$($script:State.Generation.GenerationNumber) $($script:State.Generation.GenerationId) | prior=$(@($script:State.GenerationHistory).Count)"
    Write-Host '[Prerequisite] 3 servers: 2 Domain Controllers (ROOT/ISSUING) + 1 domain-joined Member Server (IIS); no AD Site split required.' -ForegroundColor Yellow
    Write-Host '[!] Enterprise Root는 Online이며, DC에 CA를 설치하는 이 구성은 교육/데모 전용입니다.' -ForegroundColor Yellow
    Write-Host ('-'*118)
    foreach ($id in $script:PhaseCatalog.Keys) {
        if ($id -eq '900') { continue }
        $r = $script:State.Phases[$id]
        $ui = if ($r.Status -eq 'Completed') {$r.UIStatus} else {'N/A'}
        $validation = if ($r.ValidationStatus -and $r.ValidationStatus -ne 'NotValidated') {" [VAL:$($r.ValidationStatus.ToUpperInvariant())]"} else {''}
        $target = Get-PhaseExecutionTargetShortText -PhaseId $id
        Write-Host ("[{0,3}] [{1,-11}] [UI:{2,-9}]{3} [{4,-26}] {5}" -f $id,$r.Status.ToUpperInvariant(),$ui.ToUpperInvariant(),$validation,$target,$script:PhaseCatalog[$id].Title)
    }
    $c = $script:State.Phases['900']
    Write-Host ("[900] [{0,-11}] [DESTRUCTIVE] [EACH:ROOT/ISSUING/MEMBER] 현재 서버의 CONTOSO PKI Demo Cleanup" -f $c.Status.ToUpperInvariant()) -ForegroundColor Red
    Write-Host ('-'*118)
    Write-Host '[S] 상태 상세  [V] UI 검증/확인  [P] 계획만 표시  [R] Failed/Interrupted 재실행'
    Write-Host '[F] 강제 재실행 [B] 복구 스냅샷 [O] 서버별 순서  [Q] 종료'
}

function Start-InteractiveLauncher {
    while ($true) {
        Show-Menu
        $choice = (Read-Host '메뉴 선택').Trim().ToUpperInvariant()
        if ($choice -eq 'Q') { break }
        try {
            switch ($choice) {
                'S' { Show-StateDetail }
                'O' { Show-Order }
                'B' { New-RecoverySnapshot -Reason 'Manual' | Out-Null }
                'P' {
                    $id = ConvertTo-PhaseId -Value ((Read-Host '계획을 표시할 Phase 번호').Trim())
                    if ($script:PhaseCatalog.Contains($id)) { Show-PhasePlan -PhaseId $id } else { Write-Log WARN '잘못된 Phase 번호' }
                }
                'V' {
                    $id = ConvertTo-PhaseId -Value ((Read-Host 'UI 검증할 Phase 번호').Trim())
                    if ($id -ne '900' -and $script:PhaseCatalog.Contains($id)) { Invoke-UIVerification -PhaseId $id } else { Write-Log WARN '잘못된 Phase 번호' }
                }
                'R' {
                    $id = ConvertTo-PhaseId -Value ((Read-Host '재실행할 Failed/Interrupted Phase 번호').Trim())
                    if ($id -eq '30' -and $script:State.Phases['30'].ValidationStatus -eq 'Recovered') { Write-Log WARN 'Phase 30은 과거 Failed를 보존하지만 현재 Recovered입니다. Menu 50 strict preflight를 사용하십시오.' }
                    elseif ($id -ne '900' -and $script:PhaseCatalog.Contains($id) -and $script:State.Phases[$id].Status -in @('Failed','Interrupted')) { Invoke-Phase -PhaseId $id }
                    else { Write-Log WARN 'Failed/Interrupted 상태의 유효한 Phase만 R로 재실행할 수 있습니다.' }
                }
                'F' {
                    $id = ConvertTo-PhaseId -Value ((Read-Host '강제 재실행할 Phase 번호').Trim())
                    if ($id -ne '900' -and $script:PhaseCatalog.Contains($id)) {
                        $token = "FORCE-$id-$hostName"
                        if ((Read-Host "계속하려면 $token 입력") -ceq $token) { Invoke-Phase -PhaseId $id -ForceRun }
                    } else { Write-Log WARN '잘못된 Phase 번호' }
                }
                '900' { Invoke-Cleanup; if ($script:CleanupCompleted) { return } }
                default {
                    $id = ConvertTo-PhaseId -Value $choice
                    if ($id -ne '900' -and $script:PhaseCatalog.Contains($id)) { Invoke-Phase -PhaseId $id }
                    else { Write-Log WARN '잘못된 메뉴 선택'; Start-Sleep -Seconds 1 }
                }
            }
        } catch { Write-Log FAIL $_.Exception.Message }
        if ($choice -ne 'Q') { Read-Host 'Enter를 누르면 메뉴로 돌아갑니다' | Out-Null }
    }
}

try {
    if (-not (Test-IsAdministrator)) { throw '관리자 권한 Windows PowerShell에서 실행하십시오.' }
    Ensure-Directory -Path $script:Config.LogRoot
    $script:LogFile = Join-Path $script:Config.LogRoot ("launcher-v{0}-{1}-{2}.log" -f $script:Version,$hostName,(Get-Date -Format 'yyyyMMdd'))
    Write-Log INFO "Prerequisite model: 3 servers = 2 DCs (ROOT/ISSUING) + 1 Member Server; AD Site split not required"
    Write-Log INFO "Deployment=$($script:Config.DeploymentId); Domain=$($script:Config.DomainFqdn); Profile=$($script:Config.NameProfile); Fingerprint=$($script:ConfigurationFingerprint)"
    Write-Log INFO "Role server mapping: ROOT=$($script:Config.RootHost); ISSUING=$($script:Config.IssuingHost); MEMBER=$($script:Config.MemberHost); CURRENT=$hostName/$(Get-HostRole)"
    Initialize-State

    switch ($Mode) {
        'Interactive' { Start-InteractiveLauncher }
        'Status'      { Show-StateDetail }
        'Order'       { Show-Order }
        'Plan'        { Show-PhasePlan -PhaseId (ConvertTo-PhaseId -Value $Phase) }
        'RunPhase'    { Invoke-Phase -PhaseId (ConvertTo-PhaseId -Value $Phase) -ForceRun:$Force -NoUiPrompt:$SkipUiPrompt }
        'Verify'      { if ($Phase -eq '900') { throw 'Phase 900에는 UI 확인이 없습니다.' }; Invoke-UIVerification -PhaseId (ConvertTo-PhaseId -Value $Phase) }
        'Snapshot'    { New-RecoverySnapshot -Reason 'Manual-Mode' | Out-Null }
        'Cleanup'     { Invoke-Cleanup }
        'CleanupAudit'{ Invoke-CleanupAudit }
    }
} catch {
    Write-Host "Launcher fatal error: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host $_.ScriptStackTrace -ForegroundColor DarkRed
    exit 1
}
