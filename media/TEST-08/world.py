from mesh import *
import random
rng=random.Random(44)
R=rng.uniform
pick=rng.choice
gold='ffb409';lemon='ffe129';sunny='fff8aa';ice='76fffb';blue='1054d6';ink='091344'
def star(m,s,col=sunny):
    draw('gem',m@S(s*.31,s*1.52,s*.22),col,3)
    draw('gem',m@S(s*1.13,s*.31,s*.22),col,3)
aqua='00d5fc';muzzle='95f5ff';cyan='009df4';azure='0061ea';bl='163597';pink='ff5b83'
wpts=[(0,0),(.71,1.),(1.11,.79),(1.54,.34),(1.73,-.08),(1.32,.08),(.997,.015),(.84,-.23),(.62,-.13),(.36,-.16),(.23,-.33)]
wp=[(*p,0) for p in wpts]+[(.69,.325,.135)]
mesh('wing',wp,[(11,(j+1)%11,j) for j in range(11)])
def wing(m,t,k):
    flap=t*11.57
    q=m@T(k*.62,-.16,-.084)@S(k,1,1)@Z(.13+sin(flap)*.35)@Y(.12+.56*cos(flap))
    draw('wing',q,'1e79fe',1)
    for i,j in [(0,1),(1,2),(2,3),(3,4),(1,7),(1,10)]:
        line(q,wp[i],wp[j],.067 if i<4 and j<5 else .033,bl,'rod')
    for j in [1,2,3]:ball(q,wp[j],(.067,.07,.07),bl)
    line(q,(.66,.94,0),(.86,1.25,0),.105,gold,'cone',1)
def dragon(m,t):
    # Body and tail
    b=m@X(-.09+.062*sin(t*5))
    box(b,(0,-.469,0),(.641,.681,.553),cyan,'soft')
    box(b,(0,-.57,.246),(.533,.531,.43),muzzle,'soft')
    for i in range(2):
        ball(b,(0,-.657-.174*i,.673-.051*i),(.271-.06*i,.023,.024),'34ccdf')
    for k in (-1,1):
        wing(b,t,k)
        arm=b@T(k*.587,-.244,.20)@Z(k*(.43+.34*sin(t*8.15)))@X(-.63+.19*cos(t*7))
        box(arm,(0,-.28,0),(.213,.356,.226),aqua,'soft')
        for i in range(3):
            ball(arm,((i-1)*.122,-.56,.083),(.078,.122,.11),'cdffff',1)
        leg=b@T(k*.366,-.853,.096)@X(-.36+k*.25*sin(t*5))@Z(k*.24)
        box(leg,(0,-.162,0),(.247,.308,.304),cyan,'soft')
        box(leg,(0,-.296,.115),(.273,.191,.30),aqua,'soft')
        for j in [-1,0,1]:
            ball(leg,(j*.151,-.265,.366),(.076,.097,.118),'edffea')
    tail=b@T(.1,-.817,-.36)@Y(-.81)@X(-.25)
    for j in range(7):
        tail=tail@X(.14+.126*sin(t*5-j*.33))@Y(-.104)@T(0,0,-.211)
        s=.23-.017*j
        ball(tail,(0,0,0),(s,s,.234),cyan)
        if j%2==1:draw('gem',tail@T(0,s,0)@S(.11,.151,.093),blue)
    draw('gem',tail@T(0,0,-.21)@S(.214,.196,.317),gold,1)
    # Head, eyes and horns
    q=m@T(0,.468,.165)@Y(.13*sin(t*3.1)+.38*(1-ease(6.11,7.17,t)))@Z(.11*sin(t*3.37))@X(-.004+.08*cos(t*5.25))
    box(q,(0,0,0),(1.026,.837,.817),aqua,'soft')
    for i in range(3):
        crest=q@T(0,.833-.028*i,-.37*i)@X(-.45-.17*i)
        draw('gem',crest@S(.315-.047*i,.494-.065*i,.308),blue,1)
    for k in [-1,1]:
        a=q@T(.68*k,.61,0)@S(k,1,1)
        line(a,(0,0,0),(.281,.354,0),.256,gold,'taper',1)
        ball(a,(.273,.34,0),(.148,.145,.143),gold,1)
        line(a,(.272,.337,0),(.312,.716,-.136),.155,lemon,'cone',1)
        box(a@T(.312,-.482,-.161)@Z(.63),(0,0,0),(.239,.269,.163),cyan,'soft')
        blink=max([exp(-((t-j)/.063)**2) for j in (6.84,8.35,10.76)])
        e=q@T(k*.53,.037,.747)@Y(k*.216)@Z(.052*k)@S(1,1-.94*blink,1)
        ball(e,(0,0,0),(.302,.392,.134),ink)
        ball(e,(0,0,.026),(.285,.365,.127),'ffffff',6)
        ball(e,(-k*.023,-.01,.064),(.242,.335,.106),'030933')
        ball(e,(-k*.022,-.162,.125),(.173,.147,.05),'16248f')
        ball(e,(-.056,.118,.157),(.079,.094,.037),'ffffff',3)
        ball(e,(.076,-.086,.164),(.045,.054,.024),'dcffff',3)
        ball(q,(k*.77,-.248,.754),(.118,.05,.041),'ff8dab',6)
    box(q,(0,-.361,.677),(.709,.358,.29),muzzle,'soft')
    # smile
    o=q@T(0,-.43,.956)@S(1,1+.11*sin(t*7),1)
    ball(o,(0,0,0),(.344,.257,.062),ink)
    ball(o,(0,.002,.025),(.31,.229,.05),'771030')
    ball(o,(0,-.103,.061),(.233,.121,.043),pink,6)
    for k in (-1,1):
        line(o,(.205*k,.148,.055),(.194*k,.009,.071),.054,'fffff6','cone',6)
        ball(q,(.231*k,-.186,.891),(.294,.142,.137),'a6fbff')
        ball(q,(.122*k,-.157,1.022),(.028,.046,.017),ink)

