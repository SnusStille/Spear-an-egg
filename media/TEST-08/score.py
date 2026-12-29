import os
os.environ['OPENBLAS_NUM_THREADS']='1'
import numpy as np
from scipy import signal
from scipy.io.wavfile import write
F=48000
N=12*F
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
# 150 bpm, four reveals and a turnaround.
for i,root in enumerate([38,34,41,36,38]):
    a=i*2.4
    if i:whoosh(a-.38,.52,.186,1)
    hit(a,.413)
    sparkle(a+.064,[root+36,root+43,root+48,root+55],.054,.126)
    for n in [0,7,15 if i in (0,4) else 16,22]:
        note(a,root+n+12,2.4,.046,u(-.6,.6),'air')
    for j in range(6):
        b=a+.4*j
        if j in [0,2,3,4]:kick(b,.71)
        if j%2:clap(b,.225)
        hat(b+.2,.087)
        if j in (2,4):hat(b+.3,.051);hat(b+.35,.037)
        note(b+.014,root+(12 if j==3 else 0),.369,.396,0,'bass')
        note(b+.2,root+24+[0,7,12,7,12,19][j],.195,.172,(-1)**j*.32,'pluck')
    for n,k,length in [(0,67,.28),(.75,69,.20),(1.5,74,.36),(2.5,72,.19),(3,69,.29),(4,67,.21),(4.5,[65,69,77,76,74][i],.44)]:
        note(a+n*.4,k+(12 if i==3 else 0),length,.141,-.09,'lead')
    if i==3:riser(a+1.23,1.12,.14)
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
mix*=np.minimum(1,seq(12)/.007)[:,None]*np.minimum(1,(12-seq(12))/.414)[:,None]
write('audio.wav',F,(mix*32767).astype('int16'))
