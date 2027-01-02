"""Ajax 9B with its adapter added to the 16-bit weights, written as Q8_0. Reads the weights from Hugging Face as a stream.
usage: merge.py LLAMA_CPP_DIR ADAPTER.gguf OUT.gguf"""
import sys,types
src,adapter,out=sys.argv[1:4]; typ='q8_0'; sys.path[:0]=[src,src+'/gguf-py']
import time,requests,torch,gguf
def retry(get=requests.get):
    def f(*a,**k):
        for i in range(12):
            try: return get(*a,**k)
            except requests.exceptions.RequestException:
                if i==11: raise
                time.sleep(10)
    return f
requests.get=retry()   # one DNS failure must not lose 15 GB of reading
import convert_hf_to_gguf as C
from conversion.base import LazyTorchTensor
r=gguf.GGUFReader(adapter); T={t.name:torch.from_numpy(t.data.copy()) for t in r.tensors}
alpha=float(r.fields['adapter.lora.alpha'].contents()); L={n[:-7]:(T[n],T[n[:-7]+'.lora_b'],) for n in T if n.endswith('.lora_a')}
FUSED={'attn_qkv_gate':('attn_qkv','attn_gate'),'ssm_beta_alpha':('ssm_beta','ssm_alpha')}
used=set(); lazy=LazyTorchTensor.from_eager
def add(cls):
    org=cls.modify_tensors
    def new(self,d,name,bid):
        for n,t in org(self,d,name,bid):
            # the converter fuses qkv+gate and beta+alpha, the adapter and the author's file keep them apart
            p=[n] if n in L else [n.replace(x,y) for x,ys in FUSED.items() if x in n for y in ys]
            if p and all(m in L for m in p):
                rank=L[p[0]][0].shape[0]; d=[lazy(L[m][1].float())@lazy(L[m][0].float()) for m in p]; d=torch.cat(d) if len(d)>1 else d[0]
                assert d.shape==t.shape,(n,d.shape,t.shape)
                used.update(p); t=t.float()+d*(alpha/rank)
                yield n,t   # only what the adapter changes, layout.py takes the rest from the author's file
    cls.modify_tensors=new
from conversion.qwen import Qwen3_5TextModel
add(Qwen3_5TextModel)
sys.argv=['convert','--remote','pewdsiepie/Ajax-9B','--outtype',typ,'--outfile',out]; C.main()
print('merged',len(used),'of',len(L)); assert used==set(L)
