-- 복사본의 원래 만든 보호자 (null 이면 created_by 기준). 기존 행은 그대로 (#1810)
ALTER TABLE routine ADD COLUMN share_owner_member_id VARCHAR(255);
