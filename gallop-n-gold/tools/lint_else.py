"""Flags `else/elif` that follows a one-line if/for whose body holds another inline `if`: GDScript may bind it to the inner one."""
import re, glob
def split(b):
    out, d, q, cur = [], 0, None, ''
    for ch in b:
        if q: q = None if ch == q else q
        elif ch in '"\'': q = ch
        elif ch in '([{': d += 1
        elif ch in ')]}': d -= 1
        if ch == ';' and d == 0 and not q: out.append(cur.strip()); cur = ''
        else: cur += ch
    return out + [cur.strip()]
def fix():
    for f in glob.glob('game/**/*.gd', recursive=True):
        L = open(f, encoding='utf8').read().split('\n'); o = []; ch = False
        for i, p in enumerate(L):
            nx = L[i + 1] if i + 1 < len(L) else ''; m = re.match(r'(\t*)(else|elif)\b', nx); q = re.match(r'(\t*)((?:if|elif|for|while)\b.*?:) (.*)', p)
            if m and q and q.group(1) == m.group(1) and re.search(r'(^|; |: )(if|for|while) [^;]*:', re.sub(r'"[^"]*"', '""', q.group(3))):
                S = split(q.group(3)); k = next((j for j, s in enumerate(S) if re.match(r'(if|for|while)\b', s)), len(S)); T = q.group(1) + '\t'; o.append(q.group(1) + q.group(2))
                if k: o.append(T + '; '.join(S[:k]))
                if k < len(S): o.append(T + '; '.join(S[k:]))
                ch = True
            else: o.append(p)
        if ch: open(f, 'w', encoding='utf8', newline='\n').write('\n'.join(o))
bad = 0
for f in glob.glob('game/**/*.gd', recursive=True):
    L = open(f, encoding='utf8').read().split('\n')
    for i in range(1, len(L)):
        m = re.match(r'(\t*)(else|elif)\b', L[i]); p = L[i - 1]
        if not m: continue
        q = re.match(r'(\t*)(?:if|elif|for|while)\b.*?: (.*)', p)
        if q and q.group(1) == m.group(1) and re.search(r'(^|; |: )(if|for|while) [^;]*:', re.sub(r'"[^"]*"', '""', q.group(2))): bad += 1; print(f'{f}:{i}: {p.strip()[:150]}')
print('lint_else:', bad)
if '--fix' in __import__('sys').argv:
    fix()
