#!/usr/bin/env bash
# 크롤링 상태(data/)는 git 에 커밋하지 않고, 배포된 Cloudflare Pages 사이트에 압축 파일 하나로 보관한다.
#   pull : 사이트의 /_state/data.tar.gz 를 받아 data/ 를 덮어쓴다.
#          받지 못하면 실패로 끝낸다 — 빈 데이터로 크롤링해서 배포하면 그동안 모은 글이 사라지기 때문.
#   seed : 저장소의 data-seed 태그에 있는 스냅숏으로 data/ 를 채운다(사이트에 상태 파일이 아직 없을 때 한 번).
#   pack : data/ 를 out/_state/ 에 묶어 둔다. 빌드 뒤, 배포 전에 실행한다.
#          배포마다 꼭 넣어야 다음 크롤이 이어받는다(직접 wrangler 로 배포할 때도 마찬가지).
# 로컬 개발: npm run state:pull 로 최신 데이터를 받은 뒤 npm run dev / build.
set -euo pipefail
SITE="${STATE_SITE:-https://community-blog-eoc.pages.dev}"
FILES=(data/posts.json data/sites.json data/analysis.json data/sites)

case "${1:-}" in
  pull)
    tmp="$(mktemp -d)"
    curl -fsSL --retry 3 --retry-delay 5 -o "$tmp/data.tar.gz" "$SITE/_state/data.tar.gz?t=$(date +%s)"
    # grep -q 는 찾자마자 끝나서 tar 가 SIGPIPE 로 실패한다(pipefail) — 끝까지 읽게 둔다
    tar -tzf "$tmp/data.tar.gz" | grep -x 'data/posts.json' > /dev/null
    rm -rf data/sites
    tar -xzf "$tmp/data.tar.gz"
    rm -rf "$tmp"
    echo "상태 받음: posts.json $(wc -c < data/posts.json) bytes, sites $(ls data/sites | wc -l)개"
    ;;
  seed)
    git fetch --depth=1 origin tag data-seed
    git checkout data-seed -- data/
    git reset -q -- data/
    echo "data-seed 스냅숏으로 채움"
    ;;
  pack)
    mkdir -p out/_state
    extra=()
    if [ -f data/kr-crawled-at ]; then
      extra+=(data/kr-crawled-at)
      cp data/kr-crawled-at out/_state/kr-crawled-at
    fi
    tar -czf out/_state/data.tar.gz "${FILES[@]}" "${extra[@]}"
    echo "상태 묶음: $(wc -c < out/_state/data.tar.gz) bytes"
    ;;
  *)
    echo "usage: $0 pull|seed|pack" >&2
    exit 2
    ;;
esac
