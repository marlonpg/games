"""Splits `head: stmt` lines that are followed by a deeper-or-equal continuation GDScript would reject or misbind. Run after bulk edits; prints what it touched."""
import re, glob
for f in glob.glob('game/**/*.gd', recursive=True):
    L = open(f, encoding='utf8').read().split('\n'); out = []; ch = 0
    for i, p in enumerate(L):
        nx = L[i + 1] if i + 1 < len(L) else ''; ind = len(p) - len(p.lstrip('\t')); ni = len(nx) - len(nx.lstrip('\t'))
        m = re.match(r'(\t*)((?:static func|func)\b.*?\)(?: -> \w+)?:|(?:for|if|elif|while)\b.*?:) (\S.*)$', p)
        if nx.strip() and ni > ind and m and 'func()' not in p and 'func(ok' not in p and not re.search(r'(:|\(|\[|\{|,)\s*(#.*)?$', p.rstrip()): out += [m.group(1) + m.group(2), m.group(1) + '\t' + m.group(3)]; ch += 1; print(f, i + 1, p.strip()[:110])
        else: out.append(p)
    if ch: open(f, 'w', encoding='utf8', newline='\n').write('\n'.join(out))
