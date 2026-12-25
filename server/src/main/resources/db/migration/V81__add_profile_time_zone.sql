-- 가족 시간대 (#1744): 일과의 "오늘"을 정하는 달력. 기존 행과 옛 앱은 한국 시각 그대로
-- time_zone: 지금 적용하는 값 / guardian_time_zone: 보호자 새 앱이 알려 준 값
alter table profile add column if not exists time_zone varchar(50) not null default 'Asia/Seoul';
alter table profile add column if not exists guardian_time_zone varchar(50) not null default 'Asia/Seoul';
-- 그 휴대폰의 앱이 가족 시간대를 아는 새 앱인가 (하나라도 아니면 서울)
alter table profile_guardian add column if not exists is_time_zone_aware boolean not null default false;
alter table device_link add column if not exists is_time_zone_aware boolean not null default false;
