import os
os.environ['OPENBLAS_NUM_THREADS']='1'
import numpy as np
from scipy import signal
from scipy.io.wavfile import write
F=48000
N=16*F
tau=2*np.pi
rng=np.random.default_rng(413)
u=rng.uniform
s=np.sin
exp=np.exp
mix=np.zeros((N,2))
room=np.zeros((N,2))
def seq(length):
    return np.arange(int(length*F))/F
def put(start,x,vol=.5,pan=0,send=.24):
    i=round(start*F)
    if i<0:x=x[-i:];i=0
    j=min(N-i,len(x))
    if j<=0:return
    ov=x[:j,None]*vol*np.sqrt([.5-.5*pan,.5+.5*pan])
    mix[i:i+j]+=ov;room[i:i+j]+=ov*send
def env(t,atk=.003,dec=.16,tail=.03):
    return (1-exp(-t/atk))*exp(-t/dec)*np.minimum(1,(t[-1]-t)/tail)
def noise(t,f,l=0):
    a=signal.sosfilt(signal.butter(3, [l,f] if l else f,'bandpass' if l else 'low',fs=F,output='sos'),rng.normal(size=len(t)))
    return a/a.std()
def ph(hz):
    return tau*np.cumsum(hz)/F
def freq(note):
    return 440*2**((note-69)/12)
def note(at,key,length,vol,pan=0,mode='chime'):
    t=seq(length)
    f=freq(key)
    p=tau*t*f
    if mode=='chime':
        tone=s(p+.28*exp(-t*18)*s(3*p))+.36*s(2.001*p)*exp(-t*7)+.16*s(p*3.998)*exp(-14*t)
        x=tone*env(t,.0022,.21,.068)
        put(at,x,vol,pan,.41)
        put(at+.171,x,vol*.17,-pan*.87,.2)
    if mode=='bass':
        p+=1-exp(-t*36)
        x=.56*s(p)+.37*s(p*2)+.18*s(3*p)*exp(-t*12)+.19*s(.5*p)
        put(at,np.tanh(x*1.6)*env(t,.009,.42,.045),vol,pan,.034)
    if mode=='pluck':
        p-=.34*exp(-t*26)
        q=s(p+1.23*exp(-t*14)*s(2*p))+.5*s(2.002*p)+.37*s(p*1.005)+.11*s(4*p)
        put(at,q*env(t,.004,.124,.044),vol,pan,.37)
    if mode=='air':
        a=0
        for j in range(1,8):
            a+=s(p*j*(1+u(-.003,.003))+u(0,6.3))*j**-1.42
        put(at,a*env(t,.065,1.43,.22),vol,pan,.26)
    if mode=='lead':
        p=p+.14*s(tau*5*t)*np.minimum(1,t*3)-.47*exp(-t*31)
        q=.68*s(p+.36*s(p*2))+.4*s(1.002*p)+.25*s(2.006*p)+.19*s(3*p)+.16*s(4.012*p)*exp(-t*3)
        put(at,np.tanh(q*1.1)*env(t,.013,.32,.067),vol,pan,.36)
def kick(at,vol=.68):
    t=seq(.48)
    punch=s(tau*(49*t+2.01*(1-exp(-t*42))+.27*(1-exp(-t*417))))+.25*noise(t,2400)*exp(-t*290)
    put(at,np.tanh(punch*1.64)*env(t,.0008,.118,.053),vol,0,.062)
def clap(at,vol=.23):
    for i in range(3):
        t=seq(.195)
        put(at+.0108*i,noise(t,8200,820)*env(t,.001,.012 if i!=2 else .033),vol,u(-.38,.38),.41)
    put(at,s(tau*t*194)*env(t,.001,.061),vol*.71)
def hat(at,vol=.062,d=.023):
    t=seq(.173);put(at,noise(t,13700,6100)*env(t,.0008,d),vol,u(-.37,.37),.14)
def hit(at,vol=1):
    t=seq(1.54)
    put(at,np.tanh(s(tau*(42*t+2.7*(1-exp(-t*28))))*1.4)*env(t,.002,.29),vol*.85,0,.15)
    put(at,noise(t,227)*env(t,.001,.205),vol*.44,.02,.5)
    put(at,noise(t,5800,560)*env(t,.0005,.064),vol*.31,.06,.47)
    put(at,noise(t,2650,305)*env(t,.006,.42),vol*.11,-.06,.65)
def whoosh(at,d,v,pan=1,high=1):
    t=seq(d)
    f=t/d
    rise=np.sin(np.pi*f)**2
    for side in (-1,1):
        m=np.sqrt(1+side*(2*f-1)*pan)
        tone=noise(t,810,190)*.49+noise(t,3745,860)*(.23+.25*rise)+.46*noise(t,240,46)
        tone+=.15*s(ph((400-290*f)*high))+.075*s(ph((1000-830*f)*high))
        put(at,tone*rise*m,v,side*.73,.34)
