-- 가족 시간대 (#1744): 일과의 "오늘"을 정하는 달력. 기존 행과 옛 앱은 한국 시각 그대로
alter table profile
    add column if not exists time_zone varchar(50) not null default 'Asia/Seoul';
