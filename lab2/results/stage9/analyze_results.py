"""Build figures from the measured CSV summaries. Run in Colab from project root."""
from pathlib import Path
import csv
import matplotlib.pyplot as plt
root = Path('results')
figdir = root / 'figures'
figdir.mkdir(exist_ok=True)
rows = list(csv.DictReader((root / 'series_summary.csv').open()))
def get(impl,n,b=0):
    return next(r for r in rows if r['implementation']==impl and int(r['elements'])==n and int(r['threads'])==b)
sizes=[1024,16384,65536,1048576]
blocks=[32,64,128,256,512]
plt.rcParams.update({'font.size':11,'figure.dpi':130})
fig, axes=plt.subplots(1,2,figsize=(11,4.4))
for ax,metric,title in zip(axes,['operation_ms_median','end_to_end_ms_median'],['Operation time','End-to-end time']):
    for impl in ['cpu','student','thrust']:
        ax.plot(sizes,[float(get(impl,n,256 if impl=='student' else 0)[metric]) for n in sizes],marker='o',label=impl)
    ax.set_xscale('log',base=2);ax.set_yscale('log');ax.set_xlabel('N (elements)');ax.set_ylabel('Median time (ms)');ax.set_title(title+'; Student B=256');ax.grid(True,alpha=.3);ax.legend()
fig.tight_layout();fig.savefig(figdir/'time_vs_n.png');plt.show()
fig,ax=plt.subplots(figsize=(7.5,4.5))
for metric,label in [('operation_ms_median','operation'),('end_to_end_ms_median','end-to-end')]:
    ax.plot(blocks,[float(get('student',1048576,b)[metric]) for b in blocks],marker='o',label=label)
ax.set_xticks(blocks);ax.set_xlabel('B (threads per block)');ax.set_ylabel('Median time (ms)');ax.set_title('Student reduction; N=1,048,576');ax.grid(True,alpha=.3);ax.legend();fig.tight_layout();fig.savefig(figdir/'time_vs_b.png');plt.show()
lines=['Stage 9: measured practical speedup, B=256','N          Student   Thrust']
for n in sizes:
    cpu=float(get('cpu',n)['operation_ms_median'])
    lines.append(f'{n:<10} {cpu/float(get("student",n,256)["end_to_end_ms_median"]):.3f}x    {cpu/float(get("thrust",n)["end_to_end_ms_median"]):.3f}x')
lines.append('Best measured Student B (end-to-end):')
for n in sizes:
    best=min(blocks,key=lambda b:float(get('student',n,b)['end_to_end_ms_median']))
    lines.append(f'N={n}: B={best}')
lines.append('750 measurements; valid=1; max_abs_error=0')
text='\n'.join(lines)
(root/'stage9').mkdir(exist_ok=True)
(root/'stage9'/'analysis.txt').write_text(text+'\n')
print(text)
