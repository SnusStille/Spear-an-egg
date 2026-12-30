import React from "react";
import {registerRoot, Composition, AbsoluteFill, Interactive, Sequence, useCurrentFrame, useVideoConfig, interpolate, staticFile} from "remotion";
import {Video, Audio} from "@remotion/media";
import {loadFont} from "@remotion/fonts";

loadFont({family:"Lilita", url:staticFile("lilita-one-latin-400-normal.woff2")});


const ink="#140d38";
const Comic = ({children}) => {
  const frame=useCurrentFrame();
  const {durationInFrames}=useVideoConfig();
  const scale=interpolate(frame,[0,4,8,12,durationInFrames-6,durationInFrames-1],[.79,1.075,.976,1,1.022,.88],{extrapolateRight:"clamp"});
  const exit=interpolate(frame,[durationInFrames-5,durationInFrames-1],[1,0],{extrapolateLeft:"clamp"});
  return <AbsoluteFill style={{fontFamily:"Lilita",fontWeight:400,textAlign:"center",lineHeight:1.04,opacity:exit,whiteSpace:"nowrap"}}>
    <div style={{position:"absolute",top:175,left:90,width:850,transformOrigin:"50% 140px",scale,rotate:(-3+1.15*Math.sin(frame*.126))+"deg",translate:"0 "+(-6*Math.sin(frame*.169))+"px",color:"white",WebkitTextStroke:"20px "+ink,paintOrder:"stroke fill",filter:"drop-shadow(0 6px 0 #140D38) drop-shadow(0 6px 5px #1704477f)"}}>
      {children}
    </div>
  </AbsoluteFill>
};

const Challenge=()=> <Comic>
  <Interactive.Div name="Challenge" style={{fontSize:102,letterSpacing:1}}>CAN YOU</Interactive.Div>
  <Interactive.Div name="Crack" style={{fontSize:166,color:"#fff035",letterSpacing:-4}}>CRACK IT?</Interactive.Div>
</Comic>;

const Attack=()=> <Comic>
  <Interactive.Div name="Team" style={{fontSize:155,color:"#fff344",marginTop:46}}>TEAM UP!</Interactive.Div>
</Comic>;

const Cinder=()=> <Comic>
  <Interactive.Div name="Cinder unlock" style={{fontSize:80,color:"#fffcec",letterSpacing:3,marginTop:34}}>3 RESCUE WINS</Interactive.Div>
  <Interactive.Div name="Cinder" style={{fontSize:130,color:"#ffdf2e",letterSpacing:-1}}>CINDER KITE</Interactive.Div>
</Comic>;

const Aurora=()=> <Comic>
  <Interactive.Div name="Aurora unlock" style={{fontSize:80,color:"#fffcec",letterSpacing:3,marginTop:12}}>8 RESCUE WINS</Interactive.Div>
  <Interactive.Div name="Aurora" style={{fontSize:113,color:"#63fff2",letterSpacing:-1}}>AURORA FAWN</Interactive.Div>
</Comic>;

const Question=()=> <Comic>
  <Interactive.Div name="Choose" style={{fontSize:117,letterSpacing:1,marginTop:46}}>WHO’S YOUR</Interactive.Div>
  <Interactive.Div name="Your pick" style={{fontSize:154,color:"#fff035",letterSpacing:-2}}>FAVORITE?</Interactive.Div>

</Comic>;

const Duo=()=> {
  const f=useCurrentFrame();
  const {durationInFrames}=useVideoConfig();
  return <>
    <Comic>
      <Interactive.Div name="Spear" style={{fontSize:184,letterSpacing:-3,color:"#fff8de",marginTop:-15}}>SPEAR</Interactive.Div>
      <div style={{display:"flex",alignItems:"center",justifyContent:"center",marginTop:-23,gap:12}}>
        <Interactive.Div name="An" style={{fontSize:108,color:"#84faff",rotate:"-6deg"}}>AN</Interactive.Div>
        <Interactive.Div name="Egg" style={{fontSize:199,color:"#ffe327",letterSpacing:-4}}>EGG!</Interactive.Div>
      </div>
    </Comic>
    {[0,1,2,3].map((v)=>{
      const x=[183,861,185,877][v],y=[430,310,215,421][v],z=0.15+Math.pow(Math.max(0,Math.sin(.19*f+v*1.72)),3);
      return <svg key={v} width="94" height="94" viewBox="-50 -50 100 100" style={{position:"absolute",top:y-47,left:x-47,rotate:(f*1.6+v*22)+"deg",scale:z,opacity:Math.min(1,f/5,(durationInFrames-f)/6)}}>
        <path d="M0 -46 Q4 -8 34 0 Q4 8 0 46 Q-4 8 -34 0 Q-4 -8 0 -46Z" fill="#ffffbc" stroke="#1b093e" strokeWidth="6"/>
      </svg>
    })}
    <div style={{position:"absolute",left:100,top:1422,width:830,opacity:interpolate(f,[0,5,durationInFrames-6,durationInFrames-1],[0,1,1,0]),scale:interpolate(f,[0,8,14,24,44,55,72],[.5,1.07,1,1,1.047,1,1.03],{extrapolateRight:"clamp"}),rotate:"-2deg",textAlign:"center"}}>
      <Interactive.Div name="Play" style={{fontFamily:"Lilita",fontSize:96,color:"#fffef3",WebkitTextStroke:"19px #16073e",paintOrder:"stroke fill",filter:"drop-shadow(0 8px 0 #16073e)"}}>PLAY ON ROBLOX</Interactive.Div>
    </div>
  </>;
};

const Rescue=()=> {
  const {fps}=useVideoConfig();
  return <AbsoluteFill style={{background:"#170437"}}>
    <Video name="Spear aim" src={staticFile("first.mp4")} durationInFrames={2*fps} muted />
    <Video name="3D rescue" src={staticFile("video.mp4")} from={2*fps} trimBefore={2*fps} durationInFrames={14*fps} muted />
    <Audio name="Score and effects" src={staticFile("audio.wav")}/>
    <Sequence name="Hook" durationInFrames={2*fps}><Challenge/></Sequence>
    <Sequence name="Throw" from={2*fps} durationInFrames={2*fps}><Attack/></Sequence>
    <Sequence name="Fire" from={4*fps+9} durationInFrames={3*fps-9}><Cinder/></Sequence>
    <Sequence name="Ice" from={8*fps+9} durationInFrames={3*fps-9}><Aurora/></Sequence>
    <Sequence name="Question" from={11*fps} durationInFrames={2*fps}><Question/></Sequence>
    <Sequence name="Finish" from={13*fps} durationInFrames={2.7*fps}><Duo/></Sequence>
  </AbsoluteFill>;
};
const Root=()=> <Composition id="Rescue" component={Rescue} width={1080} height={1920} fps={30} durationInFrames={480}/>;
registerRoot(Root);
