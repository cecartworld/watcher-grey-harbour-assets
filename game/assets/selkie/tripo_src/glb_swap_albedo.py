# Replace the embedded baseColor image in a GLB with a new PNG (rebuilds BIN chunk; geometry/skin untouched).
import json,struct,sys
src,png,dst=sys.argv[1:4]
d=open(src,'rb').read()
jl=struct.unpack_from('<I',d,12)[0]; J=json.loads(d[20:20+jl]); bo=20+jl
bl=struct.unpack_from('<I',d,bo)[0]; B=d[bo+8:bo+8+bl]
mat=J['materials'][0]; ti=mat['pbrMetallicRoughness']['baseColorTexture']['index']
ii=J['textures'][ti]['source']; tbv=J['images'][ii]['bufferView']
new=open(png,'rb').read(); out=bytearray()
for i,bv in enumerate(J['bufferViews']):
    data=new if i==tbv else B[bv.get('byteOffset',0):bv.get('byteOffset',0)+bv['byteLength']]
    while len(out)%4: out+=b'\0'
    bv['byteOffset']=len(out); bv['byteLength']=len(data); out+=data
while len(out)%4: out+=b'\0'
J['buffers'][0]['byteLength']=len(out)
js=json.dumps(J,separators=(',',':')).encode()
while len(js)%4: js+=b' '
f=open(dst,'wb'); f.write(struct.pack('<III',0x46546C67,2,12+8+len(js)+8+len(out)))
f.write(struct.pack('<II',len(js),0x4E4F534A)); f.write(js); f.write(struct.pack('<II',len(out),0x004E4942)); f.write(out)
print(dst,'materials',len(J['materials']),'images',[im.get('name') for im in J['images']],'anims',len(J.get('animations',[])))
