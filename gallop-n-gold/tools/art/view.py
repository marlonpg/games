import sys
from PIL import Image
o=sys.argv[1]; ims=[Image.open(f).convert('RGBA') for f in sys.argv[2:]]
W=max(i.width for i in ims); H=sum(i.height+3 for i in ims); c=Image.new('RGBA',(W,H),(150,200,240,255)); y=0
for i in ims: c.alpha_composite(i,(0,y)); y+=i.height+3
c.save(o)
