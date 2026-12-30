const {createCanvas}=require('canvas')
const sharp=require('sharp')
const path=require('path')
const scale=4
// Seeded value noise with smooth interpolation. All distances are in display pixels.
/** @param {number} x @param {number} y */
function hash(x,y){
 let h=Math.imul(x,374761393)+Math.imul(y,668265263)
 h=Math.imul(h^(h>>>13),1274126177)
 return ((h^(h>>>16))>>>0)/4294967296
}
/** @param {number} x @param {number} y */
function noise(x,y){
 const i=Math.floor(x),j=Math.floor(y)
 x-=i;y-=j
 x*=x*(3-2*x);y*=y*(3-2*y)
 return (1-y)*((1-x)*hash(i,j)+x*hash(i+1,j))+y*((1-x)*hash(i,j+1)+x*hash(i+1,j+1))
}
/** @param {number} x @param {number} y */
function relief(x,y){
 return .52*noise(x/29,y/9)+.28*noise(x/11,y/4)+.14*noise(x/5,y/2)+.06*noise(x/2,y)
}
/** @param {number} texture */
async function surface(texture){
 const size=454*scale,canvas=createCanvas(size,size),c=canvas.getContext('2d')
 const pi=Math.PI,s=scale
 let seed=79;const rnd=()=>((seed=seed*16807%2147483647)/2147483647)
 const rays=Array.from({length:2500},()=>rnd()-.5),lines=Array.from({length:size},()=>rnd()-.5)
 const img=c.createImageData(size,size),d=img.data
 for(let j=0,b=0;j<size;j++)for(let i=0;i<size;i++,b+=4){
 let x=(i+.5)/s-227,y=(j+.5)/s-227,r2=(x*x+y*y)/51529
 if(r2>1)continue
 const r=Math.sqrt(r2),a=Math.atan2(y,x)
 let spec=0,grain=(rnd()-.5)*4,f=.72-.29*r2-.22*y/454
 switch(texture){
 case 0:{
 let sheen=(.5+.5*Math.cos(2*a+1.52))**2
 f=.56+(.51*sheen+.065*Math.cos(4*a-.6)+.10*rays[Math.floor((a/pi+1)*1250)%2500])*Math.min(1,3*r)-.35*r2
 break}
 case 1:{
 const z=194*r+2.7*Math.sin(32*a+5*r),w=194*r+2.7*Math.sin(32*a-5*r)
 const cut=Math.sin(z)*Math.cos(w*.5)
 f+=cut*.17+.09*Math.cos(2*a+1)
 spec=12*cut+Math.pow(Math.max(0,Math.cos(z)),6)*13
 break}
 case 2:{
 const u=(x+240)%12-6,v=(y+240)%12-6,k=Math.max(Math.abs(u),Math.abs(v))
 const edge=Math.abs(u)>Math.abs(v)?u:v
 const bevel=k>5.55?-.52:k>4?-.35*Math.sign(edge):0
 f+=bevel*.8+.05*Math.cos(.14*x)
 spec=bevel*42;break}
 case 3:{
 const u=500+(x+y)*.7071,v=500+(y-x)*.7071
 const pitch=8
 const vertical=(Math.floor(u/pitch)+Math.floor(v/pitch))%2===0
 const along=vertical?u:v,across=vertical?v:u
 const weave=(.5-.5*Math.cos(along*2*pi/pitch))*(vertical?.42:.29)-.25+.055*Math.cos(3.14*across)
 f=.81*f+.74*weave;spec=weave*25;break}
 case 4:{
 const grainLine=lines[i]+.38*Math.sin(x*3.4)
 f=.61-.23*r2+.21*Math.cos(3*x/220+1)+grainLine*.16;spec=grainLine*14;break}
 case 5:{
 const dist=Math.sqrt((x+105)**2+(y+107)**2)
 f=.88-.49*r2-.0006*y
 spec=29*Math.exp(-(dist*dist)/11000)+12*Math.exp(-((r-.936)**2)/.00065)
 grain=0;break}
 case 7:{ // An etched iron matrix with tapered lamellae at several depths.
 f=.43-.23*r2+.12*Math.cos(2*a+1)+.17*noise(x/40,y/48)
 for(let layer=0;layer<5;layer++){
   const angle=[.27,1.21,2.41,.34,2.37][layer]
   const cs=Math.cos(angle),sn=Math.sin(angle)
   const u=x*cs+y*sn,v=y*cs-x*sn
   const pitch=[23,16,19,8,5][layer]
   const k=Math.floor(v/pitch),m=Math.floor((u+180*hash(k,layer))/148)
   const seed=k*59+m+layer*733
   const length=23+48*hash(seed,1)
   const along=((u+180*hash(k,layer))/148-m-.5)*148/length
   if(Math.abs(along)>1)continue
   const across=v-(k+.2+.6*hash(seed,2))*pitch+along*(hash(seed,3)-.5)*6
   const half=pitch*(.06+.32*hash(seed,4))*(1-along*along*.84)
   const edge=half-Math.abs(across)
   if(edge<0)continue
   const polish=.1+.75*hash(seed,5)+.055*Math.sin(across*4)
   f=.28*f+.72*polish
   spec=edge<.7?(across<0?26:-14):0
 }
 break}
 case 8:{ // Aventurine, tiny inclusions are drawn in a separate reflective layer.
 f=.31-.23*r2+.19*noise(x/60,y/60)+.09*noise(x/6,y/6)
 grain*=3;break}
 case 9:{ // Snow: lighting from local changes in height.
 const h=relief(x,y)
 const slope=relief(x+.6,y+1.1)-h
 f=.60-.25*r2+.55*(h-.5)+2.08*slope
 spec=54*slope;break}
 case 10:{ // Tapisserie, stepped square pyramids with milled channels.
 const u=(x+232)%16-8,v=(y+232)%16-8
 const t=Math.abs(u)>Math.abs(v)?u:v,k=Math.abs(t)
 const bevel=k<3.6?.14:k<7.2?-.21*Math.sign(t):-.35
 f=.63-.28*r2+bevel+.04*Math.cos(k*5)
 spec=k>3.2&&k<3.8?16:k>6.8&&k<7.3?-12:0;break}
 case 11:{ // Forged carbon: chopped bundles, each with its own grain direction.
 const u=x+10*noise(x/13,y/14)+3*noise(x/3,y/5),v=y+11*noise(y/16,x/11)+3*noise(y/4,x/3)
 const i=Math.floor(u/16),j=Math.floor(v/12)
 let dist=99,phase=0
 for(let m=i-1;m<=i+1;m++)for(let n=j-1;n<=j+1;n++){
   const dx=u/16-m-hash(m,n),dy=v/12-n-hash(n,m+8)
   const d=dx*dx+dy*dy
   if(d<dist){dist=d;phase=hash(m+44,n)*pi}
 }
 const strand=Math.sin((x*Math.sin(phase)+y*Math.cos(phase))*2.5+1.5*noise(x/5,y/5))
 f=.19+.38*Math.cos(phase+.4)**4+.10*strand-.13*r2+.12*noise(x/11,y/9);break}
 case 12:{ // Linen
 const u=x+.45*noise(x/4,y/18),v=y+.45*noise(x/18,y/4)
 const thread=Math.cos(1.73*u)*Math.cos(1.75*v)
 f+=.085*(Math.sin(3.46*u)+Math.sin(3.5*v))+.12*thread+.12*(noise(u/2,v/2)-.5)
 break}
 case 13:{ // Sandstone
 const h=noise(x*.74,y*.74)
 f+=.21*(noise(x/18,y/18)-.5)+.38*(h-noise(x*.74+.55,y*.74+.6))
 grain*=4;break}
 case 14:{ // Folded steel
 const t=y*.77+x*.29+23*noise(x/67,y/52)+6*noise(x/21,y/22)
 f=.56-.21*r2+.16*Math.sin(t)+.075*Math.sin(2.3*t)+.09*Math.cos(t*.19)
 spec=21*Math.max(0,Math.cos(t))**8;break}
 case 15:{ // Malachite, concentric bands following a distorted mineral boundary
 const u=x+37*noise(x/85,y/65)+9*noise(x/23,y/21)
 const v=y+44*noise(x/54,y/90)+6*noise(x/22,y/18)
 const t=.32*Math.min(Math.hypot(u-112,v+88),Math.hypot(u+146,v-103),Math.hypot(u+32,v+251))
 f=.55-.23*r2+.14*Math.cos(t*.34)+.11*Math.sin(t)+.09*Math.sin(2*t)+.045*Math.sin(t*5)
 break}
 case 16:{ // Veined marble
 const vein=Math.abs(Math.sin(.019*x+.027*y+5*noise(x/112,y/86)+1.2*noise(x/31,y/26)+.34*noise(x/8,y/6)+.15*noise(x/3,y/2)))
 f=.35+.4*noise(x/104,y/92)-.24*r2+.24*Math.exp(-vein*9)+.41*Math.exp(-vein*46)+.09*relief(x,y)
 break}
 case 17:{ // Nacre with layered interference colours
 const t=10*noise(x/94,y/66)+3*noise(x/41,y/23)+.65*noise(x/8,y/6)+.055*y
 const l=.48+.23*Math.sin(t)+.12*Math.cos(2.3*t)+.1*relief(x,y)-.13*r2
 d[b]=201+51*Math.sin(t+.5);d[b+1]=210+45*Math.sin(t+2.5);d[b+2]=228+26*Math.cos(t+1)
 d[b+3]=255*l+grain
 continue}
 case 6:f=.73-.15*r2-.00045*y;grain*=3;break
 }
 const value=255*(f-.12*r**12)+spec*1.8+grain*2
 d[b]=d[b+1]=d[b+2]=255
 d[b+3]=value
 }
 c.putImageData(img,0,0)
 await sharp(canvas.toBuffer()).resize(454,454).png().toFile(path.join(__dirname,'../resources/texture'+texture+'.png'))
}
async function bezel(){
 const canvas=createCanvas(454*scale,454*scale),c=canvas.getContext('2d')
 c.scale(scale,scale); c.translate(227,227)
 /** @param {number} i @param {() => void} draw */
 function rotate(i,draw){c.save();c.rotate(i*Math.PI/30);draw();c.restore()}
 /**
  * @param {number} x
  * @param {number} y
  * @param {number} w
  * @param {number} h
  * @param {string | import('canvas').CanvasGradient} color
  */
 function rect(x,y,w,h,color){c.fillStyle=color;c.fillRect(x,y,w,h)}
 c.textAlign='center';c.textBaseline='middle'
 c.beginPath();c.arc(0,0,217,0,Math.PI*2);c.lineWidth=21;c.strokeStyle="#17191c";c.stroke()
 for(const radius of [206,226]){
   c.beginPath();c.arc(0,0,radius,0,Math.PI*2);c.lineWidth=1.4;c.strokeStyle='#989692';c.stroke()
 }
 for(let i=0;i<60;i++)rotate(i,()=>{

   if(i%5)rect(-.85,-219,1.7,7,'#e3dcc9')
   else{c.font='bold 13px Arial';c.fillStyle='#fff6de';c.fillText(String(i||60).padStart(2,'0'),0,-215)}
 })
 await sharp(canvas.toBuffer()).resize(454,454).png().toFile(path.join(__dirname,'../resources/bezel.png'))
}

