"""The author's Q8_0 file with the merged weights in it. Splits the tensors that the converter fuses.
usage: layout.py LLAMA_CPP_DIR AUTHOR.gguf MERGED.gguf ADAPTER.gguf OUT.gguf"""
import sys,shutil,numpy as np
src,author,wt,ad,out=sys.argv[1:]; sys.path.insert(0,src+'/gguf-py'); from gguf import GGUFReader as G
R={'attn_qkv':('attn_qkv_gate',0),'attn_gate':('attn_qkv_gate',1),'ssm_beta':('ssm_beta_alpha',0),'ssm_alpha':('ssm_beta_alpha',1)}
shutil.copyfile(author,out); o={t.name:t for t in G(out,'r+').tensors}; w={t.name:t for t in G(wt).tensors}; n=0
for m in sorted({t.name[:-7] for t in G(ad).tensors if t.name.endswith('.lora_a')}):
    c=m.split('.')[2]; x=o[m].data.reshape(-1,o[m].data.shape[-1])
    if c in R: f,i=R[c]; d=w[m.replace(c,f)]; d2=d.data[:x.shape[0]] if i==0 else d.data[-x.shape[0]:]
    else: d=w[m]; d2=d.data
    assert d.tensor_type==o[m].tensor_type and d2.shape==x.shape,m; x[:]=d2; n+=1
print('written',n)