def eyes(m,t,col):
    for k in (-1,1):
        blink=1-.9*exp(-((t-1.6)/.041)**2)
        q=m@T(.46*k,-.045,.693)@Y(.17*k)@Z(.13*k)@S(1,blink,1)
        for xyz,size,c,l in [((0,0,0),(.302,.345,.161),ink,0),((0,-.013,.044),(.268,.312,.156),col,6),((0,.016,.097),(.214,.262,.126),'0b072e',0),((-.059,.095,.2),(.081,.089,.04),'ffffff',3),((.08,-.086,.199),(.035,.044,.024),'eaffff',3)]:
            ball(q,xyz,size,c,l)

def plumage(m,t,cosmic):
    for k in (-1,1):
        w=m@T(.4*k,-.091,-.16)@S(k,1,1)@Z(.19+sin(t*8.15)*.37)@Y(.18+.21*cos(t*8.15))
        for j in range(7):
            q=w@T(.34,.26,.08*j)@Z(.91-j*.23)
            l=1.77-.105*j
            draw('gem',q@T(l*.49,0,0)@S(l*.64,.274,.14),(['e10046','fe3416','ff8219'] if not cosmic else ['480aae','843eff','00caff'])[j%3],1)
            draw('gem',q@T(l*.78,0,.052)@S(l*.39,.117,.102), 'ffe228' if not cosmic else '81fffa',6)
        ball(w,(.43,.175,.44),(.42,.34,.165),gold,1)

