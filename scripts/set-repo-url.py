import pathlib, sys
from urllib.parse import urlparse
if len(sys.argv)!=2 or urlparse(sys.argv[1]).scheme != 'https':
    sys.exit('Usage: python3 scripts/set-repo-url.py https://github.com/USER/REPO.git')
root=pathlib.Path(__file__).resolve().parents[1]
for folder in ('bootstrap','argocd','examples'):
    for p in (root/folder).rglob('*.yaml'):
        s=p.read_text()
        p.write_text(s.replace('https://github.com/YOUR-USERNAME/gitops-argocd-study-guide.git',sys.argv[1]))
