import * as T from './three.module.min.js';

import { RoomEnvironment } from './studio.js';

const smooth = (a, b, value) => T.MathUtils.smoothstep(value, a, b);

export function makeBand(view) {
  const renderer = new T.WebGLRenderer({alpha:true, antialias:true, powerPreference:'low-power'});
  renderer.setPixelRatio(Math.min(devicePixelRatio || 1, 1.7));
  renderer.toneMapping = T.ACESFilmicToneMapping;
  renderer.toneMappingExposure = 1.16;
  const scene = new T.Scene();
  // The metal reflects broad studio panels as it turns.
  const studio = new RoomEnvironment(renderer);
  const prefilter = new T.PMREMGenerator(renderer);
  scene.environment = prefilter.fromScene(studio, .035).texture;
  prefilter.dispose();
  studio.dispose();
  const camera = new T.OrthographicCamera(-3, 3, 3, -3, .1, 60);
  camera.position.set(4, 3.0, 6);
  camera.lookAt(0, 0, 0);
  const assembly = new T.Group();
  scene.add(assembly);
  const parts = Array.from({length:7}, () => new T.Group());
  assembly.add(...parts);
  const [pack, lid, cell, board, optics, base, strap] = parts;
  const mat = (color, metalness=.18, roughness=.42) => new T.MeshStandardMaterial({color,metalness,roughness});
  const graphite=mat(0x33373a,.84,.32), edge=mat(0x757978,.90,.23), dark=mat(0x202329), black=mat(0x0e141a), silver=mat(0xc9ced2,.72), gold=mat(0xc39f53,.55), sage=mat(0x727b60,.82,.34);
  function mesh(parent, geometry, material,x,y,z) {
    const obj=new T.Mesh(geometry,material);
    obj.position.set(x,y,z);
    parent.add(obj);
    return obj;
  }
  // Rounded solids are drawn in the XZ plane with the skin-facing plane below.
  function plate(parent,x,y,z,w,d,h,r,material,wall=0) {
    const s=new T.Shape(), a=w/2, b=d/2;
    r=Math.min(r,a,b);
    s.moveTo(-a+r,-b); s.lineTo(a-r,-b); s.quadraticCurveTo(a,-b,a,-b+r);
    s.lineTo(a,b-r); s.quadraticCurveTo(a,b,a-r,b); s.lineTo(-a+r,b);
    s.quadraticCurveTo(-a,b,-a,b-r); s.lineTo(-a,-b+r); s.quadraticCurveTo(-a,-b,-a+r,-b);
    if (wall) {
      const hole=new T.Path();
      hole.absellipse(0,0,a-wall,b-wall,0,2*Math.PI,true,0);
      s.holes.push(hole);
    }
    const bevel=Math.min(.042,h/4,wall ? wall/3 : Infinity);
    const g=new T.ExtrudeGeometry(s,{depth:h-2*bevel,bevelEnabled:true,bevelSegments:3,steps:1,curveSegments:8,bevelSize:bevel,bevelThickness:bevel});
    g.rotateX(-Math.PI/2);
    return mesh(parent,g,material,x,y+bevel,z);
  }
  function disc(parent,x,y,z,r,h,material) {
    return mesh(parent,new T.CylinderGeometry(r,r,h,24),material,x,y,z);
  }
  // Continuous woven loop with texture coordinates running around the wrist.
  const swatch=document.createElement('canvas'); swatch.width=swatch.height=128;
  const c=swatch.getContext('2d');
  // Alternating, overlapping yarns with fibre highlights in each knit stitch.
  c.fillStyle='#181a1a'; c.fillRect(0,0,128,128);
  c.lineCap='round';
  for (let row=-1;row<18;row++) for(let col=-2;col<18;col++) {
    const x=col*8+(row%2)*4, y=row*8;
    for(const [width,color,offset] of [[4.3,'#282a29',0],[2.2,'#454744',-.4],[.65,'#72746e',-.9]]){
      c.beginPath();c.strokeStyle=color;c.lineWidth=width;
      c.moveTo(x+offset,y);c.quadraticCurveTo(x+6+offset,y+2,x+3+offset,y+7);c.stroke();
    }
  }
  const weave=new T.CanvasTexture(swatch);
  weave.colorSpace=T.SRGBColorSpace; weave.wrapS=weave.wrapT=T.RepeatWrapping; weave.repeat.set(2.3,10);
  weave.anisotropy=Math.min(4,renderer.capabilities.getMaxAnisotropy());
  const textile=new T.MeshPhysicalMaterial({color:0xb9bbb7,map:weave,bumpMap:weave,bumpScale:.012,roughness:.89,sheen:.65,sheenColor:0x5e605b,sheenRoughness:.82});
  const vertices=[],uv=[],indices=[];
  const section=[[-.51,-.035],[-.55,-.012],[-.55,.022],[-.51,.045],[.51,.045],[.55,.022],[.55,-.012],[.51,-.035],[-.51,-.035]];
  for(let i=0;i<=144;i++){
    const t=.54+i/144*(2*Math.PI-1.08);
    section.forEach(([x,r],j)=>{
      vertices.push(x,(1.0+r)*Math.cos(t)-.18,(1.63+r)*Math.sin(t));
      uv.push(x+.55,i/144);
      if(i<144 && j<section.length-1){
        const n=i*section.length+j,m=n+section.length;
        indices.push(n,m,n+1,m,m+1,n+1);
      }
    });
  }
  const loop=new T.BufferGeometry();
  loop.setAttribute('position',new T.Float32BufferAttribute(vertices,3)); loop.setAttribute('uv',new T.Float32BufferAttribute(uv,2));
  loop.setIndex(indices);loop.computeVertexNormals();textile.side=T.DoubleSide;
  mesh(strap,loop,textile,0,0,0);
  for(const x of [-.57,.57]) plate(strap,x,-1.16,0,.08,.35,.11,.035,edge);
  plate(strap,0,-1.18,.15,1.14,.075,.08,.035,edge);
  plate(strap,0,-1.18,-.15,1.14,.075,.08,.035,edge);

  for (const z of [-.80,.80]) {
    plate(base,0,.665,z,1.02,.23,.13,.08,dark);
    for(const x of [-.53,.53]) {
      const pin=disc(base,x,.74,z,.045,.022,edge);
      pin.rotation.z=Math.PI/2;
    }
  }
  plate(base,0,.72,0,1.25,1.86,.12,.26,dark);
  plate(base,0,.70,0,.56,.64,.055,.14,black);
  for(const x of [-.38,.38]) plate(base,x,.70,0,.13,.48,.035,.06,silver);
  plate(optics,0,.845,0,.61,.75,.08,.12,black);
  for(const [x,z,color] of [[-.12,-.12,0x706553],[.12,-.12,0x693a42],[0,.14,0x37665b]]) disc(optics,x,.931,z,.083,.018,mat(color,.36,.22));
  plate(board,0,.94,0,1.10,1.57,.055,.16,mat(0x215343));
  plate(board,-.14,1.00,-.31,.54,.6,.078,.045,silver);
  plate(board,.20,1.00,.38,.29,.29,.065,.025,black);
  for(let i=0;i<12;i++){
    const x=(i%4)*.17-.28, z=.08+Math.floor(i/4)*.18;
    if(x>.05 && z>.2)continue;
    plate(board,x,1.00,z,.087,.043,.023,.009,i%3?gold:black);
  }
  for(const x of [-.43,.43]) for(const z of [-.61,.61]) disc(board,x,1.003,z,.041,.012,gold);
  plate(cell,0,1.088,0,.97,1.39,.14,.12,silver);
  plate(cell,0,1.095,.64,.93,.13,.135,.04,mat(0xc99649));
  plate(lid,0,.839,0,1.25,1.87,.407,.26,graphite,.065);
  plate(lid,0,1.24,0,1.25,1.87,.17,.26,graphite);
  for(const x of [-.60,.60]) plate(lid,x,1.27,0,.055,1.32,.06,.025,edge);
  plate(pack,0,1.417,0,1.23,1.84,.16,.36,sage);
  plate(pack,0,1.48,.935,.31,.023,.065,.02,black);
  disc(pack,0,1.58,-.56,.022,.007,mat(0xdcebd7));
  // Directional satin grain and laser-marked wordmark on the removable cap.
  const finish=document.createElement('canvas');
  finish.width=finish.height=256;
  const brush=finish.getContext('2d');
  for(let i=0;i<256;i++){
    const shade=Math.round(177+15*Math.sin(i*71.21)+13*Math.cos(i*5.82));
    brush.fillStyle='rgb('+[shade,shade,shade].join(',')+')';
    brush.fillRect(0,i,256,1);
  }
  sage.roughnessMap=new T.CanvasTexture(finish);
  sage.roughness=.41;
  const satin=new T.CanvasTexture(finish);
  satin.wrapS=satin.wrapT=T.RepeatWrapping;
  sage.bumpMap=satin; sage.bumpScale=.0018;
  const label=document.createElement('canvas');label.width=512;label.height=96;
  const ink=label.getContext('2d');ink.fillStyle='#ced1bd';ink.textAlign='center';
  ink.font='500 40px sans-serif';ink.fillText('B H A R A T I',256,62);
  const mark=new T.CanvasTexture(label);mark.colorSpace=T.SRGBColorSpace;
  const print=mesh(pack,new T.PlaneGeometry(.76,.14),new T.MeshBasicMaterial({map:mark,transparent:true,depthWrite:false}),0,1.579,.55);
  print.rotation.x=-Math.PI/2;
  // Keep the module low against the wrist while preserving each moving part's pivot.
  for(const part of parts.slice(0,6)){
    part.scale.set(.85,.72,1.12);
    part.children.forEach(child=>{child.position.y+=.28;});
  }
  // Camber the finished shell to the wrist. Apply the same surface to the port,
  // wordmark and indicator so they stay seated through the entire rotation.
  for (const part of [pack,lid,base]) {
    for (const item of part.children) {
      item.updateMatrix();
      const geometry=item.geometry;
      geometry.applyMatrix4(item.matrix);
      const pos=geometry.attributes.position;
      const normal=geometry.attributes.normal;
      const n=new T.Vector3();
      for(let i=0;i<pos.count;i++){
        const x=pos.getX(i), y=pos.getY(i), z=pos.getZ(i);
        const width=1-.07*z*z;
        pos.setXYZ(i,x*width,y-.145*z*z-.045*x*x,z);
        // Inverse-transpose of the bend preserves continuous bevel highlights.
        n.fromBufferAttribute(normal,i);
        n.x=(n.x+.09*x*n.y)/width;
        n.z+=.14*x*z*n.x+.29*z*n.y;
        n.normalize(); normal.setXYZ(i,n.x,n.y,n.z);
      }
      geometry.computeBoundingSphere();
      item.position.set(0,0,0); item.rotation.set(0,0,0);
    }
  }
  strap.scale.x=.88;
  scene.add(new T.HemisphereLight(0xe6f0ff,0x817763,.7));
  for(const [x,y,z,intensity,color] of [[4,6,3,2,0xfff3db],[-4,2,-2,1.8,0xc4d9ff],[1,-2,4,1,0xc6d2e0]]){
    const light=new T.DirectionalLight(color,intensity);light.position.set(x,y,z);scene.add(light);
  }
  renderer.domElement.setAttribute('aria-hidden','true');
  view.append(renderer.domElement);
  function resize(){
    const w=Math.max(1,view.clientWidth),h=Math.max(1,view.clientHeight);
    renderer.setSize(w,h,false);
    const half=Math.max(2.05,2.14*h/w);
    camera.left=-half*w/h;camera.right=half*w/h;camera.top=half;camera.bottom=-half;
    camera.updateProjectionMatrix();
  }
  function draw(progress){
    const orbit=smooth(0,.32,progress);
    assembly.rotation.z=-.14*(1-smooth(.32,.6,progress));
    assembly.rotation.y=-.37+2*Math.PI*orbit;
    const joints=parts.slice(1).map((_,i)=>smooth(.33+i*.088,.48+i*.088,progress));
    const spread=joints.reduce((a,b)=>a+b,0);
    let lift=spread*.53/2;
    parts.forEach((part,i)=>{part.position.y=lift;if(i<joints.length)lift-=joints[i]*.53;});
    pack.position.z=.52*joints[0];
    assembly.scale.setScalar(1.09-.38*spread/6);
    assembly.position.y=-.17;
    renderer.render(scene,camera);
  }
  resize();
  return {resize,draw,canvas:renderer.domElement};
}