def phoenix(m,t):
    b=m@T(0,-.42,-.19)@X(-.18)
    for k in range(-2,3):
        q=b@T(k*.25,-.61,-.22)@Z(.22*k+.15*sin(t*5+k*.47))@X(.4)
        l=1.17-.15*abs(k)
        draw('gem',q@T(0,-l*.54,0)@S(.232,l,.11),'ee1646',1)
        draw('gem',q@T(0,-l*.54,.044)@S(.124,l,.101),lemon,6)
    box(b,(0,0,0),(.64,.77,.62),'f63509','soft')
    ball(b,(0,-.12,.39),(.49,.59,.32),'ffc82a')
    plumage(b,t,False)
    for k in (-1,1):
        for j in [-1,0,1]:
            line(b,(k*.35+.116*j,-.59,.11),(k*.35+.15*j,-.84,.43),.113,gold,'taper',1)
    q=m@T(0,.492,.07)@Z(.12*sin(t*4.32))
    box(q,(0,0,0),(.89,.74,.72),'ff380b','soft')
    box(q,(0,-.24,.16),(.858,.51,.603),'ffbd1b','soft')
    eyes(q,t,'8dfbff')
    for k in [-1,1]:
        draw('gem',q@T(.43*k,.32,.781)@Z(.42*k)@S(.54,.138,.083),'950233')
        for i in range(3):
            draw('gem',q@T(k*.825,.13-i*.19,0)@Z(k*(.88-i*.23))@S(.52-i*.046,.154,.182),'ff8d00',1)
    for i in [-1,0,1]:
        a=q@T(.31*i,.733,.02)@Z(-i*.52)@X(-.5+.09*sin(t*7))
        draw('gem',a@T(0,.21,0)@S(.276,.80-.15*abs(i),.22),'ff5800',1)
        draw('gem',a@T(0,.34,.086)@S(.146,.659-.15*abs(i),.19),lemon,6)
    draw('gem',q@T(0,-.29,.89)@X(-.18)@S(.28,.194,.425),gold,1)
    draw('gem',q@T(0,-.49,.84)@S(.191,.116,.27),'e65208')
    draw('gem',q@T(0,.411,.75)@S(.152,.236,.125),'fff783',3)

def serpent(m,t):
    for j in range(32):
        a=j*.205
        d=.45-.009*j
        x=(.78+.115*a)*sin(a*1.9-t*3)*min(1,a*1.4)
        z=-.51-.59*(1-cos(a*1.9-t*3))
        q=m@T(x,.72-a*.51,z)@Z(-.32*cos(a*1.9-t*3))
        ball(q,(0,0,0),(d,d,d),'01c361' if j%4 else gold,1)
        ball(q,(0,-.01,d*.69),(.718*d,d*.77,d*.461),'afff86')
        if j%2==0:draw('gem',q@T(0,d*.92,0)@S(.19,d,.17),'28ff9c',6)
    q=m@T(0,.59,0)@Z(.145*cos(t*3))@Y(.21*sin(t*3))
    box(q,(0,0,0),(1.001,.736,.727),'07d97e','soft')
    for k in (-1,1):
        h=q@T(k*.64,.521,0)@S(k,1,1)
        line(h,(0,0,0),(.47,.81,-.32),.178,gold,'taper',1)
        line(h,(.24,.43,-.18),(.817,.73,-.133),.126,gold,'cone',1)
        line(h,(.47,.81,-.32),(.39,1.24,-.64),.106,lemon,'cone',1)
        for i in range(5):
            draw('gem',h@T(.376,-i*.25,.06)@Z(.89-.29*i)@S(.628,.248,.197),['065255','0caf62','8eea0b'][i%3],1)
        draw('gem',h@T(-.13,-.242,.761)@Z(.34)@S(.555,.131,.072),'005338')
        for j in range(11):
            a=.57+j*.117
            ball(q,(a*k,-.54+.247*sin(j*.47+t*4),.746),(.079-j*.005,)*3,lemon,6)
    eyes(q,t,'fceb04')
    box(q,(0,-.43,.71),(.564,.275,.384),'c8ff6d','soft')
    for k in (-1,1):
        ball(q,(k*.167,-.345,1.075),(.051,.042,.024),'154062')
        line(q,(k*.34,-.596,.972),(k*.32,-.93,.949),.117,'ffffff','cone',6)
    draw('gem',q@T(0,.419,.733)@S(.234,.326,.153),gold,1)
    draw('gem',q@T(0,.419,.817)@S(.139,.21,.122),ice,3)

