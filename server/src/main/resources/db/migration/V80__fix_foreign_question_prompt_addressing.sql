-- 외국어 되묻기 질문 지시문 보정 (#899 언어별 평가): 아이 호칭, 감정 일과의 외출 가정·인형, 보호자에게 2인칭
-- 1) 바뀌기 직전 내용을 이력에 남김
insert into prompt_template_history (id, prompt_key, locale, content, created_at, updated_at)
select gen_random_uuid()::text, t.prompt_key, t.locale, t.content, now(), now()
  from prompt_template t
 where t.prompt_key = 'GEMINI_ROUTINE_QUESTION_PREFIX' and t.locale in ('en','ja','zh','es')
   and t.content not like '%never stuffed toys or dolls%' and t.content like '%PREPARE_ITEMS asks about visible calming things (water, cushion, headphones)%';

-- 2) 호칭 줄 추가, 감정 일과 문장 교체 (기준 문장이 있는 행만, 멱등)
update prompt_template t
   set content = replace(replace(t.content, '- Questions are addressed to the guardian, in a polite and plain voice. Keep them short and concrete.', '- Questions are addressed to the guardian, in a polite and plain voice. Keep them short and concrete.
- The guardian is not the one doing the routine: ask about the user by name or without a subject, never as "you" doing it. Never use a word that means a young person (such as 孩子, 小朋友, 子ども, お子さま, niño, niña).'), 'PREPARE_ITEMS asks about visible calming things (water, cushion, headphones)', 'do not assume anyone is going out; PREPARE_ITEMS asks what to have ready nearby to calm down (water, cushion, headphones; never stuffed toys or dolls)'), updated_at = now()
 where t.prompt_key = 'GEMINI_ROUTINE_QUESTION_PREFIX' and t.locale in ('en','ja','zh','es')
   and t.content not like '%never stuffed toys or dolls%' and t.content like '%PREPARE_ITEMS asks about visible calming things (water, cushion, headphones)%';
