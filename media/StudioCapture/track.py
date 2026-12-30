"""One More Throw — original 128 bpm studio cut. No samples or network dependencies.
Python 3 + numpy, scipy and FFmpeg built with flite. Writes AAC-LC for the offline edit.
"""
import numpy as np
from scipy import signal
from pathlib import Path
import subprocess as sp
from functools import lru_cache

R = 48000
B = 60/128
N = round(R*B*32)
rng = np.random.default_rng(9521)
song = np.zeros((N,2))
vox = np.zeros_like(song)
duck = np.ones(N)
pi = np.pi
def tline(sec): return np.arange(round(sec*R))/R
def window(t,attack,decay): return np.minimum(t/attack,1)*np.minimum((t[-1]-t)/decay,1)
def hz(note): return 440*2**((note-69)/12)
def wave(t,f): return np.sin(2*pi*t*f)
def noise(t,f,band='highpass'):
    return signal.sosfilt(signal.butter(3,f,btype=band,fs=R,output='sos'),rng.standard_normal(len(t)))
def put(beat,s,level,pan=0,layer=song):
    i=round(beat*B*R)
    m=min(len(s),N-i)
    if m>0: layer[i:i+m] += (level*s[:m,None])*np.sqrt([1-pan,1+pan])
def kick(b,g=1):
    t=tline(.32)
    a=np.sin(2*pi*(48*t+2.2*(1-np.exp(-43*t))+0.17*(1-np.exp(-330*t))))
    put(b,np.tanh(1.7*a)*window(t,.0009,.074)*np.exp(-8*t)+.18*noise(t,2200)*np.exp(-410*t),.89*g)
    i=round(b*B*R)
    duck[i:i+len(t)]*=1-.88*np.exp(-15*t[:N-i])
def clap(b):
    t=tline(.24)
    for p in (1,-1):
        a=noise(t,[900,9000],'bandpass')
        env=sum(np.exp(-abs(t-j)*440) for j in (.007,.016,.028))
        put(b,a*(env+.54*np.exp(-21*t))*window(t,.002,.025),.24,p*.73)
    put(b,wave(t,205)*np.exp(-39*t),.24)
def hat(b,level,open=False):
    t=tline(.18 if open else .07)
    a=noise(t,[6550,14800],'bandpass')
    put(b,a*np.exp((-22 if open else -77)*t)*window(t,.001,.02),level,rng.uniform(-.55,.55))
def bass(b,n,d):
    t=tline(B*d)
    p=2*pi*hz(n)*(t+.0007*(1-np.exp(-70*t)))
    a=np.sin(p)+.31*np.sin(2*p)+.19*np.sin(3*p+.42)+.14*np.sin(4*p)
    put(b,np.tanh(1.5*a)*window(t,.006,.055),.52,layer=vox)
def ping(b,n,vol=.16,l=.6,pan=.0):
    t=tline(l*B)
    p=2*pi*hz(n)*t
    a=np.sin(p+np.sin(2*p)*(.39+1.65*np.exp(-27*t)))+.14*np.sin(p*3.01)
    y=a*window(t,.002,.055)*np.exp(-7*t)
    put(b,y,vol,pan)
    put(b+.375,y,vol*.22,-pan)
    put(b+.75,y,vol*.08,pan)
def chord(b,notes,d,vol):
    t=tline(B*d)
    for j,n in enumerate(notes):
        for k in (-1,1):
            p=hz(n)*(1+k*.0034)*t
            a=sum(np.sin(2*pi*p*m)*np.exp(-t*m*3)/m for m in range(1,7))
            put(b,a*window(t,.011,.085),vol,k*.7,vox)
def rush(b,length):
    t=tline(B*length)
    for pan in (.88,-.88):
        s=noise(t,[900,9500],'bandpass')*(t/t[-1])**2
        put(b-length,s*window(t,.08,.019),.153,pan)
    put(b,wave(t,55+79*np.exp(-32*t))*np.exp(-6*t),.43)
    put(b,noise(t,3200)*np.exp(-8*t),.11)
@lru_cache(None)
def phrase(words,voice):
    raw=sp.check_output(['ffmpeg','-loglevel','error','-f','lavfi','-i','flite=text='+words+':voice='+voice,
        '-ar',str(R),'-ac','1','-f','f32le','-'])
    y=np.frombuffer(raw,'<f4').astype(float)
    i=np.where(abs(y)>.009)[0]
    return y[max(i[0]-400,0):i[-1]+500]