def crack(at,vol=1):
    for j in range(14):
        t=seq(.131)
        a=u(.0028,.016)
        f=u(700,3000)
        x=noise(t,10800,1700)*.78+s(tau*f*t+.4*s(t*400))+.41*s(tau*f*1.78*t)
        put(at+.14*(j/13)**1.92,x*env(t,.00015,a),vol*u(.074,.247),u(-.45,.45),.23)
def riser(at,d,vol,pan=0):
    t=seq(d);r=t/d
    hz=(100+430*r**1.7)
    a=s(ph(hz))+.55*s(ph(hz*1.507))+.36*s(ph(hz*2))+.16*s(ph(hz*4.02))
    put(at,(a+noise(t,5300,352)*.7+noise(t,1287)*.98)*r**1.52*np.minimum(1,(1-r)*26),vol,pan,.58)
def sparkle(at,notes,gap=.057,vol=.118):
    for i,n in enumerate(notes):
        note(at+gap*i,n,.694,vol*(1-.38*i/len(notes)),u(-.65,.65))
# 120 BPM. Original score for the 16 second rescue trailer.
for bar,(root,third) in enumerate([(37,3),(33,4),(40,4),(35,4),(37,3),(33,4),(35,4),(37,3)]):
    a=bar*2
    for p,j in enumerate([0,7,third+12,14]):
        note(a+.012*p,root+12+j,2.035,.059,(-1)**p*.59,'air')
    for j in range(8):
        t=a+.25*j
        if j in ([0,3,6] if bar==0 else [0,2,4,6] if bar not in (1,3) else [0,2,4,5,6]):kick(t,.635)
        if j in (2,6):clap(t,.242)
        if j%2:hat(t,.089,.034)
        if j==7 and bar in [0,3,5]:hat(t+.125,.063);hat(t+.19,.045)
        note(t+.012,root+(12 if j in (3,7) else 0),.235,.355 if j%2==0 else .282,0,'bass')
        note(t+.004,root+24+[0,7,third+12,12,7,14,third+12,7][j],.266,.128 if j%2 else .093,(-1)**j*.48,'pluck')
    melody=[[76,None,73,71,None,68,71,None],[69,None,73,76,None,69,None,None],
            [80,76,None,71,73,None,76,78],[78,None,75,71,None,75,None,None],
            [80,85,None,83,80,76,80,None],[81,76,73,None,71,None,73,76],
            [78,75,None,71,78,83,80,78],[76,None,73,68,73,None,None,None]][bar]
    for j,n in enumerate(melody):
        if n is not None:
            note(a+j*.25,n,.34 if j<7 else .237,.121 if bar<2 else .165,-.08,'lead')
            if bar>=2:note(a+j*.25,n-12,.34,.087,.06,'lead')
hit(.015,.42);sparkle(.055,[73,80,83,85],.053,.104)
riser(1.05,.91,.114);whoosh(1.68,.74,.205);whoosh(2.42,.66,.189,-1)
for a in [3,7]:
    for j in range(3):
        at=a+.06+j*.245
        hit(at,.35+j*.055);crack(at,.64);whoosh(at-.13,.176,.24,1 if j%2 else -1,1.3)
    riser(a+.27,.695,.127)
for a,notes in [(4,[76,80,83,88,92]),(8,[73,76,80,85,88]),(11,[69,73,76,81]),(13,[71,75,78,83])]:
    hit(a,.697);sparkle(a+.073,notes,.067,.153)
    whoosh(a-.22,.48,.145,-1)
    if a==4 or a==8:
        crack(a,.71)
        whoosh(a+.09,.65,.133)
        sparkle(a+1.50,notes[::-1],.057,.115)
whoosh(6.6,.59,.131)
whoosh(15.47,.485,.182)
sparkle(14.55,[80,76,85],.092,.133)
# ambience
for j in range(2):
    t=seq(1.62)
    ir=noise(t,7336,193)*exp(-t*5.17)*np.minimum(t/.056,1)
    ir/=np.linalg.norm(ir)
    mix[:,j]+=signal.fftconvolve(room[:,j],ir)[:N]*.61
    mix[6917:,j]+=.196*room[:-6917,1-j]
    mix[13023:,j]+=.119*room[:-13023,j]
mix=signal.sosfilt(signal.butter(2,34,'highpass',fs=F,output='sos'),mix,axis=0)
mix=np.tanh(.98*mix)*.84
mix*=np.minimum(1,seq(16)/.007)[:,None]*np.minimum(1,(16-seq(16))/.135)[:,None]
write('public/audio.wav',F,(mix*32767).astype('int16'))
