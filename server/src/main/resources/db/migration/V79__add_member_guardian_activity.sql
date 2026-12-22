-- 보호자 휴대폰의 마지막 활동 (#1707). 이룸이 휴대폰도 같은 회원 id 라 last_activity_at 으로는 구분 안 됨
alter table member add column if not exists last_guardian_activity_at timestamp(6);
-- 기존 회원은 마지막 활동으로 채움 (배포 직후 전원이 비활성으로 보이지 않게)
update member set last_guardian_activity_at = last_activity_at where last_guardian_activity_at is null;
