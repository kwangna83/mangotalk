## ADDED Requirements

### Requirement: 네이티브 이미지 선택과 검증
시스템은 PhotosUI를 통해 사용자가 한 개의 이미지를 선택하고 JPEG, PNG 또는 WebP 형식, decode 가능 여부와 10MB 제한을 전송 전에 MUST 검증해야 한다.

#### Scenario: 유효한 이미지 선택
- **WHEN** 사용자가 지원 형식의 10MB 이하 이미지를 선택한다
- **THEN** 시스템은 미리보기와 전송·취소 동작을 표시한다

#### Scenario: 유효하지 않은 이미지 선택
- **WHEN** 이미지가 지원되지 않거나 decode할 수 없거나 10MB를 초과한다
- **THEN** 시스템은 Storage 요청을 보내지 않고 원인을 표시한다

### Requirement: 이미지 메시지 업로드
시스템은 인증 사용자의 private Storage 경로에 이미지를 올리고 기존 `create_image_message` 계약으로 메시지와 크기 메타데이터를 멱등하게 MUST 확정해야 한다.

#### Scenario: 업로드와 메시지 확정 성공
- **WHEN** 유효한 이미지의 Storage 업로드가 완료된다
- **THEN** 시스템은 동일 client message ID로 메시지와 첨부 메타데이터를 한 번 저장한다

#### Scenario: 메시지 확정 실패
- **WHEN** 객체 업로드 후 메시지 생성이 실패한다
- **THEN** 시스템은 실패와 재시도 동작을 표시하고 참조되지 않은 객체 삭제를 시도한다

### Requirement: 안정적인 이미지 표시
시스템은 저장된 이미지 크기로 다운로드 전 레이아웃을 예약하고 로딩 완료 후에도 목록 위치가 불필요하게 변하지 않도록 MUST 해야 한다.

#### Scenario: 크기 메타데이터가 있는 이미지
- **WHEN** 이미지 메시지에 양수 너비와 높이가 포함되어 있다
- **THEN** 시스템은 해당 종횡비의 영역을 먼저 표시하고 같은 영역에 최종 이미지를 렌더링한다

#### Scenario: 이미지 로딩 실패
- **WHEN** signed URL 발급, 다운로드 또는 decode가 실패한다
- **THEN** 시스템은 레이아웃을 유지한 오류 표시와 재시도 동작을 제공한다

### Requirement: 사용자별 제한 이미지 캐시
시스템은 attachment ID 또는 Storage path를 키로 사용해 이미지 byte와 downsample 결과를 제한된 private cache에 저장하고 signed URL이 바뀌어도 캐시를 MUST 재사용해야 한다.

#### Scenario: 스크롤 아웃 후 재진입
- **WHEN** 한 번 표시한 이미지가 화면 밖으로 나갔다가 memory 또는 disk cache가 유효한 상태로 다시 들어온다
- **THEN** 시스템은 원격 로딩 표시를 반복하지 않고 캐시된 결과를 표시한다

#### Scenario: 동일 이미지 동시 요청
- **WHEN** 목록과 상세 화면이 같은 첨부 이미지를 동시에 요청한다
- **THEN** 시스템은 하나의 진행 중 작업을 공유해 중복 다운로드를 만들지 않는다

#### Scenario: 캐시 한도 초과
- **WHEN** 이미지 cache가 설정된 항목 수 또는 총 byte 한도를 초과한다
- **THEN** 시스템은 최근 사용 시각이 오래된 미사용 항목부터 삭제한다

#### Scenario: 로그아웃
- **WHEN** 사용자가 iOS 앱에서 로그아웃한다
- **THEN** 시스템은 해당 사용자 namespace의 private 이미지 cache를 삭제한다

### Requirement: 이미지 상세보기와 사진 저장
시스템은 원본 이미지 확대·축소와 PhotoKit을 통한 사진 보관함 저장을 MUST 제공해야 한다.

#### Scenario: 이미지 저장 허용
- **WHEN** 사용자가 이미지 상세 화면에서 저장을 선택하고 사진 추가 권한을 허용한다
- **THEN** 시스템은 원본 이미지를 사진 보관함에 저장하고 완료를 안내한다

#### Scenario: 이미지 저장 거부 또는 실패
- **WHEN** 사용자가 사진 권한을 거부하거나 저장이 실패한다
- **THEN** 시스템은 상세 화면을 유지하고 설정 안내 또는 재시도 가능한 오류를 표시한다
