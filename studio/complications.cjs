const {createCanvas}=require('canvas')
const sharp=require('sharp')
const path=require('path')
const metals=[
 ['#283540','#ecfaff','#838e98','#fff','#58616d'],
 ['#5e3611','#ffe8a2','#b27a23','#ffedba','#825319'],
 ['#5c291d','#ffd3ae','#bc6a51','#ffdfcd','#8c4430'],
 ['#333334','#c4c2b7','#7b7a73','#e4e1d5','#646160'],
 ['#090c10','#62676b','#131920','#50575f','#06090d']
]
/** @typedef {string|import('canvas').CanvasGradient} Paint */
/** @param {number} index @param {boolean} lunar */
async function plate(index,lunar){
 const metal=metals[index],pi=Math.PI
 const w=lunar?182:160,h=lunar?106:160
 const canvas=createCanvas(w*4,h*4),c=canvas.getContext('2d')
 c.scale(4,4);c.translate(w/2,h/2)
 let seed=7315
 const rnd=()=> (seed=seed*16807%2147483647)/2147483647
 /** @param {number} r */
 function finish(r){
   const g=c.createLinearGradient(-r,-r,r,r)
   metal.forEach((v,i)=>g.addColorStop(i/4,v))
   return g
 }
 /** @param {number} x @param {number} y @param {number} r @param {Paint} color */
 function disk(x,y,r,color){
   c.fillStyle=color;c.beginPath();c.arc(x,y,r,0,2*pi);c.fill()
 }
 /** @param {number} x @param {number} y @param {number} r @param {number} n */
 function wheel(x,y,r,n){
   c.save();c.translate(x,y);c.rotate(rnd())
   const g=finish(r)
   c.fillStyle=g
   for(let i=0;i<n;i++){c.rotate(2*pi/n);c.fillRect(-1.8,-r-3,3.6,7)}
   c.beginPath();c.arc(0,0,r-2,0,2*pi);c.lineWidth=5;c.strokeStyle=g;c.stroke()
   for(let i=0;i<6;i++){c.rotate(pi/3);c.fillRect(-2,-r+2,4,r-2)}
   disk(0,0,8,g);disk(0,0,4,'#750e2b');disk(-1,-1,1.6,'#ff8391')
   c.restore()
 }
 if(lunar){
   c.beginPath();c.moveTo(-84,22);c.bezierCurveTo(-72,-71,72,-71,84,22)
   c.quadraticCurveTo(36,-1,0,39);c.quadraticCurveTo(-36,-1,-84,22);c.closePath()
   c.lineWidth=8;c.strokeStyle=finish(65);c.stroke();c.clip()
   const sky=c.createLinearGradient(0,-48,0,40)
   sky.addColorStop(0,'#020614');sky.addColorStop(.5,'#162c54');sky.addColorStop(1,'#040a1c')
   c.fillStyle=sky;c.fillRect(-91,-53,182,106)
   for(let i=0;i<100;i++)disk(rnd()*174-87,rnd()*91-49,.45+rnd()*1.1,i%3?'#f3cc81':'#deecff')
   const g=c.createRadialGradient(-15,-21,0,0,-7,32)
   ;['#fffcdf','#f3dba0','#c79f55','#644429'].forEach((v,i)=>g.addColorStop(i/3,v))
   disk(0,-7,32,g);c.clip()
   for(let i=0;i<500;i++){
     const x=rnd()*65-32,y=rnd()*65-39,r=.4+rnd()**6*5
     disk(x,y,r,'#60452e1d');c.beginPath();c.arc(x,y,r,.31,2.1)
     c.strokeStyle='#ffeaaa53';c.lineWidth=.6;c.stroke()
   }
 }else{
   disk(0,0,79,finish(79));disk(0,0,74,'#090d13');c.clip()
   for(let i=1;i<38;i++){
     c.beginPath();c.arc(0,0,2*i,0,2*pi);c.lineWidth=.7;c.strokeStyle='#ffffff21';c.stroke()
   }
   wheel(-44,-34,33,26);wheel(34,-43,38,30);wheel(54,27,30,25);wheel(-52,36,33,30)
   disk(0,6,42,'#161b22')
   c.beginPath()
   for(let i=0;i<620;i++)c.lineTo((3+i*.055)*Math.sin(i/8),6+(3+i*.055)*Math.cos(i/8))
   c.strokeStyle='#809399';c.lineWidth=1;c.stroke();wheel(0,6,42,30)
   c.beginPath();c.moveTo(-85,0);c.lineTo(-9,-5);c.lineTo(12,-3);c.lineTo(16,9)
   c.lineTo(1,19);c.lineTo(-79,15);c.closePath();c.fillStyle=finish(34);c.fill()
   disk(0,6,11,finish(13));disk(0,6,6,'#510925');disk(-2,4,2,'#ffc9d5')
   for(const x of [-59,-34]){
     disk(x,7,6,'#151d2d');c.beginPath();c.moveTo(x-3,9);c.lineTo(x+3,5)
     c.lineWidth=1.5;c.strokeStyle='#bdbcc0';c.stroke()
   }
 }
 const file=(lunar?'moon':'movement')+index+'.png'
 await sharp(canvas.toBuffer()).resize(w,h).png().toFile(path.join(__dirname,'../resources',file))
}
;(async()=>{for(let i=0;i<metals.length;i++){await plate(i,true);await plate(i,false)}})()
