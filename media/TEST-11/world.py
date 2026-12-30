from mesh import *
import random
rng=random.Random(44)
R=rng.uniform
pick=rng.choice
gold='ffb409';lemon='ffe129';sunny='fff8aa';ice='76fffb';blue='1054d6';ink='091344'
def star(m,s,col=sunny):
    draw('gem',m@S(s*.31,s*1.52,s*.22),col,3)
    draw('gem',m@S(s*1.13,s*.31,s*.22),col,3)
def spear(m,t):
    # dark cobalt wrapped shaft and inlaid gold head
    line(m,(-6.3,0,0),(-1.07,0,0),.097,'083cb4','rod',1)
    for i in range(4):
        k=pi*i/2
        line(m@X(k),(-6.22,.095,0),(-1.34,.095,0),.014,'24d7ff','rod',3)
    for x in [-6,-5.69,-5,-4.78,-3.15,-3.,-2.85,-1.93,-1.73,-1.56,-1.48]:
        line(m,(x,0,0),(x+.078,0,0),.127,gold,'rod',1)
    for j in range(14):
        line(m@T(-4.65+.097*j,0,0)@Z(.4),(-.048,0,0),(.048,0,0),.119,['1c1856','6132aa'][j%2],'rod')
    line(m,(-1.55,0,0),(-1.26,0,0),.186,lemon,'rod',1)
    line(m,(-1.39,0,0),(-1.32,0,0),.196,'ff8c09','rod',1)
    for k in [0,pi]:
        q=m@X(k)
        draw('gem',q@T(-1.39,.181,0)@S(.115,.093,.10),'01fffa',3)
        draw('gem',q@T(-1.24,.241,0)@Z(.75)@S(.41,.14,.12),gold,1)
        draw('gem',q@T(-1.28,.27,.12)@Z(.75)@S(.23,.05,.035),lemon,3)
        draw('gem',q@T(-5.99,.18,0)@Z(-.32)@S(.56,.13,.06),'01dafa',1)
    line(m,(-6.25,0,0),(-6.63,0,0),.118,gold,'cone',1)
    draw('blade',m,'ffb512',7)
    for k in [0,pi]:
        q=m@X(k)
        draw('blade',q@T(-.218,0,.076)@S(.742,.643,.83),'ab470a',1)
        draw('blade',q@T(-.251,0,.102)@S(.70,.545,.83),'00daf9',7)
        draw('gem',q@T(-.8,0,.235)@S(.35,.029,.03),'bbffff',3)
        star(q@T(-.3-.22*sin(t*7),.09,.205)@Z(.4+t),.047+.118*max(0,sin(t*11))**8,'fffccb')
mesh('blade',[(0,0,0),(-.994,.413,0),(-1.42,0,0),(-.994,-.413,0),(-.946,0,.176),(-.946,0,-.176)],[(i,(i+1)%4,4) for i in range(4)]+[((i+1)%4,i,5) for i in range(4)])
import json
models=json.load(open('models.json'))

def prep(name):
    for kind,cf,size,c,material in models[name]:
        x,y,z=cf[:3]
        q=T(x,y,z)
        q[:3,:3]=A(cf[3:]).reshape(3,3)
        yield kind,1 if x>0 else -1,q@S(*(A(size)*.5)),V(*c),6 if material=='Neon' else (2 if kind in ('Eye','Iris','Hoof') else 0)
bird,deer,gate=[list(prep(k)) for k in ('CinderKite','AuroraFawn','RescueVault')]
def pet(b,M,t):
    # Hinge the original Roblox parts at their shared joints.
    head=T(0,1.68,-.52)@Y(.14*sin(3.2*t))@X(sin(t*5)*.064)@Z(.071*cos(t*4.8))@T(0,-1.68,.52)
    drop=.02+.98*ease(.018,.053,abs((t+.36)%2.4-1.2))
    for k,i,q,c,m in bird if b else deer:
        p=M@Y(pi)
        if k in ('Wing','Plume','Ember'):
            p=p@T(i*.67,1.42,.34)@Z(i*(.49*sin(t*9.1)-.14))@T(-i*.67,-1.42,-.34)
        elif k in ('Leg','Hoof'):
            p=p@T(0,.82,0)@X(i*.19*sin(t*9.6)*(1 if q[2,3]>0 else -1))@T(0,-.82,0)
        elif k=='Tail':
            p=p@Y(.12*cos(12*t))@X(.1*cos(9.1*t))
        elif k not in ('Body','Bib','Star','Talon'):
            p=p@head
            if k in ('Eye','Iris','Catchlight'):
                p=p@T(0,2.04,0)@S(1,drop,1)@T(0,-2.04,0)
        batch['b' if k!='Eye' else 'soft'].append((p@q,c,m))
