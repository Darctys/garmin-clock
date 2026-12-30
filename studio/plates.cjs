const {createCanvas}=require('canvas')
const sharp=require('sharp')
const path=require('path')
const scale=4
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

/** @param {number} theme */
async function counter(theme){
 const canvas=createCanvas(128*scale,128*scale),c=canvas.getContext('2d')
 const light=[7,9,12].includes(theme)
 const surface=['#25282c','#f4dba0','#07241d','#cae8f3','#140f12','#131518','#f1ecd8'][theme-6]
 c.scale(scale,scale);c.translate(64,64)
 const bevel=c.createLinearGradient(-36,-50,36,50)
 const warm=theme===7||theme===8||theme===10
 ;[warm?'#8b532b':'#464b51',warm?'#ffdda9':'#fcfcff','#514943',warm?'#f6c588':'#dbdad6','#424448'].forEach((v,i)=>bevel.addColorStop(i/4,v))
 c.beginPath();c.arc(0,0,63,0,Math.PI*2);c.fillStyle=bevel;c.fill()
 c.beginPath();c.arc(0,0,61,0,Math.PI*2);c.fillStyle=surface;c.fill()
 c.lineWidth=.55;c.strokeStyle=light?'#291a121c':'#ffffff15'
 for(let r=1;r<60;r+=1.6){c.beginPath();c.arc(0,0,r,0,Math.PI*2);c.stroke()}
 const shadow=c.createRadialGradient(-7,-12,1,0,0,61)
 shadow.addColorStop(0,'#ffffff15');shadow.addColorStop(.7,'#00000008');shadow.addColorStop(1,'#0007')
 c.beginPath();c.arc(0,0,61,0,Math.PI*2);c.fillStyle=shadow;c.fill()
 c.fillStyle=light?'#16191e':'#fff2d9'
 for(let j=-12;j<=12;j++){
   c.save();c.rotate(j*Math.PI/18);c.fillRect(j%3?-1:-1.5,-56,j%3?2:3,j%3?5:9);c.restore()
 }
 await sharp(canvas.toBuffer()).resize(128,128).png({palette:true,colours:128}).toFile(path.join(__dirname,'../resources','counter'+theme+'.png'))
}
;(async()=>{
 await bezel()
 for(let i=0;i<7;i++)await surface(i)
 for(let i=6;i<13;i++)await counter(i)
})()
