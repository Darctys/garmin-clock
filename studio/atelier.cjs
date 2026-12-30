const {createCanvas}=require('canvas')
const path=require('path')
const sharp=require('sharp')
const {sin,cos,abs}=Math
/** @param {number} x @param {number} y */
function hash(x,y){let a=Math.imul(x,374761393)+Math.imul(y,668265263);a=Math.imul(a^(a>>>13),1274126177);return ((a^(a>>>16))>>>0)/4294967296}
/** @param {number} x @param {number} y */
function noise(x,y){let i=Math.floor(x),j=Math.floor(y);x-=i;y-=j;x*=x*(3-2*x);y*=y*(3-2*y);return (1-y)*((1-x)*hash(i,j)+x*hash(i+1,j))+y*((1-x)*hash(i,j+1)+x*hash(i+1,j+1))}
/** @param {number} k */
function material(k){
 const size=454
 const a=createCanvas(size,size),g=a.getContext('2d'),im=g.createImageData(size,size),d=im.data
 for(let j=0,b=0;j<size;j++)for(let i=0;i<size;i++,b+=4){
 let x=(i/size-.5)*454,y=(j/size-.5)*454,n=noise(x/58,y/56),h=noise(x/14,y/16),v=noise(x/4,y/4),grain=hash(i,j),z=.5*n+.27*h+.16*v+.07*grain,r,gc,bl
 if(k===0){
 let f=48*z+38*h+35*grain+22*sin(8*z),gold=Math.max(0,(v*.48+h*.18+grain*.34-.753)*7),vein=Math.max(0,1-abs(sin(x*.022+y*.013+n*4+h*.65+v*.19))*22)
 gold=Math.min(1,gold+vein*grain*.55);r=6+f*.21+gold*196;gc=9+f*.46+gold*124;bl=33+f*1.03+z*39+gold*6
 }else if(k===1){
 let a=x*.9-y*.32+8*n,t=noise(a/3,y/125),f=(.34+.65*(.5+.5*cos(a*.057+1.7*n))**3)*(.48+.68*t+.38*noise(a*2,y/55))
 r=36+194*f;gc=11+112*f*f;bl=6+42*f*f
 }else if(k===2){
 let a=y*.048+x*.04+n*2.4+h*.24,f=8+16*n+8*h+grain*3+9*cos(a)+16*Math.max(0,cos(a*1.1))**18;r=f;gc=f+1;bl=f+5
 }else if(k===3){
 let a=sin(.033*x+.018*y+n*5+h*.88+v*.26),f=8+90*z+42*n+48*Math.exp(-abs(a)*14)
 r=.95*Math.max(0,f-73);gc=f*1.1;bl=f*.8
 }else if(k===4){
 let f=0;for(let m=0;m<3;m++){let u=x*cos(2.13*m)+y*sin(2.13*m);f+=noise(u/4,(y-x)/96)*17+22*Math.max(0,cos(.13*u+n*6+h))**20}
 r=108+f+63*z;gc=154+f+50*z;bl=181+f+35*z
 }else if(k===5){
 let f=239-34*(x*x+y*y)/103058+grain*2+5*n;r=f+7;gc=f;bl=f-18
 }else if(k===6){
 let a=n*12+h*2+v*.35+y*.048,f=19+24*z+grain*3
 r=f+36*sin(a);gc=f+19+34*sin(a+2);bl=f+28+28*cos(a+.8)
 }else{
 let f=45+18*z
 for(let m=0;m<4;m++){let u=x*cos(m*.94)+y*sin(m*.94),p=hash(Math.floor((u+420)/11),m);f+=20*p+28*p*(noise(u/2,100*m)-.5)+30*Math.max(0,cos(u*.57))**34}
 r=f-8;gc=f-4;bl=f+4
 }
 if(x*x+y*y>51529)continue
 d[b]=r;d[b+1]=gc;d[b+2]=bl;d[b+3]=255
 }
 g.putImageData(im,0,0);return a
}

/** @param {number} teeth */
function wheel(teeth){
 const a=createCanvas(448,448),g=a.getContext('2d'),tau=Math.PI*2
 g.scale(4,4);g.translate(56,56)
 const metal=g.createLinearGradient(-34,-39,36,41)
 ;['#595959','#ffffff','#777777','#fafafa','#606060'].forEach((v,i)=>metal.addColorStop(i/4,v))
 g.beginPath()
 for(let i=0;i<teeth;i++){
  for(const [u,r] of [[0,44],[.16,51],[.46,51],[.62,44]]){
   const t=tau*(i+u)/teeth;g.lineTo(r*cos(t),r*sin(t))
  }
 }
 g.closePath();g.moveTo(38,0);g.arc(0,0,38,0,tau);g.fillStyle=metal;g.fill('evenodd')
 g.strokeStyle='#333';g.lineWidth=1;g.stroke()
 for(let i=0;i<5;i++){
  g.rotate(tau/5);g.fillRect(-3,0,6,40);g.fillStyle='#fff';g.fillRect(-3,0,1,38);g.fillStyle=metal
 }
 g.beginPath();g.arc(0,0,13,0,tau);g.fill()
 return a
}
function spring(){
 const a=createCanvas(512,512),g=a.getContext('2d')
 g.scale(4,4);g.translate(64,64)
 g.beginPath()
 for(let i=0;i<=700;i++){let t=i/14,r=5+50*i/700;g.lineTo(r*sin(t),r*cos(t))}
 g.strokeStyle='#91b0c8';g.lineWidth=1.9;g.stroke()
 return a
}
;(async()=>{
 for(let i=0;i<11;i++){
  const name=i<8?'texture'+(18+i):['wheel20','wheel16','spring'][i-8]
  const a=i<8?material(i):i===10?spring():wheel(i===8?20:16)
  const size=i<8?454:i===10?128:112
  await sharp(a.toBuffer()).resize(size,size).png({palette:true,colours:128,dither:0}).toFile(path.join(__dirname,'../resources',name+'.png'))
 }
})()