def environment(iceworld):
    batch.clear()
    r=random.Random(741)
    color='b7f5ff' if iceworld else '6bdf39'
    for i in range(-9,10):
        for j in range(-8,8):
            box(I,(i*2,-.25,j*2),(1,.25,1),color if (i+j)%2 else ('8dddeb' if iceworld else '56c72a'),'block',5)
    for x in range(-12,13):
        for z in range(-7,9):
            ball(I,(x+.5,0,z+.5),(.264,.061,.264),color,5,'rod')
    for j in range(-8,9):
        for side in (-1,1):
            high=r.uniform(2,7)
            x,z=j*2.7,-14+r.uniform(-1,1) if side==1 else 21
            box(I,(x,0,z),(1.54,high,1.5),'6261a0' if iceworld else 'aa502e','block',5)
            box(I,(x,high,z),(1.56,.31,1.51),color,'block',5)
            for x1,z1,y1 in [(x,z,high+.12),(r.choice([-1,1])*r.uniform(4.3,12),r.uniform(-11,-5),0)]:
                q=T(x1,y1,z1)@Y(r.uniform(-.48,.46))@S(r.uniform(.6,1.23))
                box(q,(0,1,0),(.26,1,.26),'60303c')
                for i in range(3):
                    a=1.28-.28*i
                    box(q,(0,2+i*.82,0),(a,.62,a),(['355796','5fc7ff','edffff'] if iceworld else ['09884d','2ac449','7cf326'])[i])
    for i in range(22):
        q=T(r.uniform(-30,30),r.uniform(7,19),-r.uniform(18,34))
        for j in range(3):
            box(q,(j*2, 1.1*(j%2),0),(2.6,1.2,2),'fffbea','soft',3)
    for k,i,q,c,m in gate:
        batch['block'].append((S(.34)@q,c,m))
    for i in range(32):
        box(Y(i*pi/16),(0,.065,3.8),(.35,.03,.067),['fff18e','9fffff'][i%2],'block',3)
    return dict(batch)
meadow,icefield=environment(False),environment(True)

def backdrop(env):
    for k,states in env.items():batch[k].extend(states)
