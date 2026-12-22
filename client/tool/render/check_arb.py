# 번역 검사: ko 대비 빠진 키 · 자리표시자 불일치 · 남은 한글 (실행: python3 tool/render/check_arb.py)
import json, re
ko = json.load(open('lib/l10n/app_ko.arb'))
keys = [k for k in ko if not k.startswith('@')]
holder = re.compile(r'\{([A-Za-z]\w*)\s*[,}]')
for language in ['en', 'ja', 'zh', 'es']:
    other = json.load(open(f'lib/l10n/app_{language}.arb'))
    for key in keys:
        if key not in other:
            print(language, 'missing', key)
            continue
        names = lambda text: {n for n in holder.findall(text)}
        if names(ko[key]) - names(other[key]) - {'batchim'} or names(other[key]) - names(ko[key]):
            print(language, 'placeholder', key, sorted(names(ko[key])), sorted(names(other[key])))
        if re.search('[가-힣]', other[key]):
            print(language, 'hangul', key, other[key][:60])