def say(b,words,pitch,voice='slt',gain=.52):
    a=phrase(words,voice)
    a=signal.resample(a,round(len(a)/pitch))
    t=np.arange(len(a))/R
    a=signal.sosfilt(signal.butter(2,[145,9300],fs=R,btype='bandpass',output='sos'),a)
    a=np.tanh(a*2.9/np.max(abs(a)))*window(t,.004,.014)
    put(b,a,gain)
    for side in (-1,1):
        put(b+.028,signal.resample(a,round(len(a)*(1+.012*side))),gain*.16,.79*side)
    for delay,vol,pan in [(.37,.14,.8),(.75,.085,-.8)]:
        put(b+delay,a,gain*vol,pan)
for b in (1.55,4,6,14,16,20,24,28,31.76):
    rush(b,1.3 if b in (4,16,28) else .52)
for b in (0,1.5,3.52,4,5.75,6.52,8,9.52,10,11.27,12,12.76,13.55,16,16.75,17.5,18.75,19.5,20,21.5,22,22.75,24,24.76,25.5,26.75,27.5,28,29.52,30,31.27):
    kick(b,.78 if b%1 else 1)
for b in (3,5,7,9,11,13,17,19,21,23,25,27,29,31): clap(b)
for i in range(4,32):
    if i in (14,15,28): continue
    hat(i+.5,.14,i%4==3)
    hat(i+.29,.054)
    if i%2: hat(i+.793,.079)
for b in (3.25,3.5,3.75,13.75,14,14.25,14.5,14.75,14.875,15,15.125,15.25,15.375,27.5,27.75,31,31.5):
    hat(b,.13)
changes=[(30,[54,57,61,68]),(33,[52,57,61,71]),(26,[54,57,62,64]),(28,[52,56,59,64]),
         (30,[54,57,61,68]),(26,[54,57,62,64]),(33,[52,57,61,71]),(28,[52,56,59,64])]
for i,(root,notes) in enumerate(changes):
    b=4*i
    chord(b,notes,1.6,.071)
    if i!=3: chord(b+2.48,notes,.48,.088)
    for at,len_,offset in ((0,.72,0),(.78,.45,12),(1.5,.87,0),(2.77,.6,7),(3.48,.46,12)):
        if i==3 and at>1.5:continue
        bass(b+at,root+offset,len_)
for j,(b,n) in enumerate([(0,85),(.69,81),(1.5,78),(2.3,76),(3.48,73),(4.5,73),(5.25,80),(6.5,76),(7.28,85),(7.78,83),(8.3,81),(9.22,78),(9.55,76),(10.5,74),(11.3,81),(12.48,80),(13.28,76),(13.79,73),(14.26,68),
                        (16.71,85),(17,83),(17.51,78),(18.3,81),(19.27,76),(19.75,78),(20.78,81),(21.48,86),(22.3,81),(22.8,78),(23.46,74),(24.71,88),(25,85),(25.5,81),(26.3,83),(26.5,85),(27.28,88),(27.78,92),(28.52,88),(29.27,83),(30.29,80),(30.77,76),(31.44,73)]):
    ping(b,n,.19 if b>=16 else .138,.83,(-1)**j*.39)
for b,text,pitch,voice in [(0,'Wait',1.18,'slt'),(1.08,'An egg?',1.12,'slt'),(3.9,'Throw it',1.13,'rms'),
        (6,'Go',1.33,'rms'),(6.75,'Go',1.49,'rms'),(7.5,'Go',1.65,'rms'),
        (10.62,'Oh',1.13,'slt'),(11.25,'Oh',1.35,'slt'),(14,'Pick one',1.13,'slt'),
        (16,'Ice',1.11,'rms'),(20,'Ocean',1.31,'rms'),(24,'Sky',1.48,'rms'),
        (28.2,'One',1.22,'slt'),(29.08,'more',1.25,'slt'),(30,'throw',1.37,'slt')]:
    say(b,text,pitch,voice)
for b in (15.82,19.86,23.84):
    t=tline(.26)
    put(b,np.diff(noise(t,740),prepend=0)*np.exp(-t*39),.112)
song += vox*duck[:,None]
song *= window(np.arange(N)/R,.004,.064)[:,None]
song=signal.sosfilt(signal.butter(2,32,btype='highpass',fs=R,output='sos'),song,axis=0)
song=.87*np.tanh(song*1.04)
sp.run(['ffmpeg','-loglevel','error','-y','-f','f32le','-ar',str(R),'-ac','2','-i','-',
        '-c:a','aac','-b:a','216k','-f','adts',str(Path(__file__).with_name('throw.aac'))],
        input=song.astype('<f4').tobytes(),check=True)