def emperor(m,t):
    plumage(m@T(0,-.5,-.227),t,True)
    box(m,(0,-.6,0),(.64,.748,.567),'331678','soft')
    for k in (-1,1):
        for a in range(4):
            q=m@T(k*(.26+a*.22),-.77,-.5-a*.1)@Z(k*(.5+a*.21+.21*sin(t*4+a)))@X(.42)
            draw('gem',q@T(0,-.78,0)@S(.29,1.316,.28),['9b0aff','016eff','3ce6ff','ed1fb7'][a],1)
            draw('gem',q@T(0,-1.63,.025)@S(.171,.587,.176),ice,6)
        b=m@T(k*.54,-.74,.19)@Z(k*.34)@X(-.41+.17*sin(t*5))
        box(b,(0,0,0),(.221,.494,.224),'8436ff','soft')
        box(b,(0,-.31,0),(.251,.112,.262),gold,'b',1)
        box(b,(0,-.56,.12),(.262,.222,.32),'fae9ff','soft')
    q=m@T(0,.31,.16)@Y(.21*sin(3*t))@Z(.09*cos(t*3))
    for k in (-1,1):
        b=q@T(.793*k,.624,0)@S(k,1,1)@Z(-.44+.084*sin(t*5))
        for z,s,c in [(0,1,'4c1294'),(.092,.84,gold),(.17,.636,'ff71fb')]:
            draw('gem',b@T(0,0,z)@S(.488*s,1.006*s,.361*s),c,1)
    box(q,(0,0,0),(1.05,.81,.706),'6722ec','soft')
    box(q,(0,-.293,.167),(.927,.521,.551),'f7cdff','soft')
    eyes(q,t,'26ebfe')
    for k in (-1,1):
        ball(q,(k*.132,-.357,.749),(.174,.132,.086),'ffffff',6)
        star(q@T(.793*k,-.291,.752),.084,lemon)
    draw('gem',q@T(0,-.263,.84)@S(.122,.091,.077),'321249')
    draw('gem',q@T(0,.429,.7)@S(.173,.252,.114),gold,1)
    draw('gem',q@T(0,.429,.772)@S(.092,.16,.081),ice,3)
    crown=q@T(0,.933+.05*sin(5*t),.05)@Y(t*.65)
    draw('tube',crown@S(.52,.12,.52),gold,1)
    for i in range(8):
        d=crown@Y(i*pi/4)@T(0,.172,.482)
        draw('gem',d@S(.228,.427 if i%2 else .317,.119),lemon,1)
        draw('gem',d@T(0,.02,.094)@S(.099,.139,.076),['0afff3','eb1a75'][i%2],6)
    star(m@T(0,-.665,.65)@Z(t),.259,lemon)
    for j in range(12):
        a=t*1.7+j*pi/6
        star(m@T(sin(a)*1.885,cos(a)*1.86,-1.05)@Z(-a),.164 if j%2 else .071,ice if j%2 else gold)

particles=[(R(0,2*pi),R(0,1),R(.25,.68),R(-2.7,.58),R(.027,.113)) for _ in range(103)]
def scene(t):
    batch.clear()
    i=min(3,int(t/2.4))
    u=t-i*2.4
    duration=4.8 if i==3 else 2.4
    left=duration-u
    start=1-ease(-.16,.47,u)
    end=ease(0,.4,.4-left)
    beat=exp(-(u%.4)*12)
    at=V(0,-.17 if i in (0,3) else -.28,0)
    a=.53*sin(3.1*u+.12)-.78*start+.4*end
    distance=(6.99 if i!=2 else 6.84)-2.94*start-.41*sin(u*3.4)-2.37*end-.174*beat
    if i==3: distance-=1.56*exp(-((u-2.22)/.395)**2)
    cam=V(sin(a)*distance,.5+.74*sin(u*4+i),cos(a)*distance)
    m=T(0,.12*sin(5*u),0)@Y(a*.55+.21*sin(u*4.3))@Z(.078*sin(4*u))
    [dragon,phoenix,serpent,emperor][i](m,u+8 if not i else u)
    for j,(angle,seed,vel,z,s) in enumerate(particles):
        a=angle+t*.34
        p=(seed+t*vel)%1
        radius=1.536+p*5.13
        q=T(radius*cos(a),radius*sin(a),z)@Z(t*vel*4+angle)
        c=[['b8ffff','ffec2a'],['fff8aa','ff8b10'],['bfff0a','81ffed'],['ffd541','4ffcff']][i][j%2]
        if j%3:star(q,s*(.42+.66*sin(t*5+angle)**2),c)
        else:draw('gem',q@Y(3*t)@S(s,s*2.6,s),c,1)
    return cam,at,.13*sin(3*u+i)-.25*start+.26*end,57,at,.34*end,.59+.38*beat,.37+.24*beat,0,0