/** @param {string} name */
async function overlay(name){
 const small=name==='lathe'||name==='satin'
 const side=small?128:454,size=scale*side
 const canvas=createCanvas(size,size),c=canvas.getContext('2d')
 c.scale(scale,scale);c.translate(side/2,side/2)
 if(small){
   c.beginPath();c.arc(0,0,61,0,2*Math.PI);c.clip()
   if(name==='lathe'){
     for(let i=3;i<62;i+=2.25){
       c.beginPath();c.arc(0,0,i,0,2*Math.PI)
       c.strokeStyle='#ffffff30';c.lineWidth=.7;c.stroke()
       c.beginPath();c.arc(0,0,i+.8,0,2*Math.PI)
       c.strokeStyle='#00000035';c.stroke()
     }
   }
   const g=c.createRadialGradient(-9,-10,1,0,0,61)
   g.addColorStop(0,'#ffffff18');g.addColorStop(.57,'#00000006')
   g.addColorStop(.81,'#00000029');g.addColorStop(.94,'#00000085');g.addColorStop(1,'#000000cc')
   c.fillStyle=g;c.fillRect(-64,-64,128,128)
   // Upper lip casts a shadow. The opposite chamfer catches the light.
   const lip=c.createRadialGradient(3,4,43,0,0,61)
   lip.addColorStop(0,'#00000000');lip.addColorStop(.7,'#00000007')
   lip.addColorStop(1,'#00000095')
   c.fillStyle=lip;c.fillRect(-64,-64,128,128)
   for(let i=0;i<4;i++){
     c.strokeStyle='rgba(255,239,212,'+(.31-i*.07)+')'
     c.lineWidth=1;c.beginPath();c.arc(0,0,60.5-i,-.15,1.85);c.stroke()
   }
 }else if(name==='flecks'){
   for(let i=0;i<1340;i++){
     const x=454*hash(i,2)-227,y=454*hash(i,3)-227
     if(x*x+y*y>51000)continue
     const brightness=hash(i,5)
     const radius=.34+.72*hash(i,4)**6
     c.globalAlpha=.34+.66*brightness**2
     c.fillStyle=i%3?'#ffdf99de':'#edfbfff0'
     c.beginPath();c.arc(x,y,radius,0,Math.PI*2);c.fill()
   }
 }else{
   c.beginPath();c.arc(0,0,227,0,2*Math.PI);c.clip()
   c.globalAlpha=name==='soft'?.48:1
   const edge=c.createRadialGradient(0,0,152,0,0,227)
   edge.addColorStop(0,'#00000000');edge.addColorStop(.83,'#00000014')
   edge.addColorStop(.99,'#00000080');edge.addColorStop(1,'#ffffff52')
   c.fillStyle=edge;c.fillRect(-227,-227,454,454)
   const g=c.createLinearGradient(-140,-172,120,180)
   for(const [p,a] of [[0,61],[.15,23],[.29,13],[.34,3],[.5,0],[.81,0],[1,22]]){
     g.addColorStop(p,'rgba(216,237,255,'+a/255+')')
   }
   c.fillStyle=g;c.fillRect(-227,-227,454,454)
 }
 await sharp(canvas.toBuffer()).resize(side,side).png().toFile(path.join(__dirname,'../resources/'+name+'.png'))
}
// A seamless diagonal reflection map for each metal, sampled inside the hand outlines.
async function finishes(){
 const palettes=[
   ['#525e69','#e8f8ff','#87919e','#ffffff'],
   ['#8a501b','#ffdf85','#b97b30','#fff8d9'],
   ['#824134','#ffc6a1','#c27b61','#fff1df'],
   ['#606059','#c3c0b7','#89867e','#f5f4e9'],
   ['#0a0e14','#494e56','#191e24','#898f98']
 ]
 for(const [index,palette] of palettes.entries()){
   const canvas=createCanvas(128,128),c=canvas.getContext('2d')
   const g=c.createLinearGradient(0,0,128,128)
   for(let repeat=0;repeat<2;repeat++){
     for(const [t,k] of [[0,0],[.19,1],[.33,2],[.57,1],[.65,3],[.72,1],[1,0]]){
       g.addColorStop((repeat+t)/2,palette[k])
     }
   }
   c.fillStyle=g;c.fillRect(0,0,128,128)
   await sharp(canvas.toBuffer()).png().toFile(path.join(__dirname,'../resources/metal'+index+'.png'))
 }
 for(const mode of ['soft','studio']){
   const canvas=createCanvas(260,454),c=canvas.getContext('2d')
   const g=c.createLinearGradient(130,0,249,34)
   for(const [t,a] of [[0,0],[.25,6],[.42,22],[.46,26],[.55,12],[1,0]]){
     g.addColorStop(t,'rgba(222,240,255,'+a/255+')')
   }
   c.globalAlpha=mode==='soft'?.48:1
   c.fillStyle=g;c.fillRect(0,0,260,454)
   await sharp(canvas.toBuffer()).png().toFile(path.join(__dirname,'../resources/sweep-'+mode+'.png'))
 }
}
;(async()=>{
 if(process.argv.includes('--stones')){
   for(let i=15;i<=17;i++)await surface(i)
   return
 }
 await finishes()
 const extra=process.argv.includes('--extra')
 if(!extra)await bezel()
 for(let i=extra?7:0;i<18;i++)await surface(i)
 for(const name of ['lathe','satin','soft','studio','flecks'])await overlay(name)
})()
