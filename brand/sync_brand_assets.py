"""브랜드 자산 원본 > 모듈별 사본 생성 · 대조

원본: brand/ 폴더 (손으로 고치는 곳은 여기뿐)
사본 (손으로 고치지 않음, 이 스크립트로만 만듦): 아래 BRAND_ASSET_COPIES
  - 앱 · 서버 관리자 · 소개 사이트가 각자 빌드 폴더 안에 파일을 가져야 해서 참조 대신 복사

사용:
  python3 -I brand/sync_brand_assets.py          # 원본 > 사본 덮어쓰기
  python3 -I brand/sync_brand_assets.py --check  # 어긋난 사본이 있으면 종료 코드 1 (CI)
"""
import argparse
import pathlib
import shutil
import sys

BRAND_DIR = pathlib.Path(__file__).resolve().parent
REPOSITORY_ROOT = BRAND_DIR.parent

# 원본 파일 이름 > 사본 경로 (레포 루트 기준)
BRAND_ASSET_COPIES = {
    'logo_elum.svg': (
        'client/assets/images/logo_elum.svg',
        'server/src/main/resources/static/admin/vendor/logo_elum.svg',
        'site/static/assets/logo.svg',
    ),
}


def find_outdated_copies() -> list[pathlib.Path]:
    """원본과 바이트가 다르거나 없는 사본 경로"""
    outdated_copies = []
    for source_name, copy_paths in BRAND_ASSET_COPIES.items():
        source_bytes = (BRAND_DIR / source_name).read_bytes()
        for copy_path in copy_paths:
            target = REPOSITORY_ROOT / copy_path
            if not target.is_file() or target.read_bytes() != source_bytes:
                outdated_copies.append(target)
    return outdated_copies


def write_copies() -> int:
    """원본 > 사본 전부 덮어쓰기. 쓴 파일 수를 돌려줌"""
    written_count = 0
    for source_name, copy_paths in BRAND_ASSET_COPIES.items():
        for copy_path in copy_paths:
            target = REPOSITORY_ROOT / copy_path
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(BRAND_DIR / source_name, target)
            written_count += 1
    return written_count


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument('--check', action='store_true', help='쓰지 않고 어긋난 사본만 알림')
    arguments = parser.parse_args()
    if arguments.check:
        outdated_copies = find_outdated_copies()
        for target in outdated_copies:
            print(f'outdated copy: {target.relative_to(REPOSITORY_ROOT)}')
        if outdated_copies:
            print('원본(brand/)을 고친 뒤 python3 -I brand/sync_brand_assets.py 로 사본을 다시 만든다')
            return 1
        print('brand assets ok')
        return 0
    print(f'synced {write_copies()} copies from brand/')
    return 0


if __name__ == '__main__':
    sys.exit(main())
