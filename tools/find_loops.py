"""Functions of one script that can call themselves, directly or round about.
Endless recursion closes the program on the console without a word."""
import re,glob
for p in sorted(glob.glob("scripts/**/*.gd",recursive=True)):
    s=open(p,encoding="utf8").read(); fn={}
    for m in re.finditer(r"^(?:static )?func (\w+)\(.*?(?=^(?:static )?func |\Z)",s,re.S|re.M): fn[m[1]]=m[0].split("\n",1)[-1]
    g={a:{b for b in fn if re.search(r"(?<![\w.])"+b+r"\(",t)} for a,t in fn.items()}
    for a in g:
        seen=set(); todo=list(g[a])
        while todo:
            b=todo.pop()
            if b not in seen: seen.add(b); todo+=g[b]
        if a in seen: print(p,a,sorted(b for b in g[a] if b==a or a in g[b]))
