from world import *
import moderngl as gl
import time,sys,subprocess
from pathlib import Path
w=int(os.getenv("WIDTH",1080));h=w*16//9
samples=int(os.getenv("MSAA",0))
ctx=gl.create_standalone_context(backend="egl")
print(ctx.info['GL_RENDERER'],w,h,samples,flush=True)
def program(v,f):
    return ctx.program(vertex_shader=Path(v+'.vert').read_text(),fragment_shader=Path(f+'.frag').read_text())
main=program('solid','solid')
shadow=ctx.program(vertex_shader='''#version 330
in vec3 p;
in mat4 model;
uniform mat4 lightvp;
void main(){gl_Position=lightvp*model*vec4(p,1.);}
''',fragment_shader='''#version 330
void main(){}''')
sky=program('full','sky');post=program('full','post')
skytri=ctx.vertex_array(sky,[]);quad=ctx.vertex_array(post,[])
zmap=ctx.depth_texture((2048,2048))
zmap.repeat_x=zmap.repeat_y=False
sfbo=ctx.framebuffer(depth_attachment=zmap)
fb=ctx.framebuffer(ctx.renderbuffer((w,h),samples=samples),ctx.depth_renderbuffer((w,h),samples=samples))
picture=ctx.texture((w,h),4);picture.repeat_x=picture.repeat_y=False
mid=ctx.framebuffer(picture)
out=ctx.simple_framebuffer((w,h),components=4)
logo=ctx.texture((1,1),4,None);logo.build_mipmaps()
objs={}
for k,(verts,inds) in geo.items():
    v=ctx.buffer(verts);i=ctx.buffer(inds)
    data=ctx.buffer(reserve=80*4400,dynamic=True)
    objs[k]=(data,ctx.vertex_array(main,[(v,'3f 3f','p','n'),(data,'16f 4f /i','model','color')],i),ctx.vertex_array(shadow,[(v,'3f 12x','p'),(data,'16f 16x /i','model')],i))
main['depthmap']=2;post['pic']=0;post['logo']=1
sun=norm(V(-.57,.82,.39))
main['sun'].value=tuple(sun)
def frame(t):
    cam,at,roll,fov,aim,flash,speed,burst,title,dim=scene(t)
    vp=projection(fov,w/h)@view(cam,at,roll)
    lightvp=S(.156,.156,-.01666)@T(0,0,45)@view(at+sun*45,at)
    sizes={}
    for k,states in batch.items():
        n=len(states)
        if not n:continue
        sizes[k]=n
        a,b,c=zip(*states)
        pack=np.empty((n,20),'f')
        pack[:,:16]=A(a).transpose(0,2,1).reshape(n,16)
        pack[:,16:19]=b
        pack[:,19]=c
        objs[k][0].write(pack)
    sfbo.use()
    sfbo.clear()
    ctx.enable(gl.DEPTH_TEST)
    shadow['lightvp'].write(lightvp.T.tobytes())
    for k,n in sizes.items():
        if k not in ('gem','blade','piece0'):objs[k][2].render(instances=n)
    ctx.disable(gl.DEPTH_TEST)
    fb.use();fb.clear()
    sky['t'].value=t
    sky['theme'].value=int(0 if t<4 else 1 if t<7 else 2 if t<11 else 3)
    skytri.render(vertices=3)
    ctx.enable(gl.DEPTH_TEST)
    zmap.use(2)
    main['vp'].write(vp.T.tobytes())
    main['camera'].value=tuple(cam)
    main['lightvp'].write(lightvp.T.tobytes())
    main['time']=t
    main["focal"]=float(np.linalg.norm(cam-at))+.95
    for k,n in sizes.items():objs[k][1].render(instances=n)
    ctx.disable(gl.DEPTH_TEST)
    ctx.copy_framebuffer(mid,fb)
    picture.build_mipmaps(0,4)
    out.use()
    picture.use(0);logo.use(1)
    screen=vp@V(*aim,1)
    post['focus'].value=tuple(screen[:2]/screen[3]*.5+.5)
    for k,num in dict(time=t,flash=flash,speed=speed,burst=burst,title=title,dim=dim).items():post[k]=num
    quad.render(vertices=3)
    return out.read(components=3,alignment=1)
start=time.monotonic()
if sys.argv[1]=='film':
    proc=subprocess.Popen(f'ffmpeg -hide_banner -loglevel warning -y -f rawvideo -pix_fmt rgb24 -s {w}x{h} -framerate 30 -i - -vf vflip,scale=out_color_matrix=bt709 -c:v libx264 -threads 3 -crf 15 -preset veryfast -pix_fmt yuv420p -colorspace bt709 -color_trc bt709 -color_primaries bt709 -movflags +faststart public/video.mp4'.split(),stdin=subprocess.PIPE)
    for i in range(480):
        proc.stdin.write(frame(i/30))
        if i%15==0:print(i,time.monotonic()-start,flush=True)
    proc.stdin.close();sys.exit(proc.wait())
else:
    for s in sys.argv[1:]:
        data=frame(float(s))
        with open('s'+s+'.ppm','wb') as f:
            f.write(('P6\n%d %d\n255\n'%(w,h)).encode()+data)
    print(time.monotonic()-start)
