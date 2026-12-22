-- 외국어(en ja zh es) 지시문에 한국어에만 있던 선택지 품질 규칙과 오타 보정 규칙 추가 (이슈 #899, V50 은 ko 만)
-- 기준 문장이 그대로 있는 행에만 끼워 넣고, 이미 적용된 행은 건너뜀 (멱등)

-- 1) 바뀌기 직전 내용을 이력에 남김 (append-only)
insert into prompt_template_history (id, prompt_key, locale, content, created_at, updated_at)
select gen_random_uuid()::text, t.prompt_key, t.locale, t.content, now(), now()
  from prompt_template t
 where t.locale in ('en','ja','zh','es')
   and ((t.prompt_key = 'GEMINI_ROUTINE_QUESTION_PREFIX' and t.content not like '%[Good questions and options]%' and t.content like '%[Output contract]%')
     or (t.prompt_key = 'GEMINI_ROUTINE_CREATE_PREFIX' and t.content not like '%Read through typos%' and t.content like '%[Simplifying the guardian''s words%'));

-- 2) 되묻기 질문: [Output contract] 앞에 선택지 품질 절
update prompt_template
   set content = replace(content, '[Output contract]', '[Good questions and options]
- Each question is one short sentence without the user''s name, so the guardian can pick an answer at a glance.
- Each label is a few words, not a sentence (like "Umbrella", "A new place", "Taking the bus").
- Options are concrete answers that do not overlap. Never list only category names such as "time", "place", or "person".
- Never offer an item or situation already written in routineText. Offer only what is missing and worth asking about.
- PREPARE_ITEMS options are visible things the user holds or puts in a bag. No word cards, timers, or speech-bubble cards.
- PREPARE_NEW options are changes that alter the card steps (a first-time place, transport, weather, who comes along, crowds). Never list ordinary everyday things.
- Never include items that hint at a very young age (bibs, high chairs, pacifiers).
- Never include dangerous things such as knives, fire, or hot water; choose safe items from the same routine (spoon, cutting board, cloth).
- If routineText is about feelings or mood, PREPARE_ITEMS asks about visible calming things (water, cushion, headphones) and PREPARE_NEW asks about situations where that feeling often comes up (noisy or crowded places, changed plans).
- If routineText is too vague ("get ready", "today"), give concrete answers for the most common outing or school situation.

[Output contract]'), updated_at = now()
 where prompt_key = 'GEMINI_ROUTINE_QUESTION_PREFIX' and locale in ('en','ja','zh','es')
   and content not like '%[Good questions and options]%'
   and content like '%[Output contract]%';

-- 3) 일과 생성: 간추리기 절 첫 줄에 오타 보정 규칙
update prompt_template
   set content = replace(content, '- Guardians write in a hurry and out of order.', '- Read through typos, spacing mistakes and shorthand: write the correct words, never copy them as typed.
- Guardians write in a hurry and out of order.'), updated_at = now()
 where prompt_key = 'GEMINI_ROUTINE_CREATE_PREFIX' and locale in ('en','ja','zh','es')
   and content not like '%Read through typos%'
   and content like '%- Guardians write in a hurry and out of order.%';