def egg(m,t,dt,iceworld=False):
    for i in range(24):
        j=i%3;a=(i//3+.5)*pi/4
        d=max(dt,0);mult=max(.001,1-ease(.43,.91,d))
        if d>.91:break
        q=m
        if d>0:
            s=sin(a);c=cos(a)
            x,y,z=(s*.77,(j-1)*.84,c*.77)
            speed=1+(i%5)*.16
            q=m@T(x*d*speed*3.7, (y*3.7+3.1)*d*speed-d*d*4.9,z*d*speed*2.1)@T(x,y,z)@Z(s*d*5.7)@X((j-1)*d*6.2)@Y(d*sin(i)*6)@S(mult)@T(-x,-y,-z)
        draw('piece'+str(i),q,'fff9da',8 if iceworld else 4)
def glints(t,pal,count=96):
    for j in range(count):
        u=(j*.61803+t*.34)%1
        a=j*92.61+t*.38
        rad=2.2+(j%17)*.236
        x=rad*cos(a);z=rad*sin(a)-1
        y=u*9-.1
        if z>-.5 and abs(x)<2.13:continue
        size=.064*(1+.5*sin(j+6*t))*sin(pi*u)
        if j%5:draw('gem',T(x,y,z)@Y(t*4+j)@Z(.21)@S(size*.6,size,size*.6),pal[j%len(pal)],3)
        else:star(T(x,y,z)@Z(t*.6),size*1.6,pal[j%len(pal)])
def blast(dt,pal,at):
    if not 0<dt<1.6:return
    q=T(*at)
    for i in range(122):
        m=q@Y(i*5.31)@Z(.85*sin(i*1.75)+.2)
        speed=6+i%9
        s=.034+.008*(i%7)
        draw('gem',m@T(speed*dt,-dt*dt*6,0)@X(i+dt*6)@S(s*(2+5*exp(-dt*5)),s,s),pal[i%len(pal)],3)
    if dt<.53:
        for i in range(64):
            box(q@X(.29)@Y(i*.098175),(0,0,dt*13),(dt*.65,.06*(1-dt/.54),.069),pal[i%3],'block',3)
def pedestal(c0,c1):
    for y,r,h,c,k in [(-.63,3.12,.32,c0,1),(-.34,3.09,.05,c1,3),(-.21,3.08,.087,c0,1),(-.085,2.81,.057,c1,3),(-.044,2.72,.05,c0,1)]:
        ball(I,(0,y,0),(r,h,r),c,k,'tube')
def scene(t):
    batch.clear()
    roll=flash=speed=burst=0.
    aim=V(0,2.55,0)
    fov=48
    warm=['ff8f14','fff794','ff4649','fffefe']
    cool=['4efff7','c1cfff','ff9afa','ffffff']
    if t<2. or t>=15.73:
        u=t if t<2 else t-16
        backdrop(meadow)
        a=.235*sin(u*2-.42)
        d=8.58+3.16*ease(.04,1.13,u)-2.34*ease(1.46,2,u)
        at=aim;cam=at+V(d*sin(a),.78+1.12*sin(2.5*u),d*cos(a))
        roll=.062*sin(3*u)
        egg(T(0,2.63+.098*sin(6*u),0)@Z(.029*sin(14*u))@Y(u*.61)@S(1.97,2.53,1.97),t,-1)
        for i in (-1,1):
            q=T(i*(.75+.17*sin(u*6+i)),1.66+.16*sin(4*u+i),3.51)@Y(pi*.5+i*.48)@Z(.36)@X(.49*i+.28*u)@S(.84)
            spear(q,t)
        glints(t,cool+warm)
        speed=.7*ease(1.45,2,u)
        flash=max(.64*ease(1.89,2,u),.68*(1-ease(-.27,-.11,u)) if t>15 else 0)
    elif t<3:
        backdrop(meadow)
        u=t-2
        p=V(-7+12*u,3.21+.53*sin(pi*u),0)
        m=T(*p)@Z(.12*cos(pi*u))@X(-.09+u*5.98)
        spear(m,t)
        for i in range(3):
            for j in range(30):
                q=m@X(j*.18+i*2.094+t*6)@T(-1.28-j*.21,.19+j*.012,0)@Y(.28)
                draw('gem',q@S(.24,.044*(1-j/31),.049*(1-j/31)),['ffec41','ffab00','00eaff'][i],3)
        at=p+V(-.82-.36*u,.06,0.)
        cam=at+V(1.51-4*ease(0,1,u),-.75+1.25*u,4.61+.84*u)
        fov=43+6*sin(pi*u);roll=.195+.1*sin(u*5)
        speed=1.;flash=.64*(1-ease(2,2.15,t));aim=p
    elif t<4 or 7<=t<8:
        cold=t>=7
        u=t-(7 if cold else 3)
        backdrop(icefield if cold else meadow)
        shake=sum(exp(-17*(u-h)) if u>=h else 0 for h in (.06,.31,.55))
        egg(T(0,2.61,0)@Z(.086*sin(u*57)*shake)@S(1.91,2.52,1.91),t,u-1,cold)
        for i,(x,y) in enumerate([(-.77,2.54),(.95,1.95),(.31,3.61)]):
            s=-1 if i==0 else 1
            q=T(x,y,1.51)@Y(pi/2+s*.59)@Z([.35,.2,-.32][i])@T(min(0,(u-.06-.246*i)*43),0,0)@X(i*.81)@S(.76)
            spear(q,t)
        at=aim+V(-.18+shake*.08*sin(u*84),.064*shake*sin(u*77),0)
        cam=at+V(-2.87+4.12*u,1.62-1.98*u,11-3.55*u-shake*.62)
        roll=.06*cos(u*6.28)+.023*shake
        glints(t,cool if cold else warm)
        burst=.66*ease(.2,1,u);speed=.79*u
        flash=.67*ease(.86,1,u)+.18*shake
    elif t<11:
        b=t<7
        u=t-(4 if b else 8)
        pal=warm if b else cool
        pedestal('731e4a' if b else '27358a','ffc02e' if b else '00fff2')
        egg(T(0,2.61,0)@S(1.91,2.52,1.91),t,u,not b)
        y=.64+.29*sin(5.1*u) if b else .062+.33*abs(sin(4.8*u))
        q=T(0,y-1.22*(1-ease(0,.42,u)),0)@Y(.21*sin(u*3.8)+(1-ease(.1,.75,u))*4.26)@S(.19+.81*ease(0,.38,u))
        pet(b,q,u)
        blast(u,pal,aim);glints(t,pal,169)
        near=ease(1.37,1.64,u)*(1-ease(1.74,2.45,u))
        a=(.68*cos(u*2.03)+.087)*(-1 if b else 1)
        d=(12.27 if b else 10.32)+1.2*cos(3*u)-2.22*near-3.63*ease(2.74,3,u)
        at=V(0,2.37+.19*sin(u*4.71),0)
        cam=at+V(d*sin(a),1.51*cos(u*2.63)+.32,d*cos(a))
        roll=.058*sin(u*3.26);burst=.61*exp(-u*2.1)+.14;speed=.8*exp(-u*2.17)
        flash=.73*(1-ease(0,.18,u))+.64*ease(2.86,3,u)
    else:
        u=t-11
        pal=cool+warm
        pedestal('392472','ff9efc')
        glints(t,pal,210)
        blast(u,pal,aim)
        blast(u-2,pal,aim)
        d=14.24+.61*sin(u*4.1)-3*exp(-u*6.7)-1.51*exp(-abs(u-2)*5)
        a=.25*sin(2*u)
        at=V(0,2.96+.12*sin(3*u),0)
        cam=at+V(d*sin(a),1.73+.73*cos(2*u),d*cos(a))
        for i in (-1,1):
            x=i*(1.37+.11*cos(u*3.7+i)+3.7*(1-ease(0,.36,u)))
            y=2.09+.18*sin(5*u) if i<0 else .19*abs(sin(u*4.8))
            pet(i<0,T(x,y,-.21 if i<0 else .71)@Y(-i*.48)@S(.84 if i<0 else .84),u+i+1)
        roll=.044*sin(3*u)
        burst=.16+.5*exp(-u*2.)+.46*exp(-abs(u-2)*3)
        flash=.58*(1-ease(0,.2,u))+.68*ease(4.6,4.73,u)
    return cam,at,roll,fov,aim,flash,speed,burst,0.,0.
