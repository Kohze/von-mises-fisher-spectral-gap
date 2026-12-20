"""Independent harmonic truncation of the original zonal and transverse branches."""
import json, numpy as np, cupy as cp
from pathlib import Path

def op(d,a,k,L,xp):
    # Multiplication by x in orthonormal axial spherical harmonics of S^(d-1).
    j=xp.arange(L,dtype=xp.float64)
    r=(j+1)*(j+d-2)/xp.maximum((2*j+d-2)*(2*j+d),1.)
    if d==2:r[0]=.5
    x=xp.diag(xp.sqrt(r),1)+xp.diag(xp.sqrt(r),-1)
    # Form x^2 before projecting, including the last off-block edge.
    y=(x@x)[:L,:L]
    K=xp.asarray(k)[:,None,None]
    return xp.diag(j*(j+d-2))+K*K/4*(xp.eye(L)-y)-a*K*x[:L,:L]

def check(n,k,L,xp):
    a=xp.linalg.eigvalsh(op(n,(n-1)/2,k,L,xp))
    b=xp.linalg.eigvalsh(op(n+2,(n-1)/2,k,L,xp))
    out=xp.stack([a[:,0],a[:,1],b[:,0]+n-1],axis=1)
    return cp.asnumpy(out) if xp is cp else out

def main():
    k=np.r_[0.,np.geomspace(.04,100,96)]
    out=[]
    for n in list(range(2,13))+[16,24,32]:
        x=check(n,k,72,cp)
        ref=check(n,k[::5],96,np)
        err=float(abs(x[::5]-ref).max())
        eig=x[:,2]; branch=x[1:,1]-eig[1:]
        gap=float((eig-k-(n-3)/2).min()) if n>=3 else None
        assert err<1e-7 and abs(x[:,0]).max()<1e-7
        assert np.diff(eig).min()>1e-9 and abs(eig[0]-n+1)<1e-8
        if n>2:assert branch.min()>1e-9 and gap>-1e-8
        else:assert abs(branch).max()<1e-7
        out.append(dict(n=n,err=err,min_step=float(np.diff(eig).min()),min_order=float(branch.min()),
            min_bound_slack=gap,values=x.tolist()))
        print(n,err,branch.min(),gap,eig[-1],flush=True)
    data=dict(device=cp.cuda.runtime.getDeviceProperties(0)['name'].decode(),
              fields=k.tolist(),columns=['zonal_ground','zonal_excited','transverse'],runs=out)
    Path(__file__).with_suffix('.json').write_text(json.dumps(data,indent=2)+'\n',encoding='utf-8')
if __name__=='__main__':main()
